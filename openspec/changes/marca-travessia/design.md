# Desenho e movimento

## Geometria, em grade de 64

| Ponto | x | y |
| :--- | ---: | ---: |
| Início | 8,17 | 51 |
| Topo antigo, com o alfinete | 22,5 | 29,5 |
| Vale | 33,5 | 46 |
| Novo topo | 55,5 | 13 |

A linha cruza de novo o nível do topo antigo em x = 44,5. O tracejado do nível abre um vão nesse cruzamento.

## Pesos

| Peso | Tamanho | Traço | Raio do alfinete | Nível | Hachura |
| :--- | :--- | ---: | ---: | :--- | :--- |
| Micro | abaixo de 22 | 5,2 | 6,4 | não | não |
| Pequeno | 22 a 27 | 4,5 | 5,6 | não | não |
| Padrão | 28 a 95 | 4,0 | 5,2 | sim | não |
| Vitrine | 96 ou mais | 3,0 | 4,7 | sim | sim |

## Linha do tempo, em quadros (30 fps, 1200 ms)

| Elemento | Quadros | Observação |
| :--- | :--- | :--- |
| Linha, subida | 0 a 8 | até o topo |
| Alfinete | 7 a 14 | cresce até 118% e assenta |
| Nível do topo | 10 a 16 | aparece |
| Linha, queda | 12 a 18 | depois de esperar a compra |
| Hachura do vale | 18 a 26 | só na vitrine |
| Linha, retomada | 20 a 31 | depois de esperar no vale |
| Saída | 31 a 36 | só em repetição |

A curva de cada trecho é a mesma de antes, `Cubic(.32, 0, .35, 1)`.

## Assinatura com o nome

Na assinatura horizontal, o nível do topo corre na altura-x da Bricolage Grotesque, o vale pousa na linha de base e o início desce até a descendente. Isso ainda não está no app: hoje o nome ao lado da marca é um `Text` alinhado ao centro.
