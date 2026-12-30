# Proposta: Fundamentos pela BRAPI (app)

## Por quê

A API passa a servir, pela BRAPI Pro, leituras que o app hoje mostra vazias, calcula no aparelho ou tira de uma lista fixa. O estudo está na mudança `brapi-fonte-principal` de `comprei-no-topo-api`, em `estudo.md`; as rotas e formas, em `brapi-fundamentos/design.md` do mesmo repositório.

Estado de hoje no app:

- A seção "Resultados (10 anos)" do Raio-X fica vazia: a rota devolve 404.
- O Raio-X passa `evEbitda`, `vacancyPct` e `ffoYieldPct` sempre nulos (`security_raiox_pane_business.dart`).
- O buscador baixa um perfil por ativo, 4 por vez, e filtra no aparelho (`load_explore_profiles.dart`).
- `referenceSecurities` tem 16 ativos com preço e múltiplos fixos, e alimenta o Raio-X de ativo fora da carteira.
- O Risco conta um ETF como uma posição só.

## O que muda

- **Resultados.** A seção volta a ter dado, com Anual e Trimestral.
- **Raio-X de FII.** Seção nova: indicadores, P/VP e DY mês a mês, vacância, imóveis e alocação.
- **Buscador.** Filtro e ordenação no servidor, com mais indicadores; sai a lista fixa.
- **Exposição real.** Bloco novo no Risco: peso por empresa, setor e país, abrindo ETFs e fundos.
- **Indicadores.** O app passa a ler `/api/v1/portfolio/fundamentals`; EV/EBITDA, ROIC e vacância deixam de vir vazios.

## O que não muda

- Rótulos são os de `CntTerm`; títulos são substantivos curtos; a frase de leitura fica no `Semantics`.
- A preferência Técnica ou Fundamentos continua mudando a ordem, sem esconder dado.
- Percentuais ficam visíveis com os valores ocultos. A exposição só tem percentuais.
- Bazin, Graham e a pontuação continuam calculados no app.
- Cap rate e FFO yield continuam "—": a fonte não publica.

## Dependências

- Cada onda do app depende da onda de mesmo número da API publicada.
- Onda 0 do app depois da Onda 0 da API.

## Riscos

- **Dado com atraso.** Imóveis, alocação e composição de fundo chegam meses depois. Cada bloco mostra a data de referência.
- **Tela mais densa.** O Raio-X de FII ganha cinco blocos. No celular, imóveis e alocação abrem recolhidos.
