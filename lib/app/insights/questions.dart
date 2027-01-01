import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/questions_view.dart';
import 'package:flutter/widgets.dart';

/// A fonte da aba Perguntas. Nula enquanto não está ligada.
const InsightSource<QuestionsView>? questionsSource = null;

/// O dono do que a aba lê, acima da página.
Widget questionsHost(Widget child) => child;

void explainAnswer(BuildContext context, QuestionId question) {}
