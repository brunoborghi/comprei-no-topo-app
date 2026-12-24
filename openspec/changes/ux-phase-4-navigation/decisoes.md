# Decisões antes da implementação

A leitura de app_destination.dart, app_router.dart, app_shell.dart, cnt_command_bar.dart e dos cenários 08, 09, V09, V13 e V14 encontrou os seguintes caminhos.

| Superfície | Perfil comum autenticado | Administração autenticada e permitida |
| --- | --- | --- |
| Barra móvel | Início, Ativos, Proventos, Mercado e Mais | Idêntica |
| Mais | Risco e Metas, Notícias, Explorar Ativos, Simulador FIRE e Imposto de Renda | Os mesmos e Administração |
| Desktop | Carteira, Mercado e Notícias, Planejamento | Acrescenta Administração |
| Busca | Posição, consulta de mercado, destinos autorizados e ações | Inclui destino administrativo |
| Link direto de administração | Manter a proteção da página | Verificar também autenticação e ausência de bloqueio |

**Decisão** — manter hierarquia, ordem dos destinos, rotas públicas e grupos. Não há rodada com participantes que sustente trocar abas. Corrigir autorização e apresentação dos comandos existentes. As prioridades de conta e tema em altura curta e o fechamento visível já são critérios de V13 e V14. No estado inicial as preferências ficam após os destinos, algumas descrições têm reticências e Fechar rola junto com a lista. O atalho impresso é sempre ⌘K. A busca lista todos os destinos e expõe o termo interno ControlSheet. Notícias já quebra abas abaixo de 768 dp e trata data ausente. O calendário não tem entrada específica na busca.

Na rodada final, pedir para localizar metas, IR, calendário, conta e troca de tema sem indicar menus. Anotar primeiro destino escolhido, retorno, termos usados e necessidade de ajuda. Comparar a estrutura atual a uma proposta agrupada por tarefa antes de alterar a organização. Conferir compreensão de Sharpe, Beta e poder de compra sem sugerir uma resposta.
