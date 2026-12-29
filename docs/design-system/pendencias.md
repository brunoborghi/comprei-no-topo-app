# Pendências do design system

O que a mudança `ds-cume` deixa aberto em 28/12/2026. O motivo de cada decisão está em [tasks.md](../../openspec/changes/archive/2026-12-28-ds-cume/tasks.md), na seção "Desvios". Os números estão em [medidas.md](../../openspec/changes/archive/2026-12-28-ds-cume/evidencias/medidas.md).

## Tarefas abertas

| Tarefa | O que falta | Por quê |
|---|---|---|
| 0.1 | Ver a Bricolage em Android e iOS reais | Nenhum aparelho disponível |
| 9.5 | Executar o [roteiro de acessibilidade](acessibilidade.md) com TalkBack e VoiceOver | O roteiro está pronto. Falta aparelho e pessoa |
| 9.6 | Medir quadros num Android intermediário | A parte da Web está medida |
| 9.7 | Áreas seguras, folhas, teclado aberto, gestos e vibração em Android e iOS | Nenhum aparelho disponível |
| 9.9 | Teste de reconhecimento com cinco pessoas ([padroes.md](padroes.md) 11) | Precisa de pessoas |
| 9.10 | Arquivar a mudança | Só depois do merge |

## Ao arquivar

- `ux-experiencia-clara` e `ds-cume` faziam a mesma troca de temas. A `ds-cume` foi arquivada antes, e a `ux-experiencia-clara` perdeu essa parte do delta ao ser arquivada em 29/12/2026.
- Os originais de `tokens.md`, `componentes.md`, `graficos.md`, `padroes.md` e `acessibilidade.md` continuam na pasta da mudança. Até o arquivamento, uma correção vale nos dois lugares.
- Os endereços desta pasta para `openspec/changes/archive/2026-12-28-ds-cume/` mudam com o arquivamento.

## Defeitos e alvos não atingidos

| Item | Situação |
|---|---|
| Peso do pacote Web | +255 KB com gzip, contra o alvo de +150 KB. A fonte soma 134 KB e o código, 112 KB. Decidir se o alvo muda ou o que sai |
| Velas com leitor de tela ligado, na Web | O ponteiro não chega ao gráfico: cursor e etiquetas dos alfinetes não respondem ao mouse. Visto no Chrome |
| Roda do mouse sobre as velas, no painel | O evento fica com o gráfico, e o painel não rola. Medido no Chrome |
| Velas na entrada do painel da Tabela | A área do gráfico fica vazia enquanto o painel desliza e só aparece perto do fim, em cerca de 320 ms |
| Abertura do Raio-X | O maior quadro foi de 61 a 65 ms para 109 a 150 ms |
| Proventos | Um quadro de 40 a 46 ms por passada, quando um bloco entra na tela pela primeira vez |
| Lista de Meus ativos por classe | O título "% da carteira" fica à direita e o valor, à esquerda, depois da barra |
| Resultados em 10 anos | "Dívida líquida" sai com duas casas ("R$ 630,00 mi") e os outros quadros, com uma |
| Carteira do Mercado | O preço diminui quando é largo, e o BTC fica menor que os outros |
| Título do Mercado | Mostra o símbolo cru "^BVSP". Pode ser do catálogo da simulação. Conferir com a API real |
| Raio-X de ação dos EUA | A linha da cotação termina em "BRL" com o preço em dólar. Conferir com a API real |
| Proventos com valores ocultos | A seção "Proventos de stocks" some inteira |

## Backend e contrato

**Campos que a API tem e o app não lê**

- Fundamentos por posição (`/api/v1/portfolio/fundamentals`): P/L, P/VP e rendimento em Maiores posições e na Tabela.
- EV/EBITDA, vacância e rendimento do FFO no perfil do ativo.
- Situação, período e publicação de cada indicador (`OfficialIndicators`). `CntProvenance` espera por eles. O único valor visto em `status` é "calculated": falta a lista da API.

**Campos que a API não entrega**

- Zero no lugar de ausente: receita, lucro e fluxos dos demonstrativos são declarados como não anuláveis. O app já distingue os dois quando o campo vem nulo.
- Os anos de `annualDps5y` e a separação do que é previsto.
- O período do lucro por ação. Sem ele, `CntPayoutBar` não entra.
- O período da minissérie do perfil.
- Vencimento, valor na curva e valor a mercado de renda fixa e Tesouro.
- Variação do dia da carteira, diferença pronta para o CDI e variação por posição no mês e em 12 meses.
- Volatilidade do CDI e do Ibovespa, e tempo de recuperação da drawdown máximo.
- Curvas de juros de uma semana e de um mês atrás, e a meta de inflação.
- Sinal de entrada e saída e intervalo de datas no Extrato.
- Resultado da venda antes de registrar.
- Fórmula dos indicadores que chegam prontos, para o "Como calculamos".
- Campos de perfil para visão, Tabela, leitura dos gráficos e "Tom descontraído", hoje guardados só no aparelho. Tema "Sistema" e idade do investidor também não existem.

## Decisões do planejador que o responsável ainda não reviu

**Leitura e visões**

