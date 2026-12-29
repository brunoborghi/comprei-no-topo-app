# Desenho

A aparência segue `../2026-12-29-travessia-1-motor-e-retrospectiva/direcao-visual.md` (seção 5, "Hábitos"). Onde este arquivo e aquele divergirem sobre aparência, vale aquele.

## 1. Constância (pura, sem gravação)

Serviço `contribution_streak.dart` em `lib/features/journey/domain/services/`, sobre `balances` de `JourneyInput` (`MonthBalance.contribution`).

- **Mês com aporte**: `contribution` maior que zero. Retirada não é aporte (já é a regra de `WealthHistory`).
- **Folga**: um mês sem aporte não quebra a sequência se nos 11 meses anteriores a ele não houve outra folga. Dois meses seguidos sem aporte sempre quebram.
- **Mês corrente**: sem aporte, não conta e não quebra. Com aporte, conta.
- **Mês com `contribution` nulo** (lacuna da origem): não conta e não quebra; a sequência atravessa a lacuna só se ela for de um mês.
- Saídas: sequência atual, maior sequência, total de meses com aporte, e, por mês, uma de três situações: aporte, folga, sem aporte.

Marcos (`JourneyKind.contributionStreak`, grupo `habits`): ao completar 6, 12, 24, 36, 48 e 60 meses, e depois a cada 12. `date` = fim do mês que completou; `id` = `streak/<aaaa-mm do início>/<n>`; `count` = n.

## 2. Fechamento mensal

O fechamento do mês **M** fica disponível no dia 1 de M+1. Podem ser fechados M e M−1; meses mais antigos não, para não haver preenchimento retroativo em massa. Um mês fechado não é reaberto.

Roteiro, em um painel (`showCntRightDrawer` a partir de 1200 px, página cheia abaixo), um passo por vez, com "Voltar" e "Continuar":

| Passo | Mostra | Origem | Guardado |
|---|---|---|---|
| 1. Proventos | total recebido em M (mascarável), número de pagamentos, os doze meses até M em barras, os 5 pagamentos mais recentes de M, atalho para Proventos | série mensal da carteira | nada |
| 2. Aporte | se M teve aporte; os doze meses até M em pontos, os meses com aporte e a sequência de hoje; atalho para registrar | `balances` | nada |
| 3. Alocação | maior desvio entre a meta e o peso atual das classes, em pontos percentuais; "dentro da meta" quando todas as classes estão a até 5 pontos; e cada classe com o peso atual, a meta e o desvio | `classTargets` e as alocações do resumo da carteira | `balanced`, `maxGapPp` |
| 4. Imposto | situação de M, com atalho para Imposto de Renda | relatório fiscal do ano de M (`QueryTaxReport`), pela mesma leitura de `taxGuideStatus` (`lib/features/explore_fire_tax/presentation/pages/tax_assessment.dart`) | `darf` |
| Fim | resumo, os tickers no Magic Number e o botão "Fechar <mês>" | | `closedAt`, `magic` |

Regras:

- **Sem metas por classe**: o passo 3 informa que não há meta e guarda `balanced: null`. Não inventa meta: as metas sugeridas pelo app não contam como metas da pessoa enquanto ela não as gravar.
- **Relatório fiscal**: uma leitura ao chegar ao passo 4, cancelada ao sair. O passo e o `darf` gravado dizem o mesmo que o cartão do mês em Imposto de Renda, pela mesma função (`taxGuideOf`) e sobre o mesmo `settlement`. `settlement.provisional` não muda a situação. Só a falha da leitura, ou o mês que a própria tela de IR mostra "A conferir", guarda `darf: null`. O fechamento continua possível.
- A leitura de situação do imposto hoje vive na apresentação de `explore_fire_tax`. Mover a regra para o domínio dessa funcionalidade (sem mudar o comportamento da tela de IR) e consumir dali. `journey` não importa apresentação alheia.
- "Imposto pago" vem dos ajustes do próprio investidor, não da Receita. O texto do passo diz "pelos seus registros".
- **`magic`**: lista dos tickers com quantidade maior ou igual ao Magic Number no momento do fechamento (`MagicNumberService`), no máximo 60.
- **Detalhes dos passos**: vêm do que a carteira já carregou, sem leitura nova de rede, e não são gravados. O que a origem não informa não aparece. A máscara cobre os valores em reais; percentuais, contagens e datas continuam visíveis.
- Nenhum passo bloqueia o seguinte. O fechamento registra o que a pessoa viu, não exige que tudo esteja em ordem.

## 3. Persistência (`journey.closings`)

Formato, dentro do campo `journey` criado em `travessia-3`:

```json
{ "journey": { "closings": { "2026-11": {
  "closedAt": "<timestamp do servidor>",
  "balanced": true, "maxGapPp": 3.2,
  "darf": "paid",
  "magic": ["MXRF11", "KNCR11"]
} } } }
```

