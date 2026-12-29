import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_income_stairs.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress_ring.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:material_ui/material_ui.dart';

const _covered = CntIncomeStairState.covered;
const _next = CntIncomeStairState.next;
const _distant = CntIncomeStairState.distant;

/// Degraus fictícios. A altura segue o logaritmo do valor, só para o exemplo.
List<CntIncomeStair> _steps(
  List<(String, double, String, String, CntIncomeStairState)> data,
) {
  final low = math.log(data.first.$2), high = math.log(data.last.$2);
  return [
    for (final (label, amount, value, status, state) in data)
      CntIncomeStair(
        label: label,
        value: value,
        status: status,
        state: state,
        height: high == low ? 0 : (math.log(amount) - low) / (high - low),
      ),
  ];
}

final _trail = _steps(const [
  ('Streaming', 55, r'R$ 55,00', 'Coberto · mar 2024', _covered),
  ('Internet', 200, r'R$ 200,00', 'Coberto · ago 2026', _covered),
  ('Conta de luz', 250, r'R$ 250,00', '91%', _next),
  ('10% da meta', 800, r'R$ 800,00', '28%', _distant),
  ('Mercado', 1200, r'R$ 1.200,00', '19%', _distant),
  ('25% da meta', 2000, r'R$ 2.000,00', '11%', _distant),
  ('Meta de independência', 8000, r'R$ 8.000,00', '3%', _distant),
]);

final _twelve = _steps(const [
  ('Streaming', 55, r'R$ 55,00', 'Coberto · mar 2024', _covered),
  ('Celular', 90, r'R$ 90,00', 'Coberto · jun 2024', _covered),
  ('Academia', 130, r'R$ 130,00', 'Coberto · jan 2025', _covered),
  ('Internet', 160, r'R$ 160,00', 'Coberto · jul 2025', _covered),
  ('Conta de água', 190, r'R$ 190,00', 'Coberto · fev 2026', _covered),
  ('Gás', 220, r'R$ 220,00', 'Coberto · ago 2026', _covered),
  ('Conta de luz', 250, r'R$ 250,00', '91%', _next),
  ('Condomínio', 700, r'R$ 700,00', '32%', _distant),
  ('Mercado', 1200, r'R$ 1.200,00', '19%', _distant),
  ('Aluguel', 2500, r'R$ 2.500,00', '9%', _distant),
  ('50% da meta', 4000, r'R$ 4.000,00', '5%', _distant),
  ('Meta de independência', 8000, r'R$ 8.000,00', '2%', _distant),
]);

/// Rótulos no limite de 40 caracteres.
final _long = _steps(const [
  (
    'Mensalidade da escola de música da Clara',
    180,
    r'R$ 180,00',
    'Coberto · set 2026',
    _covered,
  ),
  (
    'Plano de saúde da família com odontologia',
    240,
    r'R$ 240,00',
    'Já coberto, hoje em 94%',
    CntIncomeStairState.lapsed,
  ),
  (
    'Parcela do financiamento do apartamento',
    2400,
    r'R$ 2.400,00',
    '9%',
    _distant,
  ),
]);

const _here = r'Você está aqui · R$ 227,50';

/// O card não tem preenchimento: a rolagem chega às bordas.
Widget _stairs(
  List<CntIncomeStair> steps, {
  required int lastCovered,
  double climb = 0,
  String here = _here,
  bool masked = false,
}) => CntCardSurface(
  padding: EdgeInsets.zero,
  clipBehavior: Clip.antiAlias,
  child: CntIncomeStairs(
    steps: steps,
    lastCovered: lastCovered,
    climb: climb,
    here: here,
    masked: masked,
  ),
);

/// A escada inteira, na largura de um computador.
Widget _wide(Widget child) => StoryStage(
  size: const Size(1200, 490),
  child: Padding(
    padding: const EdgeInsets.all(CntSpace.x6),
    child: Align(alignment: Alignment.topLeft, child: child),
  ),
);

final _none = _steps(const [
  ('Streaming', 55, r'R$ 55,00', '40%', _next),
  ('Internet', 200, r'R$ 200,00', '11%', _distant),
  ('Conta de luz', 250, r'R$ 250,00', '9%', _distant),
  ('10% da meta', 800, r'R$ 800,00', '3%', _distant),
]);

final _done = _steps(const [
  ('Streaming', 55, r'R$ 55,00', 'Coberto · mar 2024', _covered),
  ('Internet', 200, r'R$ 200,00', 'Coberto · ago 2024', _covered),
  ('Conta de luz', 250, r'R$ 250,00', 'Coberto · fev 2025', _covered),
  ('10% da meta', 800, r'R$ 800,00', 'Coberto · nov 2026', _covered),
]);

final incomeStories = <CatalogStory>[
  CatalogStory(
    'CntIncomeStairs',
    StoryFamily.charts,
    'O que a renda mensal já cobre, do menor degrau ao maior.\n'
        'A altura indica ordem, e não proporção: o valor está sempre escrito.',
    (_) => [
      (
        'Entre dois degraus',
        _wide(_stairs(_trail, lastCovered: 1, climb: .55)),
      ),
      (
        'Valores ocultos',
        _wide(
          _stairs(
            _trail,
            lastCovered: 1,
            climb: .55,
            here: r'Você está aqui · R$ •••••',
            masked: true,
          ),
        ),
      ),
      (
        'Celular, a partir do ponto atual',
        StoryPhone(_stairs(_trail, lastCovered: 1, climb: .55)),
      ),
      (
        'Nenhum degrau coberto',
        _stairs(
          _none,
          lastCovered: -1,
          climb: .4,
          here: r'Você está aqui · R$ 22,00',
        ),
      ),
      (
        'Todos cobertos',
        _stairs(_done, lastCovered: 3, here: r'Você está aqui · R$ 912,00'),
      ),
      ('Um degrau', _stairs([_trail[2]], lastCovered: -1, climb: .91)),
      ('Doze degraus', _stairs(_twelve, lastCovered: 5, climb: .25)),
      (
        'Rótulos longos e degrau que já foi coberto',
        _stairs(_long, lastCovered: 0, climb: .79),
      ),
    ],
  ),
  CatalogStory(
    'CntProgressRing',
    StoryFamily.data,
    'Andamento de um item, com o percentual no centro.\n'
        'Em linha ou em tabela, use CntProgress. Acima de 100%, o anel fica '
        'cheio e o texto diz o número.',
    (_) => [
      (
        'Grande: início, meio, cheio e acima da meta',
        storyRow([
          for (final (value, text) in const [
            (0.0, '0%'),
            (.09, '9%'),
            (.64, '64%'),
            (1.0, '100%'),
            (1.3, '130%'),
          ])
            CntProgressRing(value, text: text, label: 'Exemplo'),
        ]),
      ),
      (
        'Médio e pequeno',
        storyRow([
          for (final size in [CntProgressRingSize.md, CntProgressRingSize.sm])
            for (final (value, text) in const [(.22, '22%'), (1.0, '100%')])
              CntProgressRing(value, text: text, label: 'Exemplo', size: size),
        ]),
      ),
      (
        'Valores ocultos, quando a proporção revela a quantidade',
        storyRow([
          for (final size in CntProgressRingSize.values.reversed)
            CntProgressRing(
              .64,
              text: '64%',
              label: 'Exemplo',
              size: size,
              masked: true,
            ),
        ]),
      ),
    ],
  ),
];
