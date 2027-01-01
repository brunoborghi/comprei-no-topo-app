import 'package:comprei_no_topo_app/core/copy/cnt_failures.dart';
import 'package:comprei_no_topo_app/core/copy/platform_copy.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';

/// O que as telas dizem sobre um texto da IA.
abstract final class InsightAiCopy {
  static const label = 'Gerado por IA';
  static const off = PlatformCopy.aiOff;
  static const dailyLimit = CntFailureCopy.aiDailyLimit;

  /// [subject] com artigo: "a explicação".
  static String failed(String subject) => 'Não foi possível gerar $subject';

  static String remaining(int left) =>
      '${left == 1 ? 'Resta' : 'Restam'} '
      '${CntFormat.plural(left, 'leitura', 'leituras')} com IA hoje.';

  /// "Gerado por IA · 29/12/2026", com [period] no meio quando há um.
  static String signature(DateTime at, {String? period}) =>
      [label, ?period, CntFormat.dateBr(at)].join(' · ');
}
