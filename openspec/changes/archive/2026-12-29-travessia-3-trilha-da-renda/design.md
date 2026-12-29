# Desenho

A aparência segue `../2026-12-29-travessia-1-motor-e-retrospectiva/direcao-visual.md` (seção 5, "Renda" e "Lembrança na Visão geral e cartão em Proventos"). Onde este arquivo e aquele divergirem sobre aparência, vale aquele.

## 1. Renda mensal média

Serviço puro `income_trail.dart` em `lib/features/journey/domain/services/`.

`average(month)` = soma dos proventos **recebidos** nos 12 meses que terminam em `month`, dividida por 12. Divide por 12 mesmo com menos de 12 meses de história: é a leitura conservadora e não infla o começo. Usa `incomeMonths` de `JourneyInput` (a série mensal que a carteira já entrega) e o mesmo critério de "recebido" de `travessia-1`. O mês corrente entra com o que já foi recebido.

Proventos a receber e projetados **não** entram. A renda da trilha é a que caiu na conta.

## 2. Degraus

```dart
final class IncomeStep extends Equatable {
  final String id;          // 'goal-25' na escada padrão; identificador gerado nos próprios
  final String label;       // até 40 caracteres
  final double monthlyBrl;  // > 0, mascarável
  final bool custom;
}
```

- **Escada padrão**: 10%, 25%, 50%, 75% e 100% da renda mensal da meta de independência (`FireGoal`, `lib/features/portfolio/domain/entities/fire_goal.dart`, lida da carteira). Rótulos: "10% da meta" até "Independência". Ids `goal-10`, `goal-25`, `goal-50`, `goal-75`, `goal-100`. Sem meta na leitura, a escada padrão não existe e a aba convida a criar degraus próprios.
- **Degraus próprios**: no máximo 12. Ao criar, o formulário sugere rótulos ("Streaming", "Internet", "Conta de luz", "Mercado", "Aluguel"); o valor é sempre digitado pela pessoa. Rótulo duplicado é recusado.
- A trilha mostra os dois conjuntos juntos, em ordem crescente de valor.

Situação de cada degrau no mês atual:

| Situação | Regra |
|---|---|
| Coberto | `average(mês atual)` ≥ valor |
| Em andamento | abaixo do valor; progresso = `average` ÷ valor, em percentual, sem arredondar para 100% antes de cobrir |
| Já coberto, hoje abaixo | houve um mês com `average` ≥ valor, mas o atual está abaixo |

**Próximo degrau**: o de menor valor entre os não cobertos hoje.

## 3. Marco novo (`JourneyKind.incomeStep`, grupo `marks`)

- Existe para cada degrau que já foi coberto em algum mês.
- `date`: fim do **primeiro** mês em que `average` ≥ valor.
- `id`: `income-step/<id do degrau>`.
- Dados: sem `amountBrl` (o valor do degrau é lido do degrau, e mascarado na tela).

O marco não some se a renda cair depois: ele registra a primeira vez. Editar o valor de um degrau próprio recalcula a data; apagar o degrau apaga o marco. Um degrau criado hoje pode nascer já com o marco no passado: é o efeito retroativo desejado.

## 4. Bola de neve (por ativo, sem marco)

Para cada ativo elegível segundo `MagicNumberService.isEligible`:

- **Magic Number**: cotas atuais ÷ `magicUnits`, em percentual, com teto de 100% na barra e o percentual real no texto. Atingido quando a quantidade é maior ou igual ao Magic Number.
- **Proventos como parte da posição**: soma dos proventos recebidos do ativo em toda a história ÷ saldo atual da posição, em percentual. Rótulo: "Proventos recebidos equivalem a n% da posição".

Não há marco datado aqui: o app não guarda o histórico de preço e de rendimento para dizer **quando** o Magic Number foi atingido, e inventar a data seria falso. `travessia-4` registra isso no fechamento mensal.

Não recalcular o Magic Number: usar o serviço existente, fornecido pela composição.

## 5. Persistência: campo `journey` em `/users/{uid}`

Contrato (`openspec/contracts/firestore-contract.json`, coleção `users`):

```json
"journey": { "dart": "Map<String, dynamic>", "required": false }
```

Formato nesta mudança:

```json
{ "journey": { "incomeSteps": [ { "id": "s1", "label": "Conta de luz", "monthlyBrl": 250.0 } ] } }
```

- `incomeSteps`: lista de até 12 mapas; `id` até 24 caracteres, `label` até 40, `monthlyBrl` finito e maior que zero.
- É preferência do investidor, do mesmo tipo de `cerradoNotes` e `priceAlerts`: o app grava direto no banco nomeado. Não é dado do livro financeiro.

Implementação, espelhando as notas do Cerrado (`lib/features/risk_cerrado/data/datasources/cerrado_notes_store.dart` e `.../repositories/cerrado_notes_repository_impl.dart`):

