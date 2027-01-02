import 'package:comprei_no_topo_app/core/analytics/data/web_tag.dart';

WebTag openPageTag(String measurementId) => const _NoTag();

final class _NoTag implements WebTag {
  const _NoTag();

  @override
  void hold() {}

  @override
  void set(Map<String, Object?> values) {}

  @override
  void userProperties(Map<String, String?> values) {}

  @override
  Future<void> release(bool Function() wanted) async {}
}
