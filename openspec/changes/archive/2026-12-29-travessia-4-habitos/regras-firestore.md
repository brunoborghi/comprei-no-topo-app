# Regras do Firestore para `journey.closings`

Especificação da parte da tarefa 2.3 que cabe ao repositório da API (`comprei-no-topo-api`), para uma mudança própria daquele repositório. O app não altera regras.

Depende de `../2026-12-29-travessia-3-trilha-da-renda/regras-firestore.md`, que cria `isValidJourney` aceitando só `incomeSteps`. Com aquela regra publicada e esta não, a gravação do fechamento é recusada: o roteiro mostra a falha e o mês continua aberto. **As duas podem ir na mesma mudança da API**; nesse caso, `isValidJourney` já nasce com as duas chaves.

## 1. O que o app grava

Uma transação que acrescenta um mês em `journey.closings` de `/users/{uid}`, no banco nomeado, pelo próprio titular, e atualiza `updatedAt`.

```json
{ "journey": { "closings": { "2026-11": {
  "closedAt": "<timestamp do servidor>",
  "balanced": true, "maxGapPp": 3.2,
  "darf": "paid",
  "magic": ["MXRF11", "KNCR11"]
} } } }
```

Limites (`design.md` 2 e 3):

- chave `aaaa-mm`; no máximo 60 meses guardados, e a gravação que passa disso remove os mais antigos;
- `closedAt`: a hora do servidor na gravação;
- `balanced`: booleano ou nulo; `maxGapPp`: número de 0 a 100 ou nulo;
- `darf`: `paid`, `due`, `below`, `none` ou nulo;
- `magic`: lista de até 60 tickers;
- um mês fechado não muda nem é reaberto; só podem ser fechados o mês anterior e o que veio antes dele.

Sem valores em reais e sem quantidades.

## 2. O limite das regras, e como contorná-lo

As regras do Firestore não têm laço e não conseguem tirar uma chave de dentro de um conjunto. Por isso não dá para validar "a chave que foi acrescentada, qualquer que seja". Dá para validar chaves **que a regra sabe calcular**.

Como só os meses recentes podem ser fechados, a regra calcula as chaves candidatas a partir de `request.time` e valida o conteúdo de cada uma, se ela foi acrescentada. Qualquer outra chave acrescentada é recusada.

Janela: `request.time` está em UTC, e o app decide o mês pelo relógio local. Para não recusar um fechamento legítimo na virada do mês, a regra aceita quatro chaves: do mês corrente em UTC até três meses antes. A regra exata ("M e M−1") continua no app; a do banco é a rede de proteção.

## 3. Mudança pedida

Em `tools/firestore/named.rules`. O trecho abaixo é um esboço: a sintaxe e os limites de expressão precisam ser confirmados pelos testes de regras do repositório.

1. `isValidJourney` passa a aceitar as duas chaves e a conferir `closings`:

```
function isValidJourney(journey, before) {
  return journey is map
    && journey.keys().hasOnly(['incomeSteps', 'closings'])
    && (!('incomeSteps' in journey) || isValidIncomeSteps(journey.incomeSteps))
    && (!('closings' in journey) || isValidClosings(journey.closings, before.get('closings', {})));
}
```

`before` é o `journey` gravado, ou `{}` quando não existe: `existing().get('journey', {})`. A chamada em `isValidUserProfile` precisa receber esse valor; na criação do documento `journey` continua proibido.

2. Funções novas:

