import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'ui/characters_page.dart';
import 'ui/character_detail_page.dart';
import 'ui/cover_viewer_page.dart';
import 'ui/search_page.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

final _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (_, __) => const CharactersPage(),
      routes: [
        GoRoute(
          path: 'character/:id',
          builder: (ctx, state) {
            final idStr = state.pathParameters['id'] ?? '0';
            final id = int.tryParse(idStr) ?? 0;

            final name = state.uri.queryParameters['name'];
            final thumb = state.uri.queryParameters['thumb'];
            return CharacterDetailPage(
              characterId: id,
              characterName: name,
              characterThumb: (thumb == null || thumb.isEmpty) ? null : thumb,
            );
          },
        ),

        GoRoute(
          path: 'cover',
          builder: (ctx, state) {
            final extra = state.extra;
            if (extra is GalleryArgs) {
              return CoverViewerPage(args: extra);
            }

            final url = state.uri.queryParameters['url'];
            final title = state.uri.queryParameters['title'];
            if (url == null || url.isEmpty) {

              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (ctx.mounted) ctx.pop();
              });
              return const SizedBox.shrink();
            }
            final items = [GalleryItem(url: url, title: title)];
            return CoverViewerPage(
              args: GalleryArgs(items: items, initialIndex: 0),
            );
          },
        ),

        GoRoute(
          path: 'search',
          builder: (ctx, state) => const SearchPage(),
        ),
      ],
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Marvel Browser',
      routerConfig: _router,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0E141A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFCC3C41),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Inter_regular', 
      ),
    );
  }
}
