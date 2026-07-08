import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/character_provider.dart';
import '../../../core/providers/practice_provider.dart';
import '../../../core/theme/ancient_theme.dart';
import '../../../shared/widgets/ancient_panel.dart';

class VocabPracticePage extends ConsumerStatefulWidget {
  final int practiceType;
  const VocabPracticePage({super.key, this.practiceType = 1});

  @override
  ConsumerState<VocabPracticePage> createState() => _VocabPracticePageState();
}

class _VocabPracticePageState extends ConsumerState<VocabPracticePage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final charId = ref.read(characterProvider).activeCharacter?.id;
      if (charId != null) {
        ref.read(practiceProvider.notifier).startPractice(charId, widget.practiceType);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(practiceProvider);
    final char = ref.watch(characterProvider).activeCharacter;
    final charId = char?.id;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [AncientColors.bgRadial1, AncientColors.bgRadial2],
          ),
        ),
        child: AncientPanel(
          title: '词 汇 修 炼',
          width: 500,
          height: 580,
          actions: [
            GestureDetector(
              onTap: () {
                final charId = ref.read(characterProvider).activeCharacter?.id;
                if (charId != null) ref.read(characterProvider.notifier).loadCharacterDetail(charId);
                ref.read(practiceProvider.notifier).reset();
                context.go('/practice');
              },
              child: const Text('◀ 返回', style: TextStyle(color: AncientColors.gold, fontSize: 14)),
            ),
          ],
          child: _buildContent(state, charId),
        ),
      ),
    );
  }

  Widget _buildContent(PracticeState state, int? charId) {
    switch (state.status) {
      case PracticeStatus.idle:
      case PracticeStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case PracticeStatus.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: AncientColors.accentRed, size: 48),
                const SizedBox(height: 12),
                Text(state.error ?? '修炼出错', style: const TextStyle(color: AncientColors.textMuted)),
                const SizedBox(height: 20),
                _ancientBtn('重 试', () {
                  final charId = ref.read(characterProvider).activeCharacter?.id;
                  if (charId != null) ref.read(characterProvider.notifier).loadCharacterDetail(charId);
                  ref.read(practiceProvider.notifier).reset();
                  context.go('/practice');
                }),
              ],
            ),
          ),
        );
      case PracticeStatus.finished:
        return _buildResult(state, charId);
      case PracticeStatus.questioning:
      case PracticeStatus.answering:
        return _buildQuestion(state, charId);
    }
  }

  Widget _buildQuestion(PracticeState state, int? charId) {
    final q = state.question;
    final last = state.lastAnswer;
    if (q == null) {
      return const Center(child: Text('正在获取题目...', style: TextStyle(color: AncientColors.textMuted)));
    }

    final isLoading = state.status == PracticeStatus.answering;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${state.totalAnswered + 1} 题', style: const TextStyle(color: AncientColors.textMuted, fontSize: 13)),
              if (state.session != null)
                Text('灵力 ${state.session!.currentEnergy}', style: const TextStyle(color: AncientColors.woodLight, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 24),
          const Spacer(),
          Stack(
            alignment: Alignment.center,
            children: [
              Column(
                children: [
                  Text(q.word, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AncientColors.textDark, letterSpacing: 2)),
                  const SizedBox(height: 8),
                  if (q.phonetic.isNotEmpty)
                    Text('/${q.phonetic}/', style: const TextStyle(fontSize: 16, color: AncientColors.textMuted)),
                ],
              ),
              if (last != null && last.correct) _buildReward(),
            ],
          ),
          const SizedBox(height: 32),
          ...List.generate(4, (i) {
            final isSelected = last != null && i == state.lastChoiceIdx;
            final isWrong = last != null && !last.correct && i == state.lastChoiceIdx;
            Color borderColor = AncientColors.subBorder;
            if (last != null && i == state.lastChoiceIdx) {
              borderColor = last.correct ? const Color(0xFF28A745) : const Color(0xFFDC3545);
            }
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isWrong ? const Color(0xFFF8D7DA) : (isSelected ? const Color(0xFFD4EDDA) : AncientColors.inputBg),
                  foregroundColor: AncientColors.textDark,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                    side: BorderSide(color: borderColor, width: isSelected ? 2 : 1),
                  ),
                ),
                onPressed: isLoading || last != null ? null : () {
                  if (charId != null) {
                    ref.read(practiceProvider.notifier).submitAnswer(charId, i);
                  }
                },
                child: Text(q.choices[i], style: const TextStyle(fontSize: 15, color: AncientColors.textDark, fontFamily: 'SimSun')),
              ),
            );
          }),
          if (last != null) ...[
            if (!last.correct) ...[
              const SizedBox(height: 8),
              Text('✗ 错误：${last.definition}', style: const TextStyle(
                fontSize: 14,
                color: AncientColors.accentRed,
                fontWeight: FontWeight.bold,
              )),
            ],
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AncientColors.btnTop,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                onPressed: () {
                  if (state.totalAnswered >= 10) {
                    if (charId != null) {
                      ref.read(practiceProvider.notifier).finishPractice(charId);
                    }
                  } else {
                    if (charId != null) {
                      ref.read(practiceProvider.notifier).nextQuestion(charId);
                    }
                  }
                },
                child: Text(state.totalAnswered >= 10 ? '结 束 修 炼' : '下 一 题', style: const TextStyle(fontSize: 16, letterSpacing: 4)),
              ),
            ),
          ],
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildResult(PracticeState state, int? charId) {
    final r = state.result;
    if (r == null) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(r.correctCount >= r.totalQuestions * 0.8 ? '🎉 法力精进！' : '📖 继续努力', style: const TextStyle(fontSize: 28, color: AncientColors.textDark)),
          const SizedBox(height: 20),
          _resultRow('答题数', '${r.totalQuestions}'),
          _resultRow('正确数', '${r.correctCount}'),
          _resultRow('得分', '${r.score}'),
          _resultRow('修为', '+${r.expGained}'),
          _resultRow('剩余灵力', '${r.energyLeft}'),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AncientColors.btnTop,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              onPressed: () {
                final charId = ref.read(characterProvider).activeCharacter?.id;
                if (charId != null) ref.read(characterProvider.notifier).loadCharacterDetail(charId);
                ref.read(practiceProvider.notifier).reset();
                context.go('/practice');
              },
              child: const Text('返回洞府', style: TextStyle(fontSize: 16, letterSpacing: 4)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 15, color: AncientColors.textMuted)),
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AncientColors.textDark)),
        ],
      ),
    );
  }
}

