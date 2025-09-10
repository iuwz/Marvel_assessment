import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/models.dart';
import '../logic/providers.dart';
import '../theme.dart';
import 'widgets.dart';
import 'cover_viewer_page.dart';

class CharacterDetailPage extends ConsumerWidget {
  const CharacterDetailPage({
    super.key,
    required this.characterId,
    this.characterName,
    this.characterThumb,
  });

  final int characterId;
  final String? characterName;
  final String? characterThumb;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final related = ref.watch(relatedProvider(characterId));
    final desc = ref.watch(characterDescriptionProvider(characterId));
    final links = ref.watch(characterLinksProvider(characterId));

    final size = MediaQuery.of(context).size;
    final heroHeight = size.width * 9 / 16; 

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: characterThumb != null
                ? Image.network(characterThumb!, fit: BoxFit.cover)
                : const SizedBox.shrink(),
          ),
          Positioned.fill(
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x33000000),
                    Color(0xB30E141A),
                    Color(0xFF0E141A),
                  ],
                  stops: [0.0, 0.45, 0.75],
                ),
              ),
            ),
          ),

          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: SizedBox(
                  width: double.infinity,
                  height: heroHeight, 
                  child: characterThumb != null
                      ? Center(
                          child: Image.network(
                            characterThumb!,
                            fit: BoxFit.contain,
                            alignment:
                                Alignment.center, 
                          ),
                        )
                      : _missingCardBig(),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                    kEdgePadding, 12, kEdgePadding, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('NAME', style: _sectionCaption(context)),
                      const SizedBox(height: 4),
                      Text(
                        characterName ?? '—',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 16),
                      Text('DESCRIPTION', style: _sectionCaption(context)),
                      const SizedBox(height: 6),
                      desc.when(
                        loading: () => shimmerBox(
                            height: 60, radius: BorderRadius.circular(8)),
                        error: (_, __) => Text(
                          'Description is not available from the API.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        data: (text) => Text(
                          text.trim().isEmpty
                              ? 'Description is not available from the API.'
                              : text,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              related.when(
                data: (m) => _Sections(m: m),
                loading: () => SliverToBoxAdapter(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: kEdgePadding),
                    child: shimmerBox(height: 160),
                  ),
                ),
                error: (e, st) => SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(kEdgePadding),
                    child: Text(
                      'Failed to load related content',
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.primary),
                    ),
                  ),
                ),
              ),

              links.when(
                data: (map) {
                  final order = ['detail', 'wiki', 'comiclink'];
                  final items = <_LinkRow>[];
                  for (final k in order) {
                    final url = map[k];
                    if (url != null && url.isNotEmpty) {
                      items.add(_LinkRow(
                        type: k,
                        label: _labelFor(k),
                        url: url,
                        subject: characterName,
                      ));
                    }
                  }
                  if (items.isEmpty) {
                    return const SliverToBoxAdapter(child: SizedBox.shrink());
                  }
                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                        kEdgePadding, 12, kEdgePadding, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('RELATED LINKS',
                              style: _sectionCaption(context)),
                          const SizedBox(height: 10),
                          ...items,
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  );
                },
                loading: () =>
                    const SliverToBoxAdapter(child: SizedBox(height: 16)),
                error: (_, __) =>
                    const SliverToBoxAdapter(child: SizedBox.shrink()),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(left: 8, top: 8),
              child: IconButton(
                icon: const Icon(Icons.chevron_left,
                    color: Colors.white, size: 28),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withOpacity(0.35),
                ),
                onPressed: () => context.pop(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _sectionCaption(BuildContext context) =>
      Theme.of(context).textTheme.labelLarge!.copyWith(
            color: const Color(0xFFCC3C41),
            letterSpacing: 1.1,
          );

  Widget _missingCardBig() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.image_not_supported_outlined,
              size: 36, color: Colors.white30),
          SizedBox(height: 8),
          Text(
            'Image not available\n(from Marvel API)',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54),
          ),
        ],
      ),
    );
  }
}

class _Sections extends StatelessWidget {
  const _Sections({required this.m});
  final Map<String, List<ResourceItem>> m;

  @override
  Widget build(BuildContext context) {
    final widgets = <Widget>[];

    void maybeAdd(String key, String title) {
      final items = m[key] ?? const [];
      if (items.isEmpty) return;
      widgets.add(_HorizontalSection(title: title, items: items));
      widgets.add(const SizedBox(height: 18));
    }

    maybeAdd('comics', 'COMICS');
    maybeAdd('series', 'SERIES');
    maybeAdd('stories', 'STORIES');
    maybeAdd('events', 'EVENTS');

    if (widgets.isEmpty) {
      widgets.add(Padding(
        padding: const EdgeInsets.symmetric(horizontal: kEdgePadding),
        child: Text('No related content',
            style: Theme.of(context).textTheme.bodyMedium),
      ));
    }

    return SliverList(delegate: SliverChildListDelegate(widgets));
  }
}

