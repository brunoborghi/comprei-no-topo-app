# Desenho

## 1. Vocabulário (`CntTerm`)

`label` é o nome completo de mercado; `shortLabel` é a sigla ou a forma curta, usada em faixa de indicadores, coluna de tabela e eixo; `technical` passa a guardar o nome leigo antigo, que continua aceito pela busca global e aparece na ajuda como "Também chamado de". `help` e `calculation` não mudam, salvo onde citam o nome antigo do próprio termo.

| Hoje (`label`) | `label` novo | `shortLabel` novo |
|---|---|---|
| Resultado sobre o custo | Resultado | Resultado |
| Rentabilidade | Rentabilidade | Rentab. |
| Rentabilidade (método mensal) | Rentabilidade (Dietz) | Dietz |
| Valor investido | Valor investido | Investido |
| Rendimento em 12 meses | Dividend Yield (12m) | DY |
| Rendimento sobre o custo | Yield on Cost | YoC |
| Proventos estimados em 12 meses | Proventos projetados (12m) | Proj. 12m |
| Proventos a receber | Proventos a receber | A receber |
| Diversificação | Diversificação | Diversif. |
| Peso das 3 maiores | Concentração (top 3) | Top 3 |
| Oscilação anual | Volatilidade anual | Volat. |
| Reação à bolsa | Beta | Beta |
| Retorno pelo risco | Índice de Sharpe | Sharpe |
| Perda em mês ruim | VaR mensal | VaR |
| Preço / lucro | P/L | P/L |
| Preço / patrimônio | P/VP | P/VP |
| Valor da empresa / EBITDA | EV/EBITDA | EV/EBITDA |
| Valor de mercado | Valor de mercado | Val. mercado |
| Rendimento do FFO | FFO Yield | FFO Yield |
| Retorno sobre patrimônio | ROE | ROE |
| Vacância | Vacância | Vacância |
| Renda dos imóveis | Cap rate | Cap rate |
| Quanto você precisa juntar | Patrimônio alvo | Alvo |
| Quando você chega lá | Prazo estimado | Prazo |
| Cenários | Cenários | Cenários |
| Renda possível | Renda passiva estimada | Renda est. |
| Retorno acima da inflação | Retorno real | Retorno real |
| Retirada por ano | Taxa de retirada | Retirada |
| Cotas para comprar mais uma por mês | Magic Number | Magic Number |

Antes de aplicar cada linha, o executor confere em `technical` e em `help` o que o indicador de fato calcula. Se o termo de mercado proposto não corresponder ao cálculo (por exemplo, "Perda em mês ruim" não ser um VaR, ou "Renda dos imóveis" não ser cap rate), mantém o rótulo atual naquela linha e registra em Desvios. Nome errado é pior que nome leigo.

Rótulos escritos fora de `CntTerm` seguem a mesma tabela. Outros a trocar onde aparecerem como rótulo:

| Hoje | Novo |
|---|---|
| Pior queda | Drawdown máximo |
| Distância do topo / Do topo | Drawdown |
| Sobre o custo (coluna) | YoC quando for rendimento; Resultado % quando for resultado |
| Rendimento (coluna/indicador) | DY |
| Oscilação (coluna) | Volat. |
| Recente (minigráfico) | 5 dias |
| Peso na carteira | % da carteira |
| Número mágico | Magic Number |
| Preço-teto | Preço-teto (fica: é termo de mercado) |
| Preço médio | Preço médio (fica) |

## 2. Títulos de bloco

| Hoje | Novo |
|---|---|
| Quanto custa | Valuation |
| Quanto paga | Dividendos |
| Negócio em 10 anos | Resultados (10 anos) |
| Suas compras | Compras |
| Saúde e risco | Risco |
| Mês a mês | Rentabilidade mensal |
| Renda | Renda passiva |
| Proventos por mês | Proventos mensais |
| Risco e retorno (por classe) | Risco × retorno (por classe) |
| Contribuição (por classe) | Atribuição de resultado (por classe) |
| Qualidade | Qualidade (fica) |
| Checklist fundamentalista | Checklist fundamentalista (fica) |

