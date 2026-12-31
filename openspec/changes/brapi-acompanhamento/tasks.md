# Tarefas: Acompanhamento pela BRAPI (app)

Ler `proposal.md` e `design.md` desta pasta e `brapi-acompanhamento/design.md` em `comprei-no-topo-api`. As tarefas da API estão lá. Cada onda é um PR, depois da onda de mesmo número da API publicada.

Aceite comum: o bloco "Validação" de `design.md`.

## 0. Onda 0 · Dados e encaixes (sozinha, depois da Onda 0 de `brapi-fundamentos`)

- [x] 0.1 Contrato HTTP e `firestore-contract.json`; captura e SHA-256.
- [x] 0.2 Testes e código de modelos, fontes de dados, repositórios e casos de uso.
- [x] 0.3 `firebase_messaging` em `pubspec.yaml`; `CntTerm` novos.
- [x] 0.4 Encaixes no Raio-X, sem mudar o que já aparece.
- [x] 0.5 Aceite comum.

## 1. Onda 1 · Notícias (em paralelo com 2 a 4)

- [x] 1.1 Testes: item completo, item de reserva, filtros, painel de fontes, item gerado.
- [x] 1.2 Lista, painel e a seção do Raio-X.
- [x] 1.3 Widgetbook e aceite comum.

## 2. Onda 2 · Agenda e controle

- [x] 2.1 Testes: data estimada, remarcada, subscrição; administradores e acionistas com e sem dado.
- [x] 2.2 Calendário, cabeçalho do Raio-X e a seção Controle.
- [x] 2.3 Widgetbook e aceite comum.

## 3. Onda 3 · Alertas e avisos

Só Web e Android, por decisão do titular em 31/12/2026: ver "Revisão de 31/12/2026 da Onda 3" em `design.md`. A chave pública de Web Push já existe. A chave APNs saiu do escopo.

- [x] 3.1 Testes: regras novas, alerta disparado e reativado, limite, caixa de avisos, contador, permissão negada.
- [x] 3.2 Remover a avaliação no aparelho e o alerta de exemplo.
- [x] 3.3 Formulário, lista, sino, caixa de avisos e a rota.
- [x] 3.4 `push_service.dart` e a configuração de Android e Web. No iOS, só o desligamento da criação automática de token.
- [x] 3.5 Widgetbook e aceite comum.
- [ ] 3.6 Em aparelho, com o pedido do titular: push de um alerta de teste em Web e Android.

## 4. Onda 4 · Opções e curva de juros

- [x] 4.1 Testes: com opções, sem opções, série sem volatilidade; curva com e sem juro real.
- [x] 4.2 Seção, painel e curva.
- [x] 4.3 Widgetbook e aceite comum.
