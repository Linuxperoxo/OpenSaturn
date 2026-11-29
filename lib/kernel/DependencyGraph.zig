// ┌──────────────────────────────────────────────────────┐
// │  (c) 2026 Linuxperoxo  •  FILE: DependencyGraph.zig  │
// │                 Author: Linuxperoxo                  │
// └──────────────────────────────────────────────────────┘

const DependencyGraph: type = @This();
const SinglyLinkedList: type = @import("SinglyLinkedList.zig");

pub const GraphVertex: type = struct {
    data: *anyopaque,
    open: bool,
    visiting: bool,
    node: SinglyLinkedList.Node = SinglyLinkedList.Node.init(),
    edges: SinglyLinkedList = SinglyLinkedList.init(),
};

pub const GraphEdge: type = struct {
    target: *GraphVertex,
    node: SinglyLinkedList.Node = SinglyLinkedList.Node.init(),
};

pub const Error: type = error {
    DependentNotFound,
    DependencyNotFound,
    CircularDependency,
    DuplicateVertex,
    DuplicateDependency,
    DestinationWithInsufficientSize,
};

vertexList: SinglyLinkedList,

inline fn findVertexByData(self: *const DependencyGraph, data: *anyopaque) ?*GraphVertex {
    var it = self.vertexList.first;
    while(it) |node| : (it = it.?.next) {
        const vertex = node.containerOf(GraphVertex);
        if(vertex.data == data)
            return vertex;
    }
    return null;
}

pub fn init() DependencyGraph {
    return DependencyGraph {
        .vertexList = SinglyLinkedList.init(),
    };
}

pub fn addVertex(self: *DependencyGraph, data: *anyopaque, vertex: *GraphVertex) Error!void {
    if(self.findVertexByData(data)) |_| return Error.DuplicateVertex;
    vertex.* = .{
        .data = data,
        .open = true,
        .visiting = false,
        .node = SinglyLinkedList.Node.init(),
        .edges = SinglyLinkedList.init(),
    };
    self.vertexList.prepend(&vertex.node);
}

// NOTE: Currently, this struct uses preallocated internal objects, just like SinglyLinkedList. This is because
// it is primarily used for compile-time Modsys resolution, where we cannot use the standard Allocator interface.

pub fn addDependency(self: *DependencyGraph, dependentData: *anyopaque, dependencyData: *anyopaque, edge: *GraphEdge) Error!void {
    const dependentVertex: *GraphVertex = self.findVertexByData(dependentData) orelse return Error.DependentNotFound;
    const dependencyVertex: *GraphVertex = self.findVertexByData(dependencyData) orelse return Error.DependencyNotFound;

    var it = dependentVertex.edges.first;
    while(it) |node| : (it = node.next) {
    const depEdge = node.containerOf(GraphEdge);
        if(depEdge.target == dependencyVertex)
            return Error.DuplicateDependency;
    }

    edge.* = .{
        .target = dependencyVertex,
        .node = SinglyLinkedList.Node.init(),
    };
    dependentVertex.edges.prepend(&edge.node);
}

pub fn sliceInDependencyOrder(self: *DependencyGraph, dest: []*anyopaque) Error!void {
    if(dest.len < self.vertexList.elems)
        return Error.DestinationWithInsufficientSize;

    var stack = [_]?*GraphVertex { null } ** self.vertexList.elems;
    var stackIndex: usize = 0;
    var sequenceSliceIndex: usize = 0;
    var vertexIt = self.vertexList.first;
    while(vertexIt) |node| : (vertexIt = vertexIt.?.next) {
        var currentVertex: ?*GraphVertex = node.containerOf(GraphVertex);
        while(currentVertex != null) {
            if(!currentVertex.?.open) {
                currentVertex = r: {
                    if(stackIndex == 0)
                        break :r null;
                    stackIndex -= 1;
                    break :r stack[stackIndex].?;
                };
                continue;
            }

            r: {
                var edgeIt = currentVertex.?.edges.first;
                while(edgeIt) |edge| : (edgeIt = edgeIt.?.next) {
                    const vertex = edge.containerOf(GraphEdge).target;

                    if(vertex.visiting) return Error.CircularDependency;

                    if(!vertex.open) continue;

                    {
                        stack[stackIndex] = currentVertex.?;
                        stackIndex += 1;
                    }

                    currentVertex.?.visiting = true;
                    currentVertex = vertex;

                    break :r {};
                }

                dest[sequenceSliceIndex] = currentVertex.?.data;
                currentVertex.?.open = false;
                currentVertex.?.visiting = false;
                sequenceSliceIndex += 1;
                currentVertex = y: {
                    if(stackIndex == 0)
                        break :y null;
                    stackIndex -= 1;
                    break :y stack[stackIndex].?;
                };
            }
        }
    }
}
