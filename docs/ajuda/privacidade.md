# Privacidade

Para quem usa o app e quer saber o que fica escondido na tela, o que sai do aparelho e como desligar.

## Ocultar valores

O botão fica no alto da tela e também em **Minha conta**, aba Preferências.

| Fica coberto | Continua à vista |
|---|---|
| Dinheiro: saldo, custo, resultado em reais, proventos | Percentuais, como peso na carteira e rentabilidade |
| Quantidade de ações e cotas | Códigos, nomes e datas |
| O percentual do [Magic Number](como-calculamos/magic-number.md) | Cotações e dados de mercado |

O percentual do Magic Number é a exceção entre os percentuais. O número de cotas necessárias é público, e o percentual diria quantas você tem.

Duas telas cobrem um pouco mais, por regra: [Independência financeira](telas/independencia-financeira.md) esconde também o prazo e a data de chegada, e o mapa de [Proventos](telas/proventos.md) esconde a intensidade das cores.

Ocultar vale para a tela. Um arquivo exportado leva os valores, mesmo com eles ocultos.

## Medição de uso

O app publicado envia ao Google Analytics dados de uso, para saber o que funciona e o que falha.

| Envia | Nunca envia |
|---|---|
| As telas e os recursos que você usa | Valor em dinheiro, quantidade ou preço |
| Os ativos que você registra e consulta, pelo código e pela classe | Peso de uma posição ou rentabilidade |
| Relatórios de erro, com o tipo da falha | Texto que você digita ou mensagem de erro |
| Preferências, como tema e visão, e o número de posições em faixas, como "6 a 20" | Endereço da página, e-mail ou nome |
| Um código interno da sua conta, depois do login | |

**Para desligar:** abra **Minha conta**, aba **Preferências**, e desligue **Ajudar a melhorar o app**. A escolha vale para a conta.

## O que a IA recebe

| Recurso | O que vai |
|---|---|
| Carta e explicações da Bússola | Códigos de mercado, percentuais, datas e contagens |
| Resumo do dia | Até 12 códigos de ativos, o peso de cada classe, manchetes, projeções do Focus e um resumo da Travessia |
| Tese de um ativo | A frase que você escreveu e dados públicos do ativo |
| Importação de planilha desconhecida | Até 40 títulos de coluna e o número de linhas de até 8 abas, sem os valores |

Valores em reais, quantidades e saldos não vão. A tese é o único texto seu enviado, e a tela avisa antes de gravar. Todo texto da IA traz **Gerado por IA** e pode ter erro.

## Arquivos

- Planilhas e cópias do app são lidas no seu aparelho.
- O PDF do extrato de previdência vai ao servidor só para a leitura. Ele não fica guardado.
- Arquivos exportados não têm senha. Guarde-os em lugar seguro.

## Quem vê a carteira

A entrada é pela conta Google, por convite. Cada conta vê só a própria carteira.

## Modo rua

Fora de uma rede Wi-Fi que você cadastrou, o app só abre com biometria. Ligue em **Minha conta**, aba **Segurança**.

- Funciona no Android. No navegador, o app pede a passkey em toda abertura. No iPhone, ainda não funciona.
- Cadastrar uma rede, incluir um ponto de acesso ou desligar o modo leva 1 hora de espera, seguida de confirmação.
- O Android exige a permissão de localização para informar o nome do Wi-Fi. O app lê só o Wi-Fi conectado e não guarda onde você está. O nome da rede não sai do aparelho.

Conferido em 2027-01-02.
