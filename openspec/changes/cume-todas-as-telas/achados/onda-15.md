# Achados da onda 15: Moldura, Arquivos, IA e Administração

## Tarefa aberta

- **15.7, só a parte "aviso de conexão em todas as rotas".** A história e `cume_moldura_test.dart` estão ativos, com o cabeçalho alinhado de 768 a 2560. O aviso está na Administração. Nas demais rotas ele entra em `CntPageScaffold.notice`, pela onda de cada tela (D-09), e só dá para conferir todas juntas depois de integradas. Cabe na onda 16.

## Para um PR de fundamentos

- **`CntDivider` não recebe cor.** O trilho recolhido usa a cor da moldura (`chromeBorder`) e um espaço de 20 px, que `gap` não aceita. A barra lateral troca a cor pelo tema em volta (`_ChromeDivider`). Uma variante de moldura no componente dispensa isso.
- **`CntSearchField` não tem variante sem borda nem o papel `command`.** A barra de comandos passou a usar o campo do sistema como ele é: com poço, borda e texto de 14 px, no lugar do campo liso de 17 px. A variante pedida em TM-25 devolveria o desenho anterior. O papel `command` de `CntTextStyles` ficou sem uso.
- **`CntSelectField` não tem o tamanho `sm`** que `telas.md` 15 pede para a ação por linha na revisão da importação. Foi usado o tamanho comum, até 392 px (`CntStatStrip.itemMax`).
- **`CntNotice` não limita a linha do texto.** Com texto a 150% ou 200% em tela larga, uma mensagem de mais de 80 letras passa de 680. A Administração envolve o aviso em `CntReadingWidth`. A mensagem padrão de `CntOfflineNotice` tem esse tamanho e vale para toda tela.
- **Cabeçalho de camada em página cheia (TM-05 e TM-24).** Não há componente comum. A consulta e o calendário abertos pela barra usam `_LayerPage`, em `lib/app/cnt_command_bar.dart`. O do fechamento do mês é da onda 13.
- **`CntLoadFailure` aceita uma ação secundária.** Na falha da IA há três caminhos. "Cancelar importação" fica logo abaixo do componente.

## Imagens de referência a gerar no CI

Mudam de propósito e não foram regravadas, porque as versionadas são as do Linux:

- `CntCommandBar`: campo do sistema, "Registrar compra, venda, aporte ou provento" e "Ocultar valores".
- As pranchas que mostram a barra lateral e o cabeçalho: `/fire` passa a se chamar "Independência financeira" (V-05) e a margem do cabeçalho muda até 1439 (M-01).

O CI de PR só roda contra a `main`. O artefato `golden-diff` sai quando a pilha chegar lá.

## Para as outras ondas

- `/fire` agora se chama "Independência financeira" em `AppDestination`, com "Independência" no celular. "Simulador FIRE" e "FIRE" continuam na busca. A tarefa 11.5 só precisa cuidar do título dentro da página. O catálogo (`catalog_fixtures.dart`) ainda diz "Simulador FIRE".
- "Ocultar valores" vale no cabeçalho e na barra de comandos. "Modo de privacidade" na Conta é da onda 14 e continua encontrando o comando na busca.

## Textos para o responsável conferir

- Zona de risco: "A cópia de segurança que permite desfazer a exclusão ainda não está pronta. Atualize a carteira para continuar."
- Administração fora do ar: "A API não respondeu. Cotações, proventos e análises podem não atualizar. Verifique de novo em alguns minutos."
- Durante a verificação de acesso, o subtítulo "Verificando acesso à administração" ficou: é situação, e não explicação. O outro saiu (TM-34).
