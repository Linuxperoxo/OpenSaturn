// ┌──────────────────────────────────────────────┐
// │  (c) 2025 Linuxperoxo  •  FILE: i386.zig     │
// │            Author: Linuxperoxo               │
// └──────────────────────────────────────────────┘

const interfaces: type = @import("root").interfaces;
const entry: type = @import("entry/entry.zig");
const init: type = @import("init/init.zig");
const interrupts: type = @import("interrupts/interrupts.zig");
const mm: type = @import("mm/mm.zig");
const physio: type = @import("physio/physio.zig");

pub const linker: type = @import("linker.zig");
pub const sections: type = @import("sections.zig");
pub const allocators: type = @import("allocators.zig");

pub const @"i386": interfaces.arch.ArchDescription = .{
    .impl = &[_]interfaces.arch.ArchCodeImpl {
        .{
            .name = "i386 entry code",
            .maintainer = "Linuxperoxo",
            .label = ".i386.entry",
            .code = interfaces.arch.ArchCodeImpl.ArchCodeConv {
                .nakedNoreturn = &entry.entry,
            },
        },

        .{
            .name = "i386 init code",
            .maintainer = "Linuxperoxo",
            .label = ".i386.init",
            .code = interfaces.arch.ArchCodeImpl.ArchCodeConv {
                .c = &init.init,
            },
        },

        .{
            .name = "i386 interrupts code",
            .maintainer = "Linuxperoxo",
            .label = ".i386.interrupts",
            .code = interfaces.arch.ArchCodeImpl.ArchCodeConv {
                .c = &interrupts.idtInit,
            },
        },

        .{
            .name = "i386 mm code",
            .maintainer = "Linuxperoxo",
            .label = ".i386.mm",
            .code = interfaces.arch.ArchCodeImpl.ArchCodeConv {
                .c = &mm.mmuInit,
            },
        },

        .{
            .name = "i386 physio code",
            .maintainer = "Linuxperoxo",
            .label = ".i386.physio",
            .code = interfaces.arch.ArchCodeImpl.ArchCodeConv {
                .c = &physio.physioInit,
            },
        },
    },

    .exports = .{
        .code = &[_]interfaces.arch.ArchExport.CodeExport {
            .{
                .label = ".i386.gdt",
                .code = interfaces.arch.ArchExport.ArchCodeConv {
                    .naked = &init.gdt.gdtConfig,
                },
            },

            .{
                .label = ".i386.idt.csi",
                .code = interfaces.arch.ArchExport.ArchCodeConv {
                    .c = &interrupts.csi.csiEventInstall,
                },
            },

            .{
                .label = ".i386.csi.handler",
                .code = interfaces.arch.ArchExport.ArchCodeConv {
                    // podemos fazer esse @ptrCast sem nenhum problema, o kernel
                    // nao chama diretamente essa funcao, apenas usa o ponteiro
                    // para o @export, entao, nao tem nenhum problema caso seja
                    // fn(u32) ou fn(), o unico problema seria se a funcao for
                    // chamada por esse ponteiro, nesse caso, poderiamos ter problema
                    // por causa da ABI
                    .c = @ptrCast(&interrupts.handler.csiHandler),
                },
            },
        },

        .data = &[_]interfaces.arch.ArchExport.DataExport {
            .{
                .label = "gdt_struct",
                .section = sections.section_data_persist,
                .ptr = &init.gdt.gdt_struct,
            },

            .{
                .label = "gdt_entries",
                .section = sections.section_data_persist,
                .ptr = &init.gdt.gdt_entries,
            },

            .{
                .label = "idt_struct",
                .section = sections.section_data_persist,
                .ptr = &interrupts.idt_struct,
            },

            .{
                .label = "idt_entries",
                .section = sections.section_data_persist,
                .ptr = &interrupts.idt_entries,
            },
        },
    },

    .modulesOverrider = &[_]interfaces.arch.ArchDescription.ArchModuleOverrider {
        .{
            .module = "rootfs",
            .value = 'y',
        },

        .{
            .module = "devfs",
            .value = 'y',
        },
    },
};
