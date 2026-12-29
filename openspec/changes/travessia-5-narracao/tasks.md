# Tarefas

## 0. Aprovação visual (antes de qualquer outra tarefa)
- [x] 0.1 Ler `../travessia-1-motor-e-retrospectiva/direcao-visual.md` e `../travessia-1-motor-e-retrospectiva/prototipo/Main.dc.html` (cabeçalho da página).
- [x] 0.2 Cabeçalho da Travessia com a nota e os próximos passos, e a seção "Sua travessia" do boletim, montados com os textos fictícios do protótipo, sem chamar a IA.
- [x] 0.3 Capturas em `evidencias/etapa-0/`: 390, 768 e 1440 px, claro e escuro, nas duas vozes, com nota, sem nota e sem próximos passos.
- [ ] 0.4 **Parar e pedir a aprovação do responsável.** As tarefas 1 em diante só começam depois dela.

## 1. Contrato (antes do app)
- [ ] 1.1 No repositório da API: campo `journey` na requisição, `journeyNote` na resposta e o prompt, conforme `design.md` 2. Sem acesso a esse repositório, **parar aqui** e avisar o responsável; as tarefas 2.x podem seguir, as demais não.
- [ ] 1.2 `openspec/contracts/openapi.yaml` com os dois campos; captura atualizada; `node tool/contracts/check.cjs`, `node tool/contracts/check.cjs --api` e `node --test tool/contracts/check.test.cjs` verdes.

## 2. Próximos passos
- [ ] 2.1 `journey_next.dart` com a tabela de `design.md` 1. Testes: prioridade, máximo de dois, cada passo ausente quando a mudança de origem não está aplicada, aporte só depois do dia 20.
- [ ] 2.2 Faixa de próximos passos na página Travessia, com as ações.

## 3. Narração
- [ ] 3.1 `JourneyDigest` em `lib/core/contracts/` e a montagem na composição (teste: nunca contém valor em reais, quantidade nem rótulo de degrau próprio; no máximo 8 marcos de 90 dias).
- [ ] 3.2 Envio opcional no pedido do boletim (testes: Travessia não pronta omite o campo; o boletim não espera nem pede velas).
- [ ] 3.3 Leitura e validação de `journeyNote` (testes: vazia, longa, com valor monetário, com recomendação, ausente na API antiga).
- [ ] 3.4 Seção "Sua travessia" no cartão do boletim e a linha na página Travessia, com "Gerado por IA".
- [ ] 3.5 Descarte na troca de conta (teste conta A → B).

## 4. Especificação e verificação
- [ ] 4.1 `openspec validate travessia-5-narracao --strict` válido.
- [ ] 4.2 `docs/arquitetura-e-design.md`: o resumo enviado e a validação da nota, na seção de IA.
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
