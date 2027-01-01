# Comprei no Topo — OpenSpec Project Constitution

> **Status**: Fonte de Verdade Viva (Upstream)  
> **Versão das Especificações**: `1.2.0`  
> **Origem**: Protótipo Web (Google AI Studio) → Destino de Produção: App Flutter (Google Antigravity — Android, iOS e Web Responsivo)

## 1. Propósito

O **Comprei no Topo** é uma plataforma brasileira de gestão de patrimônio, análise fundamentalista, proventos, mercado ao vivo, dados abertos Gov.BR (BCB/Tesouro), CVM 10 anos, simulação FIRE, apuração de Imposto de Renda e inteligência artificial para investidores pessoa física.

Esta pasta `openspec/` é a do **app** (`comprei-no-topo-app`): Flutter para Android, iOS e Web, em Clean Architecture (Feature-First) com BLoC/Cubit. A API .NET 10 tem a própria pasta `openspec/`, em `comprei-no-topo-api`. O protótipo web saiu do escopo.

## 2. Convenções OpenSpec

- `openspec/specs/<capability>/spec.md`: Especificações consolidadas (fonte de verdade atual). Toda regra normativa usa `MUST`, `SHOULD` ou `MAY`, sempre acompanhada de cenários testáveis `#### Scenario:` no formato `GIVEN / WHEN / THEN`.
- `openspec/changes/<change-id>/`: Mudanças do app. Contém `proposal.md`, `design.md` (opcional), `tasks.md` e `specs/<capability>/spec.md` usando seções `## ADDED Requirements`, `## MODIFIED Requirements` e `## REMOVED Requirements`.
- `openspec/contracts/`: Contratos legíveis por máquina (`openapi.yaml`, `firestore-contract.json`, `design-tokens.json`).
- **Medição obrigatória (desde 01/01/2027):** toda `proposal.md` tem a seção `## Medição`, com os eventos, telas e propriedades que a entrega acrescenta ao Google Analytics, ou `Sem medição nova:` e o motivo. Os eventos entram em `openspec/contracts/analytics-events.json` na mesma mudança. Regra em `.agents/rules/10-product-analytics.md`.
- `openspec/antigravity/`: Constituição (`AGENTS.md`), regras modulares (`.agents/rules/`) e workflows executáveis (`.agents/workflows/`) prontos para o Google Antigravity IDE.

### Um OpenSpec por repositório

- **O requisito mora em quem o cumpre.** Cálculo, persistência, rota, coleta e regra do banco são da API. Tela, texto, estado local, envio e tratamento da resposta são do app. O outro lado cita, não copia.
- **Entrega nos dois repositórios:** uma mudança em cada um, com o mesmo nome. Cada `tasks.md` tem só as tarefas do próprio repositório e diz de qual tarefa do outro depende. Cada uma é arquivada quando a sua parte termina.
- **Contratos têm um lugar só, aqui:** `openapi.yaml` e `firestore-contract.json` descrevem o que a API publica e o app consome, e o verificador do app os compara com a captura da API. Uma mudança da API que altera o contrato inclui a tarefa de atualizá-los.
- **O arquivo anterior a 29/12/2026 fica inteiro em `openspec/changes/archive/` do app,** inclusive o das entregas da API.

## 3. Invariantes de Produto (Zero Regressão)

1. **Privacidade Inline**: Mascarar saldos, quantidades, custos e DARF pessoais nunca deve ocultar dados públicos de mercado (P/L, P/VP, DY, cotações, índices, Focus, Tesouro, CVM).
2. **Integridade de Dados Reais**: Nunca mascarar falhas de IA com análises falsas; sempre aplicar retry, circuit breaker e fallback transparente entre modelos gratuitos (`gemini-4-hydrogen` → `gemini-3.5-flash-lite`).
3. **Sem Chaves no Cliente**: `GEMINI_API_KEY`, `BRAPI_TOKEN` e `DADOSDEMERCADO_API_TOKEN` existem exclusivamente no backend (`.NET 10` Cloud Run / Node.js Preview). O cliente Flutter jamais empacota ou pede chaves de API.
4. **Banco Compartilhado 1:1**: Todo documento salvo pelo Flutter ou pelo Web no Firestore deve obedecer exatamente ao schema em `openspec/contracts/firestore-contract.json`, incluindo o `databaseId` nomeado e o campo `ownerId == request.auth.uid`.
5. **Previdência Privada / Outros com Curva Anualizada**: Todo lançamento em `Previdência / Outros` deve exigir/registrar a curva anualizada (`prefixado`, `pct_cdi`, `ipca_plus`, `cdi_plus`) com capitalização composta diária (`252` dias úteis ou `365` corridos consistente com o motor de domínio).
6. **Multiplataforma Real (Android, iOS, Web)**: Toda tela deve adaptar-se aos breakpoints `<768px` (Mobile), `768px–1199px` (Tablet) e `>=1200px` / `>1440px` (Desktop Wide).

## 4. Índice de Capacidades (Capabilities)

| Capability | Onda Flutter | Escopo |
|---|---|---|
| `shell-and-design-system` | Onda 0 | Navegação 9 seções/3 grupos, temas Obsidian Dark & Editorial Light, privacidade inline, busca rápida |
| `auth-and-security` | Onda 0 | Login Gate obrigatório (Firebase Auth + `GET /api/auth/me` allowlist), Bearer JWT e logos protegidos |
| `auth-and-sync` | Onda 0 / 1 | Google Sign-In (Firebase Auth), migração atômica e sync Firestore nomeado |
| `portfolio-overview` | Onda 1 | Visão Geral executiva: 4 KPIs, saúde/risco, maiores altas/baixas, resumo mercado, FIRE e alertas |
| `assets-and-custom-curves` | Onda 1 | Meus Ativos, Raio-X fundamentalista, Graham/Bazin, Lançamento Rápido e Previdência/Outros |
| `dividends-and-ledger` | Onda 2 | Proventos YoY, YoC vs DY, top pagadores, matriz mensal e Extrato completo |
| `risk-and-cerrado` | Onda 2 | Volatilidade, Sharpe, correlação de classes e Diagrama do Cerrado |
| `live-market-and-news-focus` | Onda 2 | Mercado ao Vivo (candlesticks + indicadores), Notícias reais, Boletim Focus BCB e Calendário |
| `dados-de-mercado-public-and-dumps` | Onda 2 / 3 | Acessos públicos Gov.BR (BCB SGS, Focus, Tesouro Transparente), Curva ETTJ, Fluxo B3, CVM 10 anos, Central de Dumps `.jsonl.zip` e `/marketSnapshots` no Firestore |
| `explore-fire-and-tax` | Onda 3 | Screener, FIIs, Comparador 4 ativos, Alertas de Preço, Simulador FIRE e IR/DARF |
| `ai-and-smart-import-export` | Onda 3 | Orquestração IA resiliente (Resumo, Raio-X, Importador XLSX/CSV/JSON) e Exportação multi-formato |
| `journey-and-milestones` | Depois da Onda 3 | Travessia: marcos, topos, renda, hábitos e retrospectiva |
| `compass-and-insights` | Depois da Onda 3 | Bússola: achados, carta da semana, perguntas, Espelho e E se. Tese, balanço e painel de compra ficam em `assets-and-custom-curves`. Em `changes/jornada-de-ia` até o arquivamento |
| `portfolio-client` | Onda 1 | Carga, lançamento, importação, limpeza e apresentação da carteira servida pela API |
