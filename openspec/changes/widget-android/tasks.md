# Tarefas: Widget Android (app)

Ler `proposal.md` e `design.md` desta pasta antes de começar. As tarefas 1.x são da API e estão na mudança de mesmo nome em `comprei-no-topo-api`. Nenhum ticker, saldo ou valor do titular entra em arquivo versionado.

Aceite comum do app: `flutter analyze` com 0 problemas, `flutter test` verde, `node tool/contracts/check.cjs`, `node tool/architecture/check.cjs` e `node tool/design/literals_check.cjs` sem aumento.

## 0. Onda 0 · Prova em aparelho

Não depende da API. Nada desta onda vai para a `main` além de `prova.md`.

- [ ] 0.1 D0: widget mínimo com imagem desenhada pelo Flutter, nas duas fontes, num aparelho Android real.
- [ ] 0.2 D0: a mesma imagem redesenhada pela tarefa em segundo plano, com o app fechado.
- [ ] 0.3 D0: renovação do token do Firebase na tarefa em segundo plano e uma chamada autenticada.
- [ ] 0.4 Escrever `prova.md` com o resultado e as medidas. Um "não" em 0.1 ou 0.2 abre Q-01 e para a mudança até a resposta.

## 2. Onda 2 · Widget 4 × 2

Depende da Onda 0 aprovada e da tarefa 1.6 da API (contrato).

- [ ] 2.1 `home_widget` e o agendador em `pubspec.yaml` e na tabela de stack de `AGENTS.md`; configuração do Android (receptor, metadados, tamanho mínimo).
- [ ] 2.2 Testes e D4: entidade do retrato, DTO, repositório com `ETag` e retrato guardado por titular.
- [ ] 2.3 Testes de widget e D1: o componente 4 × 2 com os tokens, a linha e o ponto de chegada; história no Widgetbook.
- [ ] 2.4 Testes e D2: escolha do cartão pelo relógio, rodízio pelo toque e volta ao automático.
- [ ] 2.5 Testes e D3: dado antigo, sem dado, zero, parcial, valores ocultos, tema claro, escuro e alto contraste. Imagens de referência dos nove casos da prancha Estresse.
- [ ] 2.6 D4: tarefa periódica, atualização ao abrir e ao voltar ao primeiro plano, limpeza ao sair da conta.
- [ ] 2.7 D4 e D5: toque no número abre a Visão geral; descrição da imagem com a frase de leitura.
- [ ] 2.8 Aceite comum do app.
- [ ] 2.9 Pergunta ao responsável: a Visão geral passa a ler a variação do dia publicada pela API? Se sim, entra aqui, com os testes da soma migrados.
- [ ] 2.10 Depois de publicado: uma semana de uso e ajuste das janelas dos momentos, com o que foi observado em `validacao.md`.

## 3. Onda 3 · Outros tamanhos

Depende da 2.10.

- [ ] 3.1 2 × 2: número, apoio e a linha sem rótulo.
- [ ] 3.2 4 × 1: símbolo, variação e o dado do momento.
- [ ] 3.3 4 × 3: os três maiores movimentos (`movers.top`) e a faixa de proventos.
- [ ] 3.4 Imagens de referência dos três tamanhos e aceite comum do app.
