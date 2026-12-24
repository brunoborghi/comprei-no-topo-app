# Rodada 2 · Auditoria visual da web autenticada

[Comparativo de 15 jornadas](comparativo.html) · [Requisitos](specs/portfolio-user-experience/spec.md) · [Execução](tasks.md)

## Parecer para a próxima entrega

Priorizar a recuperação da entrada de arquivos e a coerência dos indicadores entre tabela e cartão. O primeiro problema impediu iniciar uma tarefa pelo caminho testado. O segundo muda a interpretação de um mesmo ativo conforme a largura. Manter os P0 anteriores de registro, falha de carga e venda. Reordenar conteúdo depois de estabilizar os estados. Não há evidência de que trocar os quatro destinos fixos da barra melhore a navegação.

## Método e alcance

Chrome no Windows, sessão autenticada da aplicação publicada em compreinotopo.borghi.dev.br, carteira populada, perfil com acesso administrativo. Inspeção por navegação, captura visual transitória, mudança de tema, largura e zoom. Tema claro, zoom padrão, janela maximizada e Visão Geral restaurados. Não houve alteração de operações, envio de arquivo, download de carteira, gravação de alertas ou execução de rotinas administrativas.

As medidas abaixo são aproximações obtidas da janela descontando o chrome do navegador. O perfil móvel usa o Flutter web com largura reduzida e entrada de mouse. Não reproduz teclado virtual, área segura, leitor de tela, gestos ou renderização nativa do Android e do iOS. Em especial, a altura de 532 é curta. O que ficou abaixo da dobra pode estar disponível ao rolar.

| Perfil | Área aproximada | Uso |
|---|---|---|
| A | 2560 × 1272, claro | Referência ampla da primeira rodada e retorno à Visão Geral |
| B | 1064 × 666, grafite | Menu lateral recolhido e conteúdo intermediário. Também conferidos Início e Conta no claro |
| C | 539 × 666, claro | Barra inferior, altura útil maior, início e planejamento |
| D | 431 × 533, grafite | Janela de 541 px com zoom de 125%, barra inferior e cabeçalho fixos |
| E | 431 × 533, claro | Mesmo tamanho de D para conferir cortes e importar arquivo |
| F | 355 × 222, grafite | Estresse breve de refluxo com zoom elevado, apenas cartão de Explorar |

As colunas do HTML controlam a largura máxima de cada quadro. Em janela estreita, os quadros se empilham. O tema e a largura podem ser combinados livremente. A matriz indica quais combinações foram observadas. As demais são explorações. Os textos e gráficos são exemplos, sem vínculo com a conta. O quadro atual sintetiza elementos relevantes, sem reproduzir integralmente uma captura. V14 e V04 comparam momentos diferentes da tarefa quando indicado.

## Matriz de inspeção e decisões

Cada V corresponde ao número do comparativo. P0 indica bloqueio ou representação potencialmente enganosa. P1 indica impacto na compreensão ou conclusão de uma tarefa central. P2 representa melhoria de descoberta a validar. As prioridades são de produto, sem estimativa de frequência.

