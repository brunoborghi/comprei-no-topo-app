# Tarefas

## 0. Aprovação visual (antes de qualquer outra tarefa)
- [x] 0.1 Ler `../2026-12-29-travessia-1-motor-e-retrospectiva/direcao-visual.md` e `../2026-12-29-travessia-1-motor-e-retrospectiva/prototipo/Main.dc.html` (cabeçalho da página).
- [x] 0.2 Cabeçalho da Travessia com a nota e os próximos passos, e a seção "Sua travessia" do boletim, montados com os textos fictícios do protótipo, sem chamar a IA.
- [x] 0.3 Capturas em `evidencias/etapa-0/`: 390, 768 e 1440 px, claro e escuro, nas duas vozes, com nota, sem nota e sem próximos passos.
- [x] 0.4 **Parar e pedir a aprovação do responsável.** As tarefas 1 em diante só começam depois dela.

## 1. Contrato (antes do app)
- [x] 1.1 No repositório da API: campo `journey` na requisição, `journeyNote` na resposta e o prompt, conforme `design.md` 2. Sem acesso a esse repositório, **parar aqui** e avisar o responsável; as tarefas 2.x podem seguir, as demais não.
- [x] 1.2 `openspec/contracts/openapi.yaml` com os dois campos; captura atualizada; `node tool/contracts/check.cjs`, `node tool/contracts/check.cjs --api` e `node --test tool/contracts/check.test.cjs` verdes.
  - A captura também traz o delta da API #78 (extrato de previdência e produto por contrato), aprovado em `check.cjs`. As três rotas de extrato ficam como lacuna do YAML até o app consumi-las.

## 2. Próximos passos
- [x] 2.1 `journey_next.dart` com a tabela de `design.md` 1. Testes: prioridade, máximo de dois, cada passo ausente quando a mudança de origem não está aplicada, aporte só depois do dia 20.
- [x] 2.2 Faixa de próximos passos na página Travessia, com as ações.

## 3. Narração
- [x] 3.1 `JourneyDigest` em `lib/core/contracts/` e a montagem na composição (teste: nunca contém valor em reais, quantidade nem rótulo de degrau próprio; no máximo 8 marcos de 90 dias).
  - `buildJourneyDigest` é chamada por `JourneyNarration`, em `lib/app/journey_narration.dart`.
- [x] 3.2 Envio opcional no pedido do boletim (testes: Travessia não pronta omite o campo; o boletim não espera nem pede velas).
  - Testes em `test/app/journey_narration_test.dart` e `ai_journey_request_test.dart`.
- [x] 3.3 Leitura e validação de `journeyNote` (testes: vazia, longa, com valor monetário, com recomendação, ausente na API antiga).
  - O motivo do descarte fica em `AiMarketBriefingModel.noteIssue`. O app não tem registro de eventos onde gravá-lo.
- [x] 3.4 Seção "Sua travessia" no cartão do boletim e a linha na página Travessia, com "Gerado por IA".
  - A nota chega à página por `JourneySources.note`.
- [x] 3.5 Descarte na troca de conta (teste conta A → B).
  - Vale também para a resposta que chega depois da troca e para o mesmo titular que entra de novo.

## 4. Especificação e verificação
- [x] 4.1 `openspec validate travessia-5-narracao --strict` válido.
- [x] 4.2 `docs/arquitetura-e-design.md`: o resumo enviado e a validação da nota, na seção de IA.
- [ ] 4.3 Comandos de `tool/contracts/README.md`, todos verdes.
- [ ] 4.4 Dez boletins reais gerados com a carteira do responsável: ler as dez notas e registrar no PR quantas passaram na validação e se alguma soou como recomendação.

## Critérios de aceite
- Com a API antiga, o app funciona igual a antes.
- Nenhuma requisição leva valor em reais ou quantidade dentro de `journey`.
- Uma nota com valor monetário ou recomendação nunca chega à tela.
- A página Travessia não dispara o boletim.

## Desvios
Etapa 0:

