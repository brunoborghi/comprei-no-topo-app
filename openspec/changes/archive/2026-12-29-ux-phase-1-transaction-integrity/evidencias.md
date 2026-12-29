# Fase 1 — evidências de execução (23/12/2026)

## Linha de base e escopo

- Checkout local `feat/align-assets-news-and-pager`, HEAD `f13e7c0`, incluindo as alterações locais preexistentes (OpenSpec, piloto e demais frentes). A implementação foi feita sobre uma cópia isolada desse estado, pois o checkout original estava fora da área gravável da sessão. Não houve commit, merge, publicação ou alteração de dados de conta real.
- Windows, Flutter 3.50.3 / Dart 3.14.3, testes unitários, Bloc e widgets com dados sintéticos; temas Papel quente e Grafite sóbrio. Sem sessão autenticada de QA, sem dispositivo físico, sem arquivos reais, sem dados pessoais.
- Contrato lido na implementação disponível do backend: POST de transação retorna 201 com a transação criada e ID do servidor; GET de carteira retorna o snapshot; DELETE por ID remove a transação. Não há garantia de idempotência para repetir o POST. A change não altera API nem regras de cálculo fiscal/formatos de arquivo.
- Linha de base: os testes existentes selecionados passaram (5/5). Reexecutados quatro cenários de abertura de painel sobre cópia intacta: 2/4 passaram; V04 falhou nos dois temas (quantidade era `10`, esperado vazio). A rota de importação via busca abriu nos dois temas, portanto o quadro cinza V15 observado na auditoria publicada **não foi reproduzido** nessa fixture. Os testes de concorrência e falha de leitura foram construídos como reproduções controladas dos riscos; não há registro red/green de todos eles na versão anterior.
- Primeiro ensaio de widgets na implementação: 22 passaram e 6 falharam por overflow na venda em 320/360/390 dp, nos dois temas. Campos reorganizados em largura reduzida; repetição sem overflow. Nenhuma falha conhecida permanece nas suítes automatizadas.

## Evidência rastreável por cenário

| Item de origem | Cenário e resultado verificado | Teste |
| --- | --- | --- |
| 1.1, 1.2 | Dupla ativação com atraso e cotação concorrente: uma chamada de gravação, nenhum sucesso antecipado; tentativa legítima igual com outro ID cria segunda entrada; Desfazer atrasado não remove lançamento de outra tentativa; Desfazer corrente remove somente ID confirmado. | `test/features/portfolio/presentation/bloc/transaction_integrity_test.dart`, `test/features/portfolio/data/transaction_write_integrity_test.dart` |
| 1.1, 1.2 | Troca de conta enquanto gravação está pendente: conclusão anterior não publica confirmação nem extrato na nova conta. Rejeição mantém rascunho; estado incerto bloqueia reenvio até consulta/revisão; 201 seguido de GET com falha preserva confirmação e ID, marca atualização necessária. | mesmas suítes; `test/features/ux_phase_1_surfaces_test.dart` |
| 1.1, 1.2 | Reconciliação automática concorrente não substitui extrato recém-confirmado nem emite outra mensagem de sucesso. Desfazer em andamento impede nova escrita concorrente, e uma nova tentativa pode prosseguir após a exclusão confirmada. | `test/features/portfolio/presentation/bloc/transaction_integrity_test.dart` |
| 1.3 | GET inválido, indisponível ou de outra conta não simula carteira vazia. Falha na mesma conta preserva resultado anterior com estado de atualização; mudança de identidade limpa estado anterior; carteira encerrada oferece acesso ao histórico em vez de primeiro acesso. | `test/features/portfolio/empty_wallet_actions_test.dart`, suítes de integridade |
| 1.4, 4.4 (parcial) · V04 | Venda inicia com quantidade vazia, título e ação explícitos, explica efeito real. Cancelamento nos dois temas não emite evento de gravação. Formulário espera confirmação correspondente, mantém dados na rejeição, ignora confirmação alheia e evita dupla ativação. | `test/features/ux_phase_1_surfaces_test.dart`, `test/features/ux_phase_1_command_transfer_test.dart` |
| 5.5 (parcial) · V15 | Entrada direta com inicialização sinteticamente falha: Importar exibe recuperação, Exportar permanece funcional, retorna e tenta novamente, seletor reaparece e sobrevive ao redimensionamento. A busca global fecha seu painel e abre Importar pelo contexto vivo. Sem seleção de arquivo real; causa do cinza publicado não confirmada. | mesmas suítes de superfícies e transferência |
| 5.6 · V10 | DTO preserva preço zero explícito, preço ausente, P/L negativo, P/VP zero e ROE nulo; modelo de apresentação/formatador compartilhado já existente no piloto mantém ausência e ordenação estável. Reteste de cartões/tabela, contagem, filtros e critérios de ausência nas fixtures existentes. | `test/features/ux_phase_1_surfaces_test.dart`, `test/widgetbook/explore_pilot_test.dart` e regressão completa |
| 6.4 (parcial) | Testes de montagem, recuperação, cancelamento e toque repetido; teclado simulado por insets em 320/390 dp e verificação de alcance da ação. Foco e teclado real ainda não homologados. | suítes de superfícies e transferência |

