// ┌────────────────────────────────────────────────┐
// │  (c) 2025 Linuxperoxo  •  FILE: meta.zig       │
// │            Author: Linuxperoxo                 │
// └────────────────────────────────────────────────┘

/// Type reflection helpers.
pub const types: type = @import("types.zig");

/// Compile-time slice and array helpers.
pub const array: type = @import("array.zig");

/// Container declaration reflection helpers.
pub const declarations: type = @import("declarations.zig");

/// Formatting that produces a comptime-known array.
pub const fmt: type = @import("comptime_fmt.zig");

/// Runtime formatting helpers used by the comptime formatter.
pub const runtime_fmt: type = @import("format.zig").format;

// Keep the original root-level API available to existing callers.
pub const child = types.child;
pub const deepChild = types.deepChild;
pub const isSlice = types.isSlice;
pub const isSinglePointer = types.isSinglePointer;
pub const arrayFromSlice = array.fromSlice;
pub const obtainDeclOfType = declarations.obtainDeclOfType;