- **Data.** 28/12/2026, no padrão do app, conforme a seção 8 da direção visual. O protótipo escreve "28 dez 2026".
- **Sem nota.** Os próximos passos começam na margem esquerda, na largura de leitura. A lembrança de `JourneyRecall`, que ocuparia o lugar da nota, não foi montada: vem de `travessia-2`.
- **Boletim.** `AiJourneyNote` fica em `ai_import_export`, porque as duas funcionalidades não se importam. O cartão real não a usa ainda. A captura é uma imitação dele, com uma manchete e um impacto inventados. A nota ali também leva "Gerado por IA", embora as outras seções do boletim não levem.
- **Número de meses na nota.** O texto é o do protótipo. Depois de fechar novembro no catálogo, a nota não muda.
- **Onde abrir.** Casos em Telas, "Travessia: hábitos e nota (protótipo)", no Widgetbook. O título e os números acima da nota são o `JourneyHeader` da mudança 1, sem alteração, e por isso mostram 6 marcos.
- **Capturas.** Sem as abas da página e sem a moldura do app.

Parte do app sem a API (29/12/2026), capturas em `evidencias/app/`:

- **Sem nota, sem lembrança.** Decidido em 29/12/2026: sem nota, a página mostra só os próximos passos, à esquerda. Especificação, `design.md` e proposta corrigidos.
- **Fechamento.** Só o mês que acabou por último vira passo. O anterior a ele continua disponível na aba Hábitos, em segundo plano. Mantido por decisão de 29/12/2026.
- **Aporte.** Exige que o relatório informe o mês corrente com fluxo zero. Sem informação, não há passo. "Depois do dia 20" é a partir do dia 21, no dia de Brasília.
- **Topo.** A distância é a do Museu, do preço pago ao último fechamento, com uma casa. Com várias compras, vale a mais perto. O passo espera todos os preços e some enquanto a pessoa reavalia.
- **Degrau.** Sem a leitura dos degraus próprios não há passo: um menor que o da meta ficaria de fora.
- **Ordem de chegada.** Nada aparece até se saber do fechamento e dos degraus, para um passo mais importante não empurrar outro.
- **Tickers do resumo.** Um marco só leva o ticker se o mesmo pedido já o envia em `portfolioTickers`, que tem no máximo 12. Sem isso, um ativo vendido ou fora dos 12 seria dado novo, e `design.md` 2 diz que não há. Mantido por decisão de 29/12/2026.
- **Campos por marco.** Só os da tabela de `api.md` 4. `topOvercome.count` sai do motor em dias e vai em meses. `count` das quedas não vai.
- **Marcos de hábito.** `contributionStreak`, `closingStreak`, `balancedStreak` e `taxClear` vão com `count`; `magicNumber`, com `ticker`. A API precisa incluí-los na tabela, ou os descarta.
- **Dinheiro na nota.** Um cifrão reprova mesmo sem número. O nome da moeda reprova junto de número, em algarismo ou por extenso. "Ganhos reais" passa.
- **"Venda" na nota.** A palavra reprova também como substantivo ("nenhuma venda"), pela regra literal. Mantido por decisão de 29/12/2026.
- **Travessia pronta.** O resumo é montado na hora do pedido, com a carteira completa que já está em memória, mesmo sem a página Travessia aberta. Nesse caso leva só os marcos que saem da carteira. As contagens de topos, a sequência de aportes, o próximo degrau e os marcos de topos, degraus próprios e fechamentos só entram depois de a página os ter apurado. A confirmar pelo responsável.
- **Página fora da tela.** Os topos só valem se forem da revisão atual da carteira, e as contagens deles, só com todos os preços lidos.
- **Boletim sem nota.** A nota da página é a do último boletim. Um boletim novo sem nota a retira. Uma falha do boletim a mantém.
- **O que é enviado.** O texto do cartão do boletim passou a citar o resumo da Travessia.
- **Teste do fechamento.** `journey_closing_test.dart` mudou em uma linha: "Fechar novembro" agora também aparece no alto da página.
