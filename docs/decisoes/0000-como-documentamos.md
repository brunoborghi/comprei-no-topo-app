# 0000. Como documentamos

Para quem escreve ou revisa uma página. Ao fim, você sabe que referência seguimos em cada parte e o que ficou de fora de propósito.

- **Estado:** em vigor
- **Data:** 2027-01-02

## Contexto e problema

A documentação estava espalhada: um README com instruções de publicação, documentos com nome de etapa (`e05`, `e06`, `e10`) e regras em `AGENTS.md`. Quatro leitores procuram coisas diferentes: sócio ou investidor, quem usa o app, dev que chega, e o titular com os agentes. Era preciso um lugar para cada um, sem inventar método.

## O que adotamos de cada referência

| Referência | Adotado | Deixado de fora |
|---|---|---|
| [Diátaxis](https://diataxis.fr/) | Cada página tem um tipo só: tutorial (`comecar/`), guia de uma tarefa (`guias/`), referência (`referencia/`) ou explicação (`arquitetura/`) | Aplicar os quatro tipos a `produto/` e `ajuda/`, que têm outro leitor |
| [arc42](https://arc42.org/) | Contexto, blocos, conceitos transversais, qualidade e riscos, em `arquitetura/` | As doze seções preenchidas por obrigação; visão de execução exaustiva |
| [Modelo C4](https://c4model.com/) | Diagramas de contexto e de contêineres, em Mermaid | Nível de componente, salvo na parte difícil; nível de código |
| [MADR](https://adr.github.io/madr/) 4.0.0 | Um arquivo por decisão em `decisoes/NNNN-titulo.md`, com contexto, opções e resultado | Direcionadores, prós e contras por opção, campos de consultados e informados |
| [Standard Readme](https://github.com/RichardLitt/standard-readme) | Ordem do README: nome, descrição curta, como rodar, como usar, como contribuir, licença por último | Banner, sumário (o README tem menos de 120 linhas), agradecimentos |

## O que quatro produtos abertos fazem

Conferido em 02/01/2027.

| Produto | Como organiza | Gerador |
|---|---|---|
| [Bitwarden](https://contributing.bitwarden.com/) | Site só para quem contribui; a ajuda de uso fica em outro endereço. Decisões numeradas em MADR, dentro de Arquitetura | Docusaurus |
| [Ghostfolio](https://github.com/ghostfolio/ghostfolio) | README curto para uso e instalação, e um arquivo à parte para o ambiente de desenvolvimento. Sem site próprio no repositório | nenhum |
| [Actual Budget](https://actualbudget.org/docs/) | Um site só, com a parte de desenvolvimento separada da de uso | Docusaurus |
| [Immich](https://docs.immich.app/) | Um site só, com Desenvolvimento separado de Administração | Docusaurus |

Copiamos três coisas: um site só, com a parte de uso separada da de desenvolvimento; as decisões numeradas; e o README curto, que aponta para o resto.

## Gerador do site

Requisitos: Markdown comum, legível também no GitHub; diagramas Mermaid; busca sem serviço externo; navegação por arquivo de configuração; modo estrito, em que link quebrado falha a geração.

| Opção | Situação em 02/01/2027 | Avaliação |
|---|---|---|
| MkDocs com Material | Em manutenção desde 11/2025, com fim de vida anunciado para 05/05/2027 | Recusado: morre em quatro meses |
| **Zensical** | Sucessor declarado, da mesma equipe; versão 0.1.9, em beta | **Escolhido** |
| Docusaurus | Maduro e ativo | Segunda opção. Exige Node, trata `.md` como MDX por padrão e não traz busca local |
| VitePress e Astro Starlight | Ativos | Mermaid ou validação de links só por plugin da comunidade |

**Decisão:** Zensical, com a versão fixa em `docs/site/requirements.txt`.

Confirmado num ensaio local antes de adotar: o modo estrito aborta com página ou âncora que não existe; Mermaid e busca funcionam sem plugin.

## Consequências

- O gerador está em 0.1.x. A versão é fixa, e subir de versão é um PR próprio. Se o projeto parar, a volta é barata: o conteúdo é Markdown comum e a navegação é uma lista.
- O gerador tira os acentos do identificador de cada título, e o GitHub não. Os arquivos ficam escritos para o GitHub; `tool/docs/site_stage.cjs` troca as âncoras ao montar o site.
- Link para fora de `docs/` (código, `openspec/`, histórico) vira link do GitHub no site. No repositório continua relativo, e `tool/docs/links_check.cjs` confere na CI se o destino existe.
- Juntar a documentação da API não depende do gerador: o workflow baixa os dois repositórios e copia `docs/` da API para `desenvolvimento/api/` antes de gerar. O modo estrito passa a conferir também os links entre os dois.
- `docs/historico/` não entra no site.

## Regras de escrita

1. Uma fonte por fato. A documentação explica e aponta; não repete lista de campos, de rotas nem de tokens.
2. Cada página diz no topo para quem é e o que a pessoa sai sabendo, em até duas linhas.
3. Guia é uma tarefa: título com verbo, pré-requisito, passos numerados, como conferir.
4. Referência é gerada quando der.
5. Páginas de `produto/` e de `ajuda/` não citam classe, arquivo nem pacote.
6. O repositório é público: exemplos com números e códigos sintéticos.
7. Cada página traz no rodapé `Conferido em AAAA-MM-DD`.

Conferido em 2027-01-02.
