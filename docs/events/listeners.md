# Listeners

Um listener é uma função registrada para receber mensagens publicadas por um
`Event`. Ele precisa escolher o produtor (`who`) e, se quiser, o tipo da
mensagem (`event`).

O contrato está em `lib/interfaces/events/events.zig`. O handler é chamado
de forma síncrona dentro de `sendEvent`; não existe uma fila automática entre
produtor e listener.

## Filtros do listener

| Campo | Efeito |
| --- | --- |
| `handler` | Função chamada quando a mensagem combina |
| `listening` | Valor de `Event.who` que o listener quer escutar |
| `event` | Valor específico de `EventOut.event` |
| `all = 0` | Compara `event` com `EventOut.event` |
| `all = 1` | Aceita qualquer `EventOut.event` desse produtor no canal |
| `satisfied = 1` | Faz o core ignorar o listener sem removê-lo |

`listening` não é o número do evento: ele precisa combinar com `Event.who`.
`event`, por outro lado, compara com `EventOut.event`. `all = 1` não significa
escutar todos os barramentos; o listener ainda precisa combinar com o produtor
registrado.

## Criando um listener

Este exemplo aceita mensagens de teclado com `event` igual a `1`:

```zig
const events: type = @import("root").interfaces.events;
const config: type = @import("root").config;

var keyboard_listener: events.EventListener = .{
    .handler = &onKeyboardEvent,
    .listening = config.kernel.options.keyboard_event.who,
    .event = 1,
    .flags = .{
        .control = .{
            .satisfied = 0,
            .all = 0,
        },
    },
};

fn onKeyboardEvent(out: events.EventOut) ?events.EventInput {
    // out.data pode carregar, por exemplo, o código da tecla.
    _ = out;
    return null;
}
```

Se o handler retorna `null`, ele não responde ao produtor. Para responder,
retorne um `EventInput`:

```zig
fn onRequest(out: events.EventOut) ?events.EventInput {
    return .{
        .sender = 1,
        .data = out.data,
        .flags = 0,
    };
}
```

Essa resposta só é encaminhada se o produtor configurou `Event.listener_out`.
O sistema não interpreta o significado de `data` ou `flags`; combine esse
formato com quem envia o evento.

## Inscrevendo-se e cancelando a inscrição

Instale o `Event` antes de registrar o listener. Para um canal padrão, use
`.default`:

```zig
fn installKeyboardListener() anyerror!void {
    try events.installListener(&keyboard_listener, .{
        .default = .keyboard,
    });
}
```

Para um canal próprio, informe `bus` e `line`:

```zig
try events.installListener(&keyboard_listener, .{
    .explicit = .{
        .bus = 0,
        .line = 7,
    },
});
```

Para cancelar a inscrição:

```zig
fn removeKeyboardListener() anyerror!void {
    try events.removeListener(&keyboard_listener, .{
        .default = .keyboard,
    });
}
```

O canal é um parâmetro `comptime`. O evento precisa existir e estar ativo; se
estiver bloqueando novas inscrições, `installListener` também retorna erro.
O estado interno de `EventListener.flags` é controlado pelo core: configure os
campos de `control`, mas não dependa de `internal` para decidir se o listener
vai receber uma mensagem.

## Atenção ao tempo de execução

Os handlers são chamados um por um, dentro da chamada de `sendEvent`. Um
handler lento atrasa o produtor e os outros listeners. Evite trabalho pesado
num listener que pode ser chamado por uma interrupção.

O sistema de eventos atual não agenda o handler em outra task. Se o trabalho
precisar ser adiado, a integração com um scheduler deve ser feita explicitamente
pelo subsistema responsável.
