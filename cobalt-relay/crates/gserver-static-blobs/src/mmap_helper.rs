//! Isolated read-only memory-mapping helper for zero-copy `rkyv` baked table archives.

use std::fs::File;
use std::io;

use memmap2::Mmap;

/// Maps an immutable baked-table file read-only into the process address space.
///
/// Isolating this single `unsafe` call in the `gserver-static-blobs` leaf crate allows all
/// other 9 workspace crates to remain under `unsafe_code = "forbid"`.
#[allow(unsafe_code)]
pub fn map_file_readonly(file: &File) -> io::Result<Mmap> {
    // SAFETY: The target file is an immutable, atomically-renamed baked `rkyv` archive
    // produced by `bake_tables` (written to a temp file and renamed into place before any
    // reader opens it). Readers never mutate the backing file while mapped, and every
    // access is validated through `rkyv::access` (`bytecheck`) before dereferencing.
    unsafe { Mmap::map(file) }
}
