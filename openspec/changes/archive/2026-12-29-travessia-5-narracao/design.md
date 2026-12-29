# Desenho

A aparência segue `../2026-12-29-travessia-1-motor-e-retrospectiva/direcao-visual.md` (seção 5, "Cabeçalho da página"). Onde este arquivo e aquele divergirem sobre aparência, vale aquele.

## 1. Próximos passos (determinístico)

Serviço puro `journey_next.dart` em `lib/features/journey/domain/services/`. Devolve no máximo dois, nesta prioridade, pulando o que não existir na instalação:

| Passo | Quando | Texto seco | Ação |
|---|---|---|---|
| Fechamento | há mês disponível para fechar (`travessia-4`) | Fechar <mês> | abre o roteiro |
| Degrau | há próximo degrau com progresso de 80% ou mais (`travessia-3`) | Faltam n% para <rótulo> | aba Renda |
| Aporte | depois do dia 20, mês corrente sem aporte e sequência atual de 3 meses ou mais (`travessia-4`) | Este mês ainda sem aporte | registrar |
| Topo | compra em travessia a 5% ou menos do preço pago (`travessia-2`) | <ticker> a n% de superar o topo | Raio-X |

Os passos aparecem só na página Travessia, acima das abas, à direita da nota, como linhas com seta sob a legenda "Próximos passos". Não viram notificação nem lembrança na Visão geral. O passo de aporte é informativo: sem cor de alerta e sem contagem de dias.

O passo "Topo" **não** é convite a comprar: o texto só informa a distância, e a ação abre o Raio-X, não o registro de compra.

## 2. Contrato (`POST /api/ai/market-briefing`)

Requisição, campo novo e opcional:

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
          kind: { type: string }          # nome de JourneyKind
          date: { type: string, format: date }
          ticker: { type: string }
          pct: { type: number }
          count: { type: integer }
    crossing: { type: integer }           # compras em travessia
    overcome: { type: integer }           # topos superados
    streakMonths: { type: integer }
    nextStepPct: { type: number }         # progresso do próximo degrau
    playful: { type: boolean }
```

Resposta, em `AiMarketBriefing`, campo novo e opcional (fora de `required`):

```yaml
journeyNote: { type: string, maxLength: 280 }
```

Regras do que o app envia:

- Só os 8 marcos mais recentes, e só os dos últimos 90 dias.
- **Nunca** `amountBrl`, valores de degraus, saldo, quantidade ou rótulos de degraus próprios (o rótulo é texto livre da pessoa).
- Tickers já são enviados hoje em `portfolioTickers`; não há dado novo sobre a composição da carteira.
- `playful` leva a preferência de tom.
- Se a Travessia não estiver pronta quando o boletim for pedido, o campo é omitido. O boletim **não** espera pela Travessia e não dispara o carregamento de velas.

Regras para a API (registrar na mudança correspondente do repositório da API):

- Com `journey` ausente ou vazio, `journeyNote` é omitido.
- O prompt instrui: uma ou duas frases, em português, sobre comportamento e tempo; sem valor em reais; sem recomendar compra, venda ou ativo; sem previsão de preço; tom seco, ou leve quando `playful`.
- Falha ao gerar a nota não derruba o boletim: a resposta vem sem `journeyNote`.

Ordem: contrato e implementação na API primeiro, depois a captura (`tool/contracts`, com `node tool/contracts/check.cjs --api`), depois o app. O app tolera a API antiga: sem `journeyNote`, nada muda.

## 3. Validação da nota no app

Antes de exibir, na borda de dados de `ai_import_export` (ao lado da validação que já existe para o boletim, ver `test/features/ai_import_export/ai_response_validation_test.dart`):

- texto não vazio depois de aparar, com até 280 caracteres;
- sem valor monetário (`R$`, `US$`, `reais`, `dólares` seguidos ou precedidos de número);
- sem as palavras de recomendação: "compre", "venda", "recomendo", "recomendamos", "deve comprar", "deve vender", "preço-alvo".

Nota reprovada é descartada em silêncio: o boletim continua válido e a página fica só com os próximos passos. Registrar o descarte como resposta inválida da nota, separado de cota e de indisponibilidade, como pede `docs/arquitetura-e-design.md` ("Resposta de IA").

## 4. Onde aparece

- **Cartão do boletim** (`lib/features/ai_import_export/presentation/widgets/ai_market_briefing_card.dart`): seção "Sua travessia" depois de `portfolioImpact`, só quando há nota válida.
- **Página Travessia**: no topo, à esquerda dos próximos passos, em display médio, com um filete de acento à esquerda e, abaixo, o selo textual "Gerado por IA" e a data. A página **não pede** o boletim: mostra a nota do último boletim gerado nesta sessão, se houver. Sem nota, não há texto no lugar dela: os próximos passos ocupam a esquerda. A lembrança de `JourneyRecall` (`travessia-2`) continua só na Visão geral.

`ai_import_export` não importa `journey`, e vice-versa. A composição em `lib/app` monta o resumo da Travessia e o entrega ao pedido do boletim por um contrato puro (um tipo `JourneyDigest` em `lib/core/contracts/`, sem dependência de funcionalidade), e entrega a nota à página.

A nota fica só em memória, por titular e geração da sessão. Não é gravada no aparelho nem no banco. Troca de conta descarta.

## 5. Textos

"Sua travessia", "Gerado por IA", e os quatro passos da seção 1 nas duas vozes:

| Passo | Seco | Descontraído |
|---|---|---|
| Fechamento | Fechar <mês> | <mês> acabou. Dois minutos e fecha |
| Degrau | Faltam n% para <rótulo> | n% para se livrar de <rótulo> |
| Aporte | Este mês ainda sem aporte | O mês está acabando. Só avisando |
| Topo | <ticker> a n% de superar o topo | <ticker> quase lá. Sem pressão |

## 6. Fora desta mudança

Conversa com a IA sobre a Travessia, missões criadas pela IA, retrospectiva narrada, notificações, cache da nota entre sessões.
