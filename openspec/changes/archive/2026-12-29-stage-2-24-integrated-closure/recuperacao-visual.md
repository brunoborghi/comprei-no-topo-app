# Recuperação de UX · 24/12/2026

Base local Flutter dff107f. A [auditoria](auditoria-navegacao.md) descreve o estado anterior em produção. Esta rodada não altera API, Web legada ou regras de cálculo. Alterações locais, sem deploy.

## Execução por fase

| Fase | Entrega | Verificação |
|---|---|---|
| 1 | Aplicar a preferência de entrada só na hidratação por identidade. Proteger posição, PM, variação, histórico e score no Raio-X. Abrir detalhe diretamente do Mercado. | Na sessão local, ocultar, mudar para grafite, navegar, retornar ao claro. A máscara permaneceu nos dois sentidos. Em 390 px, o mesmo ativo em carteira exibiu cotação pública e aviso de privacidade nos dois temas. Voltar preservou Mercado e símbolo. |
| 2 | Aviso contextual com tokens de raio, borda, espaçamento da ação. Remoção dos nove ExpansionTile. | Busca em lib/features sem ocorrências de ExpansionTile, ChoiceChip, FilterChip ou SegmentedButton genéricos. Matriz Widgetbook dos oito grupos. |
| 3 | Aviso de cobertura no resumo, memória vinculada à evolução, painel com seleção de série e lista mensal. Meus Ativos compartilha o painel protegido. Data da posição em formato local e retirada do literal vundefined. | Resumo e ação de memória visíveis no desktop. Testes de preço, pesquisa, carteira vazia e máscara do detalhe. |
| 4 | Histórico disponível no Extrato em painel próprio. Análise e Mapa deixam de repetir a busca remota. Separação de filtros locais e históricos para preservar o escopo. Mapa sem controles de escala quando vazio. | Navegação Análise → Extrato. Testes de atraso, limpeza, cancelamento, paginação, troca de revisão e CSV. |
| 5 | Mercado distingue fechamento do gráfico e cotação. Recuperação de índices e série. Focus com estados em português. Abas estáveis em Notícias, aviso único no Calendário e contagem parcial em FIIs. | Verificação do cabeçalho de Mercado e testes de falha, recuperação e navegação. A diferença entre valores de fontes distintas ainda exige conciliação externa. |
| 6 | Seletores de cenários, detalhe de risco, premissas FIRE, conferência de informes e aviso de privacidade fiscal. Administração com descrição funcional. Separação de ações de manutenção da carteira. | Testes de telas e abertura de painéis. Sem envio de informes ou execução de exclusão ou restauração real. |
| 7 | Flutter web release no navegador integrado com sessão autenticada em localhost:51939. | Matriz abaixo. A execução com dados da conta foi de navegação, sem lançamento. Tema e privacidade originais restaurados. |

## Matriz autenticada de entrada nas rotas

Cada célula indica abertura da rota em viewport simulado, sem afirmar que todos os controles internos, dados ou tempos de carga foram homologados. As rotas foram percorridas na mesma sessão. No desktop, a navegação ocorreu pela lateral. Em 390 px, pela barra inferior e pelo menu Mais.

| Destino | 390 claro | 390 grafite | 1366 claro | 1366 grafite |
|---|---|---|---|---|
| Visão Geral | abriu | abriu | abriu | abriu |
| Meus Ativos | abriu | abriu | abriu | abriu |
| Proventos e Extrato | abriu | abriu | abriu | abriu |
| Risco e Metas | abriu | abriu | abriu | abriu |
| Mercado ao Vivo | abriu | abriu | abriu | abriu |
| Notícias | abriu | abriu | abriu | abriu |
| Explorar Ativos | abriu | abriu | abriu | abriu |
| Simulador FIRE | abriu | abriu | abriu | abriu |
| Imposto de Renda | abriu | abriu | abriu | abriu |
| Administração | abriu | abriu | abriu | abriu |

## Regressão e limites

**Revalidação após a correção do menu.** Segunda compilação release concluída, análise estática sem apontamentos. Os 133 testes focais passaram, incluindo a cobertura e liberação do conteúdo ao abrir e fechar Mais. Na segunda build autenticada, Mercado → Mais → Risco funcionou em 390 px tanto em claro quanto em grafite. O gráfico voltou a renderizar no retorno ao Mercado. Repetida a troca de tema com a máscara preservada. Em Extrato → Consultar histórico → Filtros, o painel abriu com Movimentos, Renda e Direitos, e os campos ocuparam a largura útil. Não foi repetida toda a matriz após a correção pontual.

Comandos finais de verificação

```sh
flutter analyze --no-pub
flutter test --no-pub test/core/widgets test/features/market_news test/features/assets test/ledger_panel_test.dart -r expanded
flutter build web --release --no-pub --output build/ux-web
```

- Rodada integrada com `flutter test --no-pub --dart-define=PHASE2_LIMITS=true -r expanded` em 2 min 36 s. 1.527 aprovações e duas omissões intencionais em stage23_acceptance_test.dart, dependentes de ACCEPTANCE_BACKUP e ACCEPTANCE_23. Não somar as suítes focais a esse total.
- Widgetbook em 320, 360, 390, 679, 680, 1039, 1040, 1200 e 1440 px, claro e escuro. A matriz testa renderização e interações específicas. Não substitui aprovação estética de cada componente.
- Durante a verificação autenticada, Mais → Risco não respondia sobre o gráfico incorporado em Mercado. O mesmo item abriu normalmente a partir da Visão Geral. A revisão seguinte propaga a cobertura pelo modal raiz até o gráfico no navegador aninhado, suspendendo eventos do iframe até fechar o painel.
- Permanecem fora desta evidência o dispositivo físico, a conferência financeira de fontes, o ciclo de primeiro acesso e troca de conta, falhas reais de infraestrutura, fluxos destrutivos e aprovação visual individual de cada aba. Não há extratos nem capturas da conta no repositório.
