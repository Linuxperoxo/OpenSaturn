// ┌──────────────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: ArchDescription.zig  │
// │                 Author: Linuxperoxo                  │
// └──────────────────────────────────────────────────────┘

const interfaces: type = @import("root").interfaces;

const ArchCodeImpl: type = @import("ArchCodeImpl.zig");
const ArchExport: type = @import("ArchExport.zig");
pub const ArchModuleOverrider: type = interfaces.module.MenuconfigEntry;

impl: []const ArchCodeImpl,
exports: ?ArchExport = null,
modulesOverrider: ?[]const ArchModuleOverrider = null,
