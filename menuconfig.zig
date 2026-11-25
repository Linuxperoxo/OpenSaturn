// ┌─────────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: menuconfig.zig  │
// │               Author: Linuxperoxo               │
// └─────────────────────────────────────────────────┘

const MenuconfigEntry: type = @import("lib/interfaces/module/module.zig").MenuconfigEntry;

// possible values for modules:
//   - y: module code is integrated into the kernel
//   - n: module code is removed from the kernel

pub const __SaturnModulesMenuconfig__ = [_]MenuconfigEntry {
    .{
        .module = "rootfs",
        .value = 'y',
    },

    .{
        .module = "devfs",
        .value = 'y',
    },
};
