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
/// - Tier 0 (Foundation, zero workspace deps): `gserver-protocol`, `gserver-data`, `gserver-http`
/// - Tier 1 (Domain / Catalog / QA):
///   - `gserver-player` -> `gserver-data`
///   - `gserver-gameplay` -> `gserver-data`
///   - `gserver-rpc-catalog` -> `gserver-protocol`
///   - `gserver-qa-harness` -> `gserver-http`, `gserver-protocol`
/// - Tier 2 (Composition Root):
///   - `gserver` -> all runtime crates (never `gserver-qa-harness`)
fn workspace_allowlist() -> BTreeMap<&'static str, &'static [&'static str]> {
    BTreeMap::from([
        ("gserver-protocol", &[][..]),
        ("gserver-data", &[][..]),
        ("gserver-http", &[][..]),
        ("gserver-player", &["gserver-data"][..]),
        ("gserver-gameplay", &["gserver-data"][..]),
        ("gserver-rpc-catalog", &["gserver-protocol"][..]),
        (
            "gserver-qa-harness",
            &["gserver-http", "gserver-protocol"][..],
        ),
        (
            "gserver",
            &[
                "gserver-data",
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
    const GSERVER_PROD_BYTE_BUDGET: usize = 1_290_000;

    // Ratchet allowlist for pre-existing >25 KiB production `.rs` files (to be reduced across #12).
    // Any NEW production file >25 KiB or growth beyond a legacy file's ratchet fails CI immediately.
    let legacy_over_25k_ratchet: BTreeMap<&str, usize> = BTreeMap::from([
        ("crates/gserver-data/src/authentic_db.rs", 27_200),
        ("crates/gserver-data/src/bt_decrypt.rs", 27_500),
        ("crates/gserver-data/src/combat_calc/calculator.rs", 36_200),
        ("crates/gserver-data/src/drop_tables.rs", 55_500),
        ("crates/gserver-data/src/hero_skills.rs", 27_700),
        ("crates/gserver-data/src/loader.rs", 26_300),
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
        ("crates/gserver-gameplay/src/engine/pve_pvp.rs", 64_700),
        ("crates/gserver-gameplay/src/engine/shop_welfare.rs", 39_000),
        ("crates/gserver-gameplay/src/engine/social_town.rs", 43_000),
        ("crates/gserver-gameplay/src/festival_conf.rs", 47_400),
        ("crates/gserver-gameplay/src/lib.rs", 63_600),
        ("crates/gserver-gameplay/src/mail.rs", 54_100),
        ("crates/gserver-gameplay/src/player.rs", 63_200),
        ("crates/gserver-gameplay/src/protocol.rs", 30_800),
        (
            "crates/gserver-gameplay/src/shop_pub/secondary_raffle.rs",
            50_000,
        ),
        ("crates/gserver-gameplay/src/shop_pub/shops.rs", 68_800),
        ("crates/gserver-gameplay/src/shop_pub/tavern.rs", 40_500),
        ("crates/gserver-player/src/bag.rs", 47_500),
        ("crates/gserver-player/src/formation.rs", 42_300),
        ("crates/gserver-player/src/models/mod.rs", 47_400),
        ("crates/gserver-player/src/models/wire_vnsg2.rs", 40_000),
        (
            "crates/gserver-player/src/mutations/forge_furnace.rs",
            71_100,
        ),
        ("crates/gserver-player/src/mutations/hero_roster.rs", 56_700),
        (
            "crates/gserver-player/src/mutations/inventory_use.rs",
            76_100,
        ),
        ("crates/gserver-player/src/mutations/refinery.rs", 32_500),
        ("crates/gserver-player/src/store.rs", 49_200),
        ("crates/gserver-player/src/turso_db.rs", 37_600),
        ("crates/gserver-protocol/src/amf3.rs", 38_000),
        ("crates/gserver-rpc-catalog/src/bootstrap.rs", 32_200),
        ("crates/gserver-rpc-catalog/src/validator.rs", 28_900),
        ("crates/gserver/src/bridge.rs", 58_300),
        (
            "crates/gserver/src/event_pay/festival_activities.rs",
            87_800,
        ),
        ("crates/gserver/src/event_pay/helpers.rs", 68_300),
        ("crates/gserver/src/event_pay/instant_buy.rs", 70_700),
        ("crates/gserver/src/event_pay/recruit_exchange.rs", 85_600),
        ("crates/gserver/src/event_pay/specs.rs", 67_900),
        ("crates/gserver/src/player_rpcs/combat_modes.rs", 76_600),
        ("crates/gserver/src/player_rpcs/ctx.rs", 39_500),
        ("crates/gserver/src/player_rpcs/economy_bag.rs", 87_700),
        (
            "crates/gserver/src/player_rpcs/forge_mine_progression.rs",
            102_000,
        ),
        ("crates/gserver/src/player_rpcs/gear_subsystems.rs", 60_100),
        ("crates/gserver/src/player_rpcs/hero_formation.rs", 59_300),
        ("crates/gserver/src/player_rpcs/pvp_cross_modes.rs", 66_900),
        ("crates/gserver/src/world/auth_bootstrap.rs", 45_100),
        ("crates/gserver/src/world/gameplay_dispatch.rs", 29_800),
        ("crates/gserver/src/world/mod.rs", 51_000),
        ("crates/gserver/src/world/world_rpcs.rs", 87_600),
    ]);

    // Canonical utility owners + legacy duplicates slated for Wave 3/4 removal (zero new copies permitted).
    let allowed_utility_paths: BTreeSet<&str> = BTreeSet::from([
        "crates/gserver-data/src/bt_decrypt.rs",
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
    let mut gserver_prod_bytes = 0usize;

    for rs in &all_src_rs {
        let rel = rs
            .strip_prefix(&ws_root)
            .unwrap_or(rs)
            .display()
            .to_string()
            .replace('\\', "/");
        let fname = rs.file_name().and_then(|n| n.to_str()).unwrap_or("");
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