Widget _buildReward() {
  return SizedBox(
    height: 80,
    child: Stack(
      alignment: Alignment.center,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 1000),
          builder: (_, v, _) {
            final fade = v < 0.2 ? 1.0 : (1.0 - (v - 0.2) / 0.8);
            return Opacity(
              opacity: fade,
              child: Transform.translate(
                offset: Offset(0, -50 * v),
                child: const Text('✦ 修 为 +5 ✦',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 6,
                    shadows: [
                      Shadow(color: Color(0xFFFFD700), blurRadius: 20),
                      Shadow(color: Color(0xFFFFA500), blurRadius: 40),
                      Shadow(color: Color(0xFFFF4500), blurRadius: 60),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 1000),
          builder: (_, v, _) {
            final scale = 1.0 + v * 0.8;
            final fade = v < 0.15 ? 1.0 : (1.0 - (v - 0.15) / 0.85);
            return Opacity(
              opacity: fade * 0.6,
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: v < 0.15 ? 1.0 : (1.0 - (v - 0.15) / 0.85)), width: 3),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFFFFD700).withValues(alpha: (fade * 0.3)), blurRadius: 30, spreadRadius: 10),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        _sparkle(80, -15, 0.3),
        _sparkle(-70, 20, 0.5),
        _sparkle(60, 30, 0.7),
        _sparkle(-55, -10, 0.4),
        _sparkle(30, -25, 0.6),
        _sparkle(-40, 35, 0.8),
      ],
    ),
  );
}

Widget _sparkle(double dx, double dy, double delay) {
  return TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.0, end: 1.0),
    duration: const Duration(milliseconds: 700),
    builder: (_, v, _) {
      final visible = v > delay;
      if (!visible) return const SizedBox();
      final sv = (v - delay) / (1.0 - delay);
      return Opacity(
        opacity: 1.0 - sv,
        child: Transform.translate(
          offset: Offset(dx * sv, -30 * sv),
          child: Text('✦', style: TextStyle(fontSize: 16 + 8 * (1.0 - sv), color: const Color(0xFFFFD700), shadows: const [
            Shadow(color: Color(0xFFFFA500), blurRadius: 10),
          ])),
        ),
      );
    },
  );
}

Widget _ancientBtn(String label, VoidCallback? onPressed) {
  return SizedBox(
    width: 200,
    height: 44,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AncientColors.btnTop,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      onPressed: onPressed,
      child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 4)),
    ),
  );
}
