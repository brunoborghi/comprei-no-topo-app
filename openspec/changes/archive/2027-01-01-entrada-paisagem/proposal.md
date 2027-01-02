# Proposal: Entrada em paisagem

## Why

A entrada ficou para trás do resto do produto. Depois do Cume, as telas ganharam a tipografia de cartaz, os gráficos com o topo e o vale, e a Travessia. A entrada continuou sendo um painel da marca ao lado de uma coluna de acesso, com três problemas:

- O conteúdo era genérico. A sobrelinha "Carteira inteligente" serve a qualquer app de investimento, e os três recursos em destaque ("Mercado ao vivo", "Diagrama do Cerrado", "Proventos e IA") não contavam o que o produto é hoje.
- A ilustração do nome não usava a gramática dos gráficos do app nem a do logotipo: sem o rótulo "TOPO" e sem o vale hachurado.
- A história ocupava menos da metade da janela, com o título em 54 px.

## What Changes

- A entrada vira uma cena só, grafite nos dois temas. A partir de 768 px, o título e o cartão de acesso ficam lado a lado, e a ilustração corre de ponta a ponta sob os dois. No celular, a cena fica sobre a folha de acesso, como antes.
- O título usa os papéis de cartaz (`poster` e `posterSm`), seguido da resposta a ele em `lead`: "O que importa é o que você faz depois."
- A ilustração ganha o rótulo "TOPO" no nível do topo antigo e o vale hachurado, como nos gráficos do app e no logotipo Travessia.
- Os recursos em destaque passam a ser cinco, um por momento da história, e ficam sob a ilustração, cada um na largura do seu momento: Euforia (Mercado ao vivo), Topo (Meus ativos), Arrependimento (Risco e metas), Paciência (Proventos) e Novo topo (Travessia). Cada um entra quando a linha chega a ele.
- O cursor é um só: passar por um momento leva o cursor da ilustração até ele, e passar pela ilustração acende o momento.
- A sobrelinha passa a ser "Investir é uma travessia", e o texto do cartão diz que a carteira é privada.

Nada muda na autenticação, nas chamadas à API, na tela de acesso restrito nem nas boas-vindas.

## Impact

- **App:** `auth_login_gate.dart`, `cnt_pin_chart.dart`, `cnt_pin_story.dart`, a história `CntPinChart` do catálogo e `docs/design-system/componentes.md`.
- **Specs:** `app-branding-and-splash` (requisito "Entrada com a linguagem Cume") e `auth-and-security` (requisito "Fintech Showcase Login Gate Experience").
- **Imagens de referência:** `test/golden/marca/cnt_pin_chart` muda nos dois temas e precisa ser gerada no CI Linux.
- **`cume-todas-as-telas`:** a decisão M-11 perde a parte da proporção das colunas. A pendência da onda 16, de registrar a exceção em `padroes.md`, passa a valer só para o título ser a frase.
- **API e contratos:** nenhum.
