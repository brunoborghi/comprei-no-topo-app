import 'package:comprei_no_topo_app/widgetbook/stories/screens/imposto.dart';

import '../../support/cume_widths.dart';

void main() {
  // Altura de sobra: todas as etapas são montadas e medidas.
  testCume('Imposto de Renda', height: 9000, build: (_) => const TaxStory());
}
