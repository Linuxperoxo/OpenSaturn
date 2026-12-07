// ┌──────────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: ArchExport.zig   │
// │                Author: Linuxperoxo               │
// └──────────────────────────────────────────────────┘

pub const ArchCodeConv: type = @import("arch_code_conv.zig").ArchCodeConv;

pub const CodeExport: type = struct {
    desc: ?[]const u8 = null,
    label: []const u8,
    section: ?[]const u8 = null,
    code: ArchCodeConv,
};

pub const DataExport: type = struct {
    desc: ?[]const u8 = null,
    label: []const u8,
    section: ?[]const u8 = null,
    ptr: *const anyopaque,
};

code: ?[]const CodeExport = null,
data: ?[]const DataExport = null,
