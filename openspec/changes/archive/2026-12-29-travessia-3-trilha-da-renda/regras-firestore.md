# Regras do Firestore para `journey.incomeSteps`

Especificação da tarefa 1.1, para ser executada no repositório da API (`comprei-no-topo-api`), em uma mudança própria daquele repositório. O app não altera regras.

Sem esta mudança publicada, o app lê o documento normalmente, mas a gravação dos degraus próprios é recusada: "Editar degraus" mostra a falha e mantém o que foi digitado. Os degraus padrão e os da meta não dependem dela.

## 1. Estado atual

Arquivo: `tools/firestore/named.rules`, lido em `origin/main` da API em 29/12/2026. Conferir se é a versão publicada antes de editar.

- `isValidUserProfile(data, userId)`: o `hasOnly` de chaves não inclui `journey`.
- `match /users/{userId}`, `allow update`: o `affectedKeys().hasOnly([...])` não inclui `journey`.
- `allow create`: proíbe `classTargets`, `cerradoNotes`, `watchlistIds` e `compareTickers` na criação.

## 2. O que o app grava

Uma transação que altera só `journey.incomeSteps` e `updatedAt` em `/users/{uid}`, no banco nomeado, pelo próprio titular.

```json
{ "journey": { "incomeSteps": [ { "id": "s1", "label": "Conta de luz", "monthlyBrl": 250.0 } ] } }
```

Limites (`design.md` 5): até 12 degraus; `id` de 1 a 24 caracteres; `label` de 1 a 40; `monthlyBrl` número finito maior que zero.

## 3. Mudança pedida

1. Em `isValidUserProfile`, acrescentar `'journey'` ao `hasOnly` e a condição `(!('journey' in data) || isValidJourney(data.journey))`.
2. Em `allow update` de `/users/{userId}`, acrescentar `'journey'` ao `affectedKeys().hasOnly([...])`.
3. Em `allow create`, acrescentar `'journey'` à lista proibida na criação, como `cerradoNotes`.
4. Funções novas:

```
function isValidIncomeStep(step) {
  return step is map
    && step.keys().hasAll(['id', 'label', 'monthlyBrl'])
    && step.keys().hasOnly(['id', 'label', 'monthlyBrl'])
    && step.id is string && step.id.size() >= 1 && step.id.size() <= 24
    && step.label is string && step.label.size() >= 1 && step.label.size() <= 40
    && step.monthlyBrl is number && step.monthlyBrl > 0 && step.monthlyBrl <= 1000000000;
}

function isValidIncomeSteps(steps) {
  return steps is list && steps.size() <= 12
    && (steps.size() < 1 || isValidIncomeStep(steps[0]))
    && (steps.size() < 2 || isValidIncomeStep(steps[1]))
    // ... uma linha por posição, até steps[11]
    && (steps.size() < 12 || isValidIncomeStep(steps[11]));
}

function isValidJourney(journey) {
  return journey is map
    && journey.keys().hasOnly(['incomeSteps'])
    && (!('incomeSteps' in journey) || isValidIncomeSteps(journey.incomeSteps));
}
```

Observações:

- As regras não têm laço: cada posição da lista é conferida em uma linha. Conferir só a primeira, como hoje em `watchlistIds`, deixaria passar itens inválidos a partir do segundo.
- O teto de 1.000.000.000 em `monthlyBrl` existe para recusar infinito; `NaN` já falha em `> 0`. O valor é uma escolha desta especificação, a confirmar pelo responsável.
- `isValidJourney` aceita só `incomeSteps`. A mudança `travessia-4-habitos` vai acrescentar `journey.closings` e precisará estender essa função; a especificação está em `../2026-12-29-travessia-4-habitos/regras-firestore.md`, e as duas podem ir na mesma mudança da API.
- As regras não conferem nomes repetidos nem a ordem; isso é validado no app.

## 4. Critérios de aceite

Com conta de teste, no ambiente de teste (tarefa 1.3 desta mudança), e nos testes de regras do repositório da API, se existirem:

- O titular grava `journey.incomeSteps` com 1 e com 12 degraus válidos.
- É recusado: 13 degraus; `label` com 41 caracteres; `id` vazio; `monthlyBrl` zero, negativo ou texto; degrau com chave extra; `journey` com chave diferente de `incomeSteps`; item inválido na posição 2 ou 12.
- Outro usuário não grava nem lê o documento.
- A gravação que altera `journey` junto com um campo fora da lista permitida é recusada.
- As gravações que já funcionam hoje (tema, densidade, `cerradoNotes`) continuam funcionando, inclusive em documento que já tem `journey`.
- Criar o documento já com `journey` é recusado.

## 5. Depois de publicar

Marcar 1.1 e fazer 1.3 em `tasks.md`, com o registro da prova de escrita e leitura.
