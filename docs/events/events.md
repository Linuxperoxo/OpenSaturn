# Eventos

O sistema de eventos permite que uma parte do kernel avise outras sem chamar
diretamente cada consumidor. Quem produz o evento publica uma mensagem; os
listeners recebem essa mensagem se estiverem inscritos no canal e no tipo
certos.

A interface pública fica em `lib/interfaces/events/events.zig` e pode ser
acessada por `root.interfaces.events`. Os tipos e a implementação do mecanismo
ficam em `kernel/core/events/`.

Para ver como criar e registrar um consumidor, leia
[Listeners](listeners.md).

## Canal e identificação

Um evento é instalado num par `bus`/`line`:

| Campo | Faixa | Para que serve |
| --- | --- | --- |
| `bus` | `0` a `3` | Escolhe o barramento |
| `line` | `0` a `7` | Escolhe uma linha dentro do barramento |
| `who` | `u8` | Identifica o produtor |
| `event` | `u8` | Identifica o tipo da mensagem enviada |

Atualmente só cabe um `Event` em cada par `bus`/`line`. Tentar instalar outro
no mesmo lugar retorna `EventCollision`.

Há quatro canais padrão, cujos valores ficam em `config/kernel/options.zig`:

| `EventDefault` | Opção de configuração | `bus` | `line` | `who` |
| --- | --- | ---: | ---: | ---: |
| `.keyboard` | `keyboard_event` | 0 | 7 | 16 |
| `.mouse` | `mouse_event` | 1 | 7 | 32 |
| `.csi` | `csi_event` | 2 | 7 | 64 |
| `.timer` | `timer_event` | 3 | 7 | 128 |

`installEvent` usa `EventDefault` para escolher `bus` e `line`. O produtor
continua responsável por preencher `who` com o valor da configuração, para que
os listeners possam reconhecê-lo.

## Criando e instalando um evento

O produtor mantém o `Event` enquanto ele estiver instalado. Este exemplo usa o
canal padrão de teclado:

```zig
const events: type = @import("root").interfaces.events;
const config: type = @import("root").config;

fn gotResponse(input: events.EventInput) void {
    // O formato de sender, data e flags é combinado entre as partes.
    _ = input;
}

var keyboard_event: events.Event = .{
    .bus = config.kernel.options.keyboard_event.bus,
    .line = config.kernel.options.keyboard_event.line,
    .who = config.kernel.options.keyboard_event.who,
    .listener_out = &gotResponse,
    .flags = .{
        .control = .{
            .active = 1,
            .block = 0,
        },
    },
};

fn installKeyboardEvent() anyerror!void {
    try events.installEvent(&keyboard_event, .keyboard);
}
```

Para um canal próprio, passe `null` e defina `bus` e `line` diretamente no
`Event`. Não reutilize um par que já esteja ocupado.

## Enviando uma mensagem

`sendEvent` recebe o evento instalado e um `EventOut`. `event` identifica o
tipo da mensagem; `data` carrega o valor que o produtor quer enviar. Os bits
em `flags` indicam quais campos fazem parte da mensagem.

```zig
fn sendKey(key_code: usize) anyerror!void {
    try events.sendEvent(&keyboard_event, .{
        .event = 1,
        .data = key_code,
        .flags = .{
            .data = 1,
            .event = 1,
        },
    });
}
```

Um exemplo real está em `kernel/interrupts/i386/handler.zig`: o handler de
interrupções envia o número da interrupção pelo `csi_event`.

## Resposta opcional ao produtor

`Event.listener_out` pode apontar para uma função que recebe `EventInput`.
O handler do listener retorna `?EventInput`: `null` significa que não há
resposta; um valor é encaminhado para `listener_out`, se o produtor configurou
essa função.

O core apenas encaminha `sender`, `data` e `flags`. O significado desses valores
é combinado entre produtor e listener.

## Ativar, bloquear e remover

- `active = 0` impede o envio e a instalação de novos listeners.
- `block = 1` impede novas inscrições, mas não desativa o envio.

Para encerrar o canal, remova primeiro os listeners e depois o evento:

```zig
try events.removeListener(&keyboard_listener, .{
    .default = .keyboard,
});
try events.removeEvent(&keyboard_event);
```

As funções de instalação, envio e remoção retornam `events.EventErr!void`.
Veja `kernel/core/events/types.zig` para a lista completa.

## Execução síncrona

`sendEvent` percorre os listeners e chama seus handlers antes de retornar. O
sistema não cria uma fila nem agenda uma task automaticamente. Evite trabalho
demorado num handler, principalmente quando o evento pode ser enviado de um
caminho sensível como uma interrupção.
