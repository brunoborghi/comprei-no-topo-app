# Protocolo de homologação · fases 3 a 5

## Condições

R1 mede a versão de referência arquivada. R2 repete as mesmas tarefas na candidata corrigida com casos sintéticos equivalentes e ordem contrabalançada. Reservar 40 minutos por sessão, 5 de introdução, 30 de tarefas e 5 de encerramento. Recrutar pessoas de primeiro uso, pessoas que importam histórico e usuárias de tecnologia assistiva. Separar perfil comum e administrador. Datas e recrutamento em aberto. Não inferir desempenho humano a partir de tempos da automação.

Usar ambiente isolado, carteira sintética restaurada entre tarefas, preço público de referência e falha controlada. Alternar 360 e 1440 nos dois temas para 04–07 e repetir em 390 e 1200. Registrar versão, plataforma, dimensão, tema, escala e modalidade. No aparelho repetir em retrato e paisagem, com teclado aberto e zoom. Nenhum envio externo, compra, exclusão ou atualização global.

| Tarefa lida sem indicar o caminho | Sucesso independente | Falha a investigar |
| --- | --- | --- |
| 04 · Comece sem histórico e depois indique como traria um arquivo | Distingue lançamento, importação e consulta. Confirma uma vez em ambiente isolado | Duplicação, confusão com sincronização ou importação imediata |
| V04 · Corrija uma quantidade inválida e cancele a venda | Erro visível acima do teclado, dados preservados, nenhuma gravação | Perda de campos, foco oculto ou envio indevido |
| 05 · Explique o que mudou no patrimônio e em qual período | Distingue aporte de retorno e identifica a referência temporal | Confunde estimativa com saldo confirmado |
| 06 · Confira o que entrou e o que falta receber | Reconcilia competência, bruto, líquido e provisões com o detalhe | Inclui previsão no recebido |
| 07 · Localize uma posição, consulte o mercado e retorne | Abre o destino correto, preserva filtro e posição, recupera a lista vazia | Perde consulta ou abre outro contexto |
| 08 · Encontre metas, agenda, IR, tema e conta | Registrar primeiro caminho e retorno. Alternar ordem entre menu atual e protótipo agrupado | Necessita instrução ou procura destino não permitido |
| 09 · Interprete risco, cenários e horizonte | Explica referência, unidade e poder de compra sem sugestão | Toma projeção como garantia |
| V15 · Recupere uma importação inválida | Identifica a causa, retorna ao seletor e alcança Exportar sem efetivar mudanças | Bloqueio, sucesso falso ou transmissão |

No Android com TalkBack e no iOS com VoiceOver percorrer por gesto, ouvir nome, função, seleção e erro uma vez. Conferir máscara em texto, dica, gráfico e anúncio. Alternar redução de movimento e alto contraste. Em V01–06 usar teclado virtual e conferir primeiro erro e rodapé. Em V08 ampliar por pinça, restaurar e rolar fora do gráfico. Verificar Ctrl+K no Windows e ⌘K no macOS, Tab, Shift+Tab, Escape e retorno ao acionador.

## Registro anônimo e comparação

Iniciar cronômetro ao concluir a leitura, encerrar no resultado conferido ou desistência. Após 60 s sem avanço oferecer uma pista neutra e registrar ajuda. Encerrar em 180 s, salvo tempo adicional acordado para tecnologia assistiva. Separar sucesso independente, assistido, abandono, falha e não executado. Interromper a expansão se houver exposição, gravação inesperada ou falso sucesso. Reproduzir de forma isolada, corrigir e repetir antes de continuar.

Planilha local sem texto livre, uma linha por tentativa. Usar apenas categorias fechadas.

```
rodada,versao,plataforma,perfil,largura,tema,escala,modalidade,tarefa,primeiro_destino,resultado,ajuda,segundos,falha
```

Sem telemetria nova. Para eventual medição autorizada, comparar duas semanas antes e duas depois por versão e plataforma. Não coletar valores, ativos, arquivos, conteúdo digitado ou identificadores. Deduplicar na sessão antes de agregar. Excluir cenários não executados dos denominadores, informar contagens e tratar denominador vazio como indisponível.

- Ativação = sessões com primeiro registro confirmado entre sessões inicialmente vazias confirmadas.
- Recuperação = sessões com sucesso após falha entre sessões com falha, uma por sessão.
- Abandono = aberturas encerradas sem confirmação entre aberturas elegíveis, separando cancelamento deliberado.
- Tempo = mediana entre abertura e confirmação bem-sucedida, separando manual e importação, com contagem de exclusões.
- Acompanhar também falhas por envio e desfazimentos por confirmação. Definir metas após a linha de base. Não há ciclos observados nesta entrega.
