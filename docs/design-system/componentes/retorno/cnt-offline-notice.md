# CntOfflineNotice

O aviso de que o aparelho está sem conexão, no alto do conteúdo. Aparece e some sozinho.

![CntOfflineNotice no tema claro: o aviso de falta de conexão com o texto padrão, com outro texto e com a ação de tentar de novo](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-offline-notice-claro.png#only-light)
![CntOfflineNotice no tema escuro: o aviso de falta de conexão com o texto padrão, com outro texto e com a ação de tentar de novo](https://brunoborghi.github.io/comprei-no-topo-app/img/retorno/cnt-offline-notice-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fretorno%2Fcntofflinenotice%2Festados)

## Anatomia

1. **[CntNotice](cnt-notice.md)** de atenção, com o título "Você está sem conexão".
2. **Mensagem:** o que continua valendo.
3. **"Tentar de novo"** (`onRetry`), opcional.

`CntNoticeSliver` é o lugar dele numa página que rola: só ocupa espaço e margem quando há aviso, e não move o que está à vista quando ele entra ou sai.

## Variantes

| Variante | Quando escolher |
|---|---|
| Texto padrão | Os dados já carregados continuam na tela |
| `stillValid` | Dá para dizer mais: de quando são os dados, ou o que ainda funciona |
| `onRetry` | Há uma leitura a repetir |

`CntOfflineNotice.stamp` escreve a data e a hora para usar na frase.

## Estados

| Estado | O que muda |
|---|---|
| Com conexão | Nada aparece e nenhum espaço é ocupado |
| Sem conexão | O aviso entra no alto |

## Quando usar e quando não usar

Use para:

- o campo `notice` de [CntPageScaffold](../superficie/cnt-page-scaffold.md).

Não use para:

- as telas da carteira: elas usam `PortfolioReadNotice`, que junta a falta de conexão e a falha de leitura;
- uma falha com conexão: use [CntLoadFailure](cnt-load-failure.md).

## Conteúdo

- Diga o que ainda serve antes de dizer o que não funciona.

## Acessibilidade

- **Teclado e alvo:** os de [CntNotice](cnt-notice.md).
- **Leitor de tela:** anunciado ao aparecer.
- **Posição na tela:** a rolagem é corrigida, e o que a pessoa lia fica no lugar.

## Tokens

- Os de [CntNotice](cnt-notice.md).

## Código

- Componente: [cnt_offline_notice.dart](../../../../lib/core/widgets/cnt_offline_notice.dart). O estado da conexão vem de `ConnectionScope`.
- Carteira: [portfolio_read_status.dart](../../../../lib/shared/portfolio/portfolio_read_status.dart)
- História: [feedback_stories.dart](../../../../lib/widgetbook/stories/feedback_stories.dart)

```dart
CntPageScaffold(
  notice: CntOfflineNotice(onRetry: reload),
  body: sections,
)
```

## Relacionados

- [CntNotice](cnt-notice.md): o aviso por baixo deste.
- [CntLoadFailure](cnt-load-failure.md): o conteúdo que não carregou.

Conferido em 2027-01-02.
