const types = @import("types.zig");

/// Copies a comptime-known slice into a fixed-size array.
pub fn fromSlice(comptime slice: anytype) [slice.len]types.child(@TypeOf(slice)) {
    comptime if (!types.isSlice(@TypeOf(slice)))
        @compileError("expected a slice, found '" ++ @typeName(@TypeOf(slice)) ++ "'");

    var array: [slice.len]types.child(@TypeOf(slice)) = undefined;

    inline for (slice, 0..) |value, index| {
        array[index] = value;
    }

    return array;
}

test "fromSlice copies a comptime slice" {
    const std = @import("std");
    const values = [_]u8{ 1, 2, 3 };
    const slice: []const u8 = values[0..];
    const array = fromSlice(slice);

    try std.testing.expectEqualSlices(u8, &.{ 1, 2, 3 }, &array);
}
