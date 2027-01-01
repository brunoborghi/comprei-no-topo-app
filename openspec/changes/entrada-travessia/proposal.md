# Proposta: Entrada em travessia

## Por quê

A entrada hoje é uma cena de uma tela só: o título, o cartão de acesso e a ilustração com cinco momentos. Ela diz o nome do produto, mas não mostra o que ele faz. Quem chega sem conhecer o app vê cinco rótulos de menu e um botão do Google.

O pedido é uma página de apresentação que explique e documente todas as funcionalidades, com apelo comercial, e que faça a pessoa viver a Travessia antes de entrar. O acesso continua na página, como peça secundária.

## O que muda

1. **A entrada vira uma página com rolagem.** O gráfico da marca vira paisagem e fica preso na tela. Rolar faz um caminhante andar pela linha do patrimônio, e a câmera o segue por sete paradas: Partida, Euforia, Topo, Arrependimento, Paciência, Novo topo e Chegada.
2. **O caminhante é a pessoa.** Uma figura a traço que leva o alfinete como cajado, finca no topo ("Você comprou aqui"), senta no vale, acampa na paciência e chega feliz ao novo topo. O texto fala em segunda pessoa.
2a. **A cena tem fundo (direção Aurora).** Céu que muda por parada, três cadeias de montanhas em paralaxe, brilho na linha e sol nascendo na Chegada.
3. **Cada parada apresenta até três recursos** e uma miniatura viva: componentes reais do app com uma carteira de exemplo, sem chamada à API.
4. **"Tudo que o app faz":** depois da travessia, um índice das 16 áreas, pelos grupos da navegação. Tocar em qualquer recurso, na parada ou no índice, abre o painel lateral com a explicação e a miniatura maior.
5. **O acesso muda de lugar.** Um botão "Entrar" com a marca do Google fica no cabeçalho durante toda a rolagem e inicia o acesso de qualquer ponto. O cartão completo é a Chegada. O acesso continua por convite, e a página diz isso.
6. **No app instalado do celular,** a entrada abre já na Chegada, com "Conhecer o app" para percorrer a história desde o começo.

Protótipo navegável: [prototipo/index.html](prototipo/index.html). Ele fixa a composição, a geometria, o movimento e o texto. Os valores estão em [design.md](design.md).

## O que não muda

- A autenticação, a conferência em `GET /api/auth/me`, a tela de acesso restrito e as boas-vindas.
- Nenhuma chamada a `/api/*` nem ao Firestore antes da autenticação. As miniaturas usam só dados fixos.
- A cena é a mesma nos dois temas. Só o cartão de acesso e o painel de detalhe seguem o tema.
- Nenhum texto promete resultado. A linha da cena não tem eixo nem número.
- API e contratos HTTP e Firestore: nenhum. O contrato visual `design-tokens.json` ganha os tokens do fundo (`CntAurora`).

## Relação com `entrada-paisagem`

Esta mudança substitui a cena de `entrada-paisagem`. Os cinco momentos, os textos do cursor e `CntPinStory` são reaproveitados. Saem a faixa de momentos sob a ilustração (`_MomentStrip`), o cursor compartilhado e a revelação única. A tarefa 8 de lá (conferir em aparelho) perde o objeto; a 9 (aplicar deltas e arquivar) é pré-requisito da onda 1 daqui.

Quatro decisões de `entrada-paisagem` são revistas (a quarta é o descarte de montanhas, brilho, paralaxe e céu, D2 de lá), com o motivo em `design.md`: o botão do Google no primeiro viewport (D1 de lá), "nada em laço, uma revelação só" (D4) e a proibição de código de ativo e resultado na entrada.

## Medição

**Pergunta:** quem chega pela entrada percorre a travessia, e isso leva a entrar? Espera-se ver a parcela de visitas que chega à Chegada e a parcela de `login` que sai de cada origem (cabeçalho, chegada, índice).

A tela continua `entrada`. Eventos novos, todos sem `user_id` e sem dado da pessoa:

| Evento | Quando | Parâmetros |
|---|---|---|
| `landing_stop_view` | A parada fica ativa pela primeira vez na visita | `stop`: `partida`, `euforia`, `topo`, `arrependimento`, `paciencia`, `novo-topo`, `chegada` |
| `landing_stop_jump` | Toque na faixa de paradas | `stop` |
| `landing_sign_in_start` | Toque em uma ação de entrar | `source`: `header`, `arrival`, `index` |
| `landing_tour_start` | Toque em "Conhecer o app" | – |
| `surface_open` com `surface` = `landing_feature` | Painel de detalhe aberto | `feature` (identificador da área), `source`: `stop`, `index` |

`login` e `login_failed` já existem. Os eventos entram em `openspec/contracts/analytics-events.json` na onda 1, com `capability` = `app-branding-and-splash`. Se o arquivo ainda não existir (onda 1 de `medicao-de-produto` não entregue), eles entram como `planned` quando ele for criado, e a ligação fica para a onda 3 daqui.

## Impacto

- **Código novo:** `lib/features/auth/presentation/widgets/landing/`, `lib/features/auth/presentation/models/landing_content.dart`, `lib/core/copy/cnt_landing.dart`, `lib/core/widgets/cnt_trek.dart`, `cnt_trek_scene.dart` e `cnt_hiker.dart`, `lib/shared/showcase/`, `lib/app/landing.dart`.
- **Código alterado:** `auth_login_gate.dart` (a tela de acesso sai, a de acesso restrito fica), `lib/app/app.dart` (passa a vitrine ao portão), `cnt_pin_story.dart` (paradas), `lib/widgetbook/` (dados de exemplo passam a vir de `lib/shared/showcase/`; a história "Entrada" ganha as paradas), `web/index.html` (descrição e imagem de compartilhamento).
- **Specs:** `auth-and-security` (requisito "Fintech Showcase Login Gate Experience") e `app-branding-and-splash` (requisito "Entrada com a linguagem Cume" e dois requisitos novos).
- **Imagens de referência:** novas em `test/golden/marca/` para a cena e o caminhante, geradas no CI Linux.
- **Documentos:** `docs/design-system/componentes.md` e `padroes.md` (a entrada como exceção de movimento guiado pela rolagem).
