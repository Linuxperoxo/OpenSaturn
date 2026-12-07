// ┌────────────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: arch_manifests.zig │
// │                Author: Linuxperoxo                 │
// └────────────────────────────────────────────────────┘

const ArchManifest: type = @import("root").interfaces.arch.ArchManifest;

pub const __SaturnArchManifests__ = [_]ArchManifest {
    .{
        .target = .i386,
        .archContainer = @import("kernel/arch/i386/i386.zig"),
        .exposedContainers = &[_]ArchManifest.ExposedContainer {
            ArchManifest.ExposedContainer {
                .name = "entry",
                .container = @import("kernel/arch/i386/entry/entry.zig"),
            },

            ArchManifest.ExposedContainer {
                .name = "init",
                .container = @import("kernel/arch/i386/init/init.zig"),
            },

            ArchManifest.ExposedContainer {
                .name = "interrupts",
                .container = @import("kernel/arch/i386/interrupts/interrupts.zig"),
            },

            ArchManifest.ExposedContainer {
                .name = "physio",
                .container = @import("kernel/arch/i386/physio/physio.zig"),
            },

            ArchManifest.ExposedContainer {
                .name = "mm",
                .container = @import("kernel/arch/i386/mm/mm.zig"),
            },

            ArchManifest.ExposedContainer {
                .name = "lib",
                .container = struct {
                    pub const kernel: type = @import("lib/kernel/arch/i386/lib.zig");
                    pub const userspace: type = @import("lib/userspace/i386/lib.zig");
                },
            },
        },
    },
};
