# Módulos

Um módulo é uma parte opcional do kernel que declara seu nome, tipo,
arquiteturas suportadas e funções de inicialização. O Modsys usa essas
informações para decidir quais módulos entram na inicialização e em que ordem.

Este guia descreve o fluxo da branch `0.4.-`. O código registrado em
`modules.zig` é um valor do tipo
`lib/interfaces/module/Module.zig`. Os exemplos antigos com
`__SaturnModuleDescription__` não correspondem ao contrato que o Modsys atual
recebe.

## Onde ficam os tipos e as implementações?

- `lib/interfaces/module/Module.zig` define o tipo compartilhado `Module`.
- `lib/interfaces/module/module.zig` reexporta `Module` e `MenuconfigEntry`.
- `fs/`, `drivers/` e outras pastas de recurso contêm implementações concretas.
- `modules.zig` registra os módulos candidatos.
- `menuconfig.zig` escolhe quais entram nesta configuração.
- `kernel/modsys/` filtra, ordena e inicializa os selecionados.

Também existe `kernel/core/module/`, com tipos e operações de outro nível do
core. Para declarar um item em `__SaturnAllMods__` e deixá-lo passar pelo
Modsys, use `interfaces.module.Module`; não misture os dois contratos.

## Declarando um módulo

Este exemplo segue o formato usado por `fs/rootfs/rootfs.zig`. O nome do
símbolo exportado pode ser escolhido por você; o campo `name` é usado nos
registros e nas dependências.

```zig
const interfaces: type = @import("root").interfaces;
const arch: type = interfaces.arch;
const Module: type = interfaces.module.Module;

pub const my_fs: Module = .{
    .name = "my_fs",
    .desc = "Meu sistema de arquivos",
    .version = "0.1.0",
    .author = "Seu nome",
    .deps = &[_][]const u8{
        "rootfs",
    },
    .license = .mit,
    .type = .filesystem,
    .init = &init,
    .exit = &exit,
    .targets = &[_]arch.Target{
        .i386,
    },
};

fn init() anyerror!void {}
fn exit() anyerror!void {}
```

| Campo | Significado |
| --- | --- |
| `name` | Nome usado pelo menuconfig e pelas dependências |
| `desc` | Descrição curta |
| `version` | Versão informativa |
| `author` | Autor ou mantenedor |
| `deps` | Nomes dos módulos dos quais este depende; `null` se não há |
| `license` | Licença declarada |
| `type` | `driver`, `syscall`, `irq` ou `filesystem` |
| `init` | Função chamada pelo Modsys na inicialização |
| `exit` | Campo previsto pela interface para encerramento |
| `targets` | Arquiteturas nas quais o módulo pode ser usado |

`targets` é obrigatório. Se o módulo só foi implementado para i386, não declare
suporte a amd64 até a implementação existir e ter sido validada.

## Registrando o módulo

Declarar `my_fs` no seu arquivo ainda não basta. `modules.zig` reúne os
módulos disponíveis para o Modsys. Hoje, a lista contém `rootfs` e `devfs`:

```zig
const Module: type = @import("lib/interfaces/module/module.zig").Module;

pub const __SaturnAllMods__ = [_]Module{
    @import("fs/rootfs/rootfs.zig").rootfs,
    @import("fs/devfs/devfs.zig").devfs,
};
```

Quando `fs/my_fs/my_fs.zig` existir, adicione o valor exportado à mesma lista:

```zig
@import("fs/my_fs/my_fs.zig").my_fs,
```

## Escolhendo `y` ou `n`

Adicione uma entrada com o mesmo nome de `Module.name` em `menuconfig.zig`:

```zig
const MenuconfigEntry: type =
    @import("lib/interfaces/module/module.zig").MenuconfigEntry;

pub const __SaturnModulesMenuconfig__ = [_]MenuconfigEntry{
    .{
        .module = "rootfs",
        .value = 'y',
    },
    .{
        .module = "devfs",
        .value = 'y',
    },
    .{
        .module = "my_fs",
        .value = 'n',
    },
};
```

`'y'` seleciona o módulo para inicialização e `'n'` não o seleciona. Se não
houver uma entrada correspondente no menuconfig, o resolver atual não inclui o
módulo na lista final.

A descrição da arquitetura também pode sobrescrever escolhas. Por exemplo,
`kernel/arch/i386/i386.zig` força `rootfs` e `devfs` para `'y'`, para que a
arquitetura possa declarar módulos necessários ao boot sem mudar a escolha
global.

## O que o Modsys faz?

Quando o kernel inicia, `Modsys.run` resolve os módulos nesta ordem:

1. **Arquitetura:** remove módulos cujo campo `targets` não inclui o alvo atual.
2. **Menuconfig:** aplica as escolhas `y`/`n` e os overrides da arquitetura.
3. **Dependências:** verifica `deps` e ordena para que as dependências venham
   antes dos módulos que as usam.
4. **Inicialização:** chama `init` de cada módulo selecionado, nessa ordem.

Seleção e ordenação são resolvidas em comptime. Se `my_fs` declara
`deps = &[_][]const u8{"rootfs"}`, `rootfs` também precisa estar registrado,
selecionado e ser compatível com o alvo. Uma dependência com nome inválido
causa erro de compilação. Dependências circulares também impedem que o resolver
produza uma ordem válida.

## Limitações atuais

`Module` tem um campo `exit`, mas o caminho atual de `Modsys.run` chama `init` e
não percorre `exit`. A presença do campo não significa que já exista um fluxo
completo de unload ou encerramento automático.

Além disso, `Modsys.run` atualmente captura e descarta erros retornados por
`init`. Se a inicialização do módulo falhar, o erro não é propagado pelo
coordenador neste momento. Leve isso em conta ao criar comportamento que
depende do sucesso de outro módulo.

## Resumo

Para adicionar um módulo:

1. Implemente um valor `Module` no diretório do recurso.
2. Registre-o em `modules.zig`.
3. Escolha `'y'` ou `'n'` em `menuconfig.zig`.
4. Declare corretamente `deps` e `targets`.

A pasta e o arquivo são só o começo; são os registros que fazem o Modsys
encontrar o módulo.
