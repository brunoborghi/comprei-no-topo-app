# Qualidade

Para quem quer saber por que o PR falhou, ou o que já está garantido sem revisão humana. Ao fim, você sabe o que cada verificador confere e como rodá-lo.

O check obrigatório é `CI (Flutter Analyze & Test)`, de [ci-pr.yml](../../.github/workflows/ci-pr.yml). O que roda depende dos arquivos do PR: ver [Esteira](../guias/esteira.md).

## Verificadores rápidos

Rodam em todo PR, sem Flutter.

| Comando | Garante |
|---|---|
| `node tool/architecture/check.cjs` | Camadas, dependências entre funcionalidades e ciclos. Lista em [O app por dentro](app.md#o-que-o-verificador-recusa) |
| `node tool/contracts/check.cjs` | Rotas, campos e clientes do app iguais ao contrato e à captura da API. Exceção tem dono e prazo |
| `node tool/design/literals_check.cjs` | Cor, fonte, raio, espaço e duração vêm do tema |
| `node tool/design/material_check.cjs` | Nenhum controle genérico do Material novo |
| `node tool/design/catalog_check.cjs` | Todo componente tem página no catálogo |
| `node tool/design/widget_tokens.cjs` | Cores e medidas do widget Android iguais às do contrato visual |
| `node tool/analytics/generate.cjs` e `node tool/analytics/check.cjs` | Código dos eventos igual ao catálogo; nenhum parâmetro proibido |
| `node tool/docs/links_check.cjs` | Link e âncora da documentação existem |

O de arquitetura e o de contratos precisam do pacote `js-yaml`: ver [verificação local](../../tool/contracts/README.md#verificação-local).

## Testes

Rodam quando o PR toca código.

| Conjunto | Garante |
|---|---|
| `flutter analyze` | Tipos estritos, assinatura cancelada e `Future` não esquecido |
| Testes de unidade e de widget, em quatro grupos | Cálculo, estados e telas. O job final confere se nenhum arquivo de teste ficou de fora |
| Imagens de referência | O desenho não mudou. Tolerância zero: um pixel falha |
| Integração, no Chrome | O app lê as amostras produzidas pela API |
| [tv_chart_check.cjs](../../tool/charts/tv_chart_check.cjs) | O gráfico do mercado ao vivo, na página local |
| Publicação dos tokens e paleta | O contrato visual é igual ao tema, e as cores têm contraste |
| Testes Kotlin | O widget. Só quando o módulo Android ou o que ele usa muda |

## Inventários

Quatro verificadores aceitam uma lista de exceções: arquitetura, contratos, literais e Material. A regra é a mesma: a lista só diminui. O que resta está em [Riscos](riscos.md).

## O que nenhum verificador cobre

- **Aparelho e leitor de tela.** A conferência é manual, em [acessibilidade-em-aparelho](../../openspec/changes/acessibilidade-em-aparelho/tasks.md).
- **Carteira real.** A conferência é do titular, em [homologacao-carteira-real](../../openspec/changes/homologacao-carteira-real/tasks.md).
- **iOS.** A CI não gera o build de iOS.
- **60 quadros por segundo.** As regras existem; não há medição na CI.

Conferido em 2027-01-02.
