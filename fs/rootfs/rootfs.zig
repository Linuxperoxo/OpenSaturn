// ┌──────────────────────────────────────────────┐
// │  (c) 2025 Linuxperoxo  •  FILE: rootfs.zig   │
// │            Author: Linuxperoxo               │
// └──────────────────────────────────────────────┘


const interfaces: type = @import("root").interfaces;
const fs: type = @import("root").interfaces.fs;
const vfs: type = @import("root").interfaces.vfs;
const rfs: type = @import("fs.zig");
const arch: type = interfaces.arch;

const Module: type = interfaces.module.Module;

pub const rootfs: Module = .{
    .name = "rootfs",
    .desc = "default rootfs implementation for OpenSaturn",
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
    .init = &init,
    .exit = &exit,
};

fn init() anyerror!void {
    asm volatile(
        \\ jmp . # rootfs.init()
    );
}

fn exit() anyerror!void {
    unreachable;
}
