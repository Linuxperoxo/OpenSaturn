// ┌───────────────────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: menuconfig_resolver.zig   │
// │                     Author: Linuxperoxo                   │
// └───────────────────────────────────────────────────────────┘

const config: type = @import("root").config;
const lib: type = @import("root").lib;
const interfaces: type = @import("root").interfaces;
const builtin: type = @import("std").builtin;
const archDescription: interfaces.arch.ArchDescription = @import("root").__SaturnArchDescription__;

const ModsysMenuconfigResolver: type = @This();
const Allocator: type = lib.kernel.allocation.Allocator;
const Module: type = interfaces.module.Module;
const MenuconfigEntry: type = interfaces.module.MenuconfigEntry;

pub inline fn resolver(
    comptime ModsysArrayBuffer: type,
    comptime modules: []const Module,
    comptime menuconfigEntries: []const MenuconfigEntry,
) ModsysArrayBuffer {
    const MenuconfigStruct: type = createMenuconfigStructType(menuconfigEntries);

    var menuconfig: MenuconfigStruct = .{};
    resolveMenuconfigWithArchOverrider(MenuconfigStruct, &menuconfig);

    return obtainModulesWithMenuconfigValue(
        MenuconfigStruct,
        ModsysArrayBuffer,
        modules,
        &menuconfig,
        'y',
    );
}

// ---------------------------------------------------------------------------------------------------------------------

inline fn createMenuconfigStructType(modulesMenuconfigEntries: []const MenuconfigEntry) type {
    if(modulesMenuconfigEntries.len == 0) return void;

    var menuconfigStructTypeFields: [modulesMenuconfigEntries.len]builtin.Type.StructField = undefined;
    for(modulesMenuconfigEntries, &menuconfigStructTypeFields) |*moduleMenuconfigEntry, *menuconfigStructTypeField| {
        menuconfigStructTypeField.* = .{
            .name = @ptrCast(moduleMenuconfigEntry.module),
            .type = u8,
            .alignment = 1,
            .is_comptime = false,
            .default_value_ptr = @ptrCast(&moduleMenuconfigEntry.value),
        };
    }

    return @Type(.{
        .@"struct" = .{
            .fields = &menuconfigStructTypeFields,
            .decls = &[_]builtin.Type.Declaration {},
            .layout = .auto,
            .is_tuple = false,
        },
    });
}

inline fn resolveMenuconfigWithArchOverrider(comptime MenuconfigStruct: type, menuconfig: *MenuconfigStruct) void {
    if(archDescription.modulesOverrider) |architectureModuleOverriders| {
        for(architectureModuleOverriders) |architectureModuleOverrider| {
            if(@hasField(MenuconfigStruct, architectureModuleOverrider.module))
                @field(menuconfig, architectureModuleOverrider.module) = architectureModuleOverrider.value;
        }
    }
}

inline fn obtainModulesWithMenuconfigValue(
    comptime MenuconfigStruct: type,
    comptime ModsysArrayBuffer: type,
    modules: []const Module,
    menuconfig: *MenuconfigStruct,
    menuconfigTargetValue: u8
) ModsysArrayBuffer {
    var resolvedModules: ModsysArrayBuffer = ModsysArrayBuffer.init();
    for(modules) |module| {
        if(@hasField(MenuconfigStruct, module.name)) {
            switch(@field(menuconfig, module.name)) {
                'y', 'n' => |moduleMenuconfigValue| {
                    if(moduleMenuconfigValue == menuconfigTargetValue) {
                        resolvedModules.add(module);
                    }
                },
                else => @compileError(""),
            }
        }
    }
    return resolvedModules;
}
