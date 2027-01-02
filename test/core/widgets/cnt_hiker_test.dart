import 'package:comprei_no_topo_app/core/widgets/cnt_hiker.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_story.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_trek.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CntHikerPose at(double x) => CntHikerPose.at(x, walked: x * 3000);

  test('a mesma posição dá a mesma pose', () {
    for (var t = 0.0; t <= CntTrek.last; t += .05) {
      final x = CntTrek.position(t);
      expect(at(x), at(x));
    }
    expect(at(.20), isNot(at(.21)));
  });

  test('ele leva o alfinete até o topo e o deixa lá', () {
    expect(at(.03).staff, isTrue);
    expect(at(.33).staff, isTrue);
    expect(at(CntPinStory.peakX).staff, isFalse);
    expect(at(.9).staff, isFalse);
    // Some da mão no mesmo quadro em que aparece fincado.
    for (var x = .33; x < .35; x += .0001) {
      expect(at(x).staff, !CntPinStory.planted(x));
    }
  });

  test('ele se senta no vale e no acampamento, e só no vale se curva', () {
    final valley = at(CntPinStory.troughX), camp = at(CntPinStory.campX);
    expect((valley.sit, valley.droop), (1, 1));
    expect((camp.sit, camp.droop), (1, 0));
    expect((at(.60).sit, at(.60).droop), (0, 0));
  });

  test('ele só fica feliz na Chegada', () {
    expect(at(.93).joy, 0);
    expect(at(.972).joy, closeTo(.5, 1e-9));
    expect(at(.985).joy, 1);
  });

  test('com movimento reduzido, o passo não muda', () {
    for (var t = 0.0; t <= CntTrek.last; t += .1) {
      final x = CntTrek.position(t);
      expect(CntHikerPose.at(x, walked: x * 3000, still: true).phase, 0);
    }
    // A pose ainda é a da parada.
    final camp = CntHikerPose.at(CntPinStory.campX, still: true);
    expect((camp.sit, CntHikerPose.at(1, still: true).joy), (1, 1));
  });
}
