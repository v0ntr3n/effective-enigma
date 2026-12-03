# Effective Enigma — Unified Game Stack & 4-Pillar Architecture Overhaul

Monorepo hợp nhất toàn bộ 3 tầng hệ thống (**LuaJIT Client/Battle Scripts**, **Axmol v2.11.5 C++20 Win64 Client**, **Safe Rust 2021 Game Server**) cùng trọn bộ công cụ kiểm chứng của 4 trụ cột cải tổ kiến trúc:

1. **`lua_scripts/`** — Bộ mã kịch bản game hợp nhất sau cắt giảm **>50% trên cả 3 thước đo** (`8,389 -> 465` file `-94.46%`, `1,401,492 -> 663,769` dòng `-52.64%`, `48,989,206 -> 24,486,716` byte `-50.02%`), tích hợp bộ tăng tốc khởi động `bootstrap/LazyBootAccelerator.lua`, định tuyến gói miền nạp lười `packs/init.lua`, `618` alias `TMContext` bytecode không-upvalue và các bản vá `ZD-03..ZD-06`, `ZD-08`, `I2`, `I9`, `I13`, `I15`.
2. **`kestrel-canvas/`** — Client C++20 trên nền Axmol v2.11.5 x64 + LuaJIT 2.1 + Spine 4.2, tích hợp `src/assets/KestrelScriptVFS.h` (`mmap` / `CreateFileMappingW` $O(1)$), công cụ kiểm toán SIMD `tools/fast_lua_reachability.cpp`, trình đóng gói `tools/vfs_pack_builder.cpp`, các bản vá `ZD-01`, `ZD-02`, `I14` và bộ kiểm thử CTest + PBT (`tests/pbt/`).
3. **`cobalt-relay/`** — Máy chủ game 7 crate Rust 2021 (`#![forbid(unsafe_code)]`, dual-protocol HTTP MAPI + TCP AMF3/LCPacket, lưu trữ WAL CRC32), tích hợp các bản vá `ZD-07` (`MAX_LUA_SAFE_INT` trên toàn bộ 46 loại tiền tệ), `I1`, `I3`, `I7`, `I16`, `I17` và bộ kiểm thử tính chất `crates/gserver/tests/pbt_historical_bugs.rs` (`233/233` bài test PASS).
4. **`campaign/`** — Toàn bộ mã nguồn công cụ, dữ liệu đo đạc JSON và báo cáo kỹ thuật chi tiết của 4 trụ cột:
   - `campaign/pillar_1_100x/` — Trình kiểm toán đồ thị/cú pháp SIMD `136.28 ms` (**nhanh hơn `11,007x` / `207x`**) & ảo hóa gói VFS giảm syscalls Win32 từ `7,158 -> 7` (**giảm `1,022.6x`**, cold-boot **nhanh hơn `119.5x–389.1x`**).
   - `campaign/pillar_2_half_codebase/` — Trình biên dịch rút gọn đa giai đoạn `build_unified_lua.py` & danh mục kiểm toán xóa an toàn `830` file chết (`lua_scripts_safe_delete_manifest.md`).
   - `campaign/pillar_3_pbt_suite/` — Bộ **26 bài kiểm tra tính chất phổ quát** (`31,200` phép thử ngẫu nhiên, `342,772` khẳng định bất biến, tự động thu gọn phản ví dụ trên C++20, LuaJIT 2.1 và Rust 2021).
   - `campaign/pillar_4_invariants/` — Bộ khai phá & chứng minh tự động **18 bất biến liên hệ thống** đối chiếu chéo `lua_scripts` <-> `cobalt-relay` <-> `kestrel-canvas` <-> `255` SQLite `.db` & `634` bố cục `.pb`.

## Bảng tổng hợp các chỉ số đã kiểm chứng

| Hạng mục | Trước cải tiến | Sau cải tiến | Kết quả |
| :--- | :--- | :--- | :--- |
| Kiểm toán đồ thị & cú pháp toàn repo (`fast_lua_reachability`) | `1,500,000 ms` / `28,206 ms` | **`136.28 ms`–`142.35 ms`** | **Nhanh hơn `11,007x` / `207x`** (`100%` khớp `559` Tier-1) |
| Cold-Boot Win32 NTFS + Defender | `7,418.44 ms` (`8,054.92 ms`) | **`19.07 ms`** (`67.41 ms` gộp pack) | **Nhanh hơn `389.1x` (`119.5x` gộp)**, `7,158 -> 7` syscalls |
| Quy mô `lua_scripts` | `8,389` file / `1,401,492` dòng / `48.99 MB` | **`465` file / `663,769` dòng / `24.49 MB`** | **`-94.46%` file / `-52.64%` dòng / `-50.02%` byte** |
| Kiểm thử tính chất phổ quát (PBT) | Unit test tĩnh | **`26` tính chất / `31,200` trials** | **`342,772` khẳng định PASS (`100%`)**, phát hiện & sửa `8` bug mới |
| Kiểm chứng E2E `--strict-rpc` & Headless Battle | Chạy trên `8,389` file rời | Chạy trực tiếp trên `465` file nén | **`110/110` RPC `ok`**, `MainLoading 100% -> MainScene`, `4/4` Battle CLI |
