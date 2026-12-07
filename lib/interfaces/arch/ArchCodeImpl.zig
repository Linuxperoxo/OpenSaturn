// ┌───────────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: ArchCodeImpl.zig  │
// │                Author: Linuxperoxo                │
// └───────────────────────────────────────────────────┘

pub const ArchCodeConv: type = @import("arch_code_conv.zig").ArchCodeConv;

name: []const u8,
desc: ?[]const u8 = null,
maintainer: []const u8,
label: []const u8,
code: ArchCodeConv,
