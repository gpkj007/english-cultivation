import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/practice_models.dart';
import '../network/api_client.dart';

enum PracticeStatus { idle, loading, questioning, answering, finished, error }

class PracticeState {
  final PracticeStatus status;
  final SessionStartResp? session;
  final Question? question;
  final AnswerResult? lastAnswer;
  final int lastChoiceIdx;
  final SessionFinish? result;
  final String? error;
  final int totalAnswered;
  final int totalCorrect;

  const PracticeState({
    this.status = PracticeStatus.idle,
    this.session,
    this.question,
    this.lastAnswer,
    this.lastChoiceIdx = -1,
    this.result,
    this.error,
    this.totalAnswered = 0,
    this.totalCorrect = 0,
  });

  PracticeState copyWith({
    PracticeStatus? status,
    SessionStartResp? session,
    Object? question = _unset,
    Object? lastAnswer = _unset,
    int? lastChoiceIdx,
    SessionFinish? result,
    Object? error = _unset,
    int? totalAnswered,
    int? totalCorrect,
  }) =>
      PracticeState(
        status: status ?? this.status,
        session: session ?? this.session,
        question: identical(question, _unset) ? this.question : question as Question?,
        lastAnswer: identical(lastAnswer, _unset) ? this.lastAnswer : lastAnswer as AnswerResult?,
        lastChoiceIdx: lastChoiceIdx ?? this.lastChoiceIdx,
        result: result ?? this.result,
        error: identical(error, _unset) ? this.error : error as String?,
        totalAnswered: totalAnswered ?? this.totalAnswered,
        totalCorrect: totalCorrect ?? this.totalCorrect,
      );

  static const _unset = Object();
}

class PracticeNotifier extends StateNotifier<PracticeState> {
  PracticeNotifier() : super(const PracticeState());

  Future<void> startPractice(int characterId, int practiceType) async {
    state = state.copyWith(status: PracticeStatus.loading);
    try {
      final response = await apiClient.post('/practice/start', data: {
        'character_id': characterId.toString(),
        'practice_type': practiceType,
      });
      final session = SessionStartResp.fromJson(response.data);
      state = state.copyWith(status: PracticeStatus.questioning, session: session);
      await nextQuestion(characterId);
    } catch (e) {
      state = state.copyWith(status: PracticeStatus.error, error: _extractError(e));
    }
  }

  Future<void> nextQuestion(int characterId) async {
    final session = state.session;
    if (session == null) return;

    try {
      final response = await apiClient.get(
        '/practice/${session.sessionId}/question',
        params: {'character_id': characterId.toString()},
      );
      final question = Question.fromJson(response.data);
      state = state.copyWith(status: PracticeStatus.questioning, question: question, lastAnswer: null, lastChoiceIdx: -1);
    } catch (e) {
      state = state.copyWith(status: PracticeStatus.error, error: _extractError(e));
    }
  }

  Future<void> submitAnswer(int characterId, int choiceIdx) async {
    final session = state.session;
    final question = state.question;
    if (session == null || question == null) return;

    state = state.copyWith(status: PracticeStatus.answering);
    try {
      final response = await apiClient.post('/practice/${session.sessionId}/answer', data: {
        'character_id': characterId.toString(),
        'vocab_id': question.vocabId,
        'choice_idx': choiceIdx,
      });
      final answer = AnswerResult.fromJson(response.data);
      state = state.copyWith(
        status: PracticeStatus.questioning,
        lastAnswer: answer,
        lastChoiceIdx: choiceIdx,
        totalAnswered: state.totalAnswered + 1,
        totalCorrect: answer.correct ? state.totalCorrect + 1 : state.totalCorrect,
      );
    } catch (e) {
      state = state.copyWith(status: PracticeStatus.error, error: _extractError(e));
    }
  }

  Future<void> finishPractice(int characterId) async {
    final session = state.session;
    if (session == null) return;

    try {
      final response = await apiClient.post('/practice/${session.sessionId}/finish', data: {
        'character_id': characterId.toString(),
      });
      final result = SessionFinish.fromJson(response.data);
      state = state.copyWith(status: PracticeStatus.finished, result: result);
    } catch (e) {
      state = state.copyWith(status: PracticeStatus.error, error: _extractError(e));
    }
  }

  void reset() => state = const PracticeState();

  String _extractError(dynamic e) {
    if (e is Exception) return e.toString();
    return 'Practice failed';
  }
}

final practiceProvider = StateNotifierProvider<PracticeNotifier, PracticeState>((ref) => PracticeNotifier());
