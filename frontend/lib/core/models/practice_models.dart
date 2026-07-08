class SessionStartResp {
  final int sessionId;
  final int currentEnergy;
  final int maxEnergy;
  final double multiplier;

  SessionStartResp({required this.sessionId, required this.currentEnergy, required this.maxEnergy, required this.multiplier});

  factory SessionStartResp.fromJson(Map<String, dynamic> json) => SessionStartResp(
    sessionId: json['session_id'] as int,
    currentEnergy: json['current_energy'] as int,
    maxEnergy: json['max_energy'] as int,
    multiplier: (json['multiplier'] as num).toDouble(),
  );
}

class Question {
  final int vocabId;
  final String word;
  final String phonetic;
  final List<String> choices;
  final int correct;

  Question({required this.vocabId, required this.word, required this.phonetic, required this.choices, required this.correct});

  factory Question.fromJson(Map<String, dynamic> json) => Question(
    vocabId: json['vocab_id'] as int,
    word: json['word'] as String,
    phonetic: json['phonetic'] as String? ?? '',
    choices: (json['choices'] as List).cast<String>(),
    correct: json['correct'] as int,
  );
}

class AnswerResult {
  final bool correct;
  final String definition;
  final int proficiency;

  AnswerResult({required this.correct, required this.definition, required this.proficiency});

  factory AnswerResult.fromJson(Map<String, dynamic> json) => AnswerResult(
    correct: json['correct'] as bool,
    definition: json['definition'] as String? ?? '',
    proficiency: json['proficiency'] as int? ?? 0,
  );
}

class SessionFinish {
  final int totalQuestions;
  final int correctCount;
  final int score;
  final int expGained;
  final int energyLeft;

  SessionFinish({required this.totalQuestions, required this.correctCount, required this.score, required this.expGained, required this.energyLeft});

  factory SessionFinish.fromJson(Map<String, dynamic> json) => SessionFinish(
    totalQuestions: json['total_questions'] as int,
    correctCount: json['correct_count'] as int,
    score: json['score'] as int,
    expGained: json['exp_gained'] as int,
    energyLeft: json['energy_left'] as int,
  );
}
