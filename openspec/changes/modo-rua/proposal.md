# Proposta: Modo rua (app)

As regras do banco, o texto do push e a resposta do widget estão na mudança de mesmo nome em `comprei-no-topo-api`.

## Por quê

Hoje, quem pega o celular desbloqueado do responsável abre o app e vê a carteira inteira. Não há bloqueio local: nem biometria, nem senha, nem tempo de inatividade. O widget e o push ainda mostram dados com o app fechado.

O modo rua fecha essa porta. Em uma rede Wi-Fi que o responsável cadastrou como segura, o app abre como hoje. Fora dela, só abre com a biometria do aparelho.

O estudo de 01/01/2027 comparou o Modo Rua do Nubank, o Modo Protegido do Itaú, o Modo Vigilante do Inter, o Modo Seguro do PicPay e a Proteção de Dispositivo Roubado da Apple. Três padrões se repetem e entram aqui: lugar seguro por Wi-Fi, verificação extra fora dele sem aceitar a senha da tela, e espera para afrouxar a proteção.

## O que muda

1. **Chave "Modo rua" na conta.** Ligada em um aparelho, vale em todos os aparelhos e navegadores da conta.
2. **Redes seguras.** O responsável cadastra a rede em que está, com um apelido. O app reconhece a rede pelo nome e pelo identificador do ponto de acesso. A lista fica na conta, como hash.
3. **Tela de bloqueio.** Fora de uma rede segura, o app mostra só a tela "Você está fora de uma rede segura" e nada da carteira é carregado antes da biometria.
4. **Biometria sem senha de reserva.** Digital ou rosto pelo sistema. A senha, o PIN e o padrão da tela não são aceitos. Sem biometria cadastrada, o app só abre em rede segura.
5. **Validade curta.** O desbloqueio vale enquanto o app está na tela e por até 1 minuto fora dele. Sair de uma rede segura com o app aberto bloqueia na hora.
6. **Espera de 1 hora para afrouxar na rua.** Desligar o modo ou cadastrar uma rede, estando na rua, pede biometria, 1 hora de espera e biometria de novo. Em rede segura não há espera. Ligar o modo e remover uma rede são sempre imediatos.
7. **Web.** O navegador não informa o Wi-Fi, então toda sessão conta como rua: abrir ou recarregar a página pede uma passkey (Touch ID, Windows Hello, digital do celular).
8. **Widget do Android.** Com o modo ligado, mostra sempre a face bloqueada: a marca e "Toque para abrir".
9. **Push.** Com o modo ligado, a notificação traz texto genérico, sem ticker nem preço.
10. **Aba "Segurança" na gaveta Minha conta,** com a chave, as redes, o cadastro da rede atual e a contagem da espera.

## O que não muda

- O Login Gate: a conta Google e `GET /api/auth/me` continuam sendo a entrada. O modo rua é um segundo portão, depois dele.
- A API e o Firestore continuam respondendo a um token válido em qualquer rede. O modo rua é uma barreira no aparelho, não no servidor (ver "Limites" em `design.md`).
- "Valores ocultos" segue como está. Com o app bloqueado, a máscara não aparece porque nada aparece.
- O texto dos avisos dentro do app continua completo.

## Dependências

- `modo-rua` em `comprei-no-topo-api`: regras das coleções novas (Onda 1 de lá) antes da Onda 1 daqui; push e widget (Onda 2 de lá) antes da validação final.
- Pacotes novos no Android: `network_info_plus` (nome e identificador do Wi-Fi) e `permission_handler` na versão 12 (permissão de localização; a 13 exige o Android 37). A biometria usa o `androidx.biometric` por um canal nativo próprio, sem pacote do pub.dev (V-01 do design). Versões fixadas na tarefa 1.1. Entram na tabela de stack de `AGENTS.md`.
- Permissões novas no Android: localização precisa, só com o app em uso, e estado do Wi-Fi.
- Na Web não entra pacote: a passkey usa `package:web`, que já está no projeto.

## Riscos

- **Pedir localização num app de carteira.** O Android só entrega o nome do Wi-Fi com a permissão de localização precisa e a localização ligada. O app explica o motivo antes do pedido do sistema e nunca lê nem guarda coordenada.
- **Ficar de fora.** Localização desligada, permissão negada ou biometria travada viram rua ou bloqueio. A tela de bloqueio diz o motivo e leva ao ajuste do sistema.
- **Faixas e mesh.** Um roteador tem um identificador por faixa e uma rede mesh tem um por ponto. Nos primeiros dias, o app vai pedir biometria em pontos ainda não vistos da própria casa e oferecer incluí-los.
- **Digital nova no aparelho.** Quem sabe a senha da tela cadastra a própria digital nos ajustes do sistema. A tarefa 3.2 trata isso com uma chave do Android que se invalida quando a biometria muda.
- **`MainActivity` muda de base.** O `BiometricPrompt` exige `FlutterFragmentActivity`. A Onda 0 confirmou o widget e o login do Google; o toque em notificação é conferido na tarefa 1.8.
- **Passkey presa ao domínio.** A passkey vale para o domínio em que foi criada. A mudança `login-oauth-dominio-proprio` da API pode trocar o domínio; nesse caso a passkey é recriada.
- **iOS sem barreira.** A chave é da conta, mas o iPhone fica fora desta mudança: com o modo ligado, ele continua abrindo como hoje.

## Medição

Acrescentada em 02/01/2027, depois da regra 8 de `AGENTS.md`. O catálogo `openspec/contracts/analytics-events.json` ainda não está na `main`; os eventos entram nele na tarefa 3.9, e até lá nada é enviado.

| Evento | Quando | Parâmetros |
| :-- | :-- | :-- |
| `street_mode_changed` | O modo é ligado ou desligado na aba Segurança | `enabled` (sim ou não) |
| `street_lock_shown` | A tela de bloqueio aparece | `reason` (um dos motivos de D1) e `platform` |
| `street_unlock_result` | Termina uma tentativa de desbloqueio | `result` (`ok`, `canceled`, `locked` ou `failed`) e `platform` |
| `street_network_requested` | Pedido de cadastrar rede ou incluir ponto | `kind` (`network` ou `point`) |
| `street_network_confirmed` | O pedido é confirmado depois da espera | `kind` |

Nunca sai do aparelho: nome de rede, identificador de ponto de acesso, hash, apelido, número de redes ou de pontos, e-mail e qualquer valor da carteira.

## Fora de escopo

- iOS. Decisão do responsável em 01/01/2027 (P-08). Ler o Wi-Fi no iOS exige a capacidade Access WiFi Information, de conta paga da Apple.
- Proteção contra conta invadida: recusa no servidor, código de autenticador (TOTP), App Check.
- Reconhecer a rede por IP ou por localização geográfica.
- Cifrar o cache local do Firestore e as preferências.
- Verificação da assinatura da passkey no servidor.
