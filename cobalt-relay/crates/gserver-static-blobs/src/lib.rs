#![deny(unsafe_code)]
//! Zero-workspace-dependency leaf crate housing compiled static tables
//! (`generated_equip_progression`, `generated_consts`, `generated_hero_skills`,
//! `generated_m3_tables`) and the single isolated read-only `memmap2::Mmap` helper.

pub mod generated_consts;
pub mod generated_equip_progression;
pub mod generated_hero_skills;
pub mod generated_m3_tables;
pub mod mmap_helper;
pub mod templates;

pub use generated_hero_skills::HeroSkillEntry;
pub use mmap_helper::map_file_readonly;
