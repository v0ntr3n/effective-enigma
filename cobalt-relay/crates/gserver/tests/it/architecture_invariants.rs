//! Executable architecture and crate-boundary invariants for the `cobalt-relay` workspace.
//!
//! Enforces:
//! 1. Directed acyclic crate boundaries via an explicit per-crate allowlist checked against
//!    `cargo metadata --format-version 1 --no-deps --locked` across ALL dependency kinds
//!    (`normal`, `dev`, `build`), optional dependencies, target-specific dependencies, and
//!    renamed packages.
//! 2. Workspace lint inheritance (`[lints] workspace = true`) and `unsafe_code = "forbid"`
//!    across all workspace members.

use std::collections::{BTreeMap, BTreeSet};
use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;

use gserver_player::JsonValue;

#[derive(Debug, Clone, PartialEq, Eq)]
struct WorkspaceDepEdge {
    from: String,
    to: String,
    kind: String,
    optional: bool,
    target: Option<String>,
    rename: Option<String>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
struct BoundaryViolation {
    from: String,
    to: String,
    kind: String,
    optional: bool,
    target: Option<String>,
    rename: Option<String>,
    remediation: String,
}

impl BoundaryViolation {
    fn format_diagnostic(&self) -> String {
        let mut qualifiers = Vec::new();
        if self.optional {
            qualifiers.push("optional".to_string());
        }
        if let Some(ref tgt) = self.target {
            qualifiers.push(format!("target={tgt}"));
        }
        if let Some(ref alias) = self.rename {
            qualifiers.push(format!("alias={alias}"));
        }
        let qual_str = if qualifiers.is_empty() {
            String::new()
        } else {
            format!(" [{}]", qualifiers.join(", "))
        };
        format!(
            "forbidden crate dependency: {} -> {} (kind={}{qual_str}); remediation: {}",
            self.from, self.to, self.kind, self.remediation
        )
    }
}

/// Explicit project-owned dependency allowlist for the `cobalt-relay` workspace.
///
/// Layering:
/// - Tier 0 (Foundation, zero workspace deps): `gserver-protocol`, `gserver-http`, `gserver-static-blobs`
/// - Tier 1 (Data): `gserver-data` -> `gserver-protocol`, `gserver-static-blobs`
/// - Tier 2 (Player / Catalog / QA):
///   - `gserver-player` -> `gserver-data`
///   - `gserver-rpc-catalog` -> `gserver-protocol`
///   - `gserver-qa-harness` -> `gserver-http`, `gserver-protocol`
/// - Tier 3 (Gameplay + Unified State Sync):
///   - `gserver-gameplay` -> `gserver-data`, `gserver-player`, `gserver-protocol`
/// - Tier 4 (Domain Events & Player RPC Handlers):
///   - `gserver-events` -> `gserver-data`, `gserver-gameplay`, `gserver-player`, `gserver-protocol`
/// - Tier 5 (Thin Composition Root & Transport):
///   - `gserver` -> all runtime crates (never `gserver-qa-harness`)
fn workspace_allowlist() -> BTreeMap<&'static str, &'static [&'static str]> {
    BTreeMap::from([
        ("gserver-protocol", &[][..]),
        ("gserver-http", &[][..]),
        ("gserver-static-blobs", &[][..]),
        (
            "gserver-data",
            &["gserver-protocol", "gserver-static-blobs"][..],
        ),
        ("gserver-player", &["gserver-data"][..]),
        (
            "gserver-gameplay",
            &["gserver-data", "gserver-player", "gserver-protocol"][..],
        ),
        (
            "gserver-events",
            &[
                "gserver-data",
                "gserver-gameplay",
                "gserver-http",
                "gserver-player",
                "gserver-protocol",
                "gserver-rpc-catalog",
            ][..],
        ),
        ("gserver-rpc-catalog", &["gserver-protocol"][..]),
        (
            "gserver-qa-harness",
            &["gserver-http", "gserver-protocol"][..],
        ),
        (
            "gserver",
            &[
                "gserver-data",
                "gserver-events",
                "gserver-gameplay",
                "gserver-http",
                "gserver-player",
                "gserver-protocol",
                "gserver-rpc-catalog",
            ][..],
        ),
    ])
}

fn check_boundary_policy(
    workspace_crates: &BTreeSet<String>,
    edges: &[WorkspaceDepEdge],
    allowlist: &BTreeMap<&str, &[&str]>,
) -> Result<(), Vec<BoundaryViolation>> {
    let mut violations = Vec::new();

    for crate_name in workspace_crates {
        if !allowlist.contains_key(crate_name.as_str()) {
            violations.push(BoundaryViolation {
                from: crate_name.clone(),
                to: "<unregistered-workspace-crate>".to_string(),
                kind: "manifest".to_string(),
                optional: false,
                target: None,
                rename: None,
                remediation: format!(
                    "add `{crate_name}` to `workspace_allowlist()` in architecture_invariants.rs with its approved layer dependencies"
                ),
            });
        }
    }

    for edge in edges {
        if !workspace_crates.contains(&edge.from) || !workspace_crates.contains(&edge.to) {
            continue;
        }
        let allowed = allowlist.get(edge.from.as_str()).copied().unwrap_or(&[]);
        if !allowed.contains(&edge.to.as_str()) {
            let allowed_display = if allowed.is_empty() {
                "none (foundation crate)".to_string()
            } else {
                allowed.join(", ")
            };
            violations.push(BoundaryViolation {
                from: edge.from.clone(),
                to: edge.to.clone(),
                kind: edge.kind.clone(),
                optional: edge.optional,
                target: edge.target.clone(),
                rename: edge.rename.clone(),
                remediation: format!(
                    "remove `{}` from `{}`'s {} dependencies (allowed workspace deps for `{}`: {}) or move shared types into a lower-tier foundation crate",
                    edge.to, edge.from, edge.kind, edge.from, allowed_display
                ),
            });
        }
    }

    if violations.is_empty() {
        Ok(())
    } else {
        Err(violations)
    }
}

fn workspace_root() -> PathBuf {
    let manifest_dir = Path::new(env!("CARGO_MANIFEST_DIR"));
    manifest_dir
        .parent()
        .and_then(Path::parent)
        .expect("gserver crate must live at <workspace>/crates/gserver")
        .to_path_buf()
}

fn load_workspace_edges_from_cargo_metadata(
    ws_root: &Path,
) -> (BTreeSet<String>, Vec<WorkspaceDepEdge>) {
    let cargo = std::env::var("CARGO").unwrap_or_else(|_| "cargo".to_string());
    let output = Command::new(cargo)
        .current_dir(ws_root)
        .args(["metadata", "--format-version", "1", "--no-deps", "--locked"])
        .output()
        .expect("failed to execute `cargo metadata --format-version 1 --no-deps --locked`");
    assert!(
        output.status.success(),
        "cargo metadata failed (exit {:?}): {}",
        output.status.code(),
        String::from_utf8_lossy(&output.stderr)
    );

    let json_text =
        String::from_utf8(output.stdout).expect("cargo metadata output must be valid UTF-8");
    let root = JsonValue::parse(&json_text).expect("cargo metadata must emit valid JSON");

    let ws_member_ids: BTreeSet<String> = root
        .get("workspace_members")
        .and_then(JsonValue::as_array)
        .expect("metadata missing workspace_members")
        .iter()
        .filter_map(|v| v.as_str().map(ToOwned::to_owned))
        .collect();

    let packages = root
        .get("packages")
        .and_then(JsonValue::as_array)
        .expect("metadata missing packages");

    let mut ws_crates = BTreeSet::new();
    let mut raw_edges = Vec::new();

    for pkg in packages {
        let Some(pkg_id) = pkg.get("id").and_then(JsonValue::as_str) else {
            continue;
        };
        if !ws_member_ids.contains(pkg_id) {
            continue;
        }
        let pkg_name = pkg
            .get("name")
            .and_then(JsonValue::as_str)
            .expect("package missing name")
            .to_string();
        ws_crates.insert(pkg_name.clone());

        if let Some(deps) = pkg.get("dependencies").and_then(JsonValue::as_array) {
            for dep in deps {
                let dep_name = dep
                    .get("name")
                    .and_then(JsonValue::as_str)
                    .expect("dependency missing name")
                    .to_string();
                let kind = dep
                    .get("kind")
                    .and_then(JsonValue::as_str)
                    .unwrap_or("normal")
                    .to_string();
                let optional = dep
                    .get("optional")
                    .and_then(JsonValue::as_bool)
                    .unwrap_or(false);
                let target = dep
                    .get("target")
                    .and_then(JsonValue::as_str)
                    .map(ToOwned::to_owned);
                let rename = dep
                    .get("rename")
                    .and_then(JsonValue::as_str)
                    .map(ToOwned::to_owned);
                raw_edges.push(WorkspaceDepEdge {
                    from: pkg_name.clone(),
                    to: dep_name,
                    kind,
                    optional,
                    target,
                    rename,
                });
            }
        }
    }

    let ws_edges = raw_edges
        .into_iter()
        .filter(|e| ws_crates.contains(&e.to))
        .collect();

    (ws_crates, ws_edges)
}

#[test]
fn workspace_crate_boundaries_hold() {
    let ws_root = workspace_root();
    let (ws_crates, ws_edges) = load_workspace_edges_from_cargo_metadata(&ws_root);
    let allowlist = workspace_allowlist();

    assert_eq!(
        ws_crates.len(),
        allowlist.len(),
        "workspace crate set ({ws_crates:?}) drifted from boundary allowlist"
    );

    if let Err(violations) = check_boundary_policy(&ws_crates, &ws_edges, &allowlist) {
        let report = violations
            .iter()
            .map(BoundaryViolation::format_diagnostic)
            .collect::<Vec<_>>()
            .join("\n");
        panic!("Workspace crate boundary check failed:\n{report}");
    }
}

#[test]
fn workspace_lints_and_forbid_unsafe_enforced() {
    let ws_root = workspace_root();
    let root_toml =
        fs::read_to_string(ws_root.join("Cargo.toml")).expect("failed to read root Cargo.toml");
    assert!(
        root_toml.contains("[workspace.lints.rust]")
            && root_toml.contains("unsafe_code = \"forbid\""),
        "root Cargo.toml must declare [workspace.lints.rust] unsafe_code = \"forbid\""
    );
    assert!(
        root_toml.contains("[workspace.lints.clippy]")
            && root_toml.contains("await_holding_lock = \"deny\""),
        "root Cargo.toml must declare [workspace.lints.clippy] await_holding_lock = \"deny\" (Gate 2)"
    );

    for crate_name in workspace_allowlist().keys() {
        let manifest_path = ws_root.join("crates").join(crate_name).join("Cargo.toml");
        let manifest = fs::read_to_string(&manifest_path)
            .unwrap_or_else(|e| panic!("failed to read {}: {e}", manifest_path.display()));
        if *crate_name == "gserver-static-blobs" {
            // Isolated leaf crate housing the single read-only `memmap2::Mmap::map` helper.
            assert!(
                manifest.contains("unsafe_code = \"warn\"")
                    && manifest.contains("unused_must_use = \"deny\"")
                    && manifest.contains("await_holding_lock = \"deny\""),
                "leaf crate `gserver-static-blobs` ({}) must declare unsafe_code = \"warn\" with workspace deny lints intact",
                manifest_path.display()
            );
            continue;
        }
        let has_workspace_lints = manifest.lines().map(str::trim).any(|l| l == "[lints]")
            && manifest
                .lines()
                .map(str::trim)
                .any(|l| l == "workspace = true");
        assert!(
            has_workspace_lints,
            "crate `{crate_name}` ({}) must inherit `[lints] workspace = true`",
            manifest_path.display()
        );
    }
}

#[test]
fn boundary_policy_accepts_valid_fixture() {
    let allowlist = workspace_allowlist();
    let ws_crates: BTreeSet<String> = allowlist.keys().map(|s| (*s).to_string()).collect();
    let valid_edges = vec![
        WorkspaceDepEdge {
            from: "gserver-player".to_string(),
            to: "gserver-data".to_string(),
            kind: "normal".to_string(),
            optional: false,
            target: None,
            rename: None,
        },
        WorkspaceDepEdge {
            from: "gserver-gameplay".to_string(),
            to: "gserver-data".to_string(),
            kind: "normal".to_string(),
            optional: false,
            target: None,
            rename: None,
        },
        WorkspaceDepEdge {
            from: "gserver-rpc-catalog".to_string(),
            to: "gserver-protocol".to_string(),
            kind: "normal".to_string(),
            optional: false,
            target: None,
            rename: None,
        },
        WorkspaceDepEdge {
            from: "gserver-qa-harness".to_string(),
            to: "gserver-http".to_string(),
            kind: "normal".to_string(),
            optional: false,
            target: None,
            rename: None,
        },
        WorkspaceDepEdge {
            from: "gserver".to_string(),
            to: "gserver-player".to_string(),
            kind: "normal".to_string(),
            optional: false,
            target: None,
            rename: None,
        },
    ];

    assert!(
        check_boundary_policy(&ws_crates, &valid_edges, &allowlist).is_ok(),
        "valid fixture must satisfy crate boundary policy"
    );
}

#[test]
fn boundary_policy_rejects_forbidden_edges_with_diagnostics() {
    let allowlist = workspace_allowlist();
    let ws_crates: BTreeSet<String> = allowlist.keys().map(|s| (*s).to_string()).collect();
    let forbidden_edges = vec![
        WorkspaceDepEdge {
            from: "gserver-player".to_string(),
            to: "gserver-gameplay".to_string(),
            kind: "dev".to_string(),
            optional: false,
            target: None,
            rename: Some("gp_alias".to_string()),
        },
        WorkspaceDepEdge {
            from: "gserver-protocol".to_string(),
            to: "gserver-data".to_string(),
            kind: "normal".to_string(),
            optional: true,
            target: Some("cfg(unix)".to_string()),
            rename: None,
        },
        WorkspaceDepEdge {
            from: "gserver".to_string(),
            to: "gserver-qa-harness".to_string(),
            kind: "build".to_string(),
            optional: false,
            target: None,
            rename: None,
        },
    ];

    let violations = check_boundary_policy(&ws_crates, &forbidden_edges, &allowlist)
        .expect_err("forbidden fixture must fail crate boundary policy");
    assert_eq!(violations.len(), 3);

    let d0 = violations[0].format_diagnostic();
    assert!(d0.contains("gserver-player -> gserver-gameplay"));
    assert!(d0.contains("kind=dev"));
    assert!(d0.contains("alias=gp_alias"));
    assert!(d0.contains("remediation:"));

    let d1 = violations[1].format_diagnostic();
    assert!(d1.contains("gserver-protocol -> gserver-data"));
    assert!(d1.contains("kind=normal"));
    assert!(d1.contains("optional"));
    assert!(d1.contains("target=cfg(unix)"));
    assert!(d1.contains("remediation:"));

    let d2 = violations[2].format_diagnostic();
    assert!(d2.contains("gserver -> gserver-qa-harness"));
    assert!(d2.contains("kind=build"));
    assert!(d2.contains("remediation:"));
}

fn collect_rs_files(dir: &Path, out: &mut Vec<PathBuf>) {
    let Ok(entries) = fs::read_dir(dir) else {
        return;
    };
    for entry in entries.flatten() {
        let p = entry.path();
        if p.is_dir() {
            collect_rs_files(&p, out);
        } else if p.extension().and_then(|e| e.to_str()) == Some("rs") {
            out.push(p);
        }
    }
}

#[test]
fn all_source_files_respect_modular_loc_ceiling_and_canonical_amf3() {
    const MAX_SRC_FILE_LOC: usize = 2_200;

    let ws_root = workspace_root();
    let crates_dir = ws_root.join("crates");
    let mut all_src_rs = Vec::new();
    for entry in fs::read_dir(&crates_dir).expect("read crates/").flatten() {
        let src_dir = entry.path().join("src");
        if src_dir.is_dir() {
            collect_rs_files(&src_dir, &mut all_src_rs);
        }
    }
    all_src_rs.sort();
    assert!(
        !all_src_rs.is_empty(),
        "expected Rust source files under crates/*/src"
    );

    let mut amf3_files = Vec::new();
    let mut oversized = Vec::new();
    let mut forbidden_allows = Vec::new();

    for rs in &all_src_rs {
        let rel = rs.strip_prefix(&ws_root).unwrap_or(rs);
        let fname = rs.file_name().and_then(|n| n.to_str()).unwrap_or("");
        if fname == "amf3.rs" || fname == "catalog_amf3.rs" {
            amf3_files.push(rel.display().to_string().replace('\\', "/"));
        }
        let content = fs::read_to_string(rs).expect("read .rs source");
        let loc = content.lines().count();
        if loc > MAX_SRC_FILE_LOC && !fname.starts_with("generated_") {
            oversized.push(format!(
                "{} ({loc} LOC > {MAX_SRC_FILE_LOC})",
                rel.display()
            ));
        }
        if content.contains("allow(dead_code)") || content.contains("allow(unused_imports)") {
            forbidden_allows.push(rel.display().to_string());
        }
    }

    assert_eq!(
        amf3_files,
        vec!["crates/gserver-protocol/src/amf3.rs".to_string()],
        "expected exactly one canonical AMF3 codec across workspace"
    );
    assert!(
        oversized.is_empty(),
        "monolith threshold exceeded in workspace source files:\n  {}",
        oversized.join("\n  ")
    );
    assert!(
        forbidden_allows.is_empty(),
        "prohibited dead_code/unused_imports suppression in:\n  {}",
        forbidden_allows.join("\n  ")
    );
    assert!(
        ws_root.join("crates/gserver/src/event_pay_rpcs.rs").is_file(),
        "crates/gserver/src/event_pay_rpcs.rs thin entry file must exist for run_kestrel_wire_test.py"
    );
}

fn lf_normalized_byte_len(content: &str) -> usize {
    content.len() - content.bytes().filter(|&b| b == b'\r').count()
}

#[test]
fn gate1_module_size_ratchet_no_new_duplicate_utilities_and_gserver_budget() {
    const NEW_PROD_FILE_MAX_BYTES: usize = 25 * 1024;
    const GSERVER_PROD_BYTE_BUDGET: usize = 150 * 1024;

    // Ratchet allowlist for pre-existing >25 KiB production `.rs` files (reduced across #12).
    // Any NEW production file >25 KiB or growth beyond a legacy file's ratchet fails CI immediately.
    let legacy_over_25k_ratchet: BTreeMap<&str, usize> = BTreeMap::from([
        ("crates/gserver-data/src/authentic_db.rs", 27_200),
        ("crates/gserver-data/src/combat_calc/calculator.rs", 36_200),
        ("crates/gserver-data/src/drop_tables.rs", 55_500),
        ("crates/gserver-data/src/hero_skills.rs", 27_700),
        ("crates/gserver-data/src/loader.rs", 26_300),
        (
            "crates/gserver-events/src/player_rpcs/forge/castle_and_starplay.rs",
            27_500,
        ),
        (
            "crates/gserver-events/src/player_rpcs/gear/brochure_and_soul_jade.rs",
            37_000,
        ),
        (
            "crates/gserver-events/src/player_rpcs/gear/tactics_and_arm_house.rs",
            43_600,
        ),
        (
            "crates/gserver-events/src/player_rpcs/pvp/rob_grain_ops.rs",
            31_500,
        ),
        ("crates/gserver-gameplay/src/battle_copy/arena.rs", 65_600),
        (
            "crates/gserver-gameplay/src/battle_copy/campaign.rs",
            76_500,
        ),
        ("crates/gserver-gameplay/src/battle_copy/combat.rs", 67_200),
        (
            "crates/gserver-gameplay/src/battle_copy/tm_systems.rs",
            60_800,
        ),
        ("crates/gserver-gameplay/src/battle_copy/towers.rs", 70_900),
        ("crates/gserver-gameplay/src/battle_copy/welfare.rs", 59_000),
        (
            "crates/gserver-gameplay/src/battle_copy/world_modes.rs",
            71_800,
        ),
        ("crates/gserver-gameplay/src/chat_gm.rs", 28_800),
        ("crates/gserver-gameplay/src/cross_guild.rs", 79_100),
        ("crates/gserver-gameplay/src/engine/pve_pvp.rs", 65_000),
        ("crates/gserver-gameplay/src/engine/shop_welfare.rs", 39_000),
        ("crates/gserver-gameplay/src/engine/social_town.rs", 43_000),
        ("crates/gserver-gameplay/src/festival_conf.rs", 47_400),
        ("crates/gserver-gameplay/src/mail.rs", 54_100),
        ("crates/gserver-gameplay/src/player.rs", 63_200),
        ("crates/gserver-gameplay/src/protocol.rs", 30_800),
        (
            "crates/gserver-gameplay/src/shop_pub/secondary_raffle.rs",
            50_000,
        ),
        ("crates/gserver-gameplay/src/shop_pub/shops.rs", 68_800),
        ("crates/gserver-gameplay/src/shop_pub/tavern.rs", 40_500),
        ("crates/gserver-player/src/bag.rs", 48_200),
        ("crates/gserver-player/src/formation.rs", 42_300),
        ("crates/gserver-player/src/models/mod.rs", 47_400),
        ("crates/gserver-player/src/models/wire_vnsg2.rs", 40_000),
        (
            "crates/gserver-player/src/mutations/forge_companions.rs",
            28_000,
        ),
        (
            "crates/gserver-player/src/mutations/forge_furnace.rs",
            71_100,
        ),
        ("crates/gserver-player/src/mutations/hero_roster.rs", 56_700),
        (
            "crates/gserver-player/src/mutations/inventory_use.rs",
            76_100,
        ),
        ("crates/gserver-player/src/mutations/refinery.rs", 33_000),
        ("crates/gserver-player/src/store.rs", 49_200),
        ("crates/gserver-protocol/src/amf3.rs", 38_000),
        ("crates/gserver-rpc-catalog/src/bootstrap.rs", 32_200),
        ("crates/gserver-rpc-catalog/src/validator.rs", 28_900),
    ]);

    // Canonical utility owners (zero duplicate bt_decrypt.rs permitted).
    let allowed_utility_paths: BTreeSet<&str> = BTreeSet::from([
        "crates/gserver-data/src/json.rs",
        "crates/gserver-http/src/json.rs",
        "crates/gserver-http/src/md5.rs",
        "crates/gserver-player/src/json.rs",
        "crates/gserver-protocol/src/bt_decrypt.rs",
        "crates/gserver-protocol/src/md5.rs",
        "crates/gserver-protocol/src/zlib.rs",
        "crates/gserver-qa-harness/src/framing.rs",
        "crates/gserver-qa-harness/src/zlib.rs",
    ]);

    let ws_root = workspace_root();
    let crates_dir = ws_root.join("crates");
    let mut all_src_rs = Vec::new();
    for entry in fs::read_dir(&crates_dir).expect("read crates/").flatten() {
        let src_dir = entry.path().join("src");
        if src_dir.is_dir() {
            collect_rs_files(&src_dir, &mut all_src_rs);
        }
    }
    all_src_rs.sort();

    let mut size_violations = Vec::new();
    let mut dup_utility_violations = Vec::new();
    let mut numbered_part_violations = Vec::new();
    let mut gserver_prod_bytes = 0usize;

    for rs in &all_src_rs {
        let rel = rs
            .strip_prefix(&ws_root)
            .unwrap_or(rs)
            .display()
            .to_string()
            .replace('\\', "/");
        let fname = rs.file_name().and_then(|n| n.to_str()).unwrap_or("");
        if let Some(rest) = fname
            .strip_prefix("part_")
            .and_then(|s| s.strip_suffix(".rs"))
        {
            if !rest.is_empty() && rest.bytes().all(|b| b.is_ascii_digit()) {
                numbered_part_violations.push(rel.clone());
            }
        }
        if matches!(
            fname,
            "json.rs" | "md5.rs" | "zlib.rs" | "bt_decrypt.rs" | "framing.rs"
        ) && !allowed_utility_paths.contains(rel.as_str())
        {
            dup_utility_violations.push(rel.clone());
        }

        if fname == "tests.rs" || fname.starts_with("tests_") || fname.starts_with("generated_") {
            continue;
        }
        let content = fs::read_to_string(rs).expect("read .rs source");
        let bytes = lf_normalized_byte_len(&content);
        if rel.starts_with("crates/gserver/src/") {
            gserver_prod_bytes += bytes;
        }
        let ceiling = legacy_over_25k_ratchet
            .get(rel.as_str())
            .copied()
            .unwrap_or(NEW_PROD_FILE_MAX_BYTES);
        if bytes > ceiling {
            size_violations.push(format!("{rel} ({bytes} B > ceiling {ceiling} B)"));
        }
    }

    assert!(
        numbered_part_violations.is_empty(),
        "Gate 1 violation — anonymous numbered `part_<N>.rs` module(s) forbidden (use semantic domain names):\n  {}",
        numbered_part_violations.join("\n  ")
    );

    assert!(
        size_violations.is_empty(),
        "Gate 1 violation — production .rs file(s) exceeded 25 KiB / legacy ratchet:\n  {}",
        size_violations.join("\n  ")
    );
    assert!(
        dup_utility_violations.is_empty(),
        "Gate 1 violation — forbidden duplicate utility module(s) outside canonical crate:\n  {}",
        dup_utility_violations.join("\n  ")
    );
    assert!(
        gserver_prod_bytes <= GSERVER_PROD_BYTE_BUDGET,
        "Gate 1 violation — crates/gserver/src production size ({gserver_prod_bytes} B) exceeded ratchet budget ({GSERVER_PROD_BYTE_BUDGET} B)"
    );
}

#[derive(Clone, Default)]
struct TraceBufWriter(std::sync::Arc<std::sync::Mutex<Vec<u8>>>);

impl std::io::Write for TraceBufWriter {
    fn write(&mut self, buf: &[u8]) -> std::io::Result<usize> {
        self.0.lock().unwrap().extend_from_slice(buf);
        Ok(buf.len())
    }

