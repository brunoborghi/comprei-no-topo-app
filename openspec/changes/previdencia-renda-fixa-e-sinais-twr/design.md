# Decisões

## D1. O contrato muda na Onda 1, não na proposta

`openapi.yaml`, `firestore-contract.json`, `campos.csv`, `contratos.csv` e o verificador mudam juntos. O teste de `tool/contracts/check.test.cjs` que hoje exige as três rotas de extrato como "lacuna YAML app" passa a exigir o contrato descrito. A captura e o SHA-256 não mudam.

## D2. Amortização na leitura local

`TransactionType.amortizacao`, grupo `Evento corporativo`. Na avaliação local, custo e saldo caem pelo mesmo valor, sem passar de zero; o resultado em reais fica igual enquanto a amortização não passa do custo. Não altera a quantidade usada nos proventos. A API é a autoridade; a conta local só vale para a demonstração.

Na importação por arquivo, a linha de renda fixa com valor aparece como nova, sem decisão tomada: a pessoa escolhe importar ou ignorar, e o motivo avisa que um contrato sem amortização recusa o lote inteiro. O app não escolhe sozinho porque ainda não lê `payments`. Nas outras classes, ou sem valor, a linha é conflito e segue `ignore` mesmo se alguém a marcar. Repetida, aparece como duplicada. A recusa da API tem texto próprio, em vez de "os dados mudaram". O tipo não entra no formulário de lançamento até a Onda 3.

## D3. Produto

`CustomProductEntity` ganha `iof` (`bool?`), `maturity` (`String?`, `aaaa-mm-dd`), `liquidity` (`String?`) e `payments` (`String?`). Guardar texto preserva um valor que o app não conhece. O envio inclui cada campo só quando não é nulo: sem eles, o pedido fica idêntico ao atual.

## D4. Extrato

- O PDF vai cru, com `Content-Type: application/pdf`. Fica em memória, nunca em cache, log ou preferência.
- A prévia guarda a revisão do livro. A gravação usa essa revisão e uma chave nova. Resposta perdida: repetir com a mesma chave e o mesmo arquivo.
- `writable: false` desliga a gravação e lista os avisos por mês. O app nunca grava "o que der".
- Só com `legacy_rows` o app oferece migrar. A migração exige nova prévia com `mode=migrate` e confirmação que mostre quantos lançamentos saem, o total retirado e o total aportado.
- `units` e `balanceBrl` só aparecem como valor se houver ao menos um mês `ok`; senão, "Indisponível".
- Resposta só com `receipt` é sucesso: recarregar a carteira, sem esperar `preview`.
- Reverter exige o identificador da migração. Até a API listar migrações, o app o guarda por titular nas preferências, sem valor financeiro. Sem ele, a reversão não é oferecida.
- Valores em reais e cotas seguem a máscara de valores ocultos.

## D5. Textos

| Código | Texto |
|---|---|
| `contract_curve` | Rendimento pela curva do contrato |
| `curve_conflict` | Contratos divergentes na mesma posição |
| `curve_excess_redemption` | Resgate acima do saldo da curva |
| `estimated_ipca` | IPCA estimado |
| `monthly_quote` | Cota mensal do plano |

Até a Onda 2, os cinco aparecem como "Outros dados do cálculo". `monthly_quote` aparece sem número. `bank_statement` já tem texto.

`rdb_curve`, `rdb_gross_cdi` e `rdb_excess_redemption` mantêm o texto atual.

`pricingLabel`: `plan_quote` vira "Cota do plano", `bank_statement` vira "Saldo do extrato do banco" e `missing_quote` vira "Cota do plano ausente". Hoje os três caem em "Última cotação". `plan_quote` deixa de contar como cotação de mercado em `pricedByQuote` e `canSuggestQuote`, para o app não sugerir preço em lançamento que a API recusa.

## D6. Nomes neutros

O app lê o nome neutro quando ele vem e o antigo quando não vem, com o mesmo resultado. Os dois valores de `scope` são aceitos. Nas chaves de `estimates` e `blockers` vale a chave recebida: `neutralSignals` não gera uma segunda contagem.

## D7. Aviso de liquidez

`liquidityNotices` é informativo e só vale para a leitura que o trouxe. Não entra no backup nem impede venda. Texto por motivo: `maturity`, "Resgate só no vencimento, em {data}"; `grace_period`, "Resgate a partir de {data}". Outro motivo mostra só a data.

## D8. 403 e 503

O interceptor já encerra a sessão com `ACCESS_REVOKED` em qualquer rota e só repete `GET`. Os dois `503` caem em "serviço indisponível" e mantêm a sessão. Na gravação, `503` continua incerto: a tentativa é resolvida pela mesma chave antes de outra.

# Dúvidas de contrato

Para decidir com a API antes da onda indicada.

1. **Captura incompleta (Onda 1).** Vale também para `payment` do relatório fiscal. Não mostra o corpo PDF, `source`, `mode`, os cabeçalhos, `401`, `403`, `410`, `503`, o `409` da prévia, nem o `400` e o `409` da reversão. A API pode declarar isso?
2. **Duas formas de `409` na importação (Onda 1).** `StatementImportResult` ou `{code, error}`. A captura só mostra a primeira. E a repetição devolve só `{receipt}`, embora `ok` e `preview` sejam obrigatórios no esquema.
3. **Listar migrações (Onda 4).** Sem uma rota de leitura, quem troca de aparelho não consegue reverter. O recibo expira em 7 dias e a cópia não. Qual é o prazo pretendido para reverter?
4. **Zero no lugar de nulo (Onda 4).** `units` e `balanceBrl` vêm 0 sem mês conciliado, e `balanceBrl` da posição vem 0 com `missing_quote`. Podem vir nulos?
5. **Status do contrato inválido (Onda 3).** Vencimento, liquidez ou pagamento inválido devolve `409`, o mesmo de revisão alterada. Só o texto distingue. Não deveria ser `400`?
6. **Valores sem enum (Onda 1).** `payments`, `liquidity`, `type`, `pricing.method`, `pricing.reason`, `profitabilityMethod` e os códigos de aviso são texto livre na captura. E `POST /transactions` consta como `200`, mas o código devolve `201`.
7. **Regime padrão (Onda 3).** O formulário envia `Regressivo` por padrão. Agora que a API lê o campo, ele se sobrepõe à isenção inferida pelo nome em LCI e LCA? O app deve mandar vazio até a pessoa escolher?
8. **`monthly_quote` não é contagem (Onda 2).** Os demais contam posição × dia. O mapa deve misturar as duas unidades?
9. **Origem da contribuição (Onda 4).** Só existe em `notes`. O app não deve extrair dado de texto livre. Haverá um campo?
10. **IR da amortização: respondida.** A API estima IR e IOF do que passa do principal. Fica a ressalva dela: a ordem "principal primeiro" é interpretação, e juros lançados pelo líquido distorcem a estimativa. A tela deve dizer isso?
11. **Recusa sem código próprio (Onda 2).** Amortização indevida devolve `portfolio_conflict`, o mesmo código de revisão alterada, e só o texto distingue. O app compara a frase inteira. Pode haver um `code` próprio e o número da linha em campo?
12. **`503` sem código (Onda 2).** Disputa, pausa de gravação e banco indisponível vêm como `{error}`, sem `code`. O app não consegue dizer qual foi. Pode haver um?
13. **Saída dos nomes com `rdb` (Onda 2).** Depende do app. Qual versão mínima libera a retirada?
14. **`reason` do aviso de liquidez (Onda 1).** Sem enum na captura, e `redeemableFrom` sem `format: date`. Pode declarar?