class _HorizontalSection extends StatelessWidget {
  const _HorizontalSection({required this.title, required this.items});
  final String title;
  final List<ResourceItem> items;

  bool _usable(Thumbnail? t) =>
      t != null && !t.path.contains('image_not_available');

  @override
  Widget build(BuildContext context) {
    final gallery = <GalleryItem>[];
    for (final it in items) {
      if (_usable(it.thumb)) {
        gallery.add(GalleryItem(url: it.thumb!.url(), title: it.title));
      } else {
        gallery.add(const GalleryItem(url: '', title: null));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: kEdgePadding, vertical: 6),
          child: Text(
            title,
            style: Theme.of(context)
                .textTheme
                .labelLarge!
                .copyWith(color: const Color(0xFFCC3C41), letterSpacing: 1.1),
          ),
        ),
        SizedBox(
          height: 252,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: kEdgePadding),
            scrollDirection: Axis.horizontal,
            itemBuilder: (_, i) {
              final it = items[i];
              final hasImage = _usable(it.thumb);
              final imageUrl = hasImage ? it.thumb!.url() : null;

              return GestureDetector(
                onTap: hasImage
                    ? () {
                        final filtered = <GalleryItem>[];
                        final indexMap = <int>[];
                        for (var j = 0; j < gallery.length; j++) {
                          final g = gallery[j];
                          if (g.url.isNotEmpty) {
                            indexMap.add(j);
                            filtered.add(g);
                          }
                        }
                        final mappedIndex = indexMap.indexOf(i);
                        if (mappedIndex < 0) return;
                        context.push(
                          '/cover',
                          extra: GalleryArgs(
                            items: filtered,
                            initialIndex: mappedIndex,
                          ),
                        );
                      }
                    : null,
                child: SizedBox(
                  width: 148,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(
                        aspectRatio: 3 / 4,
                        child: hasImage
                            ? Padding(
                                padding: const EdgeInsets.all(2),
                                child: NetworkThumb(
                                  url: imageUrl!,
                                  fit: BoxFit.contain,
                                ),
                              )
                            : _missingCardSmall(),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        it.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemCount: items.length,
          ),
        ),
      ],
    );
  }

  Widget _missingCardSmall() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        color: const Color(0xFF121A21),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.image_not_supported_outlined,
                  size: 28, color: Colors.white30),
              SizedBox(height: 6),
              Text(
                'Image not available\n(from Marvel API)',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.type,
    required this.label,
    required this.url,
    this.subject,
  });

  final String type;
  final String label;
  final String url;
  final String? subject;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final primary = _fixExternalUrl(url);
        Uri toOpen = primary;

        final ok = await _urlLooksReachable(primary);
        if (!ok) {
          final fb = _fallbackUri(type: type, subject: subject);
          if (fb != null) toOpen = fb;
        }

        final launched =
            await launchUrl(toOpen, mode: LaunchMode.externalApplication);
        if (!launched && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Couldn't open link")),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white70),
          ],
        ),
      ),
    );
  }
}

Uri _fixExternalUrl(String raw) {
  var s = raw.trim();
  if (s.startsWith('//')) s = 'https:$s';
  if (!s.startsWith('http://') && !s.startsWith('https://')) s = 'https://$s';
  s = s.replaceFirst(RegExp(r'^http://'), 'https://');
  try {
    return Uri.parse(s);
  } catch (_) {
    return Uri.parse(Uri.encodeFull(s));
  }
}

Future<bool> _urlLooksReachable(Uri uri) async {
  try {
    final dio = Dio(BaseOptions(
      followRedirects: true,
      validateStatus: (_) => true,
      connectTimeout: const Duration(seconds: 3),
      receiveTimeout: const Duration(seconds: 3),
    ));
    final res = await dio.requestUri(uri, options: Options(method: 'HEAD'));
    final code = res.statusCode ?? 0;
    return code >= 200 && code < 400;
  } catch (_) {
    return false;
  }
}

Uri? _fallbackUri({required String type, String? subject}) {
  if (subject == null || subject.trim().isEmpty) return null;
  final q = Uri.encodeComponent(subject.trim());

  switch (type) {
    case 'wiki':
      return Uri.parse('https://marvel.fandom.com/wiki/$q');
    case 'detail':
      return Uri.parse('https://www.marvel.com/search?query=$q');
    default:
      return null; 
  }
}

String _labelFor(String type) {
  switch (type) {
    case 'detail':
      return 'Detail';
    case 'wiki':
      return 'Wiki';
    case 'comiclink':
      return 'Comiclink';
    default:
      return type;
  }
}