    fn flush(&mut self) -> std::io::Result<()> {
        Ok(())
    }
}

impl<'a> tracing_subscriber::fmt::MakeWriter<'a> for TraceBufWriter {
    type Writer = TraceBufWriter;

    fn make_writer(&'a self) -> Self::Writer {
        self.clone()
    }
}

fn run_dual_trace_and_db_sim(seed: u64) -> (Vec<u8>, Vec<u8>) {
    use gserver_gameplay::engine::GameplayEngine;
    use gserver_gameplay::protocol::{DtoValue, RpcRequest};
    use gserver_gameplay::state_sync::{
        export_gameplay_engines_to_profile, profile_to_gameplay_state,
        sync_gameplay_back_to_profile,
    };
    use gserver_player::{Clock, CurrencyType, LogicalClock, PlayerProfile, StarterPackConfig};

    let trace_buf = TraceBufWriter::default();
    let subscriber = tracing_subscriber::fmt()
        .with_max_level(tracing::Level::TRACE)
        .without_time()
        .with_ansi(false)
        .with_target(true)
        .with_writer(trace_buf.clone())
        .finish();

    let db_snapshot_bytes = tracing::subscriber::with_default(subscriber, || {
        let mut state = seed;
        let mut next_u64 = || {
            state = state.wrapping_add(0x9e37_79b9_7f4a_7c15);
            let mut z = state;
            z = (z ^ (z >> 30)).wrapping_mul(0xbf58_476d_1ce4_e5b9);
            z = (z ^ (z >> 27)).wrapping_mul(0x94d0_49bb_1331_11eb);
            z ^ (z >> 31)
        };

        let mut clock = LogicalClock::from_unix_ts(1_795_500_000);
        let mut profile = PlayerProfile::new_character(
            70_001,
            "dual_run_pid",
            "2900161",
            1,
            "DualRunHero",
            clock.now_unix_ts(),
            &StarterPackConfig::default(),
        )
        .expect("new_character");
        profile.level = 60;
        profile.currencies.insert(CurrencyType::Gold, 150_000);
        profile.currencies.insert(CurrencyType::Copper, 3_000_000);
        profile.rollover_daily_at(clock);

        let mut engine = GameplayEngine::new(seed);
        engine.register_player(profile_to_gameplay_state(&profile));

        for step in 0..32u32 {
            clock = clock.advance_secs(1 + (next_u64() % 17));
            let ts = clock.now_unix_ts();
            let op = next_u64() % 5;
            match op {
                0 => {
                    let delta = 100 + (next_u64() % 5_000);
                    profile.grant_currency(CurrencyType::Gold, delta, ts);
                    tracing::trace!(
                        step,
                        ts,
                        delta,
                        gold = profile.currency(CurrencyType::Gold),
                        "dual_run.grant_gold"
                    );
                }
                1 => {
                    let req = RpcRequest::new("raffle.multiRaffle", vec![DtoValue::from(1u32)], 1);
                    let out = engine.dispatch(70_001, &req, ts);
                    tracing::trace!(step, ts, err = %out.response.err, pushes = out.client_pushes.len(), "dual_run.raffle");
                }
                2 => {
                    let req = RpcRequest::new("dailytask.getInfo", vec![], 1);
                    let out = engine.dispatch(70_001, &req, ts);
                    tracing::trace!(step, ts, err = %out.response.err, "dual_run.dailytask");
                }
                3 => {
                    let gp = engine.players[&70_001].clone();
                    sync_gameplay_back_to_profile(&gp, &mut profile, ts);
                    export_gameplay_engines_to_profile(&engine, 70_001, &mut profile);
                    tracing::trace!(step, ts, fc = profile.fc, "dual_run.state_sync");
                }
                _ => {
                    clock = clock.advance_days(1);
                    let rolled = profile.rollover_daily_at(clock);
                    let pushes = engine.rollover_player_daily(70_001, false, clock.now_unix_ts());
                    tracing::trace!(
                        step,
                        day = clock.logical_day(),
                        rolled,
                        pushes = pushes.len(),
                        "dual_run.rollover"
                    );
                }
            }
        }

        let gp = engine.players[&70_001].clone();
        sync_gameplay_back_to_profile(&gp, &mut profile, clock.now_unix_ts());
        export_gameplay_engines_to_profile(&engine, 70_001, &mut profile);
        profile.to_storage_json_string().into_bytes()
    });

    let captured_trace = trace_buf.0.lock().unwrap().clone();
    (captured_trace, db_snapshot_bytes)
}

#[test]
fn dual_run_same_seed_trace_and_db_snapshot_equivalence() {
    let seed = 0xD0A1_5EED_2026_0418u64;
    let (trace_a, db_a) = run_dual_trace_and_db_sim(seed);
    let (trace_b, db_b) = run_dual_trace_and_db_sim(seed);

    assert!(
        !trace_a.is_empty(),
        "dual-run meta-test must capture non-empty TRACE logs"
    );
    assert_eq!(
        trace_a, trace_b,
        "Dual-Run Meta-Test FAILED: TRACE logs diverged across two identical-seed runs!"
    );
    assert_eq!(
        db_a, db_b,
        "Dual-Run Meta-Test FAILED: serialized DB snapshot diverged across two identical-seed runs!"
    );

    // Sanity check: a different seed must diverge
    let (trace_diff, _) = run_dual_trace_and_db_sim(seed ^ 0x5A5A_A5A5_1234_5678);
    assert_ne!(
        trace_a, trace_diff,
        "different seeds must produce distinct TRACE logs"
    );
}
