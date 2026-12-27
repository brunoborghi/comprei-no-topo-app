# Design

## Context

O app Flutter atende Web, Android e iOS com o mesmo código. A auditoria encontrou problemas de leitura e de estado, não de identidade. Os textos estão espalhados pelos widgets, sem catálogo, e cada tela resolve vazio, falha e ausência por conta própria.

Restrições mantidas: Clean Architecture, tokens `Cnt*`, overrides da Categoria A, máscara de valores, login obrigatório e nenhum cálculo em `build`.

## Goals / Non-Goals

**Goals**

- A pessoa explica com as próprias palavras quanto tem, quanto ganhou e o que está pendente.
- Nenhuma tela apresenta ausência, falha ou atraso como valor válido.
- O mesmo conceito tem o mesmo nome em todo o app.
- Celular, tablet e desktop mantêm a mesma ordem de prioridade.

**Non-Goals**

- Mudar fórmulas financeiras (exceto o intervalo da comparação anual, D11), contratos, rotas, ordem do menu, paleta ou tipografia.
- Criar modo "iniciante" separado.
- Adicionar suporte a outros idiomas.

## Decisions

### D1. Nome comum na frente, termo técnico a um toque

O rótulo usa a palavra comum. A ajuda mostra o termo técnico, e a busca aceita os dois.

*Alternativas:* manter as siglas com ajuda ao lado preserva o hábito de quem já conhece, mas deixa a primeira leitura opaca. Um modo iniciante duplicaria textos e testes.

### D2. Catálogo tipado em Dart

`lib/core/copy/cnt_terms.dart` declara `CntTerm` com `label`, `shortLabel`, `technical` e `help`. É Dart puro e constante, sem dependência de tela. Os textos de estado e de erro ficam em arquivos vizinhos.

*Alternativa:* arquivos ARB servem para vários idiomas. Com só pt-BR, acrescentam geração de código sem benefício imediato. O catálogo pode migrar depois.

### D3. Mudam os nomes do menu, não a estrutura

`ux-phase-4-navigation` manteve grupos, ordem e rotas por falta de teste com usuários. Isso continua valendo. "Independência financeira" e "Notícias e economia" passam pelo teste de compreensão da tarefa 0.3 antes de entrar. A busca aceita os nomes antigos.

### D4. Um estado por superfície

`CntSurfaceState` representa carregando, vazio, parcial, desatualizado, falha e pronto. O widget recebe o estado já decidido pelo BLoC. O estado substitui o conteúdo que perdeu sentido, em vez de aparecer acima dele.

- **Falha de leitura:** aparece na própria superfície.
- **Aviso flutuante:** só para resultado de uma ação, como registrar ou desfazer. Fica acima da barra inferior e não cobre controles.

**Na onda 1**, os componentes existentes cobriram os casos: `CntEmptyPortfolioState` para vazio, `PortfolioReadFailure` para falha e o selo do Mercado para atualidade. `CntSurfaceState` e `CntFreshness` só entram se uma onda seguinte precisar deles em mais de uma tela.

Com ativo sem preço, o mês atual sai do gráfico de patrimônio, com aviso abaixo dele. Mostrar só os ativos com preço mudaria a base entre um mês e outro e desenharia uma queda falsa.

### D5. "Ao vivo" é uma afirmação sobre o dado

O selo deriva do horário da última resposta válida e da regra de validade existente (`quote_validity.dart`).

| Condição | Selo | Cor |
|---|---|---|
| Resposta válida e pregão aberto | Atualiza a cada 15 s | positiva |
| Pregão fechado | Fechado · último preço de 26/12 | neutra |
| Falha com preço anterior | Sem atualização desde 14h07 | atenção |
| Falha sem preço | sem selo | — |
| Pausado | Pausado · Retomar | neutra |

A contagem regressiva sai do texto. Ela muda a cada segundo e não ajuda a decidir nada.

