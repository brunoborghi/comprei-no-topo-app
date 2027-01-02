# Sessão e dados

Para quem lê ou grava qualquer dado da pessoa. Ao fim, você sabe como a sessão começa e termina, onde cada dado mora e como uma escrita se protege de repetição e de conflito.

## Da entrada à carteira

```mermaid
sequenceDiagram
  actor P as Pessoa
  participant A as App
  participant F as Firebase Auth
  participant S as API
  participant N as Banco nomeado
  P->>A: Entrar com Google
  A->>F: Login
  F-->>A: Conta e token
  A->>A: Abre uma geração de sessão
  A->>S: GET /api/auth/me
  alt Conta na lista e mesmo titular
    S-->>A: 200
    A->>N: Lê ou cria o perfil
    A->>A: Modo rua, se estiver ligado
    A->>S: Lê a carteira
  else Fora da lista
    S-->>A: 403
    A->>P: Acesso restrito
  end
```

Nenhuma leitura privada acontece antes do `200`. Não há modo visitante ([ADR 0004](../decisoes/0004-login-obrigatorio-com-lista.md)). O código está em [auth_repository_impl.dart](../../lib/features/auth/data/repositories/auth_repository_impl.dart) e [auth_login_gate.dart](../../lib/features/auth/presentation/widgets/auth_login_gate.dart).

## A geração da sessão

Cada entrada abre uma geração nova, em [session_access.dart](../../lib/core/network/session_access.dart). Sair ou trocar de conta a invalida e cancela os pedidos em curso. O cliente HTTP confere titular e geração antes de enviar e de novo ao receber. Uma resposta atrasada da conta anterior é descartada.

| Resposta da API | O que o app faz |
|---|---|
| `401` | Renova o token e repete uma vez. Se voltar `401`, encerra a sessão |
| `403` de conta fora da lista, e-mail não verificado ou acesso revogado | Encerra a sessão |
| Outro `403` | Mantém a sessão: é permissão daquela ação |
| Falha passageira numa leitura | Repete até duas vezes. Escrita nunca é repetida sozinha |

Pedido a uma origem diferente da API configurada é recusado, para o token não sair.

## Onde cada dado mora

| Dado | Lugar | Quem acessa |
|---|---|---|
| Lançamentos, posições, produtos, ajustes e metas | Banco da API | Só por rota |
| Textos gerados por IA e teses | Banco da API | Só por rota |
| Perfil, preferências, organização das telas, escolhas da Travessia, notas do Cerrado | Banco nomeado, em `users/{uid}` | App, pelo SDK |
| Alertas, avisos e aparelhos | Banco nomeado, sob o titular | App e API |
| Modo rua e redes de confiança | Banco nomeado, sob o titular | App; a API lê o estado |
| Tema, máscara, tamanho de página e afins | Preferências do aparelho | App |
| Recibo de uma escrita ainda sem confirmação | Preferências do aparelho, numa chave por titular | App |

## Cache

- **Banco nomeado:** a cópia local do SDK fica ligada. A Travessia, as notas do Cerrado e o modo rua pedem a leitura ao servidor, porque uma cópia velha mudaria o que a pessoa vê.
- **Organização das telas:** uma cópia por titular no aparelho, para a tela abrir na ordem certa antes da rede.
- **Logos:** só em memória, por geração da sessão.
- **Livro financeiro:** vem da API a cada sessão. Dados privados de versões antigas do app são apagados das preferências ao iniciar.

## Escrita com revisão

A carteira tem uma revisão. Uma escrita diz sobre qual revisão foi feita e leva uma chave de idempotência. A API recusa a que partiu de uma revisão vencida e reconhece a repetida.

```mermaid
sequenceDiagram
  participant T as Tela
  participant O as Operações da carteira
  participant S as API
  T->>O: Registrar
  O->>O: Entra na fila do titular
  O->>O: Guarda o recibo pendente, sem o conteúdo
  O->>S: Chave de idempotência e revisão esperada
  alt Resposta chegou
    S-->>O: Recibo e revisão nova
    O->>O: Confere o recibo e apaga o pendente
    O-->>T: Confirmado
  else Rede caiu
    O->>S: Na retomada, consulta a chave
    S-->>O: Já feito, ou nunca chegou
  end
```

- Há uma escrita financeira por vez em cada conta. A tela e o importador usam a mesma fila.
- Na Web, uma trava do navegador vale para todas as abas. Sem Web Locks, a fila é por aba, e a API continua barrando o conflito.
- As metas têm revisão própria, enviada em `If-Match`.
- A importação vai em lotes de até 400 linhas, cada um com o seu recibo.

Código: [portfolio_operations.dart](../../lib/features/portfolio/data/datasources/portfolio_operations.dart) e [portfolio_lock.dart](../../lib/features/portfolio/data/datasources/portfolio_lock.dart). A validação está em [Autoridade financeira](autoridade-financeira.md); a frequência das leituras, em [Leituras da carteira](leituras-da-carteira.md).

Conferido em 2027-01-02.
