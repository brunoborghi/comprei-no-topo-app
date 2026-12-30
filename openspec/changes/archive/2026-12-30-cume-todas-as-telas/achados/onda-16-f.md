# Achados da onda 16, frente F (textos)

30/12/2026. Fecha V-01 e V-02 no núcleo, na Visão geral e na Independência, e "neste aparelho" em Arquivos.

## O que mudou

| Decisão | Antes | Depois | Onde |
| :--- | :--- | :--- | :--- |
| V-01 | "Previsto", "Anunciado" | "A receber" | Gráficos mensal e anual, selo, escada, mapa e faixa de meses, na legenda, na tabela e na leitura falada |
| V-01 | "Previsto para setembro" | "A receber em setembro" | Frase da faixa de meses |
| V-01 | "* Ainda há previsto" | "* Ainda há a receber" | Mapa anual |
| V-01 | "Já anunciados" | "A receber" | Visão geral, sob "Proventos a receber" |
| V-01 | "Total anunciado a receber" e "Total anunciado · dados parciais" | "Total a receber" e "Total a receber · dados parciais" | Visão geral, "Próximos proventos" |
| V-01 | "Anunciado a receber" | "A receber" | Independência |
| V-01 | "Anunciados não entram no saldo inicial." | "Proventos a receber não entram no saldo inicial." | Independência |
| V-01 | "Os valores anunciados são separados dos recebidos." | "Os valores a receber são separados dos recebidos." | Independência, detalhes |
| V-02 | "Distância da meta por classe" e "Diferença" | "Desvio da meta por classe" e "Desvio" | `CntDriftChart` |
| R-03 | "neste dispositivo", "do dispositivo" | "neste aparelho", "do aparelho" | Arquivos |

O fechamento do mês, na Travessia, usa o título padrão de `CntDriftChart`: a leitura falada dele mudou junto. Risco e metas e a Visão geral já passavam o título certo.

## Escolhas sem decisão escrita

- **Soma com estimativa.** `CntStackedDividendsChart` ainda diz "Previsto" quando a barra soma o que falta receber e uma estimativa, com "A receber" e "Estimado" separados no detalhe. Nenhuma tela do app passa estimativa hoje: só o catálogo mostra esse caso.
- **"A receber" repetido na Visão geral.** A legenda do indicador ficou igual ao nome dele, "Proventos a receber". Tirar a legenda parece melhor, mas muda o desenho da faixa.
- **`CntStatus.announced`.** Tem agora o mesmo texto e o mesmo desenho de `expected`, e nenhuma tela o usa. O catálogo mostra os dois selos iguais. Pode sair.
- **Especificação.** Não havia requisito de V-02 nesta mudança. Entrou um, em `risk-and-cerrado`. O nome "A receber" em todo o app entrou como requisito próprio em `dividends-and-ledger`: dentro de "Recebido do ano" o texto passava do limite de `openspec validate --strict`.

## O que não mudou

- "anunciado" como verbo, que diz o que a empresa fez: a ajuda de "Proventos a receber" e a pendência "Proventos sem data de pagamento".
- "previsto" com outro sentido: impostos previstos na Independência, direitos e pagamento previstos no Imposto, ano previsto no Focus.
- Nomes de campo, enum, chave da API, chave de filtro e comentários.
- `portfolio-user-experience` segue com "recebido, anunciado e estimado" em dois requisitos, como a frente B anotou.