| ID e superfície | Amostra | Evidência direta | Decisão de interface e verificação |
|---|---|---|---|
| V01 · Início · P1 | A–E | Em D e E, capital aplicado termina após os primeiros dígitos. Rentabilidade perde o fim, a unidade mensal é cortada e o título do score recebe reticências. Em C os mesmos campos cabem. | Usar patrimônio em largura total e linha separada para aplicado. Permitir quebra entre rótulo e valor, mantendo sinal, centavos e unidade juntos. Testar oito dígitos, perda e ganho simultâneos e máscara ativa. Não reduzir fonte para acomodar texto. |
| V02 · Proventos · P1 | A, D | O título começa com “Recebido (2…” e o indicador de progresso da renda diária perde o final. O cartão de provisões preserva os dois rótulos e a mensagem de exclusão da soma. | Fixar ano e base no título do resumo, mover a comparação anual para linha própria. Ao alternar bruto/líquido, atualizar título, totais, detalhe e anúncio de acessibilidade em conjunto. Preservar a mensagem de exclusão. |
| V03 · IR · P0/P1 | A, C | Em C o bloco de premissas ocupa cerca de 288 px e o controle de ano chega ao limite da área visível. O resumo mensal exige rolagem. | Manter natureza estimativa, período e limitações essenciais visíveis. Expandir regras detalhadas sob demanda. Exibir a competência antes do progresso. Seguir V03 da rodada 1 para venda e inconsistência no zero. Não mudar cálculo fiscal. |
| V04 · Venda · P0 | A | O formulário da primeira rodada abriu uma venda com quantidade sugerida. Não foi feita nova submissão. | Em largura estreita, ordem de foco por ativo, data, quantidade, preço, custos e resumo. Com teclado, rolar o primeiro erro acima da área obstruída. Rodapé com Cancelar e Registrar venda. Teste nativo ainda pendente. |
| V05 · Meus Ativos · P1 | B, D | O cabeçalho de classe já contém peso e quantidade. O ticker se repete abaixo do título e Var. e Rent. se dividem em linhas. O gráfico pequeno ocupa espaço entre identificação e valores. | Se nome normalizado for igual ao código, omitir a repetição. Manter o peso, definir a base do percentual e ocultar primeiro o minigráfico se faltar espaço. Preservar a classe aberta ao retornar, como observado no primeiro grupo. Testar também rolagem profunda e filtros ativos. |
| V06 · Raio-X · P1 | D | “Voltar à lista” aparece em roxo escuro sobre grafite. A cotação tem percentual sem janela explícita. Custo fica abaixo de YoC indisponível. Há um botão de lançamento local e outro global. | Associar custo a posição e preço médio. Explicitar janela quando conhecida. Mostrar ativo predefinido apenas no lançamento contextual. Indicar destino do retorno e usar cor de link legível. Medir o estilo efetivo em vez de inferir contraste por aparência. |
| V07 · Risco e Metas · P1 | B, C | Em C, três cartões consecutivos com traço ocupam aproximadamente 370 px antes de Concentração. Sharpe exibe a base de referência sem explicar o traço. Em B há espaço ocioso à direita do quinto cartão. | Apresentar concentração e diversificação primeiro se disponíveis. Agrupar as indisponibilidades com motivo individual, preservar referência e acesso à metodologia. Caso todos faltem, explicar o requisito de histórico. Separar a simulação de aporte de qualquer gravação. |
| V08 · Mercado · P1 | B, D | Em B havia seis índices com traço e 0,00% verde na observação inicial. O gráfico ficou abaixo dos filtros, sete horizontes e oito indicadores. Em D o gráfico vem primeiro e o cabeçalho usa vírgula enquanto o eixo usa ponto. A rolagem sobre o gráfico mudou sua escala. | Preservar a prioridade móvel do gráfico. Identificar última cotação, horário e vela selecionada. Exibir zero só se informado. Manter rota de rolagem da página fora do gráfico e opção de restaurar escala. Confirmar suporte do componente à localização do eixo. |
| V09 · Notícias · P2 | B, D | B exibe cinco abas. D termina em Fluxo B3 e Calendário fica fora do recorte. As manchetes amostradas exibem veículo e etiquetas, sem horário visível. | Dar acesso a todas as abas por seletor, preservar a selecionada e a posição do feed. Informar data/hora disponível com fuso ou ausência. Tornar o destino externo perceptível e indicar idioma quando conhecido. Não atribuir à notícia a hora de atualização do feed. |
| V10 · Explorar · P0 | B, D, F | Inicialmente o contador dizia zero enquanto havia esqueletos. Depois a tabela trouxe ativos e vários N/A. Os cartões dos mesmos símbolos exibiram P/VP 0,00x e DY 0,0% em verde para dados antes indisponíveis. | Unificar os estados de consulta e o formato por indicador. Reproduzir com a mesma amostra congelada nas duas larguras. Manter sinal negativo válido, zero conhecido e ausência distintos. Remover ênfase positiva para ausência. Não tratar todo zero como ausente. |
| V11 · FIRE · P1 | B, C | Os quatro cartões aparecem antes do gráfico. “Ao fim do horizonte” não informa a duração no cartão de renda. O prazo otimista tem destaque verde, o base aparece em branco no escuro. | Nomear cenário e período em texto. Exibir duração junto da renda e retorno real junto do prazo. Ligar a edição de premissas ao resultado e preservar o contexto ao voltar. Em cenário sem alcance, mostrar “Meta não atingida no período”. |
| V12 · Administração · P1 | B | Operação e saúde, consulta de fontes e central de arquivos globais aparecem em sequência. A consulta explicita leitura e prévia. Botões de atualização global e envio ficam lado a lado. | Diferenciar leitura e escrita pelo texto e agrupamento. Na revisão, apresentar ambiente, escopo, período e efeito. Preservar autorizações e confirmações. Verificar em ambiente isolado com perfis diferentes. Não se conclui ausência de proteção pela primeira tela. |
| V13 · Mais e Conta · P1 | B, C, D | Em C quatro ações rápidas cabem. Em D a folha termina no título das ações, com descrições truncadas. Conta em B traz “muted” e números de tamanho sem unidade. | Tornar tema e conta visíveis antes da lista longa. Agrupar por tarefa e usar “texto secundário” e “100%”. Manter seleção atual, fechar e retorno de foco. Conferir acesso com e sem Administração. |
| V14 · Busca · P1 | D, E | O campo tem foco imediato e uma dica ESC. A lista começa com lançamento e transferência, seguida de outros comandos. Não apareceu botão textual de fechar no recorte. | Oferecer fechamento por toque e teclado. Ao digitar um código conhecido, distinguir posição e mercado. Informar o efeito de ações que mudam preferências. Validar com teclado virtual aberto e resultado longo. |
| V15 · Arquivos · P0 | D, E | Busca → Importar / Exportar Carteira → Importar mostrou retângulo cinza sem seletor nem explicação. Em D, Exportar revelou formatos e voltar a Importar repetiu a falha. Em E, nova abertura repetiu o cinza. Escape permitiu sair após restaurar zoom. | Garantir estado inicial visível, rolável e recuperável. Nova tentativa não deve gravar ou transmitir dados. Preservar a aba Exportar. Testar abertura direta, via busca, após redimensionar, troca de aba e retorno. Causa ainda não diagnosticada. |

## Evidência de implementação

- **Explorar** — em lib/features/explore_fire_tax/presentation/pages/explore_page.dart:291 e 382 o contador depende de items.length enquanto o corpo pode estar carregando. Nas linhas 1834–1862 a tabela usa o teste maior que zero para quatro métricas. Na linha 1970 o cartão formata P/VP e DY diretamente. O código confirma a diferença de apresentação. A origem do zero e a validade de valores negativos precisam ser verificadas por campo no contrato e no mapeamento. Se o domínio já perdeu a distinção, documentar a dependência antes de inferir um resultado.
- **Arquivos** — lib/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart:29–30, 107–108 e 148 em diante prevê provedor, abas e estado inicial com instrução. Reproduzir em build equivalente ao publicado com observação de erros de construção, injeção e limites de altura. Não atribuir o cinza a uma dessas causas sem evidência. Testar sem arquivo real.
- **Raio-X** — lib/features/assets/presentation/widgets/security_raiox_pane.dart:194–198 usa TextButton.icon no retorno. Verificar a cor final no tema e nos estados de foco e ponteiro. O teste de retorno realizado preservou a primeira classe aberta.
- **Mercado** — lib/features/market_news/presentation/pages/live_market_page.dart:598 e 1092–1128 separa cotação e cálculo da vela. Os valores podem ter tempos diferentes. A hipótese é de contexto insuficiente, sem inferir erro de cálculo.

## Tema grafite e contraste

Cálculo de luminância relativa sRGB dos tokens opacos de openspec/contracts/design-tokens.json, sem estimar pixels por captura. Para cada canal normalizado, linearizar por c/12,92 até 0,04045 e pela potência 2,4 acima. Usar pesos 0,2126, 0,7152 e 0,0722 e razão (Lmaior + 0,05)/(Lmenor + 0,05). Referências de avaliação em [WCAG 2.2](https://www.w3.org/TR/WCAG22/).

| Par | Razão | Uso a verificar |
|---|---:|---|
| #F4F4F5 / #1C1D24 | 15,28:1 | Texto principal |
| #B4B4BE / #1C1D24 | 8,17:1 | Texto secundário |
| #A78BFA / #1C1D24 | 6,17:1 | Links do tema grafite |
| #34D399 / #1C1D24 | 8,73:1 | Ganho, acompanhado de sinal |
| #FB7185 / #1C1D24 | 6,24:1 | Perda, acompanhada de sinal |
| #FFFFFF / #7C3AED | 5,70:1 | Texto do botão principal |
| #262830 / #1C1D24 | 1,14:1 | Diferença entre superfícies. Insuficiente como única pista para seleção essencial. |

O último par merece atenção em seletores segmentados de tema, período e escala. Usar marca de seleção e estado semântico além da superfície. A relação entre fundos decorativos isolados não constitui falha automática. Validar texto comum ≥ 4,5:1, texto grande ≥ 3:1 e informação gráfica e controles essenciais ≥ 3:1 após composição de opacidade. Testar foco, seleção, ponteiro e alto contraste. Não foi medida a cor final de cada componente.

## Plano de homologação

1. **Dados controlados** — carteira vazia confirmada, falha inicial, apenas histórico e carteira populada. Preparar zero real, ausência, valor negativo suportado, símbolo longo, nome igual ao ticker, moeda estrangeira e montantes de oito dígitos. Separar horário da última atualização do horário do dado.
2. **Larguras e entrada** — 320, 360, 390, 432, 540, 679/680, 1039/1040, 1440 e 2560 px. Priorizar 390 × 844 e 360 × 640 em aparelho, paisagem curta e zoom da web. Repetir com texto 100% e 200% e temas claro e escuro. Conferir teclado virtual, recorte da câmera e barra de gestos.
3. **Tarefas sem orientação** — localizar arquivo sem selecionar, explicar a diferença entre ausência e zero, encontrar calendário, distinguir posição de cotação, comparar cenários FIRE e recuperar a classe anterior. Registrar primeiro toque, sucesso, erros e tempo. Não registrar carteira, identificadores ou manchetes privadas.
4. **Bloqueios para entrega** — falha de abertura sem recuperação, falso sucesso, dado ausente apresentado como valor, gravação inadvertida ou exposição sob máscara. Para cada correção exigir teste de widget com fixture, validação de fluxo em build web e captura com dados sintéticos nas duas paletas.
5. **Cobertura executada** — 17 testes passaram nas suítes mobile_ux_layout_and_data_polish, mobile_foundation, live_market_start_and_mobile_chart, explore_loading_and_roe_filter, ai_and_import_bloc e risk_fire_ir_back_and_type. Testes de estado não substituem o percurso visual V15. O comparativo teve geração dos dois quadros e modos isolados exercitada em Node. Foram exercitadas 270 combinações de jornada, modo e largura na geração do HTML. No Chrome, a inspeção visual por amostragem confirmou o recorte V10 em grafite a 320 px lado a lado. As demais combinações não tiveram revisão visual individual.

Fora da amostra desta rodada ficaram autenticação inicial, rotas internas de cada aba de notícias, comparador preenchido, criação de alertas, importação efetiva, alteração de metas, fluxos administrativos de escrita e testes moderados. As duas rodadas juntas cobrem a entrada das dez rotas principais, sem pretensão de cobrir todas as combinações de estado e dispositivo.



## Reteste de busca e filtros · Flutter local

As observações desta rodada histórica se referem à aplicação publicada. O [reteste autenticado](pilot.md) registra separadamente as 20 combinações da versão candidata e os ajustes de espaço, navegação e carregamento. Consulte também o [comparativo](comparativo.html#filtros).
