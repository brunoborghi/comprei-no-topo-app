import 'dart:async';
import 'dart:convert';

import 'package:comprei_no_topo_app/core/contracts/asset_logos.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/cnt_app.dart';

class _Logos extends Mock implements AssetLogos {}

void main() {
  late PrivacyCubit privacy;
  setUp(() async => privacy = await testPrivacy());
  tearDown(() => privacy.close());

  testWidgets('Tamanhos, uma ou duas linhas e um só nó de leitura', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final (size, logo, lines) in [
      (CntAssetCellSize.sm, 24.0, 1),
      (CntAssetCellSize.md, 32.0, 2),
      (CntAssetCellSize.lg, 44.0, 2),
    ]) {
      await tester.pumpWidget(
        cntApp(
          CntAssetCell(ticker: 'LUME11', name: 'Lume Logística', size: size),
          privacy: privacy,
        ),
      );
      expect(tester.getSize(find.byType(CntAssetLogo)), Size.square(logo));
      final code = tester.getRect(find.text('LUME11'));
      final name = tester.getRect(find.text('Lume Logística'));
      expect(name.top >= code.bottom, lines == 2);
      expect(
        tester.getSemantics(find.text('LUME11')).label,
        'LUME11\nLume Logística',
      );
    }
    semantics.dispose();
  });

  testWidgets('Tooltip só no nome cortado', (tester) async {
    for (final (width, scale, cut) in [
      (400.0, 1.0, false),
      (100.0, 1.0, true),
      (160.0, 2.0, true),
    ]) {
      await tester.pumpWidget(
        cntApp(
          const CntAssetCell(ticker: 'LUME11', name: 'Lume Logística'),
          privacy: privacy,
          width: width,
          scale: scale,
        ),
      );
      expect(find.byType(CntTooltip), cut ? findsOne : findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('O logotipo que chega da rede esmaece; o do cache, não', (
    tester,
  ) async {
    final svg = AssetLogoImage(
      bytes: utf8.encode(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 2 2"/>',
      ),
      isSvg: true,
    );
    final logos = _Logos();
    final wait = Completer<AssetLogoImage?>();
    AssetLogoImage? cache;
    when(() => logos.cached(any())).thenAnswer((_) => cache);
    when(() => logos.load(any())).thenAnswer((_) => wait.future);
    Widget logo(Key key) => cntApp(
      AssetLogoScope(
        logos: logos,
        sessionKey: 'a',
        child: CntAssetLogo(key: key, ticker: 'ITUB4'),
      ),
      privacy: privacy,
    );
    await tester.pumpWidget(logo(const Key('1')));
    cache = svg;
    wait.complete(svg);
    await tester.pump();
    await tester.pump();
    double opacity() => tester
        .widget<Opacity>(
          find
              .ancestor(
                of: find.byKey(const ValueKey('logo_ITUB4')),
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;
    expect(opacity(), lessThan(1));
    await tester.pump(CntMotion.regular.fast ~/ 2);
    expect(opacity(), moreOrLessEquals(CntMotion.enter.transform(.5)));
    await tester.pumpAndSettle();
    expect(opacity(), 1);

    await tester.pumpWidget(logo(const Key('2')));
    expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
  });
}
