import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_ai.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'question_state.dart';

/// As respostas calculadas e as explicações pedidas à IA.
@injectable
final class QuestionCubit extends Cubit<QuestionState> {
  QuestionCubit() : super(const QuestionLoading());
}
