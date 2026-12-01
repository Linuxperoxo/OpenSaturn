// ┌────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: Ais.zig    │
// │            Author: Linuxperoxo             │
// └────────────────────────────────────────────┘

const builtin: type = @import("std").builtin;
const interfaces: type = @import("root").interfaces;

const Ais: type = @This();
const Error: type = error {
    DuplicateManifest,
    ManifestNotFound,
};

manifests: []const interfaces.arch.ArchManifest,

pub fn init(manifests: []const interfaces.arch.ArchManifest) Ais {
    return Ais {
        .manifests = manifests,
    };
}

pub fn ManifestContainer(self: *const Ais, manifestTarget: interfaces.arch.ArchManifest) type {
    const manifest: interfaces.arch.ArchManifest = obtainManifestByTarget(self.manifests, manifestTarget) catch |err| {
        @compileError("Ais: error " ++ @errorName(err) ++ " in manifest target \"" ++ @tagName(manifestTarget) ++ "\"");
    };

    if(manifest.exposedContainers == null or manifest.exposedContainers.?.len == 0)
        return void;

    var manifestContainerFields: [manifest.exposedContainers.?.len]builtin.Type.StructField = undefined;
    for(manifest.exposedContainers.?, &manifestContainerFields) |containerToExposed, *containerField| {
        containerField.alignment = 1;
        containerField.default_value_ptr = &containerToExposed.container;
        containerField.is_comptime = true;
        containerField.name = @ptrCast(containerToExposed.name);
        containerField.type = type;
    }

    return @Type(.{
        .@"struct" = .{
            .fields = &manifestContainerFields,
            .layout = .auto,
            .decls = &[_]builtin.Type.Declaration {},
            .is_tuple = false,
        },
    });
}

// -------------------------------------------------------------------

pub inline fn obtainManifestByTarget(manifests: []interfaces.arch.ArchManifest, manifestTarget: interfaces.arch.ArchTarget) Error!?interfaces.arch.ArchManifest {
    var manifestFound: ?interfaces.arch.ArchManifest = null;
    for(manifests) |manifest| {
        if(manifest.target == manifestTarget) {
            if(manifestFound == null)
                manifestFound = manifest;
            return Error.DuplicateManifest;
        }
    }
    return manifestFound orelse return Error.ManifestNotFound;
}
