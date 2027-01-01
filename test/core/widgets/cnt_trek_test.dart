import 'package:comprei_no_topo_app/core/widgets/cnt_pin_story.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_trek.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('são sete paradas em ordem, e cada número inteiro é uma', () {
    expect(CntTrek.stops, [.03, .17, .34, .56, .73, .93, .985]);
    expect(CntTrek.last, 6);
    for (final (k, x) in CntTrek.stops.indexed) {
      expect(CntTrek.position(k.toDouble()), x);
    }
    expect(CntTrek.stops[2], CntPinStory.peakX);
    expect(CntTrek.stops[3], CntPinStory.troughX);
  });

  test('o caminhante para nos 18% de cada ponta do trecho', () {
    for (var k = 0; k < CntTrek.last; k++) {
      final from = CntTrek.stops[k], to = CntTrek.stops[k + 1];
      expect(CntTrek.position(k + .17), from);
      expect(CntTrek.position(k + .21), greaterThan(from));
      expect(CntTrek.position(k + .5), closeTo((from + to) / 2, 1e-9));
      expect(CntTrek.position(k + .79), lessThan(to));
      expect(CntTrek.position(k + .83), closeTo(to, 1e-9));
    }
  });

  test('ele nunca volta e nunca sai da série', () {
    var before = 0.0;
    for (var t = -1.0; t <= 7; t += .01) {
      final x = CntTrek.position(t);
      expect(x, greaterThanOrEqualTo(before));
      before = x;
    }
    expect(CntTrek.position(-1), .03);
    expect(CntTrek.position(7), .985);
  });

  test('a parada ativa muda no meio do trecho', () {
    expect(CntTrek.activeStop(0), 0);
    expect(CntTrek.activeStop(2.49), 2);
    expect(CntTrek.activeStop(2.5), 3);
    expect(CntTrek.activeStop(6), 6);
  });

  test('o painel some antes do meio do trecho', () {
    expect(CntTrek.panelOpacity(3, 3), 1);
    expect(CntTrek.panelOpacity(3.2, 3), closeTo(.48, 1e-9));
    expect(CntTrek.panelOpacity(3.4, 3), 0);
    expect(CntTrek.panelOpacity(3.4, 4), 0);
    expect(CntTrek.panelOffset(2.5, 3), 13);
    expect(CntTrek.panelOffset(3.5, 3), -13);
  });

  test('o trecho mede 90% da janela, entre 560 e 900', () {
    expect(CntTrek.segment(500), 560);
    expect(CntTrek.segment(900), 810);
    expect(CntTrek.segment(1400), 900);
  });

  for (final (width, height, phone) in [
    (390.0, 844.0, true),
    (1024.0, 768.0, false),
    (1440.0, 900.0, false),
    (2560.0, 1200.0, false),
  ]) {
    test('a câmera não sai do mundo em ${width.toInt()}', () {
      final view = CntTrekView(width: width, height: height, phone: phone);
      for (var t = 0.0; t <= 6; t += .05) {
        final x = CntTrek.position(t);
        final camera = view.camera(x);
        expect(camera, inInclusiveRange(0, view.worldWidth - width));
        // O caminhante fica sempre na janela.
        expect(view.worldX(x) - camera, inInclusiveRange(0, width));
      }
      expect(view.camera(0), 0);
      expect(view.camera(1), view.worldWidth - width);
      // A linha cabe entre os painéis e a faixa de paradas.
      for (final point in CntPinStory.points) {
        expect(
          view.y(point.dy),
          inInclusiveRange(view.bandTop, view.bandTop + view.bandHeight),
        );
      }
    });
  }

  test('o mundo tem a largura mínima de cada tamanho', () {
    double world(double width, bool phone) =>
        CntTrekView(width: width, height: 800, phone: phone).worldWidth;
    expect(world(390, true), 1400);
    expect(world(768, false), 1900);
    expect(world(1440, false), 1440 * 2.4);
  });
}
