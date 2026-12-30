import 'package:comprei_no_topo_app/app/portfolio_entry.dart';
import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_market_data.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_moment.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_startup_loader.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:material_ui/material_ui.dart';

const _retry = CntButton.ghost(
  label: 'Tentar de novo',
  size: CntControlSize.sm,
  onPressed: storyNoop,
);

final feedbackStories = <CatalogStory>[
  CatalogStory(
    'CntOfflineNotice',
    StoryFamily.feedback,
    'Falta de conexão, igual em toda tela. Aparece e some sozinho.\n'
        'Vai no topo do conteúdo e não tira do lugar o que está à vista.',
    (_) {
      Widget offline(Widget child) => ConnectionScope(
        signal: const FixedConnection(offline: true),
        child: child,
      );
      return [
        (
          'Com nova tentativa',
          offline(const CntOfflineNotice(onRetry: storyNoop)),
        ),
        (
          'Diz o que continua valendo',
          offline(
            const CntOfflineNotice(
              stillValid: 'As posições são das 14:02. Os preços não mudam até a conexão voltar.',
            ),
          ),
        ),
        (
          'Celular',
          StoryPhone(offline(const CntOfflineNotice(onRetry: storyNoop))),
        ),
      ];
    },
    covers: ['CntNoticeSliver'],
  ),
  CatalogStory(
    'CntNotice',
    StoryFamily.feedback,
    'Condição da tela que continua valendo, junto do que ela explica.\n'
        'Diga o que houve e o que fazer. A cor fica na faixa e no ícone.',
    (_) => const [
      (
        'Informação',
        CntNotice(
          type: CntNoticeType.info,
          message: 'Os preços têm atraso de 15 minutos.',
        ),
      ),
      (
        'Sucesso, com fechar',
        CntNotice(
          type: CntNoticeType.success,
          message: 'Movimentação registrada.',
          onClose: storyNoop,
        ),
      ),
      (
        'Atenção, com título',
        CntNotice(
          type: CntNoticeType.warning,
          title: 'Total incompleto',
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
        'Pequeno, dentro de um card',
        CntSectionCard(
          title: 'Cotações',
          child: CntNotice(
            size: CntNoticeSize.sm,
            type: CntNoticeType.warning,
            message: 'Mostrando os valores das 14:02.',
          ),
        ),
      ),
      (
        'Celular',
        StoryPhone(
          CntNotice(
            type: CntNoticeType.error,
            title: 'Proventos',
            message: 'Não foi possível carregar os proventos.',
            action: _retry,
            onClose: storyNoop,
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntBanner',
    StoryFamily.feedback,
    'Condição que pede uma ação, na largura da região.\n'
        'Um por tela: os outros motivos viram contagem.',
    (_) => const [
      (
        'Atenção',
        CntBanner(message: 'Dois ativos estão sem preço', onAction: storyNoop),
      ),
      (
        'Com outros motivos',
        CntBanner(
          message: 'Dois ativos estão sem preço',
          others: 2,
          onAction: storyNoop,
        ),
      ),
      (
        'Informação',
        CntBanner(
          type: CntNoticeType.info,
          message: 'Cobertura parcial: faltam proventos de 2023',
          actionLabel: 'Ver meses',
          onAction: storyNoop,
        ),
      ),
      (
        'Celular',
        StoryPhone(
          CntBanner(
            message: 'Dois ativos estão sem preço',
            others: 1,
            onAction: storyNoop,
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntToast',
    StoryFamily.feedback,
    'Resultado de uma ação que a pessoa acabou de fazer, com cntSnackBar.\n'
        'Dura 5 s, ou 8 s com ação ou erro. O novo substitui o anterior.',
    (_) => [
      for (final (label, size, message, type, action) in [
        (
          'Computador, com ação',
          const Size(1000, 220),
          'Movimentação registrada.',
          CntNoticeType.success,
          SnackBarAction(label: 'Desfazer', onPressed: storyNoop),
        ),
        (
          'Celular, acima da barra inferior',
          const Size(390, 400),
          'Não foi possível salvar. Verifique sua internet e tente de novo.',
          CntNoticeType.error,
          null,
        ),
      ])
        (
          label,
          ScaffoldMessenger(
            child: StoryStage(
              size: size,
              child: SnackBarTheme(
                data: SnackBarThemeData(
                  insetPadding: CntTheme.toastInsets(size.width),
                ),
                child: Scaffold(
                  bottomNavigationBar: size.width > 600
                      ? null
                      : Builder(
                          builder: (context) => Container(
                            height: CntSize.bottomBar,
                            color: context.cnt.chrome,
                          ),
                        ),
                ),
              ),
              open: (context) => ScaffoldMessenger.of(
                context,
              ).showSnackBar(cntSnackBar(message, type: type, action: action)),
            ),
          ),
        ),
    ],
  ),
  CatalogStory(
    'CntMoment',
    StoryFamily.feedback,
    'Um dos quatro momentos: novo Topo, meta, importação e primeiro registro.\n'
        'Uma vez por evento, 6 s. Com valores ocultos, o título perde o número.',
    (_) => [
      for (final (label, size) in const [
        ('Computador', Size(760, 220)),
        ('Celular', Size(390, 480)),
      ])
        (
          label,
          ScaffoldMessenger(
            child: StoryStage(
              size: size,
              child: SnackBarTheme(
                data: SnackBarThemeData(
                  insetPadding: CntTheme.toastInsets(size.width),
                ),
                child: const Scaffold(),
              ),
              open: (context) => ScaffoldMessenger.of(context).showSnackBar(
                CntToast(
                  duration: CntMoment.duration,
                  content: const CntMoment(
                    title: 'Novo topo',
                    amount: 189400,
                    message: 'Sua carteira passou do maior valor até hoje.',
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
    covers: ['CntMomentArt'],
  ),
  CatalogStory(
    'CntEmptyState',
    StoryFamily.feedback,
    'Lugar sem conteúdo. O título diz o estado e a frase, o próximo passo.\n'
        'Uma ação principal. Nada pendente não tem ação.',
    (_) => const [
      (
        'Página, ainda sem dados',
        CntEmptyState(
          size: CntStateSize.page,
          title: 'Comece sua carteira',
          message: 'Registre a primeira compra ou importe seu histórico.',
          actionLabel: 'Registrar compra',
          onAction: storyNoop,
          secondaryLabel: 'Importar histórico',
          onSecondary: storyNoop,
        ),
      ),
      (
        'Seção, filtro sem resultado',
        CntEmptyState(
          kind: CntEmptyKind.filtered,
          title: 'Nenhum provento neste período',
          message: 'Escolha outro ano ou limpe os filtros.',
          onAction: storyNoop,
        ),
      ),
      (
        'Nada pendente',
        CntEmptyState(
          kind: CntEmptyKind.done,
          title: 'Tudo certo com sua carteira',
          message: 'Nenhum ativo precisa de correção.',
        ),
      ),
      (
        'Sem esse dado na fonte',
        CntEmptyState(
          kind: CntEmptyKind.unavailable,
          title: 'Sem balanço para este ativo',
          message: 'A CVM não publica balanço de BDR.',
        ),
      ),
      (
        'Valores ocultos',
        CntEmptyState(
          kind: CntEmptyKind.masked,
          title: 'Valores ocultos',
          message: 'O gráfico precisa dos valores à vista.',
          onAction: storyNoop,
        ),
      ),
      (
        'Linha, dentro de tabela',
        CntEmptyState(
          size: CntStateSize.inline,
          kind: CntEmptyKind.filtered,
          title: 'Nenhum resultado',
          onAction: storyNoop,
        ),
      ),
      (
        'Celular',
        StoryPhone(
          CntEmptyState(
            size: CntStateSize.inline,
            kind: CntEmptyKind.masked,
            title: 'Valores ocultos',
            message: 'Mostre para ver a evolução',
            onAction: storyNoop,
          ),
        ),
      ),
    ],
    covers: ['CntStateLayout'],
  ),
  CatalogStory(
    'CntLoadFailure',
    StoryFamily.feedback,
    'Falha ao carregar uma parte da tela, com nova tentativa.\n'
        'Com dado anterior na tela, avise de quando ele é.',
    (_) => const [
      (
        'Página',
        CntLoadFailure(
          size: CntStateSize.page,
          subject: 'a carteira',
          cause: 'Você está sem conexão.',
          onRetry: storyNoop,
        ),
      ),
      (
        'Seção',
        CntLoadFailure(
          subject: 'os proventos',
          cause: 'O serviço demorou a responder.',
          onRetry: storyNoop,
        ),
      ),
      (
        'Seção, com outra saída',
        CntLoadFailure(
          subject: 'os proventos',
          onRetry: storyNoop,
          secondary: CntButton.quiet(
            label: 'Usar outra corretora',
            size: CntControlSize.sm,
            onPressed: storyNoop,
          ),
        ),
      ),
      (
        'Seção, tentando de novo',
        CntLoadFailure(
          subject: 'os proventos',
          retrying: true,
          onRetry: storyNoop,
        ),
      ),
      (
        'Linha',
        CntLoadFailure(
          size: CntStateSize.inline,
          subject: 'a cotação',
          onRetry: storyNoop,
        ),
      ),
      (
        'Com dado anterior',
        CntLoadFailure(
          subject: 'os proventos',
          onRetry: storyNoop,
          stale: true,
          staleSince: '14:02',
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
    covers: ['CntBone', 'CntSkeletonDelay', 'CntGround'],
  ),
  CatalogStory(
    'CntShapedSkeleton',
    StoryFamily.feedback,
    'Esqueleto com a forma do conteúdo: texto, tabela ou gráfico.\n'
        'Vai dentro de CntPending, que espera 300 ms e anuncia uma vez.',
    (_) => [
      for (final (label, shape) in [
        ('Linhas', const CntShapedSkeleton.lines()),
        const (
          'Colunas da tabela',
          CntShapedSkeleton.table(columns: [3, 1, 1, 1], rows: 3),
        ),
        const ('Curva', CntShapedSkeleton.curve(height: 140)),
        const ('Colunas', CntShapedSkeleton.columns(height: 140)),
        const ('Anel', CntShapedSkeleton.ring(height: 140)),
        ('Grade', CntShapedSkeleton.grid(height: 140)),
      ])
        (
          label,
          CntCardSurface(
            child: CntAreaSkeleton.custom(label: 'Carregando', child: shape),
          ),
        ),
    ],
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
