// ┌──────────────────────────────────────────────┐
// │  (c) 2025 Linuxperoxo  •  FILE: options.zig  │
// │            Author: Linuxperoxo               │
// └──────────────────────────────────────────────┘

const ArchTarget: type = @import("../../lib/interfaces/arch/arch.zig").ArchTarget;

pub const target: ArchTarget = .i386;
