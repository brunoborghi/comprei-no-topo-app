# Tarefas

## 1. Vocabulário
- [x] 1.1 Aplicar a tabela de `design.md` 1 a `CntTerm`, conferindo cada termo contra o cálculo; nome leigo antigo em `technical`; ajuda mostra "Também chamado de".
- [x] 1.2 Trocar os rótulos escritos fora de `CntTerm` (bancada, Raio-X, Visão geral, Risco e metas, Proventos, Explorar, Independência, Imposto de Renda, Mercado).
- [x] 1.3 Busca global continua achando o indicador pelo nome leigo antigo e pelo novo (teste).

## 2. Títulos
- [x] 2.1 Aplicar `design.md` 2 e varrer as nove áreas por títulos em forma de pergunta ou frase.

## 3. Frase de leitura
- [x] 3.1 Preferência "Mostrar leitura dos gráficos" (aparelho, padrão desligado), em Conta.
- [x] 3.2 Peças de gráfico escondem a frase visível sem a preferência, mantendo-a no `Semantics` (teste por peça representativa e teste de que a altura não é reservada).
- [x] 3.3 Retirar textos de apoio redundantes, listando cada um.
- [x] 3.4 Meses positivos, pior mês e faixa central (50%) como indicadores fixos em Rentabilidade mensal e Distribuição de retornos, da mesma conta da frase (teste com a leitura desligada, sem dado e valor igual ao da frase).

## 4. Lentes, tabela e tom
- [x] 4.1 Rótulos "Técnica", "Fundamentos", "Visão"; valores gravados intactos (teste de leitura de preferência antiga).
- [x] 4.2 "Bancada" → "Tabela" na interface.
- [x] 4.3 Tom descontraído desligado por padrão; quem já escolheu mantém a escolha (teste).

## 5. Especificações e documentos
- [x] 5.1 Deltas em `specs/` desta mudança: `MODIFIED "Resposta em frase"` (frase no leitor de tela e opcional na tela), requisito novo "Termos de mercado nos rótulos", e os requisitos vigentes que citam "Preço"/"Negócio", "bancada" ou o tom padrão. `openspec validate termos-de-mercado --strict` válido.
- [x] 5.2 Em `ux-experiencia-clara`, ajustar "Vocabulário único de indicadores" para não contradizer esta mudança.
- [x] 5.3 Atualizar `AGENTS.md` (item das lentes), `.agents/rules/` e `docs/design-system/` onde citam os nomes antigos.

## 6. Verificação
- [x] 6.1 `flutter analyze`, verificadores de `tool/design`, catálogo, arquitetura, `flutter test --exclude-tags integration --exclude-tags golden`.
- [x] 6.2 Imagens conforme `design.md` 5.
- [x] 6.3 Capturas por teste, antes e depois, de Visão geral, Raio-X e Meus ativos (tabela) em 390 e 1440 px, em `evidencias/`.

## Desvios

**Rótulos mantidos porque o termo de mercado não corresponde ao cálculo**

- "Distância do topo" e "Do topo": a medida é sobre o saldo, que inclui aportes e retiradas. "Drawdown" é a queda do retorno. O drawdown do Raio-X, medido sobre o retorno acumulado, passou a "Drawdown máximo".
- "Rendimento" na composição do saldo da Independência e "Último rendimento" de FII: são valores, não Dividend Yield.

**Diferenças de aplicação**

- "Renda possível" virou "Renda passiva estimada", como na tabela, mas o cálculo é saldo × taxa de retirada ÷ 12, e não soma de proventos. A ajuda explica.
- "Suas compras" virou "Compras", e não "Operações": o bloco lista só compras. A legenda de "Compras perto da máxima" deixou de repetir o rótulo e diz só o período, "52 semanas".
- "Indicadores do fundo" virou "Valuation", por mostrar P/VP e DY.
- As leituras de Beta e Sharpe ("Oscila menos que o Ibovespa", "Rendeu acima do CDI") foram para a ajuda do indicador. `ux-experiencia-clara` foi ajustada.
- Sem a frase, os dados que só ela trazia ganharam lugar próprio: cotas necessárias e que faltam no Magic Number, crescimento ao ano dos dividendos, distância do topo na leitura do gráfico, meses positivos, pior mês e faixa central dos meses (tarefa 3.4). A Visão geral não tem o bloco Distribuição de retornos: a faixa central aparece só no Raio-X.
- A busca acha o modo Tabela por "Bancada" e as visões por "Lente" na barra de comandos, e não em Meus ativos: como termo da página, o nome exato esconderia o comando.
- A visão `business` chama-se "Fundamentos", decisão do responsável depois da primeira entrega ("Fundamentalista"). Na barra de comandos e no menu de colunas o nome aparece com maiúscula: "Visão Fundamentos", "Colunas da visão Fundamentos".
- A tabela de Meus ativos só existe a partir de 1200 px. Por isso as capturas dela são só de 1440 px.
- As frases do cabeçalho das páginas ficaram, em forma de substantivo.

**Textos de apoio retirados ou encurtados**

- Visão geral: "O que você recebeu e o que já foi anunciado", "O que a carteira pagou nos últimos 12 meses", "Maior representatividade patrimonial", "Como o dinheiro está distribuído e quanto costuma variar", "Quanto a carteira rendeu em cada mês, em porcento", "Acima da linha tracejada, o risco foi mais bem pago…". Encurtados: metas por classe, atribuição de resultado, altas e quedas, risco × retorno.
- Raio-X: "Cada ponto é um movimento seu…", "A linha PM é o seu preço médio", descrição por extenso de Bazin, Graham e valor patrimonial, notas de proventos e de resultados.
- Proventos: "Selecione um mês para conferir os registros", "Renda recebida no ano selecionado". Encurtados: comparação anual e aviso dos filtros.
- Independência: "Escolha o prazo para comparar o saldo…", resposta em frase trocada por patrimônio alvo, aporte e prazo.
- Imposto de Renda, Pendências, Mercado e Explorar: resumos das etapas, dois subtítulos de Mercado e a nota do comparador.