### D6. Erro traduzido em um só lugar

`Failure` mantém o código e já nasce com o texto de `CntFailureCopy`. A tradução fica na origem da falha, e não em cada tela, porque muitas telas leem `failure.message` diretamente. O texto do servidor nunca é exibido. A venda acima da posição volta da API com o mesmo código de carteira alterada, por isso é reconhecida pelo texto até a API enviar um código próprio. O texto original segue para o diagnóstico, sem dados pessoais.

### D7. Cor com significado

| Uso | Cor |
|---|---|
| Ganho e perda | positiva e negativa, sempre com sinal |
| Atenção | aviso, sempre com texto |
| Seleção, foco e ação | roxo da marca |
| Classe de ativo | cor da classe, só em marcador e barra |
| Indicador sem julgamento | texto principal |

Volatilidade, Sharpe e Beta usam texto principal. Só a diversificação tem faixas e pode usar cor.

### D8. Densidade por largura

| | < 768 | 768–1199 | ≥ 1200 |
|---|---|---|---|
| Primeira tela | 1 resposta, até 2 apoios e o aviso | 1 resposta e 3 apoios | 1 resposta, 3 apoios e gráfico |
| Indicadores | 2 colunas a partir de 360 px, com texto normal | 2 ou 3 colunas | 4 ou 5 colunas |
| Abas | Uma linha. Rolagem se não couber | Alinhadas à esquerda | Alinhadas à esquerda |
| Ajuda | Folha inferior | Painel lateral | Painel lateral, também por teclado |
| Ações por item | 1 nomeada e menu | 1 nomeada e menu | Até 2 nomeadas e menu |
| Título | Nome curto | Nome completo | Nome completo e subtítulo |

Com texto acima de 130%, os indicadores passam a uma coluna, como hoje.

### D9. Componentes

| Componente | Situação | Papel |
|---|---|---|
| `CntTermLabel` | novo | Rótulo do catálogo com acesso à ajuda. Alvo de 44 px e nome acessível único |
| `CntTermHelp` | novo | Conteúdo da ajuda: o que é, como ler, base e termo técnico |
| `CntSurfaceState` | novo, sobre `CntNotice` e `CntEmptyPortfolioState` | Estados da D4 |
| `CntFreshness` | novo | Selo da D5 |
| `CntMetric` | ampliar | Aceitar `CntTerm` e leitura em palavras |
| `CntUnderlineTabs` | ajustar | Regra de abas da D8 |
| `CntFormat.month` | novo | "dez/2026" |

Não se cria componente para algo usado em uma única tela.

### D10. Comparar sem julgar

| Indicador | Referência | Leitura |
|---|---|---|
| Beta | 1,00 | "Oscila menos que o Ibovespa", "como o Ibovespa" (0,95 a 1,05) ou "mais que o Ibovespa" |
| Sharpe | zero, que equivale ao CDI | "Rendeu acima do CDI", "igual ao CDI" ou "abaixo do CDI" |
| Volatilidade | Ibovespa no mesmo período | "Ibovespa: 18,2%". Sem esse dado, só o número |

A faixa de 0,95 a 1,05 evita que uma diferença mínima vire afirmação. Nenhuma leitura usa cor de ganho, perda ou atenção. A diversificação mantém as faixas que o app já usa.

### D11. Comparação anual pelos mesmos meses

- **Ano corrente:** de 1º de janeiro até hoje, contra o mesmo intervalo do outro ano, com o mesmo dia de corte.
- **Dois anos encerrados:** janeiro a dezembro.
- **Sem comparação:** quando a carteira começou depois do início do intervalo comparado, quando os dados de proventos estão parciais ou quando o total anterior é zero. O motivo aparece junto.

O cálculo fica em `DividendsAnalyticsService`, fora do widget. É a única regra de cálculo que muda, e só na variação exibida. Totais, impostos e histórico permanecem iguais.

