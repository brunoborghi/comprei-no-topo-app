# Proposta: Recargas e configuração pela plataforma (app)

## Por quê

A API passou a usar a BRAPI Pro, com cota mensal. O levantamento de 31/12/2026 (`levantamento.md`) mostrou que o app pede dados de mercado mais vezes do que eles mudam, que repete pedidos entre telas e que nenhum intervalo pode ser ajustado sem publicar o app. A tela `/admin` só mostra o estado da API.

Estado de hoje no app:

- Cotações da carteira a cada 15 s na Visão geral e no Mercado. A API guarda a cotação da B3 por 120 s e a fonte muda a cada 5 minutos.
- O relógio de pregão só escreve "dia" ou "fech." na tela. A recarga continua à noite e no fim de semana.
- O relógio trata `^BVSP` com o horário de Nova York, e Nova York com UTC-5 fixo.
- A carteira é pedida em lotes de 25, que a API transforma em duas requisições à BRAPI cada.
- A faixa de índices pede de novo os quatro índices que o pulso da carteira já trouxe.
- O Panorama dispara todas as leituras ao abrir, seja qual for a aba.
- Notícias, Focus, perfil e histórico diário são pedidos de novo a cada tela, sem guarda com prazo.
- No Explorar, cada linha visível sem fundamentos pede um perfil.
- Na Web estreita, puxar para atualizar recarrega a página inteira.
- A faixa de índices tem preços e variações de reserva escritos no código.
- O CDI de referência é 11,25% no cálculo e 13,15% no texto da tela. Na API é 12,15%.

## Decisões do titular (31/12/2026)

1. B3 no pregão: o app pede a cada 60 s e a API guarda 5 minutos.
2. Fora do pregão, parar por classe de ativo: B3 e EUA têm uma leitura ao abrir a tela e nada mais até a abertura. Cripto e câmbio continuam. Feriados contam.
3. Editáveis pela tela de administração: tempos e tetos da BRAPI, chaves liga/desliga e manutenção, IA e listas de conteúdo, acesso e parâmetros financeiros.
4. Painel de consumo com 90 dias de histórico por dia e por classe.

## O que muda

- **Configuração remota.** O app lê `GET /api/v1/config` depois da entrada e usa os valores no lugar das constantes. Sem resposta, vale o padrão do código.
- **Recarga por mercado.** Cada temporizador usa o intervalo da classe do ativo e para quando o mercado dele fecha, com o estado que a API informa.
- **Menos pedidos repetidos.** Lista inteira de cotações num pedido, faixa de índices reaproveitando o pulso, guarda com prazo por sessão e pedidos em voo compartilhados em todas as leituras de mercado.
- **Panorama por aba** e **Explorar sem um perfil por linha**.
- **Administração.** Quatro seções novas em `/admin`: Configurações, Acesso, Consumo e Histórico.
- **Chaves, listas e padrões financeiros** vindos da configuração.
- **Sem preço inventado.** Saem os preços de reserva da faixa de índices.

## O que não muda

- A regra de visibilidade: tela oculta, aba em segundo plano ou modal aberto não recarregam.
- O botão de atualizar e a pausa manual do Mercado.
- O que o usuário já gravou (meta FIRE, curvas, alertas).
- A área administrativa continua só para administradores.
- Design system: nenhum token novo; a tela de administração usa os componentes que existem.

## Dependências

- A mudança de mesmo nome em `comprei-no-topo-api`. A Onda 0 daqui vem depois da Onda 0 de lá publicada.
- 1A e 1B daqui funcionam com a API de hoje, mas só reduzem o consumo da BRAPI por inteiro com a 1A de lá.
- 1C (Consumo) depende da 1B de lá. 1C (Acesso) depende da 1E de lá. 1D depende da 1C, 1D e 1E de lá.

## Riscos

- **Configuração fora do ar.** O app usa a última lida na sessão; sem nenhuma, o padrão do código. Nenhuma tela trava esperando a configuração.
- **Preço parado parece defeito.** Com o mercado fechado, o rótulo que já existe diz "fech." e a hora do preço continua visível.
- **Guarda no app esconde dado novo.** O botão de atualizar ignora a guarda. Os prazos vêm da configuração.
- **Valor errado gravado pelo administrador.** A API recusa fora do mínimo e do máximo. A tela mostra o limite e o padrão, pede confirmação e o Histórico permite ver o valor anterior.
- **CDI de referência.** Unificar em 12,15% muda o resultado de ativos sem referência gravada. A tarefa 1D.4 só troca depois da medição da API (1E.3 de lá).