## Matriz executada

| Superfície | Larguras/condições | Resultado automatizado |
| --- | --- | --- |
| Venda V04 | 320, 360, 390, 679/680, 1039/1040, 1200, 1440 dp × dois temas; 320 a 200%; insets simulados em 320/390 | 18 combinações: quantidade vazia, sem exceção de layout, cancelar sem gravação |
| Importação V15 | 360×640, 432×532, 390×844, 1200×900 × dois temas; 360 a 200%; redimensionamento | 8 combinações: recuperar inicialização, alternar abas, seletor acessível |
| Transferência de painel pela busca / venda | dois temas | 4/4; baseline 2/4 |
| Carteira indisponível/encerrada | 390/1200 dp × dois temas | 4 combinações; vazio inicial continua coberto |
| V10/piloto | 390/1200 dp × dois temas, 320 com texto ampliado, ordenação em ambas as direções | passou na regressão completa |

## Gates executados

No checkout da implementação, com SDK Flutter local gravável e dependências já resolvidas (sem baixar pacotes):

```sh
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
openspec validate ux-phase-1-transaction-integrity --strict
openspec validate improve-portfolio-ux --strict
```

- Análise estática: nenhum problema encontrado após ajustes de lint.
- Regressão completa: 369 testes aprovados; inclui 7 cenários Bloc, 4 de repositório/API, 28 de superfícies, 4 de transferência e a regressão de carteira. Não confundir aprovação automatizada com homologação de uma versão publicada.
- Ambos os comandos OpenSpec em modo strict retornaram changes válidas. Revisão do diff limitada ao código, testes e documentação desta fase; nenhuma alteração do contrato de backend.
- Revalidação de integração em segunda cópia do checkout já com alterações concorrentes da fase 2: preservado `CntFieldWell` com correção equivalente de quebra da dica e melhorias de foco/semântica; combinadas as notas de piloto sem reverter itens centrais da fase 2. Aplicação do patch validada com `git apply --check`, e aplicada somente na cópia. Análise sem problemas, **432 testes aprovados** e ambas as changes validadas em strict. Nenhuma alteração no checkout original.
- Os logs locais do executor foram preservados fora do repositório; este relatório contém somente resultados sintéticos e não inclui stack traces com caminhos pessoais.

## Lacunas e continuidade

- API: sem chave de idempotência ou consulta por identificador de tentativa, timeout/5xx é ambíguo; não repetir automaticamente. Uma consulta posterior e revisão explícita são necessárias. O rascunho é recuperado durante a sessão, não constitui persistência durável entre reinícios. Reconciliar operações incertas após fechar/reabrir o aplicativo é uma lacuna do contrato, não garantia de exatamente uma gravação distribuída.
- QA pendente: reprodução V15 no build publicado equivalente; repetir V04 e as mutações em ambiente isolado autenticado; conferir foco real, teclado virtual, redimensionamento e seletor nativo; testar aparelhos físicos/leitores de tela, especialmente em texto ampliado. As fixtures não substituem tais verificações. Nenhuma gravação real foi usada para homologação.
- Não encerrar/arquivar a change e não lançar expansão como homologada. Itens centrais 1.1–1.4 e 5.6 sincronizados pela evidência local; 4.4, 5.5 e 6.4 continuam abertos. O comparativo visual original permanece histórico e o piloto mantém decisões anteriores.