- `lib/features/journey/domain/repositories/journey_settings_repository.dart`: `Future<Result<JourneySettings>> read()` e `Future<Result<JourneySettings>> saveSteps(List<IncomeStep> steps, {required JourneySettings base})`.
- `lib/features/journey/data/datasources/journey_settings_store.dart`: `FirebaseFirestore.instanceFor` no banco nomeado, leitura do servidor, escrita em **transação** que altera só `journey.incomeSteps` e preserva as outras chaves de `journey` e do documento.
- O repositório confere titular e geração da sessão antes e depois. Falha de escrita devolve `Failure`; a tela mantém a edição e não mostra sucesso otimista.
- Leitura inválida (tipo errado, valor não finito) descarta o item inválido e mantém os válidos.

## 6. Aba Renda (página Travessia)

Quarta aba de `CntSegmentedTabs`, preguiçosa: **Linha**, **Topos**, **Renda**, **Retrospectiva**. Se `travessia-2` não estiver aplicada, a página passa a ter duas abas: **Renda** e **Retrospectiva**.

1. **Cabeçalho**: a renda mensal média (dinheiro, `CntAmount`) e o próximo degrau com "Faltam n%".
2. **Trilha**: `CntIncomeStairs`, a escada da renda, do menor degrau ao maior, da esquerda para a direita. O trecho coberto vem em linha cheia com a área preenchida, o restante tracejado, e o ponto "Você está aqui" fica na subida para o próximo degrau, na fração `(average − degrau anterior) ÷ (próximo − degrau anterior)`. Sobre cada patamar: a situação ("Coberto · mar 2025", "62%", "Já coberto, hoje em 91%"), o rótulo e o valor (mascarável). A altura dos patamares segue o logaritmo do valor e indica ordem, não proporção; a ajuda do bloco diz isso. Com mais de 8 degraus, ou abaixo de 900 px, a escada rola na horizontal e começa posicionada no ponto atual. O cálculo das alturas e da fração é função pura no domínio, com teste.
3. **Ação "Editar degraus"**: `showCntRightDrawer` a partir de 1200 px e folha inferior abaixo; formulário com `CntFieldWell`, valores em reais com as regras de digitação de `OrderAmounts` (`1.250` são mil duzentos e cinquenta reais).
4. **Bola de neve**: grade de `CntProgressRing`, um por ativo elegível, ordenada pelo percentual do Magic Number, com o ticker e a frase dos proventos como parte da posição (seção 4). Tocar abre o Raio-X.

Valores ocultos: valores dos degraus, renda média, cotas e o percentual do Magic Number ficam mascarados (`CntProgressRing` com `masked`); os demais percentuais e as datas ficam visíveis. O percentual do Magic Number é a exceção porque, junto com o Magic Number do ativo, revela a quantidade de cotas; é a mesma regra de `CntMagicNumber`.

Estados: sem proventos recebidos ("A trilha começa no primeiro provento"), sem meta e sem degraus próprios (convite a criar), falha de leitura dos degraus próprios (a escada padrão continua, com aviso e "Tentar de novo"), gravando, falha de gravação.

## 7. Cartão em Proventos

"Próximo degrau": legenda, o percentual em display, a frase e uma linha fina de progresso com o ponto atual e o ponto do degrau. Tocar leva a `/travessia` na aba Renda. Proventos não pode importar `journey`: o cartão entra como espaço preenchido pela composição em `lib/app`, e some quando não há próximo degrau. O cálculo usa a leitura da carteira que Proventos já tem; os degraus próprios são lidos uma vez por sessão.

Se a leitura dos degraus próprios falhar e não houver leitura anterior confirmada na sessão, o cartão some com o seu espaço, sem aviso: o próximo degrau da meta poderia pular um degrau próprio menor. A aba Renda, que tem onde avisar, continua com a escada da meta e "Tentar de novo" (seção 6). Com a leitura feita e nenhum degrau próprio gravado, o cartão mostra o degrau da meta.

## 8. Textos (`CntVoiceCopy`)

| Fato | Seco | Descontraído |
|---|---|---|
| `incomeStep` | Proventos cobrem <rótulo> | <rótulo> agora é por conta da casa |
| Meta coberta | Proventos cobrem a meta de independência | Chegou. Pode avisar o chefe |
| Próximo degrau | Faltam n% para <rótulo> | n% para se livrar de <rótulo> |
| Já coberto, hoje abaixo | Já coberto. Hoje em n% | Já pagou. Deu uma escorregada |
| Sem proventos | A trilha começa no primeiro provento | Nenhum provento ainda. Paciência |

## 9. Fora desta mudança

Editar a meta de independência, projeção de quando o próximo degrau será coberto (seria previsão de renda), notificações, marco datado do Magic Number.
