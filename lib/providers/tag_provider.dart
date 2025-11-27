import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/tag_model.dart';
import '../services/tag_service.dart';

final tagServiceProvider = Provider((ref) => TagService());

class TagState {
  final bool isLoading;
  final List<TagModel> tags;
  final String? error;

  TagState({
    this.isLoading = false,
    this.tags = const [],
    this.error,
  });

  TagState copyWith({
    bool? isLoading,
    List<TagModel>? tags,
    String? error,
  }) {
    return TagState(
      isLoading: isLoading ?? this.isLoading,
      tags: tags ?? this.tags,
      error: error,
    );
  }
}

class TagNotifier extends StateNotifier<TagState> {
  final TagService _tagService;

  TagNotifier(this._tagService) : super(TagState()) {
    loadTags();
  }

  Future<void> loadTags() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final tags = await _tagService.getAllTags();
      state = state.copyWith(
        isLoading: false,
        tags: tags,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> createTag(String name) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _tagService.createTag(name);
      await loadTags();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> deleteTag(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _tagService.deleteTag(id);
      await loadTags();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }
}

final tagProvider = StateNotifierProvider<TagNotifier, TagState>((ref) {
  return TagNotifier(ref.read(tagServiceProvider));
});