*Exemplo:* em 27/12, o app compara 1º/01 a 27/12 dos dois anos. Se a primeira movimentação foi em nov/2025, mostra "Sem comparação: sua carteira começou em nov/2025".

## Composição por tela

Os valores são fictícios.

### Visão geral

```text
CELULAR 390                          DESKTOP 1440
Patrimônio               14h07       Patrimônio      Resultado      Proventos     Rentabilidade
R$ 184.213,56                        R$ 184.213,56   +R$ 25.944,36  R$ 8.248,59   +13,63%
+R$ 25.944,36 sobre o custo          Investido       +16,39% sobre  estimados     desde fev/2025 (?)
                                     R$ 158.269,20   o custo (?)    12 meses (?)
[!] 2 ativos sem preço  Conferir >
                                     [ Patrimônio | Rentabilidade ]    | Próximos proventos
Rentabilidade     Proventos          gráfico, sem repetir o total      | Meta de independência
+13,63% (?)       R$ 8.248,59 (?)                                      | Alertas
[ gráfico ]                          Maiores altas e baixas            | Maiores posições
Próximos proventos                   Sua carteira está diversificada   Ver risco >
Sua carteira está diversificada >    3 classes fora da meta            Ajustar metas >
3 classes fora da meta >             Mercado hoje                      Notícias >
Mercado hoje >
```

Risco vira uma frase com até três sinais. Metas mostram os três maiores desvios. O editor fica em Risco e metas.

### Meus ativos

```text
R$ 184.213,56 · 13 ativos · preços de hoje, 14h07          [Por classe | Lista]

ITSA4                                     R$ 13.776,00
Itaúsa · 1.200 un · 7,5%                  +25,88% sobre o custo
                                          Rentabilidade +37,24%
BBAS3                                     Sem preço
Banco do Brasil · 500 un                  Informar saldo
```

A data aparece na linha só quando difere da data do cabeçalho. No desktop, os nomes completos ficam no cabeçalho das colunas.

### Raio-X

Cabeçalho com ticker, nome, preço, variação do dia e uma ação principal. Gráfico e Alerta ficam lado a lado. Abas "Análise", "Resultados" e "Movimentações", abrindo na primeira que tiver conteúdo. Para FIIs, "Resultados" vira "Fundo". Em renda fixa, aparecem taxa, vencimento e valor líquido estimado.

### Proventos

1. **Recebido em 2026**, com comparação dos mesmos meses de 2025.
2. **A receber**, com a próxima data.
3. Média mensal e rendimento sobre o custo como apoio.
4. Gráfico com o total do ano em destaque até a escolha de um mês.
5. Quem mais pagou, por classe e ações americanas.

"Renda diária" sai do topo. A meta de independência já tem lugar próprio.

### Extrato

A busca fica acima do resumo, para não mudar de lugar quando o resultado muda. Resumo só com o que existe no período. "Previstos" vem recolhido acima de "Realizados", com contagem e soma. O filtro de período usa "Escolher período".

### Risco e metas

```text
Onde está o risco?          Quanto oscila?              Compensa?
Diversificada               11,3% em 12 meses           Rendeu acima do CDI
3 maiores somam 33,3%       oscila menos que o          0,78 · 22 meses
                            Ibovespa (0,69)
```

Maiores posições e diferença da meta vêm em seguida. A correlação fica fechada, com uma frase: "Ações e FIIs costumam andar juntos (0,58)". A frase cita só o par que mais andou junto e o valor, sem limiar nem classificação. O relatório de risco não traz a volatilidade do Ibovespa, então a oscilação mostra apenas o número.

### Mercado

Ativo, preço, variação e um horário. Período logo abaixo do gráfico no celular, como exige a spec. "Indicadores" abre uma lista com nome completo e sigla. Fonte e intervalo de atualização ficam nas opções do gráfico.

### Notícias e economia

