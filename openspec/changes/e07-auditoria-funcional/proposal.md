# E07 · Corrigir as três falhas da auditoria

Escopo local de 27/12/2026. Sem mudança de contrato público, interface, elegibilidade da B3 ou política de acesso.

1. Ao trocar ou fechar o ativo, cancelar a consulta da CVM. Mostrar apenas o resultado da seleção atual, mesmo em A → B → A, erro e ausência.
2. Distinguir conteúdo de IA inválido de resposta válida e de dados insuficientes explícitos. Conferir a fronteira com o provedor e o cliente.
3. Compartilhar a autorização e a resolução pendente de perfil apenas para a mesma conta e geração. Voltar a verificar após erro ou troca de sessão.

O aceite deste recorte exige testes de regressão das três falhas e repetição das verificações conjuntas. As demais pendências funcionais da E07 e a adoção da E06 seguem separadas.

## 1. Raio-X e CVM

A seleção passou a emitir eventos para `CvmFinancialsBloc`. O BLoC substitui a assinatura anterior e a camada de dados cancela o transporte. Um ticker fora da B3 encerra a consulta. A seção esconde o dado da seleção anterior já no primeiro quadro. A resposta de outro ticker é recusada com falha tipada. A consulta usada pela comparação em Explorar permanece independente.

Na versão anterior, seis dos sete testes de widget falharam. Passaram agora os sete e a reprodução isolada no BLoC em `test/features/assets/cvm_financials_race_test.dart`. Cobrem sucesso, ausência e erro tardios, A → B → A, saída da B3, fechamento e divergência de ticker. O grupo de Ativos, Mercado, comparação e DI passou com 92 testes. Análise dos arquivos limpa e inventário zero. A DI gerada contém a nova fábrica e os dois registros de mercado, apesar dos avisos anteriores do gerador.
