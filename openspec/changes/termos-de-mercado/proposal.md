# Termos de mercado e telas menos textuais

## Por quê

Na comparação com outros apps de investimento, o responsável achou o app muito textual e com termos incomuns. Duas causas:

1. O vocabulário único (`lib/core/copy/cnt_terms.dart`) usa descrições leigas como rótulo ("Rendimento em 12 meses", "Oscilação anual", "Reação à bolsa") e guarda o termo de mercado só na ajuda (`technical`). Quem vem de outro app procura DY, P/L, Volatilidade e não encontra.
2. A mudança `ds-cume` acrescentou texto corrido: frase de leitura visível em cada gráfico, títulos de bloco em forma de pergunta ("Quanto custa", "Quanto paga"), nomes próprios (lente "Negócio", "Bancada") e tom descontraído ligado por padrão.

## O que muda (decisão do responsável em 28/12/2026: as quatro recomendações)

1. **Termo de mercado como rótulo.** O rótulo de cada indicador passa a ser o termo ou a sigla de mercado; a descrição leiga vai para a ajuda do termo, que já existe.
2. **Títulos de bloco diretos.** Substantivos curtos no lugar de perguntas e frases.
3. **Frase de leitura fora da tela por padrão.** Continua no rótulo de acessibilidade do gráfico (leitor de tela) e volta à tela por uma preferência em Conta, desligada por padrão.
4. **Lentes e bancada com nomes reconhecíveis.** "Técnica" e "Fundamentalista"; "Tabela".

Junto: o tom descontraído passa a vir desligado por padrão (a preferência continua em Conta).

## O que não muda

Cálculo, contrato HTTP, schema, rotas, tokens visuais, desenho dos gráficos, valores gravados das preferências (`price`/`business`, chave da bancada), rota `/noticias` e demais rotas, a regra dos valores ocultos, o texto da ajuda (`help`, `calculation`).

## Impacto

Rótulos em todas as áreas, testes que procuram texto, imagens de referência (geradas no Linux do CI: ver `design.md`), especificações `shell-and-design-system`, `portfolio-overview`, `assets-and-custom-curves`, e a mudança aberta `ux-experiencia-clara` (requisito "Vocabulário único de indicadores").
