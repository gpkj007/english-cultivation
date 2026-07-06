class CharacterDetail {
  final int id;
  final String name;
  final String? avatarUrl;
  final String school;
  final int grade;
  final String textbookVer;
  final int realmId;
  final String realmName;
  final int subStage;
  final int exp;
  final int maxExp;
  final int totalExp;
  final String spiritRoot;
  final String? spiritRootIcon;
  final int currentEnergy;
  final int maxEnergy;
  final int fatigueLevel;
  final int consecutiveDays;
  final int totalPracticeDays;
  final int breakthroughCount;

  CharacterDetail({
    required this.id,
    required this.name,
    this.avatarUrl,
    required this.school,
    required this.grade,
    required this.textbookVer,
    required this.realmId,
    required this.realmName,
    required this.subStage,
    required this.exp,
    required this.maxExp,
    required this.totalExp,
    required this.spiritRoot,
    this.spiritRootIcon,
    required this.currentEnergy,
    required this.maxEnergy,
    required this.fatigueLevel,
    required this.consecutiveDays,
    required this.totalPracticeDays,
    required this.breakthroughCount,
  });

  factory CharacterDetail.fromJson(Map<String, dynamic> json) => CharacterDetail(
    id: json['id'] as int,
    name: json['name'] as String,
    avatarUrl: json['avatar_url'] as String?,
    school: json['school'] as String? ?? '',
    grade: json['grade'] as int,
    textbookVer: json['textbook_ver'] as String? ?? '',
    realmId: json['realm_id'] as int,
    realmName: json['realm_name'] as String,
    subStage: json['sub_stage'] as int,
    exp: json['exp'] as int? ?? 0,
    maxExp: json['max_exp'] as int? ?? 0,
    totalExp: json['total_exp'] as int? ?? 0,
    spiritRoot: json['spirit_root'] as String? ?? '',
    spiritRootIcon: json['spirit_root_icon'] as String?,
    currentEnergy: json['current_energy'] as int? ?? 100,
    maxEnergy: json['max_energy'] as int? ?? 100,
    fatigueLevel: json['fatigue_level'] as int? ?? 0,
    consecutiveDays: json['consecutive_days'] as int? ?? 0,
    totalPracticeDays: json['total_practice_days'] as int? ?? 0,
    breakthroughCount: json['breakthrough_count'] as int? ?? 0,
  );
}

class CharacterSummary {
  final int id;
  final String name;
  final int realmId;
  final String realmName;
  final int subStage;
  final int exp;
  final String spiritRoot;
  final int grade;

  CharacterSummary({
    required this.id,
    required this.name,
    required this.realmId,
    required this.realmName,
    required this.subStage,
    required this.exp,
    required this.spiritRoot,
    required this.grade,
  });

  factory CharacterSummary.fromJson(Map<String, dynamic> json) => CharacterSummary(
    id: json['id'] as int,
    name: json['name'] as String,
    realmId: json['realm_id'] as int,
    realmName: json['realm_name'] as String,
    subStage: json['sub_stage'] as int,
    exp: json['exp'] as int? ?? 0,
    spiritRoot: json['spirit_root'] as String? ?? '',
    grade: json['grade'] as int,
  );
}
