// ┌─────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: Modsys.zig  │
// │            Author: Linuxperoxo              │
// └─────────────────────────────────────────────┘

const lib: type = @import("root").lib;
const interfaces: type = @import("root").interfaces;

const Modsys: type = @This();
const Module: type = interfaces.module.Module;
const MenuconfigEntry: type = interfaces.module.MenuconfigEntry;
const Allocator: type = lib.kernel.allocation.Allocator;
const BitmapAllocator: type = lib.kernel.allocation.BitmapAllocator(8192);
const ModsysMenuconfigResolver: type = @import("menuconfig_resolver.zig");
const ModsysDependencyResolver: type = @import("dependency_resolver.zig");
const ModsysArchResolver: type = @import("arch_resolver.zig");

modules: []const Module,
menuconfig: []const MenuconfigEntry,

pub inline fn init(allModules: []const Module, allMenuconfigEntries: []const MenuconfigEntry) Modsys {
    return Modsys {
        .modules = allModules,
        .menuconfig = allMenuconfigEntries,
    };
}

pub inline fn run(self: *const Modsys) void {
    if (self.modules.len == 0) return;

    const modulesResolved: ?[]const Module = comptime r: {
        const ModsysArrayBuffer: type = @import("array_buffer.zig").ModsysArrayBuffer(Module,self.modules.len);

        const archModulesResolved: ModsysArrayBuffer = ModsysArchResolver.resolver(ModsysArrayBuffer, self.modules);
        if(archModulesResolved.elems == 0) break :r null;
        const menuconfigModulesResolved: ModsysArrayBuffer = ModsysMenuconfigResolver.resolver(ModsysArrayBuffer, archModulesResolved.buffer[0..archModulesResolved.elems], self.menuconfig);
        if(menuconfigModulesResolved.elems == 0) break :r null;
        const dependencyModulesResolved: ModsysArrayBuffer = ModsysDependencyResolver.resolver(ModsysArrayBuffer, menuconfigModulesResolved.buffer[0..menuconfigModulesResolved.elems]);

        break :r dependencyModulesResolved.buffer[0..dependencyModulesResolved.elems];
    };

    if(modulesResolved == null) return;

    inline for (modulesResolved.?) |module| {
        @call(.never_inline, module.init, .{}) catch {};
    }
}
