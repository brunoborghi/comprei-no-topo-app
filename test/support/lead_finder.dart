import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// O texto da frase de abertura, com os espaços comuns: na tela, alguns não
/// quebram.
Finder findLead(String text) => find.descendant(
  of: find.byType(CntLeadLine),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is Text && widget.data?.replaceAll('\u00A0', ' ') == text,
  ),
);