Manchetes primeiro. "Resumo do dia" mostra título, impacto na carteira e o que acompanhar. "Sobre este resumo" reúne modelo, horário e dados enviados.

### Explorar ativos

Cada item tem "Comparar" e um menu com "Ver gráfico", "Criar alerta" e "Registrar compra". O cabeçalho dos indicadores abre a ajuda.

### Independência financeira

A primeira frase responde à pergunta: "Investindo R$ 3.000,00 por mês, você chega a R$ 2,4 milhões em out/2048". Depois vêm o progresso, os controles e os cenários "Conservador", "Base" e "Otimista", com a diferença de retorno na ajuda.

### Imposto de Renda

Título "Imposto de 2026", com "declaração em 2027" abaixo. A tela segue três etapas: conferir os meses, conferir bens e rendimentos, gerar o resumo. O aviso de que o cálculo é auxiliar fica ao lado do valor estimado.

### Registrar

Tipo e ativo primeiro. A classe vem preenchida quando o ativo é reconhecido e continua editável. O título e o botão acompanham o tipo: "Registrar compra". O botão de fechar fica no canto superior direito do painel.

## Acessibilidade e privacidade

- A ajuda abre por toque, mouse e teclado, fecha com Esc e devolve o foco.
- O leitor de tela anuncia o nome comum, o valor e a leitura em palavras, uma vez.
- Com valores ocultos, a leitura em palavras de dados pessoais também se oculta. "Diversificada" revela composição.
- A mudança do selo de atualização é anunciada só quando o estado muda.

## Como medir

Teste moderado com cinco pessoas, sendo ao menos duas iniciantes, com a carteira fictícia. Reaproveita o roteiro de `improve-portfolio-ux` e acrescenta:

1. "Quanto você ganhou até hoje? E quanto disso veio de proventos?"
2. "Este +25,88% e este +37,24% são a mesma coisa?"
3. "Sua carteira está concentrada? Como você sabe?"
4. "O preço que está na tela é de agora?"
5. "Falta quanto para sua meta de independência?"

Critério: quatro de cinco pessoas acertam sem ajuda, e nenhuma interpreta dado ausente como zero. É um sinal qualitativo, sem valor estatístico. Aplicar antes e depois. Não há coleta de uso nesta proposta.

## Risks / Trade-offs

- **Usuários experientes estranham os nomes novos.** → O termo técnico continua na ajuda e na busca. As tabelas de Explorar mantêm as siglas.
- **Nomes longos em 320 px e a 200%.** → Forma curta obrigatória no catálogo e teste de largura por termo.
- **Uma explicação simplificada demais fica errada.** → Conferir cada definição com o motor de cálculo e guardar o caso de teste que a sustenta.
- **Conflito com a refatoração.** → Começar depois dela e dividir as ondas por funcionalidade.
- **Textos que vêm da API continuam técnicos.** → Mapear códigos conhecidos no app e registrar o restante para a API.

## Migration Plan

Cada onda é um PR independente e reversível. As ondas 1 e 2 criam a base. As ondas 3 a 5 podem seguir em paralelo porque atuam em funcionalidades distintas. Não há migração de dados nem mudança de preferências salvas.

## Decisões do responsável · 27/12/2026

1. **Verbo:** "Registrar" substitui "Lançar", "Aportar" e variações em todo o app.
2. **Tema claro:** permanece branco (`#FFFFFF`), como nos tokens. A documentação que cita papel quente é corrigida.
3. **Volatilidade e Sharpe:** comparação com uma referência, sem juízo como "baixa" ou "bom" (D10).
4. **Comparação entre anos:** verificada no código. O app já recebe os meses dos dois anos, e a regra é a D11.

## Open Questions

Nenhuma que bloqueie a implementação. O limiar da frase de correlação será definido na tarefa 0.4. Sem definição, a tela mostra só o par de maior correlação e o valor.