O executor procura outros títulos de página, painel, seção e cartão em forma de pergunta ou frase, nas nove áreas, e troca por substantivo curto no mesmo critério, listando cada troca no relatório. "Raio-X" fica: é o nome da tela.

## 3. Frase de leitura

- A frase continua sendo gerada (`lib/core/utils/cnt_readouts.dart` e afins) e continua no `Semantics` do gráfico.
- Nova preferência só no aparelho, no molde de `DevicePreferences`/`LensCubit`: "Mostrar leitura dos gráficos", em Conta, padrão desligado. Um `InheritedWidget` no molde de `CntVoice` leva o valor às peças; sem ele na árvore vale desligado.
- Com a preferência desligada a peça não reserva a altura da frase.
- Ficam visíveis sempre: avisos de estado (vazio, falha, pendente, dado parcial), o motivo de um valor ausente e as notas de estimativa ("Estimada"). Não são frase de leitura.
- O dado que só a frase trazia vira indicador curto no próprio bloco, sempre na tela e da mesma conta da frase: "Meses positivos" e "Pior mês" em Rentabilidade mensal, "Faixa central (50%)" em Distribuição de retornos. Sem dado suficiente, o indicador não aparece.
- Textos de apoio sob títulos de seção que só repetem o título ou descrevem o óbvio saem; o que explica uma regra ou um limite do dado fica. Cada remoção vai listada no relatório.

## 4. Lentes e tabela

- `CntLens.price` → rótulo "Técnica"; `CntLens.business` → "Fundamentalista". Valores gravados (`price`, `business`) e o padrão (business) não mudam. O rótulo do seletor passa de "Lente" a "Visão".
- "Bancada" → "Tabela" em toda a interface (Conta, barra de comandos, botão, atalhos). Nomes de classe e chaves gravadas não mudam.
- Tom descontraído: padrão passa a desligado (`CntVoice.of` sem ancestral devolve `playful: false`, e o padrão da preferência gravada passa a falso para quem nunca escolheu). `CntVoiceCopy.missingPage` vira "Página não encontrada."

## 5. Imagens de referência

As de `test/golden` são as do Linux do CI; em Windows 83 delas diferem por suavização de borda. Esta mudança altera imagens por causa dos rótulos. Procedimento: regravar localmente só as que mudaram de conteúdo, enviar, e trocar pelas do pacote `golden-diff` do CI se o job `Reference Images` reprovar (o planejador faz essa troca).

## 6. Referências indicadas pelo responsável

Investing, Investidor10 e Status Invest. O que se toma delas, de memória do planejador (o executor não precisa abrir os sites; se abrir e encontrar forma diferente, a dos sites vale e vai para Desvios):

- **Indicador é sigla com valor grande e rótulo curto**, em grade: `P/L`, `P/VP`, `DY`, `EV/EBITDA`, `ROE`, `LPA`, `VPA`, `Margem líquida`, `Dív. líq./EBITDA`. Sem frase ao lado.
- **Grupos de indicadores com nome de categoria:** "Valuation", "Endividamento", "Eficiência", "Rentabilidade", "Crescimento". No Raio-X, os quadros de indicadores seguem esses nomes quando os dados que já existem couberem neles.
- **Seções com substantivo:** "Cotação", "Proventos"/"Dividendos", "Resultados", "Indicadores", "Comparação com índices".
- **Variação por janela em rótulos curtos:** `Dia`, `Mês`, `12M`, `Ano` (YTD), `5A`.
- **Tabela de ativos** com cabeçalhos em sigla e ordenação pelo cabeçalho.
- **Abas "Técnica" e "Fundamentalista"** são nomes correntes para as duas leituras.

Densidade: onde hoje um bloco tem título, frase e nota, o alvo é título e dado. Nada de dado é removido; o que sai é prosa.
