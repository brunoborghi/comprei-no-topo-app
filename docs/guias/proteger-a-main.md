# Proteger a main

Para quem cria ou confere a regra `protect-main` de um repositório. Ao fim, a `main` só recebe mudança por PR com a CI verde.

## O que a regra exige

Vale igual em `comprei-no-topo-app` e `comprei-no-topo-api`:

- mudança só por pull request, sem número mínimo de aprovações;
- o check obrigatório do repositório verde;
- ninguém apaga a `main` nem reescreve o histórico dela;
- ninguém está isento, nem o titular.

| Repositório | Check obrigatório |
|---|---|
| `comprei-no-topo-app` | `CI (Flutter Analyze & Test)` |
| `comprei-no-topo-api` | `CI (.NET 10 Build & Test)` |

O ramo não precisa estar atualizado com a `main`. Se entrar atrás dela, o deploy roda a verificação inteira antes de publicar. Ver [esteira](esteira.md#quando-a-main-quebra).

O check é procurado pelo nome. Renomear o job sem mudar a regra trava todos os PRs.

## Pré-requisito

`gh` autenticado com permissão de administração no repositório.

## Conferir a regra

1. Liste as regras e anote o número da `protect-main`:

   ```bash
   gh api repos/brunoborghi/comprei-no-topo-app/rulesets --jq '.[] | "\(.id) \(.name) \(.enforcement)"'
   ```

2. Veja o conteúdo:

   ```bash
   gh api repos/brunoborghi/comprei-no-topo-app/rulesets/<número>
   ```

## Criar ou corrigir

As duas regras já existem. Mudar uma delas é decisão do titular.

Pela tela, em **Settings → Rules → Rulesets**:

1. **New branch ruleset**, ou a `protect-main` existente. Nome `protect-main`, **Enforcement status** `Active`.
2. **Target branches:** `Include default branch`.
3. Marque **Restrict deletions** e **Block force pushes**.
4. Marque **Require a pull request before merging**, com `Required approvals` em 0.
5. Marque **Require status checks to pass**, deixe **Require branches to be up to date before merging** desmarcado e acrescente o check da tabela.

Pela linha de comando, no PowerShell:

```powershell
$repo = "brunoborghi/comprei-no-topo-app"
$check = "CI (Flutter Analyze & Test)"

$body = @{
  name = "protect-main"
  target = "branch"
  enforcement = "active"
  conditions = @{ ref_name = @{ include = @("~DEFAULT_BRANCH"); exclude = @() } }
  rules = @(
    @{ type = "deletion" },
    @{ type = "non_fast_forward" },
    @{
      type = "pull_request"
      parameters = @{
        required_approving_review_count = 0
        dismiss_stale_reviews_on_push = $false
        require_code_owner_review = $false
        require_last_push_approval = $false
        required_review_thread_resolution = $false
      }
    },
    @{
      type = "required_status_checks"
      parameters = @{
        strict_required_status_checks_policy = $false
        required_status_checks = @(@{ context = $check })
      }
    }
  )
} | ConvertTo-Json -Depth 10

$id = gh api "repos/$repo/rulesets" --jq '.[] | select(.name == \"protect-main\") | .id'
if ($id) {
  $body | gh api "repos/$repo/rulesets/$id" --method PUT --input -
} else {
  $body | gh api "repos/$repo/rulesets" --method POST --input -
}
```

Para a API, troque `$repo` e `$check`. O trecho corrige a regra que existe, em vez de criar outra com o mesmo nome.

## Nome dos ramos

A regra não cobra nome de ramo. A convenção é o tipo e o assunto: `feat/<assunto>`, `fix/<assunto>`, `refactor/<assunto>`, `chore/<assunto>` e `docs/<assunto>`.

## Como conferir

Os dois comandos de [Conferir a regra](#conferir-a-regra) mostram `active` e o check certo. Num PR com a CI em curso, o botão de merge fica bloqueado.

Em 02/01/2027, a regra dos dois repositórios foi lida pela API do GitHub e está como descrito aqui. O trecho de PowerShell não foi executado, para não alterar a regra.

Conferido em 2027-01-02.