- `darf`: `paid`, `due`, `below`, `none` ou nulo. Mapear de `taxGuideStatus`: "DARF pago" → `paid`, "a pagar" → `due`, "Abaixo do mínimo" → `below`, "Sem DARF" → `none`, "A conferir" → nulo.
- Sem valores em reais nem quantidades. Guardar no máximo os 60 meses mais recentes; a gravação remove os mais antigos.
- Atualizar o contrato Firestore descrevendo `closings`. As regras do banco precisam aceitar a chave `closings` dentro de `journey`: a mudança no repositório da API está especificada em `regras-firestore.md`, nesta pasta, e pode ir junto com a de `travessia-3`.
- `JourneySettingsRepository` ganha `closeMonth(month, record, {required base})`: transação que grava só `journey.closings.<mês>`, recusa se o mês já existe, preserva `incomeSteps` e o resto do documento, e confere titular e geração. Sem rede, a gravação falha com `Failure`; não há sucesso otimista nem fila local.

## 4. Marcos a partir dos fechamentos (grupo `habits`)

| `kind` | Quando | `id` |
|---|---|---|
| `closingStreak` | 3, 6, 12 e 24 meses fechados em sequência, depois a cada 12 | `closing/<aaaa-mm do início>/<n>` |
| `balancedStreak` | 3, 6 e 12 fechamentos seguidos com `balanced == true` | `balanced/<aaaa-mm do início>/<n>` |
| `taxClear` | 12 fechamentos seguidos com `darf` em `paid`, `below` ou `none` | `tax/<aaaa-mm do início>/12` |
| `magicNumber` | primeiro fechamento em que o ticker aparece em `magic` | `magic/<ticker>` |

`date` = `closedAt` do fechamento que completou a sequência. Fechamento com `balanced` ou `darf` nulos interrompe a sequência correspondente sem gerar aviso.

O motor recebe os fechamentos como entrada opcional. Sem eles, a saída é a das mudanças anteriores.

## 5. Aba Hábitos (página Travessia)

Entre **Renda** e **Retrospectiva**. O filtro da aba Linha ganha "Hábitos".

1. **Constância**: `CntYearRings` (um anel por ano, o mais antigo no centro, doze segmentos, três estados: aporte, folga, sem aporte), com a sequência atual no centro. Ao lado, "n meses seguidos com aporte" em cartaz, a frase da folga, a explicação dos anéis e a legenda. É binário de propósito: não mostra quanto foi aportado, então não precisa de máscara. Não é mapa de calor e não usa escala de cor: usa os papéis de cor já publicados. Com mais de 4 anos de história, os anéis mostram os 4 mais recentes e a lista mostra todos.
2. **Acessibilidade dos anéis**: rótulo com o resumo no grafismo; cada segmento alcançável pelo leitor de tela ("Março de 2026: aporte"); e "Ver como lista", que mostra os mesmos meses em linhas por ano. A lista é o padrão abaixo de 480 px e com escala de texto de 200%.
3. **Fechamento**: bloco com o mês disponível, `CntStepRail` com os quatro passos e o botão "Fechar <mês>"; ou "<mês> fechado", com os passos preenchidos e sem botão. É a ação principal da aba.
4. **Sequências**: meses fechados, dentro da meta e imposto em dia, cada uma com o número em display, doze traços que enchem conforme a contagem e a frase de apoio.

Estados: sem aportes no histórico, fechamentos não lidos (a constância continua, com aviso), gravando, falha de gravação, mês já fechado em outro aparelho (recarrega e mostra como fechado).

## 6. Aviso do fechamento

Do dia 1 ao dia 10, se M não está fechado, a linha de lembrança da Visão geral (de `travessia-2`) pode mostrar "Fechamento de <mês> disponível", com prioridade acima das outras lembranças. Dispensar grava o `id` `closing-available/<aaaa-mm>` e ela não volta naquele mês. Sem `travessia-2` aplicada, o aviso existe só no cartão da aba Hábitos.

Não há notificação do sistema, selo no ícone do app nem contagem regressiva.

## 7. Textos (`CntVoiceCopy`)

| Fato | Seco | Descontraído |
|---|---|---|
| `contributionStreak` | n meses seguidos com aporte | n meses seguidos. O boleto que lute |
| Sequência encerrada | Sequência encerrada em n meses | n meses. Acontece nas melhores famílias |
| Folga usada | Folga usada em <mês> | <mês> foi folga. Todo mundo merece |
| `closingStreak` | n meses fechados em sequência | n meses em dia. Quem diria |
| `balancedStreak` | n meses dentro da meta | n meses no prumo |
| `taxClear` | 12 meses com o imposto em dia | Doze meses sem dever nada ao Leão |
| `magicNumber` | Magic Number atingido em <ticker> | <ticker> já se paga sozinho |
| Fechamento disponível | Fechamento de <mês> disponível | <mês> acabou. Dois minutos e fecha |

A sequência encerrada aparece uma vez, na aba Hábitos, sem cor de erro e sem destaque. Não vira lembrança na Visão geral. "Uma vez" é uma visita por aparelho: a frase aparece na primeira visita à aba depois do fim da sequência e não volta naquele aparelho (`streak-ended/<aaaa-mm>`, na lista de lembranças já vistas). Um mês isolado não é sequência. A maior sequência continua visível.

## 8. Fora desta mudança

Notificações, metas de aporte em reais, comparação com outros investidores, reabrir ou editar um fechamento, fechamento automático.
