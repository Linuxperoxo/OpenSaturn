/// Returns the child type of a pointer or optional type.
pub fn child(comptime T: type) type {
    return switch (@typeInfo(T)) {
        .pointer => |info| info.child,
        .optional => |info| info.child,
        else => @compileError("expected pointer or optional type, found '" ++ @typeName(T) ++ "'"),
    };
}

/// Recursively unwraps pointer and optional types.
pub fn deepChild(comptime T: type) type {
    return switch (@typeInfo(T)) {
        .pointer => |info| deepChild(info.child),
        .optional => |info| deepChild(info.child),
        else => T,
    };
}

/// Returns whether `T` is a slice type.
pub fn isSlice(comptime T: type) bool {
    return switch (@typeInfo(T)) {
        .pointer => |info| info.size == .slice,
        else => false,
    };
}

/// Returns whether `T` is a single-item pointer type.
pub fn isSinglePointer(comptime T: type) bool {
    return switch (@typeInfo(T)) {
        .pointer => |info| info.size == .one,
        else => false,
    };
}

test "type helpers" {
    const std = @import("std");

    try std.testing.expect(child([]const u8) == u8);
    try std.testing.expect(child(?*u32) == *u32);
    try std.testing.expect(deepChild(?*?*const u16) == u16);
    try std.testing.expect(isSlice([]u8));
    try std.testing.expect(!isSlice([*]u8));
    try std.testing.expect(isSinglePointer(*u8));
    try std.testing.expect(!isSinglePointer([]u8));
}
