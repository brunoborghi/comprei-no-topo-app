# E07 · Corrigir as três falhas da auditoria

Escopo local de 27/12/2026. Sem mudança de contrato público, interface, elegibilidade da B3 ou política de acesso.

1. Ao trocar ou fechar o ativo, cancelar a consulta da CVM. Mostrar apenas o resultado da seleção atual, mesmo em A → B → A, erro e ausência.
2. Distinguir conteúdo de IA inválido de resposta válida e de dados insuficientes explícitos. Conferir a fronteira com o provedor e o cliente.
3. Compartilhar a autorização e a resolução pendente de perfil apenas para a mesma conta e geração. Voltar a verificar após erro ou troca de sessão.

O aceite deste recorte exige testes de regressão das três falhas e repetição das verificações conjuntas. As demais pendências funcionais da E07 e a adoção da E06 seguem separadas.

## 1. Raio-X e CVM

A seleção passou a emitir eventos para `CvmFinancialsBloc`. O BLoC substitui a assinatura anterior e a camada de dados cancela o transporte. Um ticker fora da B3 encerra a consulta. A seção esconde o dado da seleção anterior já no primeiro quadro. A resposta de outro ticker é recusada com falha tipada. A consulta usada pela comparação em Explorar permanece independente.

Na versão anterior, seis dos sete testes de widget falharam. Passaram agora os sete e a reprodução isolada no BLoC em `test/features/assets/cvm_financials_race_test.dart`. Cobrem sucesso, ausência e erro tardios, A → B → A, saída da B3, fechamento e divergência de ticker. O grupo de Ativos, Mercado, comparação e DI passou com 92 testes. Análise dos arquivos limpa e inventário zero. A DI gerada contém a nova fábrica e os dois registros de mercado, apesar dos avisos anteriores do gerador.

## 2. Análise do ativo e resumo de mercado

A API valida o conteúdo do provedor antes de montar a resposta. O Flutter recusa objetos vazios, campos obrigatórios ausentes ou inválidos, itens com tipo errado e sentimento desconhecido. Uma resposta HTTP 200 inválida vira `ServerFailure` com código `AI_INVALID_RESPONSE`. O aviso de DRE insuficiente permanece quando há análise válida. O app ainda aceita o formato plano completo. Falhas HTTP de cota e tempo limite mantêm o tratamento existente.

Os quatro casos de conteúdo vazio da auditoria falharam antes da correção. Os seis casos de IA e as verificações complementares passaram em `test/features/ai_import_export/ai_response_validation_test.dart`. O grupo do Flutter passou com 42 testes, sem problemas de análise. A API aprovou 21 casos de privacidade e IA, incluindo 16 novos. Build Release limpo, 486 testes fora de Integration, 11 testes do comparador e verificadores de arquitetura aprovados. Captura preservada com 86 rotas e 58 operações públicas. Sem chamada ao provedor real.

## 3. Autorização e perfil

O evento do Firebase e o resultado do login compartilham a operação ainda em curso para o mesmo UID e geração. A operação vai da autorização à conferência final do titular do perfil. A conclusão libera novas tentativas e a saída invalida o vínculo. Uma resposta antiga não limpa a operação seguinte. O repositório não guarda o perfil concluído.

Antes da alteração, cinco de sete testes de sessão falharam. A reprodução original mostrou duas chamadas ao perfil para uma autorização. Ao aguardar o início da leitura antes de disparar o evento, repetia-se também a autorização. Nos dois casos corrigidos houve uma chamada interceptada a `/api/auth/me` e uma ao perfil simulado. Um oitavo caso confirmou o descarte de erro ocorrido depois de sair. Sem medição de faturamento.

Os oito casos de `test/features/auth/authorized_profile_test.dart` passaram. O grupo de sessão, rede, administração e composição, incluindo os dois controles de revisão e risco da auditoria, passou com 101 testes. Análise local limpa e inventário zero.
