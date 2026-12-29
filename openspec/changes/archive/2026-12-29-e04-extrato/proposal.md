# E04 · Extrato de ponta a ponta

## Why

O histórico da carteira mistura a sessão, o transporte, a paginação e a exportação com o desenho do painel. A troca de filtros, de revisão ou de sessão pode invalidar uma operação pendente.

## What Changes

- Manter GET /api/v1/portfolio/ledger, política, leiaute, unidades, cálculo e ordenação vigentes.
- Mover a coordenação da consulta .NET para a aplicação e isolar leitura e relógio.
- Limitar cada LedgerBloc a uma abertura do histórico. Separar leitura Dio, conversão do CSV e gravação.
- Preservar as entradas pelo extrato e os filtros locais enquanto a tela de origem permanecer aberta.

## Impact

Sem alteração no contrato HTTP, Firestore, frequência de atualização automática ou tokens visuais. A leitura integral por solicitação continua até a etapa de otimização do banco.
