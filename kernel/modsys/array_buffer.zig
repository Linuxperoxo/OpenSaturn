// ┌────────────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: array_buffer.zig   │
// │                Author: Linuxperoxo                 │
// └────────────────────────────────────────────────────┘

pub fn ModsysArrayBuffer(comptime T: type, comptime size: comptime_int) type {
    return struct {
        const Self: type = @This();

        buffer: [size]T,
        elems: usize,

        pub fn init() Self {
            return Self {
                .buffer = undefined,
                .elems = 0,
            };
        }

        pub fn add(self: *Self, elem: T) void {
            self.buffer[self.elems] = elem;
            self.elems += 1;
        }
    };
}
