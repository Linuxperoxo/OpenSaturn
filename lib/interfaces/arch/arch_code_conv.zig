// ┌─────────────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: arch_code_conv.zig  │
// │                 Author: Linuxperoxo                 │
// └─────────────────────────────────────────────────────┘

pub const ArchCodeConv: type = union {
    c: *const fn() callconv(.c) void,
    naked: *const fn() callconv(.naked) void,
    nakedNoreturn: *const fn() callconv(.naked) noreturn,
};
