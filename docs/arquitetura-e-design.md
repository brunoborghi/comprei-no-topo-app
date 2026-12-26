# Arquitetura, design e revisão de entregas

Estas instruções complementam o [AGENTS.md](../AGENTS.md) para o Flutter Web, Android e iOS. A API .NET é o backend. O Flutter é a referência visual e funcional. Consulte [OpenAPI](../openspec/contracts/openapi.yaml), [Firestore](../openspec/contracts/firestore-contract.json), [tokens](../openspec/contracts/design-tokens.json), [overrides](../openspec/flutter-overrides.md) e a especificação da funcionalidade.

## Do pedido ao teste

1. Delimite os estados afetados, dados exibidos, titular, critério de saída e comportamento em caso de erro. Para uma correção, escreva o teste que reproduz a falha.
2. Trace a ação da interface até o adaptador. No caminho de volta, traduza o DTO, a unidade, os nulos, a revisão e os erros antes de expor o estado.
3. Preserve rotas, gestos, atalhos, temas, modo de privacidade e contratos. Se o contrato mudar, atualize o OpenSpec antes do código e confira a mesma captura nos dois repositórios.
4. Mude o mínimo de camadas necessário. Registre o resultado e os riscos remanescentes no PR.

## Limites verificáveis

| Camada | Decisão |
|---|---|
| `app` | Composição de dependências, roteador, ciclo de sessão e efeitos entre funcionalidades. Inicialização ocorre uma vez fora de `build` |
| `core` | Componentes, tipos e utilitários independentes de funcionalidades. Conexões entre módulos ficam na composição |
| `features/*/domain` | Entidades imutáveis, casos de uso e portas em Dart puro. Sem Flutter, Dio, Firebase, persistência ou classes da apresentação |
| `features/*/data` | DTOs, mapeamento de valores, adaptadores, repositórios, cancelamento e erros tipados. Encapsular os SDKs |
| `features/*/presentation` | Widgets renderizam e emitem eventos. BLoC coordena eventos assíncronos e concorrência. Cubit gerencia estado simples. Nada de consultas, cálculos financeiros ou efeitos de rede em `build` |

Exemplo de uma consulta de extrato. A página emite a troca de período. O BLoC cancela a consulta substituída, chama o caso de uso e aceita a resposta apenas se titular, geração e consulta coincidirem. O adaptador desserializa a página. O estado diferencia carregamento inicial, vazio, erro, conteúdo completo e conteúdo parcial. Uma leitura incompleta nunca gera um total aparentemente definitivo.

- Para buscas substituíveis, use `restartable` e descarte o resultado atrasado. Para escritas ordenadas, use `sequential`. Use `droppable` somente se ignorar a repetição for correto. Transformadores de tipos de evento distintos não serializam operações entre si.
- Mantenha estados imutáveis e comparáveis. Isole reconstruções com `BlocSelector`. Use `BlocListener` para navegação e mensagens. Feche timers, assinaturas, controladores e requisições na saída do escopo que os criou.
- Nunca importe a apresentação de outra funcionalidade. Integre pelos contratos do domínio ou pela composição. Não acesse o localizador de serviços a partir de regras financeiras. Aplique a mudança à fonte de DI e regenere os arquivos afetados quando necessário.

## Sessão e dados

Exija Firebase e confirmação positiva de `/api/auth/me` com o mesmo UID antes de liberar dados privados. Use o cliente Dio compartilhado e `expectedOwnerId` nas ações privadas. Na troca de conta, invalide a geração e descarte respostas, imagens, arquivos e confirmações atrasadas. Uma negativa local de permissão mantém a sessão. Revogação global encerra o escopo privado.

O SDK usa `FirebaseFirestore.instanceFor` no banco nomeado. Produtos, lançamentos, posições, ajustes e metas autenticadas usam exclusivamente a API. A fila de comandos é compartilhada pela carteira e pelo importador. A confirmação exige revisão e recibo ou manifesto da mesma intenção e sessão. Preserve a versão independente de metas. Consulte [a validação da E05](e05-autoridade.md). Não salve snapshots ou alertas em chaves globais. Recibo pendente usa o titular e sobrevive ao logout para recuperação exclusiva pelo autor. Falha de rede após envio exige consulta do recibo antes de repetir o comando.

Todo timer ou stream novo deve identificar o dono, a frequência, o custo em chamadas, a condição de pausa e o descarte. Mantenha no máximo uma consulta equivalente em voo. Ao retomar, verifique a validade dos dados antes de atualizar. Diferencie relógio visual de consulta remota. Meça também com aba oculta, duas sessões e reconexão.

Para fluxos periódicos use [VisibleRefreshState](../lib/core/widgets/visible_refresh.dart). Para filtros adiados use `VisibleFilterState` ou controle a visibilidade por evento no BLoC. Preserve o prazo nas trocas de aba, descarte o trabalho da sessão anterior entre chamadas e teste uma rede mais lenta que o intervalo. Siga o [ensaio da E06](e06-leituras.md#como-reproduzir) ao alterar a frequência, a política de repetição ou a retomada.

## Design e acessibilidade

- Reuse o tema `CntTheme`, `context.cntText`, os tokens semânticos e componentes do catálogo. Use IBM Plex Sans com números tabulares para valores financeiros. Use IBM Plex Mono apenas nas exceções registradas em AGENTS. Cores de marca e valores de tema são definidos centralmente.
- Preserve a hierarquia de título, dado principal, período e ação. Diferencie indisponível, estimado e zero. Para ganhos e perdas, use sinal ou texto junto à cor. Respeite a máscara em cards, gráficos, tooltips, acessibilidade, prévias e transições.
- Teste 390, 768, 1.200 e 1.440 px nos dois temas. Verifique foco por teclado, escala de texto, contraste, leitores de tela, movimento reduzido, toque, rolagem e ausência de sobreposição. Garanta ação acessível também nas telas vazias e de erro.
- Ao mudar um componente reutilizável, atualize os casos do Widgetbook. Preserve a interface vigente durante refatorações. Use os testes de renderização e de interação para detectar alterações inadvertidas.

## Aceite

Execute os [comandos de validação](../tool/contracts/README.md). Inclua pelo menos o cenário esperado e a falha que motivou a mudança. Para operações privadas, teste conta A → logout durante operação → conta B, inclusive retornos tardios. Para números financeiros, teste moeda, escala, precisão, período e valores ausentes. Ao remover uma violação antiga, remova somente a entrada correspondente do inventário. Não libere falha por aumento da referência.
