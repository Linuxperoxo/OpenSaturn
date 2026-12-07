// ┌────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: Ais.zig    │
// │            Author: Linuxperoxo             │
// └────────────────────────────────────────────┘

const lib: type = @import("root").lib;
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

pub fn exportArchSymbols(self: *const Ais, manifestTarget: interfaces.arch.ArchTarget) void {
    const manifest: interfaces.arch.ArchManifest = obtainManifestByTargetWithCompileError(self.manifests, manifestTarget);
    const archDescription = self.archDescriptionForTarget(manifest.target);

    for(archDescription.impl) |implementation| {
        @export(implementation.code.activedField(), .{
            .name = implementation.label,
        });
    }

    if(archDescription.exports) |exports| {
        if(exports.code) |codeExports| {
            for(codeExports) |codeExport| {
                @export(codeExport.code.activedField(), .{
                    .name = codeExport.label,
                    .section = codeExport.section,
                });
            }
        }

        if(exports.data) |dataExports| {
            for(dataExports) |dataExport| {
                @export(dataExport.ptr, .{
                    .name = dataExport.label,
                    .section = dataExport.section,
                });
            }
        }
    }
}

pub fn archDescriptionForTarget(
    self: *const Ais,
    manifestTarget: interfaces.arch.ArchTarget,
) interfaces.arch.ArchDescription {
    const manifest = obtainManifestByTargetWithCompileError(self.manifests, manifestTarget);
    return obtainArchDescriptionWithCompileError(manifest.archContainer, manifest.target);
}

pub fn ManifestContainer(self: *const Ais, manifestTarget: interfaces.arch.ArchTarget) type {
    const manifest: interfaces.arch.ArchManifest = obtainManifestByTargetWithCompileError(self.manifests, manifestTarget);

    if(manifest.exposedContainers == null or manifest.exposedContainers.?.len == 0)
        return void;

    var manifestContainerFields: [manifest.exposedContainers.?.len + 2]builtin.Type.StructField = undefined;

    manifestContainerFields[0] = .{
        .alignment = 1,
        .default_value_ptr = &manifest.target,
        .is_comptime = true,
        .name = "target",
        .type = interfaces.arch.ArchTarget,
    };

    manifestContainerFields[1] = .{
        .alignment = 1,
        .default_value_ptr = &manifest.archContainer,
        .is_comptime = true,
        .name = "arch",
        .type = type,
    };

    for(manifest.exposedContainers.?, 2..) |containerToExposed, index| {
        manifestContainerFields[index].alignment = 1;
        manifestContainerFields[index].default_value_ptr = &containerToExposed.container;
        manifestContainerFields[index].is_comptime = true;
        manifestContainerFields[index].name = @ptrCast(containerToExposed.name);
        manifestContainerFields[index].type = type;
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

inline fn obtainManifestByTarget(
    manifests: []const interfaces.arch.ArchManifest,
    manifestTarget: interfaces.arch.ArchTarget
) Error!interfaces.arch.ArchManifest {
    var manifestFound: ?interfaces.arch.ArchManifest = null;
    for(manifests) |manifest| {
        if(manifest.target == manifestTarget) {
            if(manifestFound != null)
                return Error.DuplicateManifest;
            manifestFound = manifest;
        }
    }
    return manifestFound orelse return Error.ManifestNotFound;
}

inline fn obtainManifestByTargetWithCompileError(
    manifests: []const interfaces.arch.ArchManifest,
    manifestTarget: interfaces.arch.ArchTarget
) interfaces.arch.ArchManifest {
    return obtainManifestByTarget(manifests, manifestTarget) catch |err| {
        @compileError("Ais: error " ++ @errorName(err) ++ " in manifest target \"" ++ @tagName(manifestTarget) ++ "\"");
    };
}

inline fn obtainArchDescriptionWithCompileError(comptime ArchContainer: type, manifestTarget: interfaces.arch.ArchTarget) interfaces.arch.ArchDescription {
    return lib.kernel.meta.obtainDeclOfType(ArchContainer, interfaces.arch.ArchDescription) catch |err| {
        @compileError("Ais: error " ++ @errorName(err) ++ " arch container of manifest target \"" ++ @tagName(manifestTarget) ++ "\"");
    };
}
