pub const Error = error{
    DeclNotFound,
    MoreDeclSomeType,
};

pub fn obtainDeclOfType(comptime Container: type, comptime Decl: type) Error!Decl {
    const declarations = @typeInfo(Container).@"struct".decls;
    var found: ?Decl = null;
    inline for (declarations) |declaration| {
        const value = @field(Container, declaration.name);
        if (@TypeOf(value) == Decl) {
            if (found != null)
                return Error.MoreDeclSomeType;
            found = value;
        }
    }
    return found orelse Error.DeclNotFound;
}

test "obtainDeclOfType finds a unique declaration" {
    const std = @import("std");
    const Container = struct {
        pub const answer: u32 = 42;
        pub const text: []const u8 = "answer";
    };

    try std.testing.expectEqual(@as(?u32, 42), try obtainDeclOfType(Container, u32));
    try std.testing.expect((try obtainDeclOfType(Container, bool)) == null);
}

test "obtainDeclOfType detects ambiguous declarations" {
    const std = @import("std");
    const Container = struct {
        pub const first: u8 = 1;
        pub const second: u8 = 2;
    };

    try std.testing.expectError(Error.MoreDeclSomeType, obtainDeclOfType(Container, u8));
}
