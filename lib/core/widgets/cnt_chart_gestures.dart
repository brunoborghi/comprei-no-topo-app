part of 'cnt_chart_frame.dart';

/// Dois dedos sobre o gráfico medem um trecho. Um dedo só não disputa o gesto:
/// a página rola e o arraste horizontal percorre os pontos.
class _TwoFingerRecognizer extends OneSequenceGestureRecognizer {
  void Function(Offset a, Offset b)? onUpdate;
  final _points = <int, Offset>{};

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      event.kind == PointerDeviceKind.touch &&
      _points.length < 2 &&
      super.isPointerAllowed(event);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _points[event.pointer] = event.localPosition;
    if (_points.length < 2) return;
    resolve(GestureDisposition.accepted);
    _report();
  }

  void _report() {
    if (_points.values.toList() case [final a, final b]) onUpdate?.call(a, b);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerMoveEvent && _points.containsKey(event.pointer)) {
      _points[event.pointer] = event.localPosition;
      _report();
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      _points.remove(event.pointer);
    }
    stopTrackingIfPointerNoLongerDown(event);
  }

  @override
  void rejectGesture(int pointer) {
    super.rejectGesture(pointer);
    _points.remove(pointer);
    stopTrackingPointer(pointer);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    _points.clear();
    resolve(GestureDisposition.rejected);
  }

  @override
  String get debugDescription => 'dois dedos';
}
