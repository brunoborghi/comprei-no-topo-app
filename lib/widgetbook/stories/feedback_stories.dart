import 'package:comprei_no_topo_app/app/portfolio_entry.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_market_data.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_startup_loader.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:material_ui/material_ui.dart';

const _retry = OutlinedButton(
  onPressed: storyNoop,
  child: Text('Tentar novamente'),
);

final feedbackStories = <CatalogStory>[
  CatalogStory(
    'CntNotice',
    StoryFamily.feedback,
    'Aviso dentro da tela, junto do que ele explica.\n'
        'Diga o que houve e o que fazer. A cor fica no ícone e no título.',
    (_) => const [
      (
        'Informação',
        CntNotice(
          type: CntNoticeType.info,
          message: 'Os preços têm atraso de 15 minutos.',
        ),
      ),
      (
        'Sucesso',
        CntNotice(
          type: CntNoticeType.success,
          message: 'Movimentação registrada.',
        ),
      ),
      (
        'Atenção',
        CntNotice(
          type: CntNoticeType.warning,
          message: 'Dois ativos estão sem preço e ficaram fora do total.',
        ),
      ),
      (
        'Erro, com ação',
        CntNotice(
          type: CntNoticeType.error,
          message: 'Não foi possível carregar os proventos.',
          action: _retry,
        ),
      ),
      (
        'Celular',
        StoryPhone(
          CntNotice(
            type: CntNoticeType.error,
            message: 'Não foi possível carregar os proventos.',
            action: _retry,
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntLoadFailure',
    StoryFamily.feedback,
    'Falha ao carregar uma parte da tela, com nova tentativa.\n'
        'Com dado anterior na tela, avise que ele é antigo.',
    (_) => const [
      ('Sem dado', CntLoadFailure(subject: 'os proventos', onRetry: storyNoop)),
      (
        'Com dado anterior',
        CntLoadFailure(
          subject: 'os proventos',
          onRetry: storyNoop,
          stale: true,
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntQueryPanel',
    StoryFamily.feedback,
    'Resultado de uma consulta de mercado e os seus estados.\n'
        'Uma atualização que falha mantém o resultado anterior.',
    (_) => [
      for (final (label, failed, hasData, clear) in [
        ('Com resultado', false, true, false),
        ('Falha ao atualizar', true, true, false),
        ('Falha inicial', true, false, false),
        ('Nada encontrado', false, false, true),
      ])
        (
          label,
          CntQueryPanel(
            loading: false,
            failed: failed,
            hasData: hasData,
            onRetry: storyNoop,
            onClear: clear ? storyNoop : null,
            child: const CntSectionCard(child: Text('WEGE3 · R\$ 34,20')),
          ),
        ),
    ],
  ),
  CatalogStory(
    'CntPagedEmptyState',
    StoryFamily.feedback,
    'Lista filtrada sem itens. Oferece limpar os filtros.\n'
        'Carteira vazia usa CntEmptyPortfolioState.',
    (_) => const [
      ('Com saída', CntPagedEmptyState(onClearFilters: storyNoop)),
      ('Só mensagem', CntPagedEmptyState(message: 'Nenhuma venda em 2025.')),
    ],
  ),
  CatalogStory(
    'CntEmptyPortfolioState',
    StoryFamily.feedback,
    'Conta sem posições: explica e leva ao primeiro registro.\n'
        'Também abre como guia para quem já tem carteira.',
    (_) => const [
      (
        'Primeiro acesso',
        AppPortfolioEntry(child: CntEmptyPortfolioState.start()),
      ),
      (
        'Vazio de uma seção',
        AppPortfolioEntry(
          child: CntEmptyPortfolioState(
            title: 'Nenhuma renda recebida neste ano',
            message: 'Importe o extrato ou lance um provento.',
          ),
        ),
      ),
      (
        'Celular',
        StoryPhone(AppPortfolioEntry(child: CntEmptyPortfolioState.start())),
      ),
    ],
  ),
  CatalogStory(
    'CntClosedPortfolioState',
    StoryFamily.feedback,
    'Carteira que já teve posições e hoje não tem nenhuma.\n'
        'O histórico continua no extrato.',
    (_) => const [('Normal', CntClosedPortfolioState())],
  ),
  CatalogStory(
    'CntPending',
    StoryFamily.feedback,
    'Troca só a parte que falta por um esqueleto.\n'
        'Rótulos e controles vizinhos continuam na tela.',
    (context) => [
      for (final loading in [true, false])
        (
          loading ? 'Carregando' : 'Pronto',
          CntPending(
            loading: loading,
            placeholder: const Align(
              alignment: Alignment.centerLeft,
              child: CntSkeleton(width: 160, height: CntSpace.x6),
            ),
            child: Text('R\$ 428.750,42', style: context.cntText.kpi),
          ),
        ),
    ],
  ),
  CatalogStory(
    'CntAreaSkeleton',
    StoryFamily.feedback,
    'Primeira carga de uma lista. Tem a forma do que vai chegar.\n'
        'Pulsa até a resposta, sem girar nem piscar.',
    (_) => [
      for (final area in SkeletonArea.values)
        (area.title, CntAreaSkeleton(area: area, rows: 2)),
    ],
  ),
  CatalogStory(
    'CntSkeleton',
    StoryFamily.feedback,
    'Bloco de esqueleto, para compor a forma de um conteúdo.\n'
        'CntBone mede a largura como fração da linha.',
    (_) => const [
      ('Largura toda', CntSkeleton()),
      (
        'Medida própria',
        Align(
          alignment: Alignment.centerLeft,
          child: CntSkeleton(
            width: 160,
            height: CntSpace.x8,
            radius: CntRadius.control,
          ),
        ),
      ),
      ('Metade da linha', CntBone(.5, CntSpace.x4)),
    ],
    covers: ['CntBone'],
  ),
  CatalogStory(
    'CntTopProgress',
    StoryFamily.feedback,
    'Trilho no topo da tela ou do painel enquanto algo atualiza.\n'
        'Um por superfície.',
    (_) => const [
      ('Sem medida', CntTopProgress()),
      ('Com medida', CntTopProgress(value: .6)),
      ('Pausado', CntTopProgress(paused: true)),
    ],
  ),
  CatalogStory(
    'CntStartupLoader',
    StoryFamily.feedback,
    'Tela de abertura, durante a conferência da sessão.\n'
        'O símbolo se desenha uma vez.',
    (_) => const [
      ('Celular', StoryStage(size: Size(390, 640), child: CntStartupLoader())),
    ],
  ),
];
