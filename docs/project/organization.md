# Organização do OpenSaturn

Este guia ajuda a responder duas perguntas antes de começar uma mudança:

1. **Em qual parte do repositório esse código deve ficar?**
2. **O que mais precisa ser atualizado para o kernel encontrar a mudança?**

Os exemplos seguem a estrutura da branch `0.4.-`. O projeto ainda está
evoluindo; quando uma mudança reorganizar uma área, atualize também a
documentação relacionada.

## Como as peças principais se conectam

O build começa em `build.zig`: ele escolhe o alvo, configura o linker e compila
`kernel/kernel.zig`. Esse arquivo conecta as partes que formam o kernel.

`saturn.zig` agrupa e expõe interfaces, core, bibliotecas, configuração,
módulos e fusioners. Pense nele como um ponto de entrada para importar essas
partes, não como o lugar onde suas implementações devem ser escritas.

Alguns arquivos na raiz funcionam como listas de registro:

| Arquivo | O que registra |
| --- | --- |
| `codes.zig` | Manifestos de arquitetura disponíveis |
| `modules.zig` | Módulos candidatos a entrar no kernel |
| `menuconfig.zig` | Módulos selecionados nesta configuração |
| `fusioners.zig` | Fusioners disponíveis |

Criar um arquivo não o registra automaticamente. Por exemplo,
`fs/myfs/myfs.zig` não será carregado só porque existe: o módulo também precisa
ser adicionado a `modules.zig` e selecionado em `menuconfig.zig`.

## Mapa rápido do repositório

```text
.
├── boot/                 arquivos relacionados ao boot
├── config/               opções de compilação e configuração do kernel
├── docs/                 guias e exemplos
├── drivers/              implementações de drivers
├── fs/                   implementações de sistemas de arquivos
├── fusioners/            recursos opcionais conectados ao core
├── kernel/
│   ├── arch/              descrição e integração de cada arquitetura
│   ├── core/              mecanismos compartilhados do kernel
│   ├── entry/             pontos de entrada por arquitetura
│   ├── interrupts/        interrupções por arquitetura
│   ├── modsys/            seleção e inicialização de módulos
│   └── ...
├── lib/
│   ├── interfaces/        tipos e contratos compartilhados
│   └── kernel/            utilitários reutilizáveis do kernel
├── linkers/               scripts do linker por arquitetura
├── mm/                    gerenciamento de memória por arquitetura
├── build.zig              configuração do build
├── kernel/kernel.zig      raiz do módulo compilado do kernel
└── saturn.zig             agregador de interfaces e componentes
```

Alguns exemplos concretos:

- `config/arch/types.zig` lista os alvos de arquitetura e
  `config/arch/options.zig` escolhe o alvo desta configuração.
- `fs/rootfs/` e `fs/devfs/` contêm implementações de sistemas de arquivos.
- `lib/kernel/allocation/` contém código de alocação reutilizável.
- `linkers/i386/i386-linker.ld` define o layout da imagem i386.
- `mm/i386/` contém o gerenciamento de memória específico do i386.

## Código genérico e código específico de arquitetura

O código que pode funcionar da mesma forma em mais de uma arquitetura deve
ficar numa parte genérica. O que depende de registradores, instruções, tabelas
de página ou convenções de boot deve ficar junto da arquitetura.

| Responsabilidade | Local típico |
| --- | --- |
| Mecanismos compartilhados do core | `kernel/core/<área>/` |
| Descrição e integração de uma arquitetura | `kernel/arch/<arch>/` |
| Entrada e inicialização específicas | `kernel/entry/<arch>/`, `kernel/init/<arch>/` |
| Interrupções e I/O específicos | `kernel/interrupts/<arch>/`, `kernel/physio/<arch>/` |
| Gerenciamento de memória da arquitetura | `mm/<arch>/` |
| Primitivas de baixo nível da arquitetura | `lib/kernel/arch/<arch>/` |

Por exemplo, o código i386 não está todo dentro de `kernel/arch/i386/`:
a descrição fica em `kernel/arch/i386/i386.zig`, a entrada fica em
`kernel/entry/i386/` e o gerenciamento de memória fica em `mm/i386/`.

Isso evita espalhar condicionais como “se for i386 faça X, se for amd64 faça
Y” por arquivos genéricos. Se uma diferença pertence a um alvo, mantenha-a
perto da implementação desse alvo e conecte-a pelo ponto de integração da
arquitetura.

### Exemplo: seguir o gerenciamento de memória i386

`codes.zig` associa o alvo à descrição da arquitetura e expõe os containers
necessários. Este trecho reduzido mostra a conexão com `mm/i386/mm.zig`:

```zig
.{
    .target = .i386,
    .arch = @import("kernel/arch/i386/i386.zig"),
    .exposed = &[_]ArchManifest.ContainerExposed{
        .{
            .name = "mm",
            .container = @import("mm/i386/mm.zig"),
        },
    },
}
```

O manifesto completo do i386 também expõe `entry`, `init`, `interrupts`,
`physio` e `lib`. O nome `"mm"` precisa combinar com o import feito em
`kernel/arch/i386/i386.zig`, onde o container fica disponível como
`root.__SaturnArchImpl__.mm`.

