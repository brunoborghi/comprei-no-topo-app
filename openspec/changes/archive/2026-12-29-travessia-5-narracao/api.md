# Nota da Travessia no boletim: mudança na API

Especificação da tarefa 1.1, para ser executada no repositório da API (`comprei-no-topo-api`), em uma mudança própria daquele repositório, seguindo o `AGENTS.md` de lá. O app não altera a API.

Sem esta mudança, nada quebra: o app tolera a API atual, o boletim sai como hoje e a página Travessia mostra só os próximos passos calculados no aparelho.

## 1. Estado atual

Lido em `origin/main` da API em 29/12/2026.

- Rota: `POST /api/ai/market-briefing` e o alias `/api/v1/ai/market-briefing`, em `src/CompreiNoTopo.Api/Endpoints/AiEndpoints.cs`, com limite de taxa `ai` e acesso `AllowlistedInvestor`.
- Requisição: `MarketBriefingRequest`, em `src/CompreiNoTopo.Application/DTOs/MarketAndAiDtos.cs` (`Headlines`, `Indices`, `Focus`, `FocusSummary`, `PortfolioTickers`, `AllocationSummary`, `ForceRefresh`).
- Geração: `GeminiAiService.GenerateMarketBriefingAsync`, em `src/CompreiNoTopo.Infrastructure/Ai/GeminiAiService.cs`. Uma chamada ao modelo com esquema de saída; `ValidateAnalysis` confere os campos obrigatórios.
- **A resposta copia todas as propriedades que o modelo devolveu** (`foreach (var prop in result.Data.EnumerateObject())`). Um campo a mais devolvido pelo modelo chega ao cliente sem conferência. Esta mudança precisa fechar isso para `journeyNote`.
- Testes: `tests/CompreiNoTopo.Tests/Infrastructure/PrivateInsightsTests.cs` e `EndpointPortTests.cs`; captura em `tests/CompreiNoTopo.Tests/contracts.runtime.json`.

## 2. Contrato

Requisição, campo novo e opcional `journey`:

```yaml
journey:
  type: object
  properties:
    pins:
      type: array
      maxItems: 8
      items:
        type: object
        required: [kind, date]
        properties:
          kind: { type: string }
          date: { type: string, format: date }
          ticker: { type: string }
          pct: { type: number }
          count: { type: integer }
    crossing: { type: integer }
    overcome: { type: integer }
    streakMonths: { type: integer }
    nextStepPct: { type: number }
    playful: { type: boolean }
```

Resposta, em `AiMarketBriefing`, campo novo e opcional, fora de `required`:

```yaml
journeyNote: { type: string, maxLength: 280 }
```

Nada muda em método, alias, status, escopo, cache (`private, no-store`) ou limite de taxa. `access.csv` não muda: é a mesma rota.

O que o app envia (para entender o dado, não para confiar nele): só os 8 marcos mais recentes dos últimos 90 dias; nunca valor em reais, saldo, quantidade ou rótulo de degrau próprio. Os tickers já chegam hoje em `portfolioTickers`.

## 3. Entrada: saneamento na API

O corpo vem do cliente e entra no prompt. Tratar como dado não confiável, no mesmo espírito do saneamento que já existe para manchetes e tickers.

- `journey` ausente, nulo ou que não é objeto: seguir como hoje, sem nota.
- `pins`: no máximo 8; os demais são descartados.
- `kind`: aceito só se estiver na lista da seção 4. Marco com `kind` desconhecido é descartado, sem erro.
- `date`: data válida, não futura além de 1 dia; senão o marco é descartado.
- `ticker`: aparado, maiúsculas, até 20 caracteres, só `A-Z`, `0-9`, `.` e `-`. Fora disso, o marco segue sem ticker. Isso impede texto livre no prompt por esse campo.
- `pct` e `nextStepPct`: finitos; limitados a -100..1000 e 0..100, respectivamente. Fora do intervalo, o campo é ignorado.
- `count`, `crossing`, `overcome`, `streakMonths`: inteiros de 0 a 1000. Fora disso, ignorados.
- Se depois do saneamento não sobrar marco nem número, tratar como `journey` vazio.
- Corpo malformado em `journey` **não** devolve 400: o boletim sai sem nota. A nota é acessória.
- Não registrar o conteúdo de `journey` em log. Registrar só se houve nota, se foi descartada e por quê.

## 4. Marcos conhecidos

O nome é o do enum `JourneyKind` do app. A API traduz cada um em uma descrição curta para o prompt; o nome cru não vai ao modelo.

