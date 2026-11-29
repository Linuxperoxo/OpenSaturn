// ┌──────────────────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: dependency_resolver.zig  │
// │                   Author: Linuxperoxo                    │
// └──────────────────────────────────────────────────────────┘

const interfaces: type = @import("root").interfaces;
const lib: type = @import("root").lib;
const mem: type = lib.kernel.mem;

const ModsysDependencyResolver: type = @This();
const DependencyGraph: type = lib.kernel.DependencyGraph;
const Module: type = interfaces.module.Module;

pub inline fn resolver(comptime ModsysArrayBuffer: type, comptime modules: []const Module) ModsysArrayBuffer {
    var dependencyGraph: DependencyGraph = DependencyGraph.init();
    const edgeCount: usize = comptime r: {
        var count: usize = 0;
        for(modules) |module| {
            if(module.deps) |dependencies|
                count += dependencies.len;
        }
        break :r count;
    };

    var graphVertices: [modules.len]DependencyGraph.GraphVertex = undefined;
    var graphEdges: [edgeCount]DependencyGraph.GraphEdge = undefined;

    for(modules, 0..) |*module, moduleIndex| {
        // check duplicate modules in modules.zig
        for(modules[0..moduleIndex]) |previousModule| {
            if(mem.eql(module.name, previousModule.name, .{}) or module.init == previousModule.init) {
                @compileError(
                    "Modsys: DuplicateVertex \"" ++ module.name ++ "\""
                );
            }
        }
        dependencyGraph.addVertex(moduleOpaque(module), &graphVertices[moduleIndex]) catch |err| {
            @compileError(
                "Modsys: " ++ @errorName(err) ++ " in " ++ "\"" ++ module.name ++ "\""
            );
        };
    }

    var edgeIndex: usize = 0;
    for(modules) |*moduleWithDependencies| {
        if(moduleWithDependencies.deps) |dependencies| {
            for(dependencies) |dependencyName| {
                r: {
                    for(modules) |*dependencyModule| {
                        if(mem.eql(dependencyName, dependencyModule.name, .{})) {
                            dependencyGraph.addDependency(
                                moduleOpaque(moduleWithDependencies),
                                moduleOpaque(dependencyModule),
                                &graphEdges[edgeIndex],
                            ) catch |err| {
                                @compileError(
                                    "Modsys: " ++ @errorName(err) ++ " in " ++ "\"" ++ moduleWithDependencies.name ++ "\""
                                );
                            };
                            edgeIndex += 1;
                            break :r {};
                        }
                    }
                    @compileError(
                        "Modsys: invalid dependency \"" ++ dependencyName ++ "\"" ++ " in module \"" ++ moduleWithDependencies.name ++ "\""
                    );
                }
            }
        }
    }

    var dependencyOrder: [modules.len]*anyopaque = undefined;
    dependencyGraph.sliceInDependencyOrder(dependencyOrder[0..]) catch |err| {
        @compileError("Modsys: " ++ @errorName(err));
    };

    var resolvedModules: ModsysArrayBuffer = ModsysArrayBuffer.init();
    for(dependencyOrder) |moduleData| {
        const module: *const Module = @ptrCast(@alignCast(moduleData));
        resolvedModules.add(module.*);
    }

    return resolvedModules;
}

inline fn moduleOpaque(module: *const Module) *anyopaque {
    return @ptrCast(@constCast(module));
}
