# O que o app espera da API: Organizar telas

O requisito das regras mora na mudança de mesmo nome em `comprei-no-topo-api` (`proposal.md`, `design.md`, `tasks.md` e o delta de `portfolio-api-and-persistence`). Aqui fica só o que o app precisa saber dela.

## Ordem

A Onda 0 do app só vai para produção depois da tarefa 0.5 da API (regras publicadas no banco nomeado). O código do app pode ser escrito antes, contra o emulador com as regras do PR da API.

## O que as regras aceitam

Campo opcional `layout` em `/users/{uid}`, alterável só pelo titular e só em atualização:

| Parte | Aceito |
|---|---|
| `layout` | mapa só com `v`, `phone`, `large` e `nav` |
| `v` | inteiro de 1 a 99, **obrigatório** sempre que `layout` existe |
| `phone`, `large` | mapas de até 64 chaves; chaves com `a-z`, `0-9`, `-` e `.`, até 48 caracteres em média |
| `nav` | mapa só com `order` (lista de até 16 textos) e `bar` (lista de exatamente 4 textos); itens com `a-z`, `0-9` e `-` |

## O que isso pede do app

1. **Toda gravação leva `layout.v`.** A atualização por caminho de campo grava `layout.v`, a superfície (`FieldPath('layout', forma, chave)`) e `updatedAt` no mesmo `updateDoc`. Sem `v`, a primeira gravação num perfil sem `layout` é recusada.
2. **Nada de `layout` na criação do perfil.** O perfil é criado como hoje; a organização entra numa atualização posterior.
3. **Chaves e ids no formato.** Superfície: `a-z`, `0-9`, `-` e `.`. Destinos da navegação: `a-z`, `0-9` e `-` (os `id` de `AppDestination` já são assim). Teste no app que percorre `lib/app/arrange.dart` e recusa chave fora do formato ou com mais de 48 caracteres.
4. **`nav.bar` sempre com 4 itens.** Restaurar o padrão da barra apaga `nav.bar`, não grava lista menor.
5. **"Restaurar tudo" apaga o campo `layout` inteiro.**
6. **O interior de cada superfície não é validado pelas regras** (não há laço nas regras). O app valida o que lê: id desconhecido, largura desconhecida ou tipo errado é tratado como ausente (`design.md`, D3).
7. **Teto de tamanho.** O app não grava mais de 40 ids por superfície nem mais de 64 superfícies por forma.

## Contrato

`openspec/contracts/firestore-contract.json` fica no app e é atualizado na tarefa 0.2: campo `layout` em `/users/{uid}`, versão 1.10.0, no formato dos campos vizinhos (`journey` é o precedente de mapa aninhado).

## O que a API não faz

Nenhuma rota HTTP, nenhum código .NET e nenhuma leitura do campo no servidor. Conferido em 01/01/2027: o servidor não lê os campos de preferência do perfil.
