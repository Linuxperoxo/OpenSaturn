// ┌──────────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: ArchExport.zig   │
// │                Author: Linuxperoxo               │
// └──────────────────────────────────────────────────┘

pub const ArchCodeConv: type = @import("arch_code_conv.zig").ArchCodeConv;

pub const CodeExport: type = struct {
    desc: ?[]const u8 = null,
    label: []const u8,
    code: ArchCodeConv,
};

pub const DataExport: type = struct {
    desc: ?[]const u8 = null,
    label: []const u8,
    section: ?[]const u8,
    ptr: *const anyopaque,
};

code: ?[]CodeExport = null,
data: ?[]DataExport = null,
