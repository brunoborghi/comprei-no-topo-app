# Decisões da E04

O endpoint mantém parâmetros, política, cache privado e tradução dos erros. QueryLedgerHandler usa a identidade autenticada, a carteira completa e atual e o dia civil de São Paulo obtido de TimeProvider. A porta pede fontes de renda apenas para renda e direitos. LedgerQuery.Build continua responsável pela revisão, pelo identificador, cursor, ordenação e totais.

Um painel usa um único LedgerBloc. Uma intenção de consulta substitui a anterior e cancela o transporte. Paginação e exportação compartilham a exclusão de repetições. Titular, geração de sessão e geração da consulta são conferidos antes e depois das esperas. A gravação exige máscara desativada, a mesma resposta lógica e todas as linhas. Ao fechar o painel, a solicitação corrente perde o direito de produzir efeitos mesmo durante a animação de saída.

A reversão pode repor o consumidor anterior e o endpoint separadamente na revisão de referência. A chave LEDGER_TRANSACTIONS permite ocultar só o acesso ao histórico. Nenhum dado persistido precisa de conversão.
