# Tarefas: Widget Android (app)

Ler `proposal.md` e `design.md` desta pasta antes de começar. As tarefas 1.x são da API e estão na mudança de mesmo nome em `comprei-no-topo-api`. Nenhum ticker, saldo ou valor do titular entra em arquivo versionado.

Aceite comum do app: `flutter analyze` com 0 problemas, `flutter test` verde, `node tool/contracts/check.cjs`, `node tool/architecture/check.cjs` e `node tool/design/literals_check.cjs` sem aumento.

## 0. Onda 0 · Prova em aparelho

Não depende da API. Nada desta onda vai para a `main` além de `prova.md`.

- [x] 0.1 `Worker` em Kotlin com o app fechado há mais de uma hora: `getIdToken(false)` no SDK nativo e uma chamada autenticada a `GET /api/auth/me`. Repetir depois de reiniciar o aparelho.
- [x] 0.2 Número e linha desenhados em `Canvas` com `Bricolage Grotesque` (`wght` 600, `wdth` 96) e `IBM Plex Sans`, lidas de `flutter_assets`. Foto da tela ao lado do estudo visual.
- [ ] 0.3 Um dia de uso: horário de cada atualização, para saber o intervalo real no aparelho. Falta a noite. Não segura a Onda 2, por decisão do responsável em 31/12/2026.
- [x] 0.4 Escrever `prova.md`. Se 0.1 falhar, a mudança para e vira pergunta.

## 2. Onda 2 · Widget 4 × 2

Depende da Onda 0 aprovada e da tarefa 1.4 da API (rota). O contrato (1.6 da API) foi registrado em 31/12/2026, com a captura da API `5ee336a`.

- [x] 2.1 Tabela de stack de `AGENTS.md` (sem o pacote `home_widget`, ver D4); configuração do Android (receptor, metadados, tamanho mínimo).
- [x] 2.2 Testes em Kotlin e D4: retrato, leitura da rota com `ETag` e retrato guardado por titular. O CI passa a rodar os testes do módulo Android.
- [x] 2.3 Testes e D1: gerador do arquivo Kotlin a partir de `design-tokens.json`; desenho 4 × 2 com a linha, o alfinete e o ponto de chegada.
- [x] 2.4 Testes e D2: escolha do cartão pelo relógio, rodízio pelo toque e volta ao automático.
- [x] 2.5 Testes e D3: dado antigo, sem dado, zero, parcial, valores ocultos, tema claro, escuro e alto contraste. Imagens de referência em `android/app/src/test/golden` (17 casos e a prévia do seletor).
- [x] 2.6 D4: tarefa periódica, atualização ao abrir e ao voltar ao primeiro plano, limpeza ao sair da conta.
- [x] 2.7 D4 e D5: toque no número abre a Visão geral; descrição da imagem com a frase de leitura.
- [ ] 2.8 Aceite comum do app.
- [ ] 2.9 No aparelho, com a rota da API publicada: colocar o widget, conferir pregão, fechamento, manhã seguinte, valores ocultos, tema claro e saída da conta.
- [ ] 2.10 Pergunta ao responsável: a Visão geral passa a ler a variação do dia publicada pela API? Se sim, entra aqui.
- [ ] 2.11 Depois de publicado: uma semana de uso e ajuste das janelas dos momentos, com o que foi observado em `validacao.md`.

## 3. Onda 3 · Outros tamanhos

Depende da 2.11.

- [ ] 3.1 2 × 2: número, apoio e a linha sem rótulo.
- [ ] 3.2 4 × 1: símbolo, variação e o dado do momento.
- [ ] 3.3 4 × 3: os três maiores movimentos (`movers.top`) e a faixa de proventos.
- [ ] 3.4 Imagens de referência dos três tamanhos e aceite comum do app.