`mm/i386/mm.zig` funciona como uma fachada: importa os arquivos locais e expõe
as operações que a arquitetura usa. A implementação detalhada fica em arquivos
como `page.zig`, `types.zig` e `mmu.zig`.

Assim, uma rotina de page mapping do i386 pertence a `mm/i386/`, não a
`kernel/core/` só porque o core também usa memória. São responsabilidades
diferentes.

## Interfaces, bibliotecas e implementações

`lib/interfaces/` guarda tipos e contratos compartilhados. Por exemplo,
`lib/interfaces/module/module.zig` reexporta `Module` e `MenuconfigEntry`, que
são usados pelo sistema de módulos.

A implementação concreta fica em outro lugar:

| Contrato ou mecanismo | Implementação |
| --- | --- |
| Tipos compartilhados de VFS em `lib/interfaces/vfs/` | Operações comuns em `kernel/core/vfs/` |
| Interface de módulo em `lib/interfaces/module/` | Módulos concretos em `fs/`, `drivers/` etc. |
| Utilitários genéricos em `lib/kernel/` | Consumidos pelos subsistemas do kernel |

Uma regra prática:

- Se está definindo **como duas partes conversam**, procure `lib/interfaces/`.
- Se está implementando **comportamento comum do kernel**, procure `kernel/`
  ou `kernel/core/`.
- Se é uma **ferramenta reutilizável de baixo nível**, procure `lib/kernel/`.
- Se só serve a um filesystem, driver ou fusioner, mantenha o código junto
  desse recurso.

Evite transformar `lib/interfaces/` numa pasta de helpers ou `lib/kernel/`
numa gaveta para código sem lugar definido. Se uma função só serve a um
subsistema, normalmente fica mais fácil de encontrar ao lado dele.

## Módulos: implementação e registro

Para adicionar um módulo, mantenha sua implementação numa pasta própria e
atualize os registros centrais:

1. Crie a implementação, por exemplo `fs/myfs/myfs.zig`.
2. Exporte um valor do tipo `interfaces.module.Module`.
3. Adicione esse valor a `__SaturnAllMods__` em `modules.zig`.
4. Adicione a escolha correspondente em `menuconfig.zig`.

O registro atual se parece com isto:

```zig
pub const __SaturnAllMods__ = [_]Module{
    @import("fs/rootfs/rootfs.zig").rootfs,
    @import("fs/devfs/devfs.zig").devfs,
};
```

E o menu associa um nome à escolha:

```zig
.{
    .module = "devfs",
    .value = 'y',
}
```

`'y'` seleciona o módulo para inicialização e `'n'` não o seleciona. O nome
precisa combinar com `Module.name`. Veja o [guia de módulos](../modules/README.md)
para o fluxo completo.

## Arquiteturas, configuração e integração

Para adicionar ou ampliar uma arquitetura:

- declare o alvo em `config/arch/types.zig`;
- conecte a implementação pelo manifesto em `codes.zig`;
- coloque as partes específicas em `kernel/entry/<arch>`,
  `kernel/init/<arch>`, `kernel/interrupts/<arch>`, `kernel/physio/<arch>` e
  `mm/<arch>`, conforme necessário;
- registre o linker correspondente em `linkers/<arch>/` e
  `linkers/linkers.zig`;
- selecione o alvo em `config/arch/options.zig` para testar.

A existência de uma pasta ou de um item no enum não quer dizer que a
arquitetura esteja pronta. Confira o campo de suporte da descrição e valide o
caminho completo. O [guia de arquitetura](../arch/README.md) explica esse
processo com mais detalhes.

Opções de compilação e comportamento ficam em `config/`, em vez de serem
espalhadas como valores fixos pela implementação. Antes de adicionar uma
opção, pense:

1. Qual parte do código é dona dela?
2. É mesmo uma opção de configuração ou só uma constante interna?
3. Qual arquivo de integração precisa importá-la ou expô-la?

## Testes, documentação e arquivos gerados

`tests.zig` reúne as suites; os tipos ficam em `lib/interfaces/tests` e o
código de execução fica em `kernel/testing`. A execução em runtime ainda está
em desenvolvimento, então confira o estado do runner antes de depender dele
para validar uma mudança.

Para documentação, explique primeiro a responsabilidade da parte, depois
mostre caminhos reais e um exemplo pequeno. Quando uma interface ou caminho
mudar, atualize também os guias afetados para não deixar exemplos antigos
parecendo o fluxo atual.

Arquivos como `.zig-cache/`, `zig-out/` e a imagem do kernel são artefatos de
build, não código-fonte. O `.gitignore` já cobre esses arquivos; evite
adicioná-los a um commit normal.

## Checklist antes de abrir uma PR

- [ ] Coloquei o código na parte que corresponde à responsabilidade dele?
- [ ] Separei comportamento genérico de implementação específica de alvo?
- [ ] Atualizei `codes.zig`, `modules.zig` ou `fusioners.zig`, se necessário?
- [ ] Atualizei `config/` se a mudança realmente adiciona uma opção?
- [ ] Mantive interfaces compartilhadas separadas das implementações?
- [ ] Atualizei os exemplos ou a documentação afetada?
- [ ] Deixei artefatos de build fora do commit?

Não precisa mover tudo que já existe para obedecer a este guia de uma vez.
Para código antigo, aplique essas convenções quando a área for modificada e
faça reorganizações maiores em mudanças pequenas, com escopo claro.
