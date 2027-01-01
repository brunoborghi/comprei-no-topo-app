import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/letter.dart';

abstract final class LetterCopy {
  static const notWritten = 'A carta desta semana ainda não foi escrita';
  static const notWrittenMessage =
      'A IA escreve uma carta por semana a partir dos achados da carteira.';
  static const write = 'Escrever agora';
  static const writing = 'Escrevendo';
  static const nothingNew = 'Nada novo esta semana';
  static const nothingNewMessage =
      'Nenhum achado nem marco novo. A carta volta quando houver o que contar.';
  static const archive = 'Cartas anteriores';
  static const noArchive = 'Nenhuma carta anterior';
  static const noArchiveMessage =
      'As próximas cartas ficam guardadas aqui por 26 semanas.';
  static const backToCurrent = 'Voltar para esta semana';
  static const subject = 'a carta';

  /// "Carta desta semana" ou "Semana de 21/12/2026".
  static String title(Letter letter, {required bool current}) =>
      current ? 'Carta desta semana' : week(letter);

  static String week(Letter letter) =>
      'Semana de ${CntFormat.dateBr(letter.weekStart)}';

  static const journeyOnly = 'Marcos da Travessia';

  static String items(Letter letter) => letter.items.isEmpty
      ? journeyOnly
      : CntFormat.plural(letter.items.length, 'achado', 'achados');
}
