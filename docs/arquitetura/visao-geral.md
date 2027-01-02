# Visão geral

Para quem vai mexer no app e ainda não o conhece. Ao fim, você sabe o que o sistema faz, com quem ele conversa e o que não pode piorar.

O Comprei no Topo é um app de acompanhamento de carteira em Flutter, com o mesmo código na Web, no Android e no iOS. Ele mostra e registra; a API .NET guarda o livro financeiro, busca dados de mercado e fala com a IA.

## Contexto

Diagrama de contexto do [modelo C4](https://c4model.com/). Cada seta vai de quem inicia a conversa para quem responde.

```mermaid
flowchart TB
  pessoa(["Pessoa com conta na lista de acesso"])
  app["<b>App Comprei no Topo</b><br/>Flutter: Web, Android e iOS"]
  api["<b>API Comprei no Topo</b><br/>.NET 10, em outro repositório"]
  firebase["<b>Firebase</b><br/>Login, banco nomeado e mensagens"]
  ga["<b>Google Analytics 4</b><br/>Medição de uso"]
  mercado["<b>Fontes de mercado</b><br/>BRAPI, B3, BCB, CVM, Tesouro e outras"]
  ia["<b>Gemini</b><br/>Modelo de IA do Google"]

  pessoa -->|"consulta e registra"| app
  app -->|"carteira, mercado e IA<br/>HTTPS com o token do Firebase"| api
  app -->|"entra com Google, grava preferências,<br/>alertas e avisos"| firebase
  app -->|"eventos de uso,<br/>só em produção"| ga
  api -->|"confere o token, lê alertas,<br/>envia avisos"| firebase
  api -->|"busca cotações e documentos"| mercado
  api -->|"pede texto e leitura de arquivo"| ia
```

O que o desenho afirma, e onde conferir:

| Afirmação | Onde está |
|---|---|
| O app só fala com a API para mercado, carteira e IA. Não há chave de mercado nem de IA no cliente | [dio_client.dart](../../lib/core/network/dio_client.dart), [ADR 0002](../decisoes/0002-api-dotnet-unica-porta.md) |
| O app fala direto com o Firebase para entrar e para o que não é livro financeiro | [register_module.dart](../../lib/core/di/register_module.dart), [Sessão e dados](sessao-e-dados.md) |
| A medição só liga em build de produção | [register_module.dart](../../lib/core/di/register_module.dart), [Medição](../guias/medicao.md) |
| A API ainda não envia eventos ao Google Analytics | Previsto em [medicao-de-produto](../../openspec/changes/medicao-de-produto/proposal.md). Por isso não há seta |

Links de notícia e de documento abrem no navegador da pessoa e não aparecem no desenho.

## O que não pode piorar

Estes objetivos vêm das invariantes do [AGENTS.md](../../AGENTS.md), seção 4. Quem os confere está em [Qualidade](qualidade.md).

| Objetivo | O que significa aqui |
|---|---|
| Dado de uma conta não chega a outra | Toda leitura e toda escrita privada conferem o titular e a geração da sessão, antes e depois |
| Número financeiro tem uma origem só | O livro vem da API. O app não grava lançamento, posição nem meta direto no banco |
| Ausência não vira zero | Dado que falta aparece como falta, com a origem e a data quando existem |
| O valor pessoal pode ser escondido | A máscara cobre dinheiro e quantidade; a medição nunca os leva |
| Três larguras, três plataformas | Abaixo de 768 px, de 768 a 1199 px e a partir de 1200 px, com o mesmo código |
| Fluidez | 60 quadros por segundo, com regras próprias em [07-performance](../../.agents/rules/07-performance-and-functional-parity.md) |

## Para onde ir

- [Contêineres](conteineres.md): o que roda, onde e como é publicado.
- [O app por dentro](app.md): pastas, camadas e dependências.
- [Sessão e dados](sessao-e-dados.md): login, cache e escrita.
- [Qualidade](qualidade.md): os verificadores.
- [Riscos](riscos.md): as exceções em aberto.
- [Limites e dependências](limites-e-dependencias.md): as regras de cada funcionalidade.
- [Decisões](../decisoes/0000-como-documentamos.md): por que é assim.

Conferido em 2027-01-02.
