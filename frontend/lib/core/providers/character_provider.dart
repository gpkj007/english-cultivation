import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../network/api_client.dart';
import '../models/character_models.dart';

class CharacterState {
  final bool loading;
  final String? error;
  final List<CharacterSummary> characters;
  final CharacterDetail? activeCharacter;
  const CharacterState({this.loading = false, this.error, this.characters = const [], this.activeCharacter});
  CharacterState copyWith({bool? loading, String? error, List<CharacterSummary>? characters, CharacterDetail? activeCharacter}) =>
      CharacterState(
        loading: loading ?? this.loading,
        error: error,
        characters: characters ?? this.characters,
        activeCharacter: activeCharacter ?? this.activeCharacter,
      );
}

class CharacterNotifier extends StateNotifier<CharacterState> {
  CharacterNotifier() : super(const CharacterState());

  Future<void> loadCharacters() async {
    state = state.copyWith(loading: true, error: null);
    try {
      final response = await apiClient.get('/characters');
      final list = (response.data['characters'] as List)
          .map((e) => CharacterSummary.fromJson(e as Map<String, dynamic>))
          .toList();
      state = state.copyWith(loading: false, characters: list);
      if (list.isNotEmpty && state.activeCharacter == null) {
        loadCharacterDetail(list.first.id);
      }
    } on DioException catch (e) {
      state = state.copyWith(loading: false, error: e.response?.data?['error'] as String? ?? 'Failed to load characters');
    }
  }

  Future<void> loadCharacterDetail(int id) async {
    try {
      final response = await apiClient.get('/characters/$id');
      state = state.copyWith(activeCharacter: CharacterDetail.fromJson(response.data));
    } on DioException catch (_) {}
  }

  Future<CharacterDetail?> createCharacter({required String name, required int grade, required String textbookVer}) async {
    try {
      final response = await apiClient.post('/characters', data: {
        'name': name,
        'grade': grade,
        'school': '',
        'textbook_ver': textbookVer,
      });
      await loadCharacters();
      return CharacterDetail.fromJson(response.data);
    } on DioException catch (e) {
      state = state.copyWith(error: e.response?.data?['error'] as String? ?? 'Failed to create character');
      return null;
    }
  }

  Future<bool> activateCharacter(int id) async {
    try {
      await apiClient.post('/characters/$id/activate');
      await loadCharacterDetail(id);
      return true;
    } on DioException catch (_) {
      return false;
    }
  }
}

final characterProvider = StateNotifierProvider<CharacterNotifier, CharacterState>((ref) => CharacterNotifier());
