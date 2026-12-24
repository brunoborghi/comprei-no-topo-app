# Estados da tentativa e recuperação

```mermaid
stateDiagram-v2
    [*] --> Preparada: grava referência local por titular
    Preparada --> Enviada: POST ou DELETE com chave
    Enviada --> Rejeitada: rejeição definitiva
    Enviada --> Incerta: resposta perdida ou falha de transporte
    Enviada --> Confirmada: recibo recebido
    Incerta --> Consultando: atualização ou reinício da mesma conta
    Consultando --> Incerta: falha ou 404 não reconhecido
    Consultando --> Confirmada: recibo confirmado
    Consultando --> Encerrando: 404 operation_not_found
    Encerrando --> Cancelada: cancelamento venceu a disputa
    Encerrando --> Confirmada: commit venceu a disputa
    Encerrando --> Incerta: falha de comunicação
    Consultando --> Expirada: 410
    Confirmada --> AguardandoCarteira: consultar projeção
    AguardandoCarteira --> AguardandoCarteira: GET falhou ou revisão anterior
    AguardandoCarteira --> Atualizada: ID e revisão conferidos
    AguardandoCarteira --> Superada: revisão posterior alterou a posição
    Cancelada --> RevisaoManual: conferir extrato
    Expirada --> RevisaoManual: conferir extrato
    RevisaoManual --> [*]: leitura concluída
    Rejeitada --> [*]
    Superada --> [*]
    Atualizada --> [*]
```

## Invariantes do Flutter

1. Antes do envio, persistir apenas operationId e action no SharedPreferences da conta. Depois da confirmação, acrescentar transactionId e revision. Nenhum rascunho, preço, ativo ou valor é necessário para a consulta.
2. Enquanto a referência estiver pendente, bloquear outra gravação pelo mesmo cliente nessa conta. Uma leitura da conta B não consome a referência de A. A troca de sessão não transfere o recibo.
3. A recuperação não refaz o POST ou DELETE financeiro. O interceptor mantém a renovação de autenticação da requisição original com a mesma chave e identidade. O GET de estado desativa a repetição automática. Só o 404 tipado autoriza a tentativa de cancelamento. Um 404 genérico durante rollback continua inconclusivo.
4. Um recibo já salvo permite ir direto ao GET da carteira. Manter a referência durante falha de leitura ou projeção atrasada. Se a operação se tornou conhecida e a carteira foi conferida, liberar a referência. Uma nova intenção legítima recebe outra chave.
5. O primeiro Raio-X depende de identidade, tentativa e posição positiva da mesma classe e código. A confirmação sem carteira atualizada não abre a posição. Após reiniciar, recuperar pelo extrato sem reproduzir navegação ou submissão anterior.

SharedPreferences depende da persistência do dispositivo. Remoção de dados locais, perfis de navegador distintos e concorrência entre abas podem impedir a recuperação pelo cliente. O servidor continua protegendo cada chave já utilizada. Não existe fila de reenvio de dados financeiros.
