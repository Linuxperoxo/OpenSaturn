// ┌──────────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: arch_target.zig  │
// │               Author: Linuxperoxo                │
// └──────────────────────────────────────────────────┘

pub const ArchTarget: type = enum {
    i386,
    amd64,
    arm,
    avr,
    xtensa,
    riscv64,
};
