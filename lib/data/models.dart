class Thumbnail {
  final String path;
  final String ext;
  const Thumbnail(this.path, this.ext);

  factory Thumbnail.fromJson(Map<String, dynamic> j) =>
      Thumbnail(j['path'] as String, j['extension'] as String);

  String url({String variant = 'portrait_uncanny'}) =>
      '$path/$variant.$ext'.replaceAll('http://', 'https://');
}

class CharacterSummary {
  final int id;
  final String name;
  final Thumbnail thumb;

  CharacterSummary({required this.id, required this.name, required this.thumb});

  factory CharacterSummary.fromJson(Map<String, dynamic> j) => CharacterSummary(
        id: j['id'] as int,
        name: j['name'] as String? ?? '',
        thumb: Thumbnail.fromJson(j['thumbnail'] as Map<String, dynamic>),
      );
}

class ResourceItem {
  final int id;
  final String title;
  final Thumbnail? thumb;
  ResourceItem({required this.id, required this.title, this.thumb});

  factory ResourceItem.fromJson(Map<String, dynamic> j) => ResourceItem(
        id: j['id'],
        title: j['title'] ?? j['name'] ?? '',
        thumb:
            j['thumbnail'] != null ? Thumbnail.fromJson(j['thumbnail']) : null,
      );

  ResourceItem copyWith({int? id, String? title, Thumbnail? thumb}) =>
      ResourceItem(
        id: id ?? this.id,
        title: title ?? this.title,
        thumb: thumb ?? this.thumb,
      );
}

class Paged<T> {
  final List<T> items;
  final int offset, count, total;
  Paged(this.items, this.offset, this.count, this.total);
}
