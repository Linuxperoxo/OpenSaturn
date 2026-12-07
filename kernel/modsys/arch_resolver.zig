// ┌────────────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: arch_resolver.zig  │
// │                Author: Linuxperoxo                 │
// └────────────────────────────────────────────────────┘

const interfaces: type = @import("root").interfaces;

const Module: type = interfaces.module.Module;

const arch = @import("root").__SaturnArchImpl__;

pub fn resolver(comptime ModsysArrayBuffer: type, modules: []const Module) ModsysArrayBuffer {
    var resolvedModules: ModsysArrayBuffer = ModsysArrayBuffer.init();
    for(modules) |module| {
        if(moduleSupportThisArch(module, arch.target)) {
            resolvedModules.add(module);
        }
    }
    return resolvedModules;
}

// --------------------------------------------------------------------------------------------------

inline fn moduleSupportThisArch(module: Module, toFindtarget: interfaces.arch.ArchTarget) bool {
    for(module.targets) |moduleTarget| {
        if(moduleTarget == toFindtarget)
            return true;
    }
    return false;
}
