# Travessia 3: trilha da renda passiva e bola de neve

Depende de `travessia-1-motor-e-retrospectiva` aplicada. Não depende de `travessia-2-topos`, mas reaproveita as abas da página se ela já estiver aplicada.

## Por quê

A meta de independência é um número grande e distante. O caminho até ela fica mais concreto quando vira degraus: os proventos já pagam o streaming, depois a conta de luz, o mercado, o aluguel. É a parte da Travessia que olha para a frente.

## O que muda

1. **Renda mensal média**: a média dos proventos recebidos nos últimos 12 meses, mês a mês.
2. **Degraus**: uma escada padrão, em frações da meta de renda da independência, e degraus próprios que a pessoa nomeia e valoriza ("Conta de luz").
3. **Marco de degrau**: o primeiro mês em que a renda média cobriu o degrau.
4. **Aba Renda** na página Travessia, com a trilha e a bola de neve por ativo (Magic Number e proventos recebidos como parte da posição).
5. **Próximo degrau em Proventos**: um cartão com quanto falta, em percentual.
6. **Campo novo** `journey` em `/users/{uid}`, para os degraus próprios.

## O que não muda

A meta de independência (`fireTarget`) continua somente leitura no app, como decidido em `stage-2-22-fire-assumptions`. O cálculo do Magic Number e o Simulador de independência não mudam. Nenhuma rota HTTP nova.

## Pré-requisito fora deste repositório

As regras de segurança do Firestore ficam no repositório da API. Antes de qualquer tela, o campo `journey` precisa estar permitido para escrita pelo próprio titular. Tarefa 1.1.

## Impacto

`openspec/contracts/firestore-contract.json`, funcionalidade `journey` (ganha a camada `data`), composição de Proventos em `lib/app`, especificações `journey-and-milestones` e `dividends-and-ledger`.
