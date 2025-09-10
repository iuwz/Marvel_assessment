
import 'package:dio/dio.dart';

import 'marvel_api.dart';
import 'models.dart';

class MarvelRepository {
  MarvelRepository(this.api);
  final MarvelApi api;

  
  final Map<int, Thumbnail?> _storyCoverCache = {};

  Future<Paged<CharacterSummary>> listCharacters({
    required int offset,
    int limit = 20,
    String? query,
  }) async {
    final Response<Map<String, dynamic>> res = await api.get(
      '/characters',
      query: {
        'limit': limit,
        'offset': offset,
        if (query != null && query.isNotEmpty) 'nameStartsWith': query,
        'orderBy': 'name',
      },
    );

    final data = res.data!['data'] as Map<String, dynamic>;
    final results = (data['results'] as List).cast<Map<String, dynamic>>();
    final items = results.map((e) => CharacterSummary.fromJson(e)).toList();

    return Paged<CharacterSummary>(
      items,
      data['offset'] as int,
      data['count'] as int,
      data['total'] as int,
    );
  }

  Future<String> characterDescription(int id) async {
    final Response<Map<String, dynamic>> res = await api.get('/characters/$id');
    final data = res.data!['data'] as Map<String, dynamic>;
    final results = (data['results'] as List);
    if (results.isEmpty) return '';
    final desc = (results.first['description'] as String?) ?? '';
    return desc.trim();
  }

  Future<Map<String, String>> characterUrls(int id) async {
    final Response<Map<String, dynamic>> res = await api.get('/characters/$id');
    final data = res.data!['data'] as Map<String, dynamic>;
    final results = (data['results'] as List);
    if (results.isEmpty) return {};
    final urls = (results.first['urls'] as List?) ?? const [];
    final out = <String, String>{};
    for (final u in urls) {
      final t = u['type'] as String?;
      final link = u['url'] as String?;
      if (t != null && link != null && link.isNotEmpty) {
        out[t] = link;
      }
    }
    return out;
  }

  
  Future<Map<String, List<ResourceItem>>> characterRelated(int id) async {
    final responses = await Future.wait<Response<Map<String, dynamic>>>([
      api.get('/characters/$id/comics', query: {'orderBy': '-onsaleDate'}),
      api.get('/characters/$id/series'),
      api.get('/characters/$id/stories'),
      api.get('/characters/$id/events'),
    ]);

    List<ResourceItem> parse(Response<Map<String, dynamic>> r) {
      final data = r.data!['data'] as Map<String, dynamic>;
      final list = (data['results'] as List).cast<Map<String, dynamic>>();
      return list.map((e) => ResourceItem.fromJson(e)).toList();
    }

    bool validThumb(Thumbnail? t) =>
        t != null && !t.path.contains('image_not_available');

    final comics = parse(responses[0]);
    final series = parse(responses[1]);
    var stories = parse(responses[2]);  
    final events = parse(responses[3]);

   
    const deriveCap = 24;
    final indicesNeedingCovers = <int>[];
    for (var i = 0;
        i < stories.length && indicesNeedingCovers.length < deriveCap;
        i++) {
      if (!validThumb(stories[i].thumb)) {
        indicesNeedingCovers.add(i);
      }
    }

    if (indicesNeedingCovers.isNotEmpty) {
      final derivations = await Future.wait(indicesNeedingCovers.map((i) async {
        final storyId = stories[i].id;

        if (_storyCoverCache.containsKey(storyId)) {
          return MapEntry(i, _storyCoverCache[storyId]);
        }

        final t = await storyCoverFromFirstComic(storyId);
        _storyCoverCache[storyId] = t;
        return MapEntry(i, t);
      }));

      for (final entry in derivations) {
        final i = entry.key;
        final thumb = entry.value;
        if (validThumb(thumb)) {
          stories[i] = stories[i].copyWith(thumb: thumb);
        }
      }
    }

    return {
      'comics': comics,
      'series': series,
      'stories': stories,
      'events': events,
    };
  }

  Future<Thumbnail?> storyCoverFromFirstComic(int storyId) async {
    final Response<Map<String, dynamic>> res =
        await api.get('/stories/$storyId/comics', query: {
      'limit': 1,
      'orderBy': '-onsaleDate',
    });

    final data = res.data!['data'] as Map<String, dynamic>;
    final results = (data['results'] as List);
    if (results.isEmpty) return null;

    final thumbJson = results.first['thumbnail'] as Map<String, dynamic>?;
    if (thumbJson == null) return null;
    final t = Thumbnail.fromJson(thumbJson);
    if (t.path.contains('image_not_available')) return null;
    return t;
  }
}
