# Proteger a main

Para quem cria ou confere a regra `protect-main` de um repositório. Ao fim, você sabe o que a regra exige e como aplicá-la.

## O que vale na `main`

A branch `main` dos 3 repositórios (`comprei-no-topo-api`, `comprei-no-topo-app` e `comprei-no-topo-web`) segue **GitHub Flow** protegido:

- **Convenção de branches**: `feat/<slug>`, `fix/<slug>`, `refactor/<slug>`, `chore/<slug>`.
- **Validação obrigatória em PR (`ci-pr.yml`)**:
  - `comprei-no-topo-api`: `CI (.NET 10 Build & Test)`
  - `comprei-no-topo-app`: `CI (Flutter Analyze & Test)`
  - `comprei-no-topo-web`: `CI (Web TypeCheck)`
- **CD de produção**: continua disparando apenas em `push` para `main` (após merge do PR aprovado pelo CI).
- **CI seletiva no app**: PR só de documentação roda os verificadores e termina; o job Android só roda quando o módulo muda. Com código, rodam em paralelo a análise, quatro grupos de testes, as imagens de referência e os contratos com o build Web. O check obrigatório exige todos os que deviam rodar e confere se cada arquivo de teste foi executado.
- **Ramo atualizado não é exigido**: um PR pode entrar atrás da `main`. Nesse caso o deploy roda a verificação inteira antes de publicar.
- **Reaproveitamento**: os deploys dispensam a repetição da CI somente quando a CI do PR aprovou exatamente o mesmo código (`tool/ci/reuse-verification.cjs`). Em caso de dúvida, executam a verificação completa.

## Ativar o Ruleset `protect-main` (perfil dev solo)

Via **GitHub UI** (em cada repositório: **Settings → Rules → Rulesets → New branch ruleset**):
- **Ruleset Name**: `protect-main` | **Enforcement status**: `Active`
- **Target branches**: `Include default branch` (`main`)
- **Rules**:
  - Marcar **Restrict deletions** e **Block force pushes**
  - Marcar **Require a pull request before merging** (`Required approvals = 0`)
  - Marcar **Require status checks to pass** (`Require branches to be up to date before merging` = OFF) e adicionar o check do repositório (`CI (.NET 10 Build & Test)`, `CI (Flutter Analyze & Test)` ou `CI (Web TypeCheck)`).

Via **PowerShell (`gh api`)** (requer GitHub CLI `gh` autenticado):

```powershell
$REPOS = @(
  @{ Name = "brunoborghi/comprei-no-topo-api"; Check = "CI (.NET 10 Build & Test)" },
  @{ Name = "brunoborghi/comprei-no-topo-app"; Check = "CI (Flutter Analyze & Test)" },
  @{ Name = "brunoborghi/comprei-no-topo-web"; Check = "CI (Web TypeCheck)" }
)

foreach ($R in $REPOS) {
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
          required_status_checks = @(
            @{ context = $R.Check }
          )
        }
      }
    )
  } | ConvertTo-Json -Depth 10

  Write-Output "Aplicando Ruleset em $($R.Name)..."
  $body | gh api "repos/$($R.Name)/rulesets" --method POST --input -
}
```

Conferido em 2027-01-02.
