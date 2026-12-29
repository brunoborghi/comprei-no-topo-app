# Homologação e liberação dos dados de mercado

Onda 5. Ler antes o [plano das ondas](../dados-1-fechamentos-por-simbolo/plano.md).

## Why

As ondas 1 a 4 publicam código desligado ou em comparação. Falta a regra que diz quando cada função pode valer, quem aprova e como voltar. Fechamento novo muda retorno já publicado, e isso não pode acontecer por efeito de um deploy.

## What Changes

1. Cinco pregões completos de cada mercado em comparação, com medidas agregadas.
2. Ensaio dos 82 meses com e sem os fechamentos novos, janela por janela.
3. Ensaio de falha e de reversão.
4. Registro da decisão por função: manter, promover ou recuar.

## Impact

Nenhum código novo de produto. Configuração por função na API e relatórios em `evidencias.md`, sem ativo, saldo ou titular. Cada promoção é um pedido explícito do titular.
