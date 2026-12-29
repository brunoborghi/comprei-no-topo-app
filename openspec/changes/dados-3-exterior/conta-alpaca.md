# Conta gratuita da Alpaca

Quem cria a conta é o titular: ela pede o seu e-mail e o aceite dos termos. Conta **só de papel** (Paper Only), sem dinheiro, sem corretora e sem documento.

## Passo a passo

1. Abra <https://app.alpaca.markets/signup>. Informe e-mail e uma senha nova, só deste serviço.
2. Confirme o e-mail pelo link recebido. Você cai no painel de papel.
3. Se o site oferecer abrir conta real ("Open Live Account"), **não continue**. É ali que pedem CPF, documento e endereço, e não precisamos disso.
4. Ative a verificação em duas etapas nas configurações de segurança.
5. No alto à esquerda, confira que a conta escolhida é "Paper".
6. Na tela inicial, no painel "API Keys", gere a chave. Aparecem dois valores: Key ID e Secret Key. **O segredo só aparece uma vez.** Guarde os dois no seu gerenciador de senhas.
7. Não assine o Algo Trader Plus (US$ 99 por mês). O Basic é o padrão e custa zero.

Os nomes dos botões podem mudar. Se algo pedir cartão, documento ou depósito, pare.

## Teste

No seu computador, com Node 22, na raiz do app. Não cole a chave em chat, commit ou PR.

PowerShell:

```powershell
$env:APCA_API_KEY_ID = Read-Host 'Key ID'
$env:APCA_API_SECRET_KEY = Read-Host 'Secret Key' -MaskInput
node openspec/changes/dados-3-exterior/sondas/alpaca.mjs
Remove-Item Env:APCA_API_KEY_ID, Env:APCA_API_SECRET_KEY
```

`-MaskInput` exige PowerShell 7. Bash:

```bash
read -r -p 'Key ID: ' APCA_API_KEY_ID; read -r -s -p 'Secret Key: ' APCA_API_SECRET_KEY; echo
export APCA_API_KEY_ID APCA_API_SECRET_KEY
node openspec/changes/dados-3-exterior/sondas/alpaca.mjs
unset APCA_API_KEY_ID APCA_API_SECRET_KEY
```

A última linha diz SIM ou NÃO. A saída não traz preço nem chave: pode ser colada em `evidencias.md`.

| Resultado | O que fazer |
|---|---|
| SIM | A onda 3 segue com a conferência (D3.1) |
| NÃO, só IEX liberada | A Alpaca não serve para fechamento. Pular D3.1 e manter a chave sem uso ou apagá-la |
| Recusado (401) | Chave copiada errada ou gerada em outra conta |

## O que a conta permite

O [contrato de dados](https://files.alpaca.markets/disclosures/library/Alpaca+-+Market+Data+-+Master+Services+Agreement.pdf), nas cláusulas 6(b) e 9:

- pessoa física: uso pessoal e não comercial;
- não repassar os dados a terceiros, nem derivados;
- não entregar os dados a ferramenta de IA que os guarde ou treine com eles;
- encerrada a conta, apagar as cópias em cinco dias úteis.

O app tem mais de uma conta autorizada e usa o Gemini. Por isso o dado da Alpaca **não vai para a tela, para as coleções compartilhadas nem para o contexto da IA**. Isto é leitura do contrato, não parecer jurídico.
