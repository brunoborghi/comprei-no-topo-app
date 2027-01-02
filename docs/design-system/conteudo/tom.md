# Tom

Para quem escreve um texto do app. Ao fim, você sabe como ele soa e onde cabe humor.

## O tom padrão

Claro e direto. O app diz o que aconteceu, com o número, e para. Ele trata de dinheiro: não comemora, não assusta e não dá conselho.

| Em vez de | Escreva |
|---|---|
| Parabéns! Você bateu um recorde! | Novo topo. |
| Cuidado: sua carteira despencou | 2,7% abaixo do topo, há 61 dias. |
| Você deveria diversificar mais | Ações BR é a maior classe, com 43,5% da carteira. |
| Erro 503 no servidor | O serviço está indisponível agora. Tente em alguns minutos. |

O texto nunca recomenda compra nem venda. Isso vale também para o que a IA escreve.

## O tom descontraído

O nome do produto é uma piada de investidor, e alguns textos podem entrar nela. A pessoa liga **Tom descontraído** em Minha conta. Vem desligado, e a escolha vale só naquele aparelho.

Os textos com duas versões estão em [cnt_voice.dart](../../../lib/core/copy/cnt_voice.dart):

| Momento | Seco, o padrão | Descontraído |
|---|---|---|
| Novo topo | Novo topo. | Novo topo. Desta vez ele é seu. |
| Carteira vazia | Sua carteira começa aqui. | Sua carteira começa aqui. O topo vem depois. |
| Primeiro provento | Primeiro provento recebido | O primeiro pingou. Guarde o comprovante |
| Nenhum aviso | Nenhum aviso. | Nenhum aviso. Aproveite o silêncio. |

## Regras do humor

- **O humor é tempero.** A versão seca vem primeiro e se basta. Sem ela, não há descontraída.
- **A informação não muda.** Se a piada esconde o número, a piada sai.
- **A provocação é leve.** Ela brinca com a situação e nunca faz graça de um prejuízo.
- **Nenhuma versão cita valor em dinheiro.** As duas funcionam com os valores ocultos.
- **Não há humor** em erro, confirmação, imposto, segurança nem em ação sem volta.
- **Marco lembra, não festeja.** Sem confete nem janela por cima. Ele premia um hábito, e nunca um resultado.

Alguns textos têm uma versão só, de propósito: a meta de independência alcançada e a página não encontrada, por exemplo.

## Criar um texto com duas versões

Acrescente-o a `CntVoiceCopy` e leia com `CntVoice.of(context)`. Não escreva a condição na tela. Fora desse arquivo, o tom é o seco.

Conferido em 2027-01-02.
