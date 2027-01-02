# Roteiro de teste em aparelho: Modo rua

Junta num lugar só o que ficou para o aparelho do responsável: tarefa 1.8 (Onda 1), tarefa A.2.6 da API (push e widget) e tarefa 3.6 (aceite final). O que for observado vai para `validacao.md` (tarefa 3.7).

Ao anotar o resultado, não registrar nome de rede, identificador de ponto, ticker nem valor da carteira. Basta "passou" ou o que apareceu de diferente.

## Antes de começar

- APK da `main` com as Ondas 2 e 3, gerado pelo workflow "Build Android APK". Ele substitui o APK de prova.
- Regras do Firestore publicadas com `pointLabels` (feito em 02/01/2027).
- Um alerta de preço fácil de disparar, para o teste do push.
- O widget da carteira na tela inicial.
- "Casa" abaixo é o Wi-Fi que será cadastrado como rede segura. "Rua" é qualquer outra conexão: dados móveis servem.

## 1. Primeira ativação, em casa

| # | Passo | Esperado |
|---|---|---|
| 1.1 | Abrir o app no Wi-Fi de casa, Minha conta, aba Segurança | Chave do modo rua desligada |
| 1.2 | Ligar a chave | Painel explicando a localização, depois o pedido de permissão do sistema |
| 1.3 | Conceder "durante o uso", dar o apelido da rede e o nome do ponto | Pedido de biometria |
| 1.4 | Confirmar a biometria | Modo ligado, "Você está em:" com o apelido, e a rede na lista |
| 1.5 | Fechar e abrir o app, ainda em casa | Abre direto, sem biometria. É aqui que a chave de segurança nasce (N-01) |

## 2. Na rua

| # | Passo | Esperado |
|---|---|---|
| 2.1 | Com o app aberto em casa, desligar o Wi-Fi | Tela de bloqueio, sem e-mail, apelido de rede nem valor |
| 2.2 | Desbloquear com a digital | App abre e a carteira carrega |
| 2.3 | Sair do app e voltar em menos de 1 minuto | Continua aberto |
| 2.4 | Sair do app e voltar depois de 1 minuto | Tela de bloqueio |
| 2.5 | Fechar o app pelo seletor e abrir de novo | Tela de bloqueio, mesmo em menos de 1 minuto |
| 2.6 | Na tela de biometria, tocar em cancelar | Continua bloqueado, sem aviso de erro |
| 2.7 | Errar a digital cinco vezes, sem cancelar | Aviso de biometria travada (pendência da 1.8) |

## 3. Captura de tela

| # | Passo | Esperado |
|---|---|---|
| 3.1 | Na rua, com o app desbloqueado, capturar a tela | O sistema recusa |
| 3.2 | Na rua, abrir o seletor de apps | Miniatura do app em branco |
| 3.3 | Em casa, capturar a tela | Funciona |

## 4. Afrouxar com espera

| # | Passo | Esperado |
|---|---|---|
| 4.1 | Na rua, desbloqueado, pedir para desligar o modo | Biometria, depois o cartão do pedido com contagem de 1 hora |
| 4.2 | Cancelar o pedido | Cartão some na hora |
| 4.3 | Pedir de novo e esperar 1 hora | Cartão passa a oferecer Confirmar |
| 4.4 | Confirmar com a biometria | Modo desligado. Ligar de novo em seguida |
| 4.5 | Em casa, desligar e ligar o modo | Só biometria, sem espera |

## 5. Pontos de acesso com nome

| # | Passo | Esperado |
|---|---|---|
| 5.1 | Em casa, trocar para a outra faixa do roteador | Tela de bloqueio com o aviso de ponto novo |
| 5.2 | Desbloquear e pedir "Incluir este ponto" | Cartão do pedido, com contagem |
| 5.3 | Depois de 1 hora, confirmar e dar um nome ao ponto | Ponto entra na rede com o nome |
| 5.4 | Abrir "Pontos de acesso" da rede | Dois pontos, com "Você está neste ponto" no atual |
| 5.5 | Renomear um ponto | Nome novo na lista |
| 5.6 | Remover um ponto | Some da lista; nessa faixa, o app volta a bloquear |
| 5.7 | Na rede com um ponto só | Sem Remover no ponto, com a orientação de remover a rede |
| 5.8 | Em outro aparelho da conta, ou no navegador | Mesmas redes e nomes |

## 6. Permissão, localização e "Abrir os ajustes"

| # | Passo | Esperado |
|---|---|---|
| 6.1 | Negar a permissão de localização nos ajustes e abrir o app | Bloqueio com o motivo da permissão e "Abrir os ajustes" |
| 6.2 | Tocar em "Abrir os ajustes", conceder e voltar | Ajustes do app abrem; na volta, o estado é lido de novo |
| 6.3 | Desligar a localização do aparelho e abrir o app | Bloqueio com o motivo da localização; o botão abre os ajustes de localização |

## 7. Biometria que muda

| # | Passo | Esperado |
|---|---|---|
| 7.1 | Cadastrar uma digital nova no sistema e abrir o app na rua | Bloqueado, com o aviso de biometria alterada, sem opção de confirmar |
| 7.2 | Em casa, aba Segurança | "Confirmar nova biometria" |
| 7.3 | Cancelar a confirmação | Aviso continua (N-05) |
| 7.4 | Confirmar, e depois desbloquear na rua | Abre normalmente |
| 7.5 | Se possível: retirar o bloqueio de tela, recriá-lo com uma digital e abrir na rua | Bloqueado, como em 7.1 (N-02) |
| 7.6 | Se possível: apagar todas as digitais e abrir na rua | Bloqueio por falta de biometria; o botão abre o cadastro do sistema (pendência da 1.8) |

## 8. Push e widget (tarefa A.2.6 da API)

A API guarda o estado do modo por até 5 minutos: esperar esse tempo depois de ligar ou desligar.

| # | Passo | Esperado |
|---|---|---|
| 8.1 | Com o modo ligado, disparar o alerta de teste | Notificação "Um alerta seu disparou" e "Abra o app para ver.", sem ticker |
| 8.2 | Tocar na notificação | App abre na tela de bloqueio, se na rua; depois do desbloqueio, os avisos (pendência da 1.8) |
| 8.3 | Olhar o widget com o modo ligado | Face bloqueada, sem números |
| 8.4 | Desligar o modo e esperar a atualização | Widget volta ao retrato; notificação volta ao texto completo |

## 9. Web

| # | Passo | Esperado |
|---|---|---|
| 9.1 | Chrome do computador, com o modo ligado na conta | Tela de bloqueio pedindo a passkey deste navegador |
| 9.2 | Criar a passkey e entrar | App abre; a aba Segurança mostra a passkey e o aviso de que ela aceita o PIN do aparelho |
| 9.3 | Recarregar a página | Tela de bloqueio de novo |
| 9.4 | Remover a passkey deste navegador | Volta a pedir a criação |
| 9.5 | Repetir 9.1 a 9.3 no Chrome do celular | Mesmo comportamento |

## 10. iPhone

Fora desta mudança. Com o modo ligado na conta, o app no iPhone abre sem bloqueio, e a aba Segurança informa isso.
