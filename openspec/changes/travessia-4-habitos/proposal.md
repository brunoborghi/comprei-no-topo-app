# Travessia 4: constância e fechamento mensal

Depende de `travessia-1-motor-e-retrospectiva` e de `travessia-3-trilha-da-renda` aplicadas (usa o campo `journey` e o repositório criados nela). Aproveita `travessia-2-topos` se estiver aplicada (a linha de lembrança da Visão geral e o filtro da aba Linha).

## Por quê

Os topos olham para trás e a trilha olha para a frente. Falta o presente: o que a pessoa faz todo mês. O hábito que importa em investimento é mensal, não diário. Por isso a constância conta meses com aporte, e o único ritual é um fechamento do mês que leva dois minutos.

## O que muda

1. **Constância**: sequência de meses com aporte, com um mês de folga perdoado a cada 12. Derivada do histórico, sem gravar nada.
2. **Fechamento mensal**: um roteiro de quatro passos sobre o mês que acabou (proventos, aporte, alocação, imposto), concluído com "Fechar o mês".
3. **Registro do fechamento** em `journey.closings`, só com data, percentuais e situações. Sem valores em reais.
4. **Sequências**: meses fechados em sequência, carteira dentro da meta, imposto em dia, Magic Number atingido.
5. **Aba Hábitos** na página Travessia, com o calendário de aportes.
6. **Aviso discreto** do fechamento disponível, na linha de lembrança da Visão geral.

## O que não muda

Nenhuma notificação do sistema, nenhum lembrete diário, nenhum contador que zere com alarde. Contrato HTTP, cálculo de imposto, metas de alocação e notas do Cerrado continuam iguais. Sem rota nova.

## Limite conhecido

O app não guarda histórico de alocação nem de imposto pago mês a mês. Por isso "dentro da meta", "imposto em dia" e "Magic Number atingido" só contam **a partir do primeiro fechamento**: não são retroativos. A constância de aportes é retroativa.

## Impacto

`openspec/contracts/firestore-contract.json` (formato de `journey.closings`), funcionalidade `journey`, uma leitura do relatório fiscal ao abrir o fechamento, especificação `journey-and-milestones`.