| `kind` | Descrição para o prompt | Campos usados |
|---|---|---|
| `start` | primeira compra registrada | `date` |
| `firstIncome` | primeiro provento recebido | `date`, `ticker` |
| `wealthSummit` | meses seguidos de novo topo do patrimônio | `date`, `count` |
| `incomeRecord` | mês recorde de proventos | `date` |
| `anniversary` | aniversário de investimento, em anos | `date`, `count` |
| `topOvercome` | compra feita perto da máxima que voltou a ficar acima do preço pago | `date`, `ticker`, `pct`, `count` (duração em meses) |
| `heldThroughDrop` | posição mantida durante uma queda | `date`, `ticker`, `pct` |
| `boughtTheDrop` | compra feita durante uma queda | `date`, `ticker`, `pct` |
| `incomeStep` | a renda mensal passou a cobrir um degrau | `date` |
| `contributionStreak` | meses seguidos com aporte | `date`, `count` |
| `closingStreak` | meses seguidos com o fechamento mensal feito | `date`, `count` |
| `balancedStreak` | fechamentos seguidos com a alocação dentro da meta | `date`, `count` |
| `taxClear` | meses seguidos com o imposto em dia, pelos registros do investidor | `date`, `count` |
| `magicNumber` | os proventos de uma cota do ativo passaram a pagar outra cota | `date`, `ticker` |

Os cinco últimos vêm da mudança `travessia-4-habitos`. Conferir o enum em `lib/features/journey/domain/entities/journey_pin.dart` do app na hora de implementar. O app só envia o `ticker` de um marco quando o mesmo pedido já o traz em `portfolioTickers`; a API pode exigir o mesmo e descartar o ticker que não estiver lá. Como o desconhecido é descartado, app novo com API antiga só perde esses marcos na nota.

## 5. Geração

Uma chamada só, a mesma do boletim. Não fazer segunda chamada ao modelo: dobraria custo e consumo do limite de taxa.

- Com `journey` útil depois do saneamento: acrescentar ao prompt um bloco com os marcos traduzidos e os números, e acrescentar `journeyNote` ao esquema de saída como campo **opcional** (fora de `required`), com a descrição:
  "Uma ou duas frases, em português, sobre o comportamento e o tempo do investidor nos marcos informados. Sem valor em dinheiro. Sem recomendar compra, venda ou ativo. Sem previsão de preço. Tom sóbrio" e, quando `playful` for verdadeiro, "Tom leve, com humor autoirônico discreto; nunca debochar de perda".
- Com `journey` ausente ou vazio: prompt e esquema iguais aos de hoje.
- O bloco da Travessia fica separado das instruções, marcado como dado, para o modelo não tratar o conteúdo como instrução.

## 6. Saída: validação na API

Antes de montar a resposta, tirar `journeyNote` do que o modelo devolveu e só recolocá-lo se passar em tudo:

- `journey` útil foi enviado nesta requisição;
- é texto, não vazio depois de aparar, com até 280 caracteres (acima disso descarta; não cortar no meio da frase);
- não contém valor monetário: `R$`, `US$`, `reais`, `dólares` junto de número;
- não contém termos de recomendação: "compre", "venda", "recomendo", "recomendamos", "deve comprar", "deve vender", "preço-alvo".

Nota reprovada é omitida. O boletim sai com 200 e os campos de hoje. Falha só da nota nunca vira 429, 503 nem repetição da chamada.

O app repete essa validação (`design.md` 3). As duas existem de propósito: a API protege todos os clientes, e o app protege contra API antiga ou alterada.

## 7. Testes de aceitação (escrever antes do código)

Com o provedor falso que os testes de `PrivateInsightsTests` já usam:

1. Sem `journey`: prompt e esquema enviados ao provedor são os de hoje; a resposta não tem `journeyNote`, mesmo que o provedor devolva o campo.
2. Com `journey` válido e nota válida: a resposta traz `journeyNote`; os demais campos não mudam.
3. Nota com "R$ 1.200", com "compre", vazia, com 281 caracteres, ou que não é texto: a resposta sai 200 sem `journeyNote`.
4. Provedor não devolve `journeyNote`: 200 sem o campo.
5. Saneamento: 9 marcos viram 8; `kind` desconhecido é descartado; `ticker` com espaço, quebra de linha ou texto de instrução não chega ao prompt; `pct` infinito é ignorado; `journey` como texto ou lista não devolve 400.
6. O que chega ao provedor não contém o nome cru do `kind` nem campo que o app não deveria mandar (um `amountBrl` enviado por engano é ignorado).
7. `playful` verdadeiro muda só a instrução de tom.
8. O alias `/api/v1/ai/market-briefing` se comporta igual.
9. Isolamento e cache continuam como hoje: os testes existentes de resposta não reutilizada e de `no-store` seguem verdes, e a nota de um titular nunca aparece para outro.
10. Log: nenhum conteúdo de `journey` ou da nota é registrado.

## 8. Aceite

Conforme o `AGENTS.md` da API: `node tools/architecture/check.cjs`, build Release, `dotnet format --verify-no-changes`, suítes unitárias e de integração obrigatórias, e a captura do contrato atualizada pelo procedimento do repositório (nunca editada à mão para passar no teste).

Depois de publicada, no app: tarefa 1.2 (`openspec/contracts/openapi.yaml` com os dois campos, captura atualizada, `node tool/contracts/check.cjs --api`).

## 9. Escolhas desta especificação, a confirmar pelo responsável

- Uma chamada só ao modelo, com a nota como campo opcional do mesmo esquema.
- `kind` desconhecido descartado em vez de repassado.
- Nota longa descartada em vez de cortada.
- Limites numéricos da seção 3.
