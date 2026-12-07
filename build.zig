// ┌──────────────────────────────────────────────┐
// │  (c) 2025 Linuxperoxo  •  FILE: build.zig    │
// │            Author: Linuxperoxo               │
// └──────────────────────────────────────────────┘

const std: type = @import("std");

const arch: type = @import("config/arch/config.zig");
const compile: type = @import("config/compile/config.zig");
const saturn_linkers = @import("linkers/linkers.zig") {};

pub const target: std.Target.Cpu.Arch = switch(arch.options.target) {
    .i386 => .x86,
    .amd64 => .x86_64,
    .arm => .arm,
    .avr => .avr,
    .xtensa => .xtensa,
    .riscv64 => .riscv,
};

pub const optimize: std.builtin.OptimizeMode = switch(compile.options.optimize_mode) {
    .small => .ReleaseSmall,
    .fast => .ReleaseFast,
};

pub fn build(b: *std.Build) void {
    const saturn = b.addExecutable(.{
        .name = "sImage.elf",
        .root_module = b.addModule("kernel", .{
            .root_source_file = b.path("kernel/kernel.zig"),
            .target = b.resolveTargetQuery(.{
                .cpu_arch = target,
                .os_tag = .freestanding,
            }),
            .optimize = optimize,
            .stack_protector = false,
            .code_model = .default,
            .imports = &[_]std.Build.Module.Import {
                .{
                    .name = "saturn",
                    .module = b.addModule(
                        "saturn",
                        .{
                            .root_source_file = b.path("saturn.zig"),
                            .optimize = optimize,
                            .stack_protector = false,
                            .target = b.resolveTargetQuery(.{
                                .cpu_arch = target,
                                .os_tag = .freestanding,
                            }),
                        }
                    ),
                },
            },
        }),
    });

    const saturn_install = b.addInstallArtifact(saturn, .{});
    var saturn_step = b.step("saturn", "Install Saturn Binary");

    const fs: type = std.fs;
    const allocator = b.allocator;
    const cache_dir = b.cache_root;
    const path = fs.path.join(allocator, &.{
        cache_dir.path.?,
        @tagName(arch.options.target) ++ "-linker.ld",
    }) catch {
        @panic(
            @tagName(arch.options.target) ++
            " linker error"
        );
    };
    const file = fs.cwd().createFile(path, .{
        .truncate = true,
    }) catch {
        @panic(
            @tagName(arch.options.target) ++
            " linker error"
        );
    };

    if (arch.options.target == .i386) {
        const phys = @import("config/kernel/mem/phys.zig");
        const virtual = @import("config/kernel/mem/virtual.zig");
        const linker_symbols = std.fmt.allocPrint(
            allocator,
            "kernel_phys_address = 0x{x};\nkernel_text_virtual = 0x{x};\nkernel_data_virtual = 0x{x};\n",
            .{ phys.kernel_phys, virtual.kernel_text, virtual.kernel_data },
        ) catch {
            @panic("i386 linker configuration error");
        };
        _ = file.write(linker_symbols) catch {
            @panic("i386 linker configuration error");
        };
    }

    _ = file.write(@field(saturn_linkers, @tagName(arch.options.target))) catch {
        @panic(
            @tagName(arch.options.target) ++
            " linker error"
        );
    };

    saturn.setLinkerScript(b.path(path));
    saturn.root_module.addIncludePath(b.path("include"));

    saturn_step.dependOn(&saturn.step); // Compiler
    saturn_step.dependOn(&saturn_install.step); // Install binary
}
