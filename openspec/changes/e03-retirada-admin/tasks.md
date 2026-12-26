# E03 · Verificação

- [x] Retirar os dois painéis e seus acessos exclusivos, preservando o cartão de saúde e as ações pessoais.
- [x] Comprovar que abrir o mercado não consulta o status de arquivos.
- [x] Verificar autorização anterior a 410 nas cinco entradas e preservar as leituras.
- [x] Conferir a leitura do histórico de proventos e as escolhas anteriores à retirada.
- [x] Conferir contratos, oito famílias históricas e suítes completas na validação conjunta.
- [x] Registrar a ordem obrigatória de publicação e seus critérios no procedimento da API. A evidência da execução em produção fica no plano integrado.

## Evidência local

`flutter analyze --no-pub` sem problemas. Passaram 61 testes focados, incluindo administração em 390, 768, 1.200 e 1.440 px nos dois temas, controle de acesso, ações pessoais, carregamento independente do mercado e CVM. A verificação de dependências do Flutter ficou com 87 ocorrências legadas e zero novas.

A geração do arquivo de DI emitiu quatro alertas sobre dependências. O arquivo gerado inclui os quatro registros. O teste de abertura do mercado confere a presença dos registros, resolve o Cubit com o grafo real de injeção e intercepta as chamadas Dio localmente. A abertura realizou somente três GETs.

Na API, 56 testes focados passaram, incluindo autorização dos cinco POSTs, diagnóstico de fontes e arquivos, curadoria, coleta e leitura histórica. A validação conjunta registra a execução no emulador e a publicação.
