# Caso de referência v1

Antes da execução, 850 compras sintéticas de uma unidade a R$ 10, sem taxas, devem produzir 850 unidades e R$ 8.500 investidos, tolerância zero. Lotes 0, 1 e 2 com 400, 400 e 50 linhas. Antes do segundo commit esperar 400, após a perda da segunda resposta esperar 800 e 50 não enviadas. A repetição exata não grava. Trocar quantidade de uma linha já confirmada deve manter o contador. Em massa separada, repetir um identificador externo e exigir decisão explícita. Ignorar a repetição não deve perder as compras iguais com identidades distintas.

Na entrada da 06 a 02 já consolidava cada POST em uma transação. O cliente retinha somente contadores locais e o servidor deduplicava por valor ou ID externo, sem recibo de lote. A fixture Flutter universal_batch_import_test.dart evidenciava a parada em 400 sem consulta de recuperação.
