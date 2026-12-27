# Tarefas

Cada onda é um PR. Cada tarefa cita os achados de [auditoria.md](auditoria.md).

**Pronto em cada onda:** `flutter analyze` sem ocorrências, `flutter test` verde, `node tool/architecture/check.cjs` sem violações, Widgetbook atualizado, revisão em 390, 768, 1200 e 1440 px nos dois temas, a 200% e com valores ocultos.

## 0. Preparação

Decisões do responsável registradas em [design.md](design.md) em 27/12/2026.

- [x] 0.1 Integrar a refatoração de arquitetura e conferir se as referências de arquivo da auditoria continuam válidas.
- [x] 0.2 Corrigir as menções a papel quente em `AGENTS.md`, `.agents/rules/03-responsive-design-tokens.md` e `openspec/antigravity/VISUAL_BLUEPRINT.md`, com os valores de `design-tokens.json`. Não alterar o tema.
- [ ] 0.3 Aplicar o teste de compreensão na versão atual e nos nomes propostos, com cinco pessoas. Ajustar [linguagem.md](linguagem.md).
- [x] 0.4 Definir o limiar da frase de correlação e verificar se a volatilidade do Ibovespa está disponível no relatório de risco (V13, D10).

## 1. Estados honestos (P0)

- [x] 1.1 Representar os estados com os componentes existentes (`CntEmptyPortfolioState`, `PortfolioReadFailure` e o selo do Mercado), com casos no Widgetbook. `CntSurfaceState` e `CntFreshness` não foram criados: ver D4.
- [x] 1.2 Derivar o selo do Mercado da última resposta válida. Testar falha com e sem preço, pregão fechado e pausa (A01, A10).
- [x] 1.3 Exibir "Sem preço" em classe e posição sem valor, sem alterar as somas confirmadas (A02).
- [x] 1.4 Aplicar vazio próprio em Proventos e Risco, no lugar dos indicadores (A03, A04).
- [x] 1.5 Tratar rentabilidade nula como indisponível em qualquer método, retirá-la da média da classe e testar `unavailable` com falta de preço e de custo (A05).
- [x] 1.6 Aplicar a regra D11 no serviço de proventos. Testar ano corrente, 29 de fevereiro, dois anos encerrados, carteira mais nova, dados parciais e ano anterior zerado (A06).
- [x] 1.7 Informar no patrimônio parcial quantos ativos ficaram de fora e retirar o mês atual do gráfico enquanto faltar preço (A07). Os meses anteriores vêm da API.
- [x] 1.8 Manter a falha de leitura na superfície e reservar o aviso flutuante para resultado de ação (A08).
- [x] 1.9 Remover o "Estimado N/D" fixo (A09).

## 2. Vocabulário e mensagens

- [x] 2.1 Criar o catálogo `CntTerm`, `CntTermLabel` e `CntTermHelp`. Testar que cada termo tem forma curta e explicação e cabe em 320 px.
- [x] 2.2 Conferir cada definição de [linguagem.md](linguagem.md) com o cálculo correspondente e corrigir o guia onde divergir (L01).
- [x] 2.3 Centralizar a tradução de falhas e testar que nenhum texto contém termo interno ou código (L04, L05).
- [x] 2.4 Criar `CntFormat.month` e aplicar em gráficos, seletores e tabelas. Trocar `toStringAsFixed` por formatador em textos exibidos (L06, L12).
- [x] 2.5 Unificar "Registrar" em cabeçalho, busca, Raio-X, Explorar, Tesouro e independência financeira (L03).
- [x] 2.6 Atualizar nomes e subtítulos dos destinos. Manter rotas e aceitar os nomes antigos na busca (L10, L14, V23). "Independência financeira" e "Notícias e economia" aguardam a tarefa 0.3.
- [x] 2.7 Padronizar maiúsculas e "p.p." e retirar nomes de instituições fixos (L10, L11, L13).
- [x] 2.8 Criar teste que falha se um termo proibido voltar aos textos exibidos.

## 3. Carteira

- [x] 3.1 Reordenar a Visão geral, retirar a repetição do patrimônio e resumir risco e metas (V01, V02, V03, V24).
- [x] 3.2 Refazer a linha de posição com nome primeiro, data por exceção e nomes completos dos resultados (V04, L02).
- [x] 3.3 Mostrar total, quantidade e horário no topo de Meus ativos em celular e tablet (V05).
- [x] 3.4 Renomear e ajustar as abas do Raio-X e abrir na primeira com conteúdo (V06, V07).
- [x] 3.5 Ajustar o registro: título por tipo, classe preenchida, "Taxas" e posição do botão de fechar (V19, V20).

## 4. Proventos, extrato e risco

- [x] 4.1 Reordenar o resumo de Proventos e destacar o total do ano no gráfico (V08, V09).
- [x] 4.2 Separar previstos de realizados e omitir totais sem movimento no Extrato (V10, V11).
- [x] 4.3 Organizar Risco por pergunta, usar a mesma faixa de diversificação da Visão geral e aplicar as comparações da D10 (V12).
- [x] 4.4 Fechar a correlação por padrão e resumir em uma frase (V13).
- [x] 4.5 Aplicar as cores por significado (V22).

## 5. Mercado e planejamento

- [x] 5.1 Reduzir o cabeçalho do Mercado a um horário e agrupar indicadores e intervalo (V14, V15).
- [x] 5.2 Renomear o resumo por IA e mover modelo e dados enviados para "Sobre este resumo" (L09, L15).
- [x] 5.3 Nomear a ação principal em Explorar, reunir as demais em menu e abrir a ajuda no cabeçalho (V17).
- [x] 5.4 Reescrever a independência financeira a partir da resposta e corrigir os espaços (V16, L07).
- [x] 5.5 Organizar o Imposto de Renda por ano e etapa, com o aviso junto do valor (V18, L08).

## 6. Acabamento e aceite

- [x] 6.1 Aplicar a regra única de abas e conferir todas as telas (V21).
- [ ] 6.2 Revisar em aparelho Android e iOS: teclado aberto, gestos, áreas seguras e folhas de ajuda. Roteiro em [aceite.md](aceite.md).
- [ ] 6.3 Verificar a ajuda e os estados com teclado, TalkBack e VoiceOver. Registrar junto de `ux-phase-5-accessibility-quality`. Teclado e semântica têm testes; faltam os leitores de tela em aparelho.
- [ ] 6.4 Repetir o teste de compreensão e comparar com a tarefa 0.3.
- [ ] 6.5 Atualizar `openspec/flutter-overrides.md` (feito) e arquivar a mudança, depois de 0.3 e 6.2 a 6.4.
