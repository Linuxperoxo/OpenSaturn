// ┌───────────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: ArchManifest.zig  │
// │                Author: Linuxperoxo                │
// └───────────────────────────────────────────────────┘

const ArchDescription: type = @import("ArchDescription.zig");
const ArchTarget: type = @import("archTarget.zig").ArchTarget;

pub const ExposedContainer: type = struct {
    name: []const u8,
    desc: ?[]const u8 = null,
    container: type,
};

target: ArchTarget,
archDescription: ArchDescription,
exposedContainers: ?[]ExposedContainer = null,