```
function monthKey(year, month) {
  return string(year) + '-' + (month < 10 ? '0' + string(month) : string(month));
}

// offset de 0 a 3 meses antes do mês de request.time
function closableKey(offset) {
  let y = request.time.year();
  let m = request.time.month() - offset;
  return m >= 1 ? monthKey(y, m) : monthKey(y - 1, m + 12);
}

function isValidClosing(c) {
  return c is map
    && c.keys().hasAll(['closedAt'])
    && c.keys().hasOnly(['closedAt', 'balanced', 'maxGapPp', 'darf', 'magic'])
    && c.closedAt == request.time
    && (!('balanced' in c) || c.balanced == null || c.balanced is bool)
    && (!('maxGapPp' in c) || c.maxGapPp == null
        || (c.maxGapPp is number && c.maxGapPp >= 0 && c.maxGapPp <= 100))
    && (!('darf' in c) || c.darf == null || c.darf in ['paid', 'due', 'below', 'none'])
    && (!('magic' in c) || (
        c.magic is list && c.magic.size() <= 60
        && c.magic.join(',').size() <= 1259
        && c.magic.join(',').matches('^[A-Z0-9.,-]*$')
    ));
}

function addedIsValid(closings, added, key) {
  return !(key in added) || isValidClosing(closings[key]);
}

function isValidClosings(closings, before) {
  let diff = closings.diff(before);
  let added = diff.addedKeys();
  return closings is map && closings.size() <= 60
    && diff.changedKeys().size() == 0
    && added.size() <= 1
    && added.hasOnly([closableKey(0), closableKey(1), closableKey(2), closableKey(3)])
    && addedIsValid(closings, added, closableKey(0))
    && addedIsValid(closings, added, closableKey(1))
    && addedIsValid(closings, added, closableKey(2))
    && addedIsValid(closings, added, closableKey(3))
    && (diff.removedKeys().size() == 0 || closings.size() == 60);
}
```

O que cada condição garante:

- `changedKeys().size() == 0`: mês fechado não muda.
- `added.size() <= 1` e `hasOnly([...])`: um mês por gravação, e só da janela recente.
- `closedAt == request.time`: a data vem do servidor.
- `removedKeys()` só com o mapa em 60: remoção só acontece na poda dos mais antigos. Sem isso, apagar um mês permitiria fechá-lo de novo.
- `magic`: a lista inteira é conferida de uma vez, juntando os itens. Item que não é texto, ou com caractere fora de letras maiúsculas, números, ponto e hífen, recusa a gravação. 1259 é 60 tickers de 20 caracteres mais as vírgulas.

## 4. O que as regras não garantem

Fica no app, e deve constar na revisão da mudança da API:

- que o mês fechado é exatamente M ou M−1 no relógio da pessoa (a regra aceita uma janela de quatro meses);
- que a poda remove os **mais antigos** (a regra só confere que sobram 60);
- que cada ticker de `magic` tem até 20 caracteres (a regra confere o total);
- que os valores gravados correspondem ao que a pessoa viu no roteiro.

Um cliente adulterado consegue, no pior caso, gravar no próprio documento um fechamento recente com situações falsas. É dado de preferência do próprio titular, sem efeito no livro financeiro.

## 5. Critérios de aceite

Com conta de teste e nos testes de regras do repositório da API:

- O titular grava o fechamento do mês anterior, com todos os campos e com os opcionais nulos ou ausentes.
- É recusado: alterar um mês já fechado; acrescentar dois meses na mesma gravação; fechar um mês de mais de três meses atrás ou um mês futuro; `closedAt` diferente da hora do servidor; `darf` fora da lista; `maxGapPp` negativo, acima de 100 ou texto; `magic` com 61 itens, com item que não é texto ou com letra minúscula; chave extra no fechamento; `closings` que não é mapa.
- É recusado apagar um mês com menos de 60 guardados.
- Com 60 meses guardados, a gravação que acrescenta um e remove um é aceita.
- Virada do ano: em janeiro, as chaves de dezembro, novembro e outubro do ano anterior são aceitas.
- Gravar `incomeSteps` em um documento que já tem `closings`, e o contrário, continua funcionando e não altera a outra chave.
- As gravações que já funcionam hoje (tema, densidade, `cerradoNotes`) continuam funcionando em documento com `journey`.
- Outro usuário não lê nem grava.

## 6. Escolhas desta especificação, a confirmar pelo responsável

- A janela de quatro meses em UTC, em vez de tentar reproduzir o fuso da pessoa.
- A conferência de `magic` juntando os itens: depende de `join` recusar item que não é texto. Se os testes de regras mostrarem que não recusa, trocar por 60 linhas, uma por posição, ou baixar o limite da lista.
- Remoção só na poda. Consequência: a pessoa não consegue apagar um fechamento pelo app, o que hoje o plano também não prevê.
