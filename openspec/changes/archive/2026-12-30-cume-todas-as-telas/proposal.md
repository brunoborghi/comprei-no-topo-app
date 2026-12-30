# Cume em todas as telas, na largura toda

## Por quê

A mudança `ds-cume` entregou o sistema: tema, 191 componentes, catálogo, imagens de referência e três verificadores. O levantamento de 29/12/2026 mostra que o que falta está nas telas, e não no sistema.

- **269 superfícies** lidas em sete áreas, mais o próprio sistema, e **329 lacunas** registradas. Sete em cada dez são de tela: a tela não usa o que o sistema já tem. As outras pedem um componente ou um parâmetro novo.
- **Largura.** `CntPageScaffold` limita o conteúdo a `CntSize.contentMax` (1680) e o alinha à esquerda. Numa janela de 2560 sobram 564 px vazios com a barra lateral aberta e 740 com ela recolhida. A especificação `shell-and-design-system` já pede conteúdo "fluidly to full available width" acima de 1440: o teto entrou depois, nos documentos do Cume, e contraria o requisito.
- **Retirar o teto não basta.** Quatro telas (Meus ativos, Mercado, Panorama e Independência financeira) nem usam o andaime e já ocupam tudo: nelas o conteúdo estica sem refluir. Na Visão geral, os blocos ficam ao lado da coluna lateral, que acaba cedo, e deixam uma faixa vazia de até 392 px até o fim da página, já a partir de 1200. Um gráfico sozinho numa linha de 2244 px fica na proporção de 7 para 1.
- **Estados.** É a classe com mais lacunas. Falha que se parece com vazio, valores ocultos que trocam a estrutura por uma frase, dado antigo sem a hora, e nenhum aviso de falta de conexão.
- **Nenhuma tela inteira é conferida acima de 1440.** Não há teste que monte uma tela em 1920 ou 2560, e o seletor de largura do catálogo para em 1440.

O levantamento completo está em [inventario/](inventario/README.md). As decisões que dependem do responsável estão em [decisoes.md](decisoes.md).

## O que muda

1. **Largura total.** O conteúdo de toda tela ocupa a área útil inteira, menos as margens, em qualquer largura. O texto corrido continua limitado a `readingMax` (680).
2. **Refluxo pela largura da área.** Uma grade do sistema decide quantas colunas cabem a partir da largura mínima que cada item declara. Ela mede a área, e não a janela: acerta sozinha com a barra recolhida ou um painel aberto. Nenhuma tela escreve regra própria de coluna.
3. **Andaime de página.** `CntPageScaffold` ganha seções lado a lado, uma região na largura toda depois da coluna lateral e o lugar do aviso de conexão. As quatro telas que não o usam passam a usar as mesmas margens.
4. **Estados completos.** Carregando, atualizando, vazio, falha, dado antigo, parcial, valores ocultos e sem conexão desenhados em cada região com dado remoto, ocupando a mesma área do conteúdo.
5. **Aderência por área.** Cada tela passa a seguir a composição de [telas.md](../archive/2026-12-28-ds-cume/telas.md) e da direção visual: primeira dobra, um só violeta cheio, vocabulário de `CntTerm`, números por `CntFormat`, alvo de 44 e movimento de `CntMotion`.
6. **Conferência em seis larguras.** Toda tela tem teste de montagem em 390, 768, 1200, 1440, 1920 e 2560, nos dois temas. O catálogo ganha 1920 e 2560 no seletor.
7. **Literais a zero.** Sai o protótipo da direção (`lib/widgetbook/direcao_cume*.dart`, 40 dos 67 literais). Os 14 restantes fora do PDF do imposto são ajustados. O PDF e dois tempos que não são movimento ficam isentos, com o motivo escrito no verificador.
8. **Fechamento.** Quando todas as telas estiverem na largura toda, o token `contentMax` sai do tema e do contrato, que é republicado.

## O que não muda

- Nenhuma regra de negócio, rota HTTP, schema do Firestore ou cálculo.
- Nenhum valor de token de cor, tipografia, raio, espaço ou movimento. A única mudança no contrato visual é a retirada de `contentMax`, na última onda.
- Os overrides de Categoria A de [flutter-overrides.md](../../flutter-overrides.md): ordem de blocos por visão, modo Tabela, regra das abas, telas que abrem com a resposta, máscara de valores, assinatura, grafismos da Travessia e tema das velas. As lacunas que pedem mexer neles estão em [decisoes.md](decisoes.md) e só viram tarefa com a resposta do responsável.
- O painel lateral direito continua com metade da janela, de 560 a 960. Diálogos e folhas não mudam de tamanho.
- O que depende de campo que a API não entrega ([pendencias.md](../../../docs/design-system/pendencias.md), "Backend e contrato") continua fora.
- O que pede aparelho ou pessoas continua em `acessibilidade-em-aparelho`.

## Impacto

- **Código:** `lib/core/widgets` e `lib/core/theme` na onda 1 e na última. Depois, só `lib/features/<área>/presentation`, um arquivo de história por área em `lib/widgetbook/stories/screens/` e os testes da área.
- **Contrato:** `openspec/contracts/design-tokens.json` é republicado uma vez, na onda de fechamento (`flutter test tool/design/publish_tokens.dart`), com a versão maior incrementada.
- **Verificadores:** `tool/design/literals-baseline.json` só diminui. `material_check.cjs` passa a ler `lib/app` e `lib/widgetbook`.
- **Especificações:** deltas em dez capacidades, em [specs/](specs/).
- **Documentos:** `docs/design-system/padroes.md` (1.1 e 2), `componentes.md`, `tokens.md` e `pendencias.md`, e `.agents/rules/05-testing-and-quality.md` (larguras de conferência).
- **Mudanças ativas com arquivos em comum:** `patrimonio-diario` (tarefas 2.2 e 2.5 a 2.7, no card de evolução) e `pendencias-da-carteira` (tarefas 2.7 a 2.9). A onda 2 só começa depois delas ou combina a ordem.
- **Execução:** 16 ondas. A primeira e a última são sozinhas. As 14 do meio rodam em paralelo, cada uma numa sessão própria e num PR próprio, sem arquivo de `lib/` em comum. Ver [design.md](design.md), seção 4, e [tasks.md](tasks.md).
