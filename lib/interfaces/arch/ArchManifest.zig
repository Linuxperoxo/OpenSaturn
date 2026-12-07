// ┌───────────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: ArchManifest.zig  │
// │                Author: Linuxperoxo                │
// └───────────────────────────────────────────────────┘

const ArchDescription: type = @import("ArchDescription.zig");
const ArchTarget: type = @import("arch_target.zig").ArchTarget;

pub const ExposedContainer: type = struct {
    name: []const u8,
    desc: ?[]const u8 = null,
    container: type,
};

target: ArchTarget,
archContainer: type,
exposedContainers: ?[]const ExposedContainer = null,
