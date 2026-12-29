# Raio-X de FIIs

Onda 6. Ler antes o [plano das ondas](../dados-1-fechamentos-por-simbolo/plano.md).

## Why

O Raio-X de um FII mostra P/VP e rendimento, mas não o que o fundo tem. A vacância hoje só entra por cadastro manual do relatório do gestor. O informe trimestral da CVM traz imóvel por imóvel, e a brapi Pro o entrega pronto, com histórico.

## What Changes

1. Coleta trimestral de imóveis, vacância e carteira por FII em posição.
2. Bloco "Imóveis e carteira" no Raio-X: vacância com histórico, maiores imóveis por receita e, em fundo de papel, os maiores CRIs e cotas de outros FIIs.
3. Conferência com o arquivo da CVM antes de mostrar.

## Impact

- **API:** leitor de `/fii/properties`, `/fii/properties/history` e `/fii/portfolio`; rota de leitura por ticker; coleção `market/shared/fiiReports`.
- **App:** bloco no Raio-X, só em FIIs.
- **Score:** não muda. A vacância que alimenta o Score continua a de hoje.
- **Custo:** até três chamadas por lote de 20 FIIs a cada nova competência.

## Fora de escopo

Vacância financeira, contratos e inquilinos (o informe não traz), previsão de rendimento e uso do preço devolvido por `/fii/indicators`, que é de fim de mês.
