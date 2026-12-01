# Como o OpenSaturn organiza uma arquitetura

Dar suporte a uma arquitetura nova envolve mais do que escrever um `entry`.
O kernel precisa saber qual implementação escolher, quais partes pertencem
àquele alvo e qual linker script usar. Vamos seguir o caminho do i386 na branch
`0.4.-`.

Para uma visão mais ampla das pastas do repositório, veja o
[guia de organização](../project/organization.md).

## Onde ficam os arquivos?

O código fica separado por responsabilidade, em vez de ser amontoado num único
diretório:

| Caminho | Responsabilidade |
| --- | --- |
| `kernel/arch/i386/i386.zig` | Descrição e integração do i386 |
| `kernel/entry/i386/` | Entrada após o bootloader |
| `kernel/init/i386/` | Inicialização da arquitetura |
| `kernel/interrupts/i386/` | Interrupções e exceções |
| `kernel/physio/i386/` | Operações de I/O específicas do alvo |
| `mm/i386/` | Gerenciamento de memória do i386 |
| `lib/kernel/arch/i386/` | Primitivas de baixo nível do i386 |
| `linkers/i386/i386-linker.ld` | Layout da imagem no linker |

Nem toda arquitetura precisa de todos esses arquivos desde o início. O
importante é não colocar código específico do i386 numa parte genérica só
porque ainda não existe um diretório correspondente.

## Como o kernel encontra a arquitetura escolhida?

Os alvos disponíveis estão em `config/arch/types.zig`. O alvo selecionado pela
configuração atual fica em `config/arch/options.zig`; na branch `0.4.-`, o
valor inicial é `.i386`.

`codes.zig` mantém os manifestos. Cada manifesto associa um target à descrição
da arquitetura e pode expor containers como `entry` e `mm`:

```zig
.{
    .target = .i386,
    .arch = @import("kernel/arch/i386/i386.zig"),
    .exposed = &[_]ArchManifest.ContainerExposed{
        .{
            .name = "entry",
            .container = @import("kernel/entry/i386/entry.zig"),
        },
        .{
            .name = "mm",
            .container = @import("mm/i386/mm.zig"),
        },
    },
}
```

O manifesto completo do i386 também expõe `init`, `interrupts`, `physio` e
`lib`. `kernel/ar/ar.zig` procura o manifesto cujo target combina com a opção
escolhida e monta os containers acessíveis por `root.__SaturnArchImpl__`.

Por isso, em `kernel/arch/i386/i386.zig` aparecem imports como:

```zig
const root: type = @import("root");
const entry: type = root.__SaturnArchImpl__.entry;
const mm: type = root.__SaturnArchImpl__.mm;
```

Se o nome em `.exposed` for `"mm"`, o código acessa
`root.__SaturnArchImpl__.mm`. Esses nomes precisam combinar.

## O que a descrição da arquitetura faz?

`kernel/arch/i386/i386.zig` conecta os pontos de execução ao contrato
`ArchDescription`, definido em `lib/interfaces/arch/arch.zig`. Por exemplo,
informa a função de entrada, a inicialização de MM e labels usadas pelo
assembly e pelo linker.

Um trecho simplificado:

```zig
pub const __SaturnArchDescription__: interfaces.arch.ArchDescription = .{
    .usable = true,
    .entry = .{
        .maintainer = "Linuxperoxo",
        .label = ".i386.entry",
        .entry = &entry.entry,
    },
    .mm = .{
        .maintainer = "Linuxperoxo",
        .label = ".i386.mm",
        .entry = &mm.mmuInit,
    },
    // init, interrupts, physio, symbols, overrider e outros dados...
};
```

O exemplo é abreviado: a struct exige outros campos. Use
`kernel/arch/i386/i386.zig` e `ArchDescription` como referência para a
implementação completa.

O `entry` é o primeiro código do kernel chamado pelo bootloader. No i386,
`kernel/entry/i386/entry.zig` prepara o estado inicial e passa o controle às
rotinas de inicialização. Já `mm/i386/mm.zig` expõe `mmuInit`, ligado ao campo
`.mm` da descrição.

Esse arquivo de arquitetura conecta as peças; a implementação continua nos
diretórios `entry`, `init`, `interrupts`, `physio` e `mm`.

## Roteiro para adicionar uma arquitetura

1. Adicione o nome do alvo em `config/arch/types.zig`.
2. Crie a descrição em `kernel/arch/<arch>/<arch>.zig`.
3. Coloque cada implementação específica no diretório correspondente:
   `kernel/entry/<arch>`, `kernel/init/<arch>`,
   `kernel/interrupts/<arch>`, `kernel/physio/<arch>` e `mm/<arch>`, conforme
   necessário.
4. Adicione um manifesto em `codes.zig`. Liste em `.exposed` os containers que
   a descrição vai acessar.
5. Adicione o linker script em `linkers/<arch>/` e conecte-o em
   `linkers/linkers.zig`.
6. Selecione temporariamente o alvo em `config/arch/options.zig` e compile.
   Não mude o alvo padrão sem revisar o impacto para o resto do projeto.

A lista de targets não é uma lista de arquiteturas prontas. Um target pode
existir em `config/arch/types.zig` e `codes.zig` enquanto ainda falta código ou
suporte no linker. Confira o campo `.usable` e valide o caminho completo antes
de considerar a arquitetura funcional.

## Como decidir se o código é genérico?

Pergunte: “Esse código depende de uma característica própria do processador ou
pode ser usado da mesma forma por mais de uma arquitetura?”

- Tabelas de página, registradores e instruções específicas ficam em `mm/<arch>`
  ou no diretório específico correspondente.
- Contratos compartilhados ficam em `lib/interfaces/`.
- Estruturas reutilizáveis e independentes da arquitetura ficam em
  `lib/kernel/`; por exemplo, os alocadores em `lib/kernel/allocation/`.
- Código que só serve a um subsistema deve ficar junto dele, em vez de ganhar
  uma abstração global cedo demais.

É mais fácil extrair uma parte comum quando aparecem dois usos reais do que
manter uma abstração sem usuário.

## Linker e configuração

Os scripts ficam em `linkers/<arch>/`; `linkers/linkers.zig` associa o nome do
alvo ao conteúdo do script, e `build.zig` seleciona esse conteúdo durante a
compilação.

Se uma mudança altera endereços físicos ou virtuais, seções do kernel ou o
formato carregado pelo bootloader, confira os três lugares. Atualizar apenas
`mm/<arch>` não muda automaticamente o layout final do executável.

## Antes de terminar

- [ ] O target está declarado em `config/arch/types.zig`?
- [ ] O target foi registrado em `codes.zig`?
- [ ] Os nomes em `.exposed` combinam com os imports da descrição?
- [ ] Os pontos de entrada e inicialização apontam para funções existentes?
- [ ] O linker script está registrado e corresponde ao layout do código?
- [ ] O suporte está realmente implementado, e não apenas listado?