- Raio-X: preço-teto com um método só; drawdown máximo sobre o retorno acumulado, e não sobre o saldo; saída das barras de cinco anos e da telha de crescimento; "Ver no Mercado"; nome "Checklist fundamentalista".
- Visão geral: patrimônio e rentabilidade em blocos separados; metas ao lado da alocação; mercado na coluna lateral a partir de 1200 px; o indicador vira "retorno do mês" em Fundamentos com "Tudo".
- Volatilidade anual, de 12 a 36 meses, no gráfico de risco e retorno.
- Frase da contribuição sobre a soma dos ganhos, e não sobre o saldo.
- Nem todo gráfico tem frase, mesmo com a leitura ligada: barras, rosca, cascata, mapa e faixas têm só o resumo para leitor de tela.
- Mapa de posições como segunda visão a partir de 1040 px, sem o teste de compreensão.

**Tabela**

- Lista única, sem "Por classe". Coluna "Recente" no lugar de "30 dias".
- O painel não segue as setas: Enter troca o ativo. Com a barra lateral aberta em 1440 px, sobram três colunas.
- Rodapé com média ponderada só em hoje, DY e YoC.
- Os títulos que ordenam são paradas de teclado à parte.

**Telas**

- Registro em diálogo, com o resumo ao lado a partir de 936 px.
- Imposto de Renda: cascata até a base de cálculo, uma por modalidade; selos extras dos meses; critérios de "feito". Com valores ocultos, a tela pede para mostrá-los.
- Explorar: sem mapa de calor; barra do alerta pela faixa de 52 semanas; excluir alerta pede confirmação.
- Extrato: total só quando os registros são do mesmo tipo; subtotal do mês inteiro no cabeçalho.
- Risco: medidor de concentração de 0 a 10.000, nas faixas 1.500 e 2.500.
- Independência: a projeção roda ao soltar o deslizante; o momento só vale com meta confirmada.
- Mercado: tela cheia só na faixa de controles; preço em reais sem "R$" no cabeçalho.
- Meus ativos: maior alta e maior queda em duas linhas no cartão do pregão.

**Componentes e gráficos**

- Tooltip dos gráficos só com ponteiro. Alerta da barra lateral como ponto, com o número no texto de ajuda.
- Sem crescimento no ano em andamento. Média mensal dividida por doze.
- Padrão de área por classe só em alto contraste.
- Imagem de referência só nos dois temas, na densidade confortável.
- Cards dentro do painel ficam mais escuros que ele, no escuro. Visto na conferência e mantido.
- `CntChartItems` e `ChartCellBoard` seguem separados: uma é lista, a outra é grade.
- O cartão principal da tela não tem o realce de topo que a assinatura previa.
- Pendências da carteira, prazos, datas da Independência e notas do extrato continuam cobertos com valores ocultos.
- Textos novos de ajuda para EV/EBITDA, valor de mercado e rendimento do FFO.
- A origem dos fundamentos é dita por bloco, e não por indicador. O requisito da mudança foi ajustado a isso.

## Integração contínua

- O job `integration` com o Chrome foi exercitado só no Windows. Conferir no primeiro PR.
- As imagens de referência foram geradas no Windows. Se o Linux do CI der diferença, versionar as do artefato `golden-diff`.

## Depois do arquivamento (28/12/2026)

- A mudança `ds-cume` foi arquivada em `openspec/changes/archive/2026-12-28-ds-cume/` com cinco tarefas abertas: 0.1 e 9.7 (aparelho Android e iOS), a parte de Android da 9.6, 9.9 (teste com cinco pessoas) e 9.10 (concluída por este arquivamento).
- A mudança `ux-experiencia-clara`, hoje arquivada, perdeu o bloco `MODIFIED "Chrome grafite no tema claro"`: ele repunha a moldura grafite no tema claro, que a `ds-cume` trocou pela moldura clara por decisão do responsável, e passou a reprovar a validação. Ela ainda traz `ADDED "Temas grafite sóbrio e claro neutro"`, requisito que agora já existe na especificação: o arquivamento dela vai recusar esse delta até ele ser retirado ou virar `MODIFIED`.
- `openspec validate --all --strict` reprova 21 itens que já reprovavam em `main` antes do arquivamento (especificações antigas sem o formato estrito). Nenhum vem desta mudança.
- As imagens de referência em `test/golden` são as do Linux do CI. Em Windows, 83 delas diferem na suavização de borda.

## Marca Travessia (29/12/2026)

A mudança `marca-travessia` foi arquivada em `openspec/changes/archive/2026-12-29-marca-travessia/` com três tarefas abertas:

- 9: conferir a marca nas molduras grafite do catálogo. Perdeu o objeto: o protótipo saiu do catálogo na onda 1 de `cume-todas-as-telas`.
- 11: ícone adaptativo do Android. Feito na mudança `marca-travessia-android`, encerrada em `openspec/changes/archive/2026-12-29-marca-travessia-android/`: o ícone existia e ainda desenhava o logotipo antigo. A conferência em aparelho passou para `acessibilidade-em-aparelho`, tarefas 1.5 a 1.7.
- 12: assinatura com o nome alinhada pela tipografia (`design.md` da mudança). O encaixe está descrito em `marca/README.md`, seção 4, e vale hoje só para os arquivos de fora do app.

Fora das tarefas, por decisão:

- Ícone alternativo violeta. O arquivo existe em `marca/icone-violeta.svg`. Trocar de ícone no iOS pede `CFBundleAlternateIcons` e uma tela.
- Abertura no iOS. `LaunchImage` continua vazia, com o fundo `#0E0E12`. A marca só aparece quando o Flutter assume.
