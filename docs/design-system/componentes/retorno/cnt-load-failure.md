# CntLoadFailure

O que aparece quando um conteúdo não carregou: diz o que faltou, a causa quando se sabe, e oferece tentar de novo.

![CntLoadFailure no tema claro: falha em página, em seção, com outra saída, tentando de novo, em linha e com dado anterior na tela](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-load-failure-claro.png#only-light)
![CntLoadFailure no tema escuro: falha em página, em seção, com outra saída, tentando de novo, em linha e com dado anterior na tela](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-load-failure-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntloadfailure%2Festados)

## Anatomia

1. **Arte** da queda, ou um ícone em `inline`.
2. **Título:** "Não foi possível carregar" e o que faltou (`subject`, com artigo).
3. **Causa** (`cause`), opcional.
4. **"Tentar de novo"** (`onRetry`) e outra saída (`secondary`), opcionais.

## Variantes

| Variante | Quando escolher |
|---|---|
| `page`, `section` e `inline` | Os tamanhos de [CntEmptyState](cnt-empty-state.md) |
| `title` | A falha não é de leitura, e a frase padrão não serve |
| `stale` | Há um dado anterior na tela. Vira um [CntNotice](cnt-notice.md) de atenção, com a hora do dado |

## Estados

| Estado | O que muda |
|---|---|
| Tentando de novo (`retrying`) | O botão entra em espera |
| Com dado anterior | O conteúdo continua à vista, e o aviso diz de quando ele é |

## Quando usar e quando não usar

Use para:

- uma página, seção ou tabela que não conseguiu ler os dados.

Não use para:

- uma busca que não achou nada: use [CntEmptyState](cnt-empty-state.md);
- uma ação que falhou: use [CntToast](cnt-toast.md);
- falta de conexão na página toda: use [CntOfflineNotice](cnt-offline-notice.md);
- esconder um dado que ainda serve: mantenha o dado, com `stale`.

## Conteúdo

- `subject` é o nome do conteúdo, com artigo: "os proventos".
- A causa é uma frase de gente: "Sem conexão." Código de erro não aparece.

## Acessibilidade

- **Teclado:** Tab chega a "Tentar de novo" e à outra saída. Em espera, o botão continua focável.
- **Leitor de tela:** anunciada como erro. A arte não é lida.
- **Área baixa:** quando a altura é pouca, o conteúdo rola por dentro.

## Tokens

- Os de [CntEmptyState](cnt-empty-state.md) e, com dado anterior, os de [CntNotice](cnt-notice.md). [Espaço](../../fundamentos/_gerado/space.md): `x2` entre os botões do aviso.

## Código

- Componente: [cnt_loading.dart](../../../../lib/core/widgets/cnt_loading.dart)
- História: [feedback_stories.dart](../../../../lib/widgetbook/stories/feedback_stories.dart)

```dart
CntLoadFailure(
  subject: 'os proventos',
  cause: 'Sem conexão.',
  retrying: loading,
  onRetry: reload,
)
```

## Relacionados

- [CntEmptyState](cnt-empty-state.md): vazio, sem falha.
- [CntPending](cnt-pending.md): a espera antes dela.

Conferido em 2027-01-02.
