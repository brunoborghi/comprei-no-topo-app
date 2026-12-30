# Telas que conversam

## Por quê

A auditoria de 30/12/2026, em [auditoria.md](auditoria.md), comparou as 109 capturas do catálogo (todas as telas e abas, 1440 e 390 px, tema escuro) sobre a `main` em `de9c309f`. Componentes, cores e tipografia são os mesmos em todo o app. O desencontro está entre as telas:

- **Duas vozes.** A entrada e a Travessia abrem com frases sobre o que a pessoa fez ("4 superados, 2 em travessia."). As telas da carteira abrem com rótulos e números.
- **Onze aberturas diferentes.** Cada tela começa de um jeito. Risco e metas e Extrato não têm frase nem número principal. No Mercado a busca vem antes de tudo.
- **A mesma grandeza com vários nomes.** Topo, patrimônio, renda e independência mudam de nome conforme a tela.
- **A Travessia é uma ilha.** Só dois atalhos levam a ela. No Raio-X, "Em travessia há 3 meses" é texto sem link.

A entrada promete cinco momentos, cada um ligado a uma área. Mercado e Risco e metas não falam do momento que a entrada atribui a eles.

O responsável viu Risco e metas e Proventos nas duas vozes, em maquete, e escolheu a voz da Travessia para o app todo (decisões T-01 a T-06, em [decisoes.md](decisoes.md)).

## O que muda

1. **Frase de abertura em toda tela.** Uma frase calculada pelos dados que a tela já tem, sem IA, na versão seca e na descontraída, que continua valendo com os valores ocultos. Ela aparece sempre, sem depender de "Mostrar leitura dos gráficos".
2. **O número principal fica.** Onde já existe (Visão geral, Meus ativos, Proventos), a frase entra acima dele e ele mantém o destaque (T-02).
3. **Ordem de abertura única:** aviso, abas, frase, número principal e indicadores, busca e filtros, conteúdo.
4. **Caminhos da tela.** Até três links tirados dos dados da própria tela, que levam a outra tela. Os próximos passos da Travessia continuam só nela (T-04).
5. **A maior queda com a linha do topo** em Risco e metas, no desenho da entrada.
6. **Um nome por grandeza** para topo, patrimônio, renda e independência, em `CntTerm`.
7. **Compra em travessia vira link** do Raio-X para a aba Topos.

## O que não muda

- Nenhuma regra de negócio, rota HTTP, schema Firestore ou cálculo financeiro. Nenhuma frase pede dado novo à API: se o dado não está no estado da tela, vale a frase reserva.
- Nenhum token: a frase usa estilos que `CntTextStyles` já tem. Estilo ou medida nova vira pergunta.
- A Travessia, a entrada, Conta, Registro e Administração.
- Títulos de bloco continuam substantivos curtos. A regra passa a dizer que a frase é da abertura da página, e não do bloco.
- A preferência "Mostrar leitura dos gráficos" continua valendo para a frase de cada gráfico.
- Os próximos passos da Travessia: mesma lista, mesma prioridade, só na página dela.

## Impacto

- **Especificações:** `shell-and-design-system`, `portfolio-overview`, `assets-and-custom-curves`, `dividends-and-ledger`, `risk-and-cerrado`, `live-market-and-news-focus`, `explore-fire-and-tax`.
- **Código:** `lib/core/widgets`, `lib/core/utils`, `lib/core/copy`, `lib/app`, e as páginas de `lib/features/**/presentation`. Catálogo em `lib/widgetbook`.
- **Overrides de Categoria A:** preservados. A mudança acrescenta a frase e os caminhos; não remove bloco, gesto nem animação.
- **Contrato:** `design-tokens.json` não muda.
- **Risco aceito (T-03):** Mercado, Panorama e Explorar entram agora. Se a integração da Brapi mudar os campos dessas telas, as frases delas são revistas na mudança da Brapi.
- **Depende de:** nada em aberto. Convive com `cume-movimento`: esta mudança não edita `cnt_page_scaffold.dart`, `cnt_primitives.dart` nem `cnt_table.dart`. Se uma tarefa precisar editar um deles, ela para e vira pergunta.
