# Proposta: Medição de produto (Google Analytics 4)

## Por quê

O app não mede nada do próprio uso. Não há Analytics no projeto Firebase, nenhum observador de rota ou de Bloc e nenhum tratamento global de erro. Hoje não dá para responder, com dado, quais telas são usadas, onde a primeira carteira trava, quais recursos (IA, FIRE, IR, Travessia, Tabela) alguém adotou, nem quanto erro e espera a pessoa vê.

As próximas entregas (Bússola, hiperpersonalização, previdência) são apostas de produto. Sem medição, cada uma entra e ninguém sabe se funcionou.

## O que muda

1. **Google Analytics 4 pelo Firebase**, com `firebase_analytics`, nos três alvos (Web, Android, iOS) e numa propriedade só.
2. **Um catálogo de eventos como contrato**, em `openspec/contracts/analytics-events.json`: telas, camadas, eventos, parâmetros e propriedades do usuário. O código Dart dos eventos é gerado dele. Nada é enviado por nome escrito à mão.
3. **Tagueamento do que já existe**: 14 rotas e suas abas, as camadas (Raio-X, registro, arquivos, busca, conta, avisos), as ações de valor de cada área com sucesso e falha, as preferências, os erros mostrados e os tempos de carga. A lista está em [catalogo.md](catalogo.md).
4. **Controle da pessoa**: medição ligada por padrão, aviso único na primeira entrada e a chave "Ajudar a melhorar o app" em Minha conta, valendo para a conta em todos os aparelhos.
5. **Painel no GA4**: uma coleção de relatórios "Produto" e seis Explorações (funil de ativação, retenção, adoção de recursos, aviso até a abertura, caminhos, qualidade), mais a exportação diária para o BigQuery com consultas guardadas no repositório. O roteiro está em [painel.md](painel.md).
6. **Crashlytics** em Android e iOS, para o rastro completo dos erros, ligado e desligado pela mesma chave. O relatório leva o tipo do erro e o rastro, nunca a mensagem.
7. **Eventos do servidor**: a API envia ao mesmo GA o que acontece sem o app aberto (aviso enviado, rotinas), pela mudança de mesmo nome em `comprei-no-topo-api`.
8. **Disciplina obrigatória**: toda entrega nova traz a seção "Medição" na proposta e os eventos no catálogo. O CI do PR falha quando há rota sem nome de tela, camada sem identificador, Bloc sem decisão de medição, evento fora do catálogo ou parâmetro proibido.

## O que não muda

- Nenhum valor em dinheiro, quantidade, preço médio, e-mail, nome ou texto digitado sai do aparelho para o GA. O verificador barra.
- Custo zero no volume esperado: GA4 padrão e BigQuery dentro da cota gratuita (10 GB guardados e 1 TB de consulta por mês). O projeto já tem faturamento (plano Blaze), então passar da cota gera cobrança.
- Sem publicidade: Google Signals e personalização de anúncios desligados, sem identificador de publicidade.
- Desenvolvimento, Widgetbook, testes e simulação não enviam nada.
- Nenhuma rota da API muda. O domínio (`domain/`) não conhece medição.
- Nenhuma tela muda de desenho, fora a chave nova em Minha conta e o aviso único.

## Medição

Esta mudança é a própria medição. Ela responde quais telas e recursos são usados, onde a primeira carteira trava e quanto erro e espera a pessoa vê.

- **Telas, camadas, eventos e propriedades:** todos os do catálogo inicial, em [catalogo.md](catalogo.md).
- **Número que deve mudar:** nenhum ainda. A entrega cria a linha de base das próximas.

## Impacto

- **Dependências novas:** `firebase_analytics` e `firebase_crashlytics` (as versões que o resolvedor escolher para o `firebase_core` atual).
- **Dependência entre repositórios:** a mudança `medicao-de-produto` de `comprei-no-topo-api`. Ela depende da onda 1 daqui (o catálogo). Daqui, só a onda 10 depende dela.
- **Código novo:** `lib/core/analytics/`, `lib/app/analytics/`, um arquivo `presentation/analytics/*_measures.dart` por área, `tool/analytics/`.
- **Código alterado:** `lib/main.dart`, `lib/app/app.dart`, o roteador, `cnt_layers.dart`, `cnt_page_route.dart` e `CntSegmentedTabs` (parâmetro obrigatório novo, com todos os pontos de chamada), Minha conta, o perfil (`UserProfileEntity` e modelo), o módulo Android do widget, os três workflows do GitHub.
- **Contratos:** `analytics-events.json` novo; `firestore-contract.json` ganha o campo opcional `analyticsEnabled` em `users`.
- **Specs:** capacidade nova `product-analytics`; deltas em `repo-governance-and-cicd` e `shell-and-design-system`.
- **Regras:** `AGENTS.md` (invariante 8), `.agents/rules/10-product-analytics.md`, modelo de PR e `openspec/project.md`. Estes quatro já entram com esta proposta (decisão D12).
- **Fora do repositório:** criar a propriedade GA4, ajustar a coleta e montar o painel no console, pelo titular (onda 0 e onda 10).

As decisões do titular estão em [decisoes.md](decisoes.md). O desenho está em [design.md](design.md). A ordem de execução está em [tasks.md](tasks.md).
