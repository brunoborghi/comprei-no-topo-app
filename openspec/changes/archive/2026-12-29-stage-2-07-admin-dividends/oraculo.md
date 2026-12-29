# Oráculo v1

O serviço anterior aguardava todas as tarefas sem orçamento agregado, o repositório ocultava erros como ausência e a confirmação refazia a consulta. O merge anterior não tinha limite superior efetivo. A gravação automática usava Take(250).

Antes de executar, esperar vazio para A, timeout para B, retificação para C e cache legível. O cancelamento precisa encerrar a espera e uma resposta tardia não pode alterar o resultado. Duas prévias da mesma base devem permitir um único vencedor. Repetir a mesma chave recupera o recibo, trocar autor, versão ou chave não publica. Para 249 e 250 eventos completos aceitar a prévia. Para 251 indicar corte e impedir gravação. Preservar eventos anteriores, posteriores e desdobramentos. Usar somente dados sintéticos para escrita.
