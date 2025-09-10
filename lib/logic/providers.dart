import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/marvel_api.dart';
import '../data/marvel_repository.dart';
import '../data/models.dart';


final apiProvider = Provider((_) => MarvelApi());
final repoProvider = Provider((ref) => MarvelRepository(ref.read(apiProvider)));


class CharactersState {
  final List<CharacterSummary> items;
  final bool isLoading;
  final bool hasMore;
  final String query;
  final int offset;

  const CharactersState({
    required this.items,
    required this.isLoading,
    required this.hasMore,
    required this.query,
    required this.offset,
  });

  factory CharactersState.initial() => const CharactersState(
        items: [],
        isLoading: false,
        hasMore: true,
        query: '',
        offset: 0,
      );

  CharactersState copyWith({
    List<CharacterSummary>? items,
    bool? isLoading,
    bool? hasMore,
    String? query,
    int? offset,
  }) {
    return CharactersState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      query: query ?? this.query,
      offset: offset ?? this.offset,
    );
  }
}

class CharactersNotifier extends StateNotifier<CharactersState> {
  CharactersNotifier(this.ref) : super(CharactersState.initial());

  final Ref ref;
  static const _pageSize = 20;

  Future<void> ensureFirstPage() async {
    if (state.items.isEmpty && !state.isLoading) {
      await refresh();
    }
  }

  Future<void> updateQuery(String q) async {
    final query = q.trim();
    state = CharactersState.initial().copyWith(query: query);
    Future.microtask(loadMore);
  }

  Future<void> refresh() async {
    state = CharactersState.initial().copyWith(query: state.query);
    await loadMore();
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;

    state = state.copyWith(isLoading: true);

    final repo = ref.read(repoProvider);
    final res = await repo.listCharacters(
      offset: state.offset,
      limit: _pageSize,
      query: state.query.isEmpty ? null : state.query,
    );

    final newItems = [...state.items, ...res.items];
    final newOffset = state.offset + res.count;
    final hasMore = newOffset < res.total;

    state = state.copyWith(
      items: newItems,
      offset: newOffset,
      hasMore: hasMore,
      isLoading: false,
    );
  }
}

final charactersProvider =
    StateNotifierProvider<CharactersNotifier, CharactersState>(
  (ref) => CharactersNotifier(ref),
);


final characterDescriptionProvider =
    FutureProvider.autoDispose.family<String, int>((ref, characterId) async {
  final repo = ref.read(repoProvider);
  return repo.characterDescription(characterId);
});

final relatedProvider = FutureProvider.autoDispose
    .family<Map<String, List<ResourceItem>>, int>((ref, characterId) async {
  final repo = ref.read(repoProvider);
  return repo.characterRelated(characterId);
});

final characterLinksProvider = FutureProvider.autoDispose
    .family<Map<String, String>, int>((ref, characterId) async {
  final repo = ref.read(repoProvider);
  return repo.characterUrls(characterId);
});


class SearchState {
  final List<CharacterSummary> items;
  final bool isLoading;
  final bool hasMore;
  final String query;

  const SearchState({
    required this.items,
    required this.isLoading,
    required this.hasMore,
    required this.query,
  });

  factory SearchState.initial() =>
      const SearchState(items: [], isLoading: false, hasMore: true, query: '');

  SearchState copyWith({
    List<CharacterSummary>? items,
    bool? isLoading,
    bool? hasMore,
    String? query,
  }) {
    return SearchState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      query: query ?? this.query,
    );
  }
}

class SearchNotifier extends StateNotifier<SearchState> {
  SearchNotifier(this.ref) : super(SearchState.initial());
  final Ref ref;

  static const _pageSize = 20;
  int _offset = 0;

  int _token = 0;

  void clear() {
    _offset = 0;
    _token++;
    state = SearchState.initial();
  }

  Future<void> updateQuery(String q) async {
    final query = q.trim();

    _offset = 0;
    _token++;
    final token = _token;

    state = SearchState.initial().copyWith(
      query: query,
      isLoading: query.isNotEmpty,
    );

    if (query.isEmpty) return;
    await _loadMoreForToken(token);
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore || state.query.isEmpty) return;
    await _loadMoreForToken(_token);
  }

  Future<void> _loadMoreForToken(int token) async {
    if (token != _token) return;

    state = state.copyWith(isLoading: true);

    final repo = ref.read(repoProvider);
    final res = await repo.listCharacters(
      offset: _offset,
      limit: _pageSize,
      query: state.query,
    );

    if (token != _token) return; 
    _offset += res.count;
    state = state.copyWith(
      isLoading: false,
      hasMore: _offset < res.total,
      items: [...state.items, ...res.items],
    );
  }
}

final searchProvider =
    StateNotifierProvider.autoDispose<SearchNotifier, SearchState>(
  (ref) => SearchNotifier(ref),
);
