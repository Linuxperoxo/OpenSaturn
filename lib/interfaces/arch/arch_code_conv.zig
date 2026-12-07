// ┌─────────────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: arch_code_conv.zig  │
// │                 Author: Linuxperoxo                 │
// └─────────────────────────────────────────────────────┘

pub const ArchCodeConv: type = union(enum) {
    c: *const fn() callconv(.c) void,
    naked: *const fn() callconv(.naked) void,
    nakedNoreturn: *const fn() callconv(.naked) noreturn,

    pub fn activedField(comptime self: *const @This()) @TypeOf(switch(self.*) {
        .c => self.c,
        .naked => self.naked,
        .nakedNoreturn => self.nakedNoreturn,
    }) {
        return switch(self.*) {
            .c => self.c,
            .naked => self.naked,
            .nakedNoreturn => self.nakedNoreturn,
        };
    }
};
