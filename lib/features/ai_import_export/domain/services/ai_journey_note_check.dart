import 'package:comprei_no_topo_app/core/utils/ai_text_rules.dart';

/// Por que a nota da Travessia foi descartada. É uma resposta inválida só da
/// nota: o boletim continua válido, e não há cota nem indisponibilidade.
enum AiJourneyNoteIssue { notText, empty, tooLong, money, advice }

/// A nota que pode ser exibida, ou o motivo do descarte. Os dois nulos: a
/// resposta não trouxe nota, como na API anterior.
typedef AiJourneyNoteCheck = ({String? note, AiJourneyNoteIssue? issue});

const maxJourneyNote = 280;

/// Confere a nota que veio na resposta do boletim. Nunca corrige nem corta: o
/// que não passa inteiro é descartado.
AiJourneyNoteCheck checkAiJourneyNote(Object? raw) {
  AiJourneyNoteCheck reject(AiJourneyNoteIssue issue) =>
      (note: null, issue: issue);
  if (raw == null) return (note: null, issue: null);
  if (raw is! String) return reject(AiJourneyNoteIssue.notText);
  final note = raw.trim();
  if (note.isEmpty) return reject(AiJourneyNoteIssue.empty);
  if (note.length > maxJourneyNote) return reject(AiJourneyNoteIssue.tooLong);
  if (mentionsMoney(note)) return reject(AiJourneyNoteIssue.money);
  if (mentionsAdvice(note)) return reject(AiJourneyNoteIssue.advice);
  return (note: note, issue: null);
}
