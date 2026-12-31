import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// O texto da frase de abertura, com os espaços comuns: na tela, alguns não
/// quebram.
Finder findLead(String text) => _lead((shown) => shown == text);

/// A frase de abertura que tem [part].
Finder findLeadContaining(String part, {bool skipOffstage = true}) =>
    _lead((shown) => shown.contains(part), skipOffstage: skipOffstage);

Finder _lead(bool Function(String shown) test, {bool skipOffstage = true}) =>
    find.descendant(
      of: find.byType(CntLeadLine, skipOffstage: skipOffstage),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.data != null &&
            test(widget.data!.replaceAll('\u00A0', ' ')),
        skipOffstage: skipOffstage,
      ),
      skipOffstage: skipOffstage,
    );
