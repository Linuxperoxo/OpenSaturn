// ┌──────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: devfs.zig    │
// │            Author: Linuxperoxo               │
// └──────────────────────────────────────────────┘

const interfaces: type = @import("root").interfaces;
const arch: type = interfaces.arch;
const ops: type = @import("ops.zig");
const module: type = interfaces.module;
const fs: type = interfaces.fs;
const vfs: type = interfaces.vfs;
const dfs: type = @import("fs.zig");
const libs: type = @import("libs.zig");

const Mod: type = module.Module;
const ModType: type = module.ModType;
const ModControlFlags: type = module.ModControlFlags;
const ModErr: type = module.ModErr;
const ModuleDescription: type = module.ModuleDescription;
const ModuleDescriptionTarget: type = module.ModuleDescriptionTarget;
const ModuleDescriptionLibMine: type = module.ModuleDescriptionLibMine;
const ModuleDescriptionLibOut: type = module.ModuleDescriptionLibOut;

pub const devfs: Mod = .{
    .name = "devfs",
    .desc = "default devfs implementation for OpenSaturn",
    .author = "linuxperoxo",
    .version = "0.1.0",
    .license = .gpl2_only,
    .type = .filesystem,
    .targets = &[_]arch.ArchTarget {
        .i386,
        .amd64,
        .arm,
        .avr,
        .riscv64,
        .xtensa,
    },
    .deps = &[_][]const u8{
        "rootfs",
    },
    .init = &init,
    .exit = &exit,
};

fn init() anyerror!void {
    asm volatile(
        \\ jmp . # devfs.init()
    );
}

fn exit() anyerror!void {
    unreachable;
}
