// ┌──────────────────────────────────────────────┐
// │  (c) 2025 Linuxperoxo  •  FILE: arch.zig     │
// │            Author: Linuxperoxo               │
// └──────────────────────────────────────────────┘

pub const ArchDescription: type = @import("ArchDescription.zig");
pub const ArchManifest: type = @import("ArchManifest.zig");
pub const ArchTarget: type = @import("arch_target.zig").ArchTarget;
pub const ArchCodeImpl: type = @import("ArchCodeImpl.zig");
pub const ArchExport: type = @import("ArchExport.zig");
