import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart';
import '../logic/providers.dart';
import '../theme.dart';
import 'widgets.dart';

class CharactersPage extends ConsumerStatefulWidget {
  const CharactersPage({super.key});

  @override
  ConsumerState<CharactersPage> createState() => _CharactersPageState();
}

class _CharactersPageState extends ConsumerState<CharactersPage> {
  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(charactersProvider.notifier).refresh();
    });

    _controller.addListener(() {
      final st = ref.read(charactersProvider);
      if (_controller.position.pixels >
              _controller.position.maxScrollExtent - 400 &&
          !st.isLoading &&
          st.hasMore) {
        ref.read(charactersProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openSearch() async {
    await context.push('/search');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(charactersProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        toolbarHeight: 64,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        title: Image.asset('assets/marvel_logo.png', height: 36),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black, Color(0xE6000000), Color(0x00000000)],
              stops: [0.0, 0.75, 1.0],
            ),
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(0.5),
          child: Divider(height: 0.5, thickness: 0.5, color: Colors.white12),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _openSearch,
            tooltip: 'Search',
          ),
        ],
      ),
      body: RefreshIndicator.adaptive(
        color: Theme.of(context).colorScheme.primary,
        onRefresh: () => ref.read(charactersProvider.notifier).refresh(),
        child: CustomScrollView(
          controller: _controller,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              sliver: SliverList.separated(
                itemCount: state.items.length + (state.hasMore ? 1 : 0),
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  if (index >= state.items.length) {
                    return Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: kEdgePadding),
                      child: shimmerBox(height: 260),
                    );
                  }
                  final c = state.items[index];
                  return _CharacterCard(item: c);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CharacterCard extends StatelessWidget {
  const _CharacterCard({required this.item});
  final CharacterSummary item;

  @override
  Widget build(BuildContext context) {
    final title = item.name;
    final imageUrl = item.thumb.url(variant: 'landscape_incredible');

    return GestureDetector(
      onTap: () => context.push(
        Uri(
          path: '/character/${item.id}',
          queryParameters: {'name': item.name, 'thumb': imageUrl},
        ).toString(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: kEdgePadding),
        child: Stack(
          alignment: Alignment.bottomLeft,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9, 
              child: NetworkThumb(url: imageUrl, radius: 18),
            ),

            Positioned(
              left: 18,
              bottom: 18,
              child: _SlantedLabel(
                text: title,
                textStyle: Theme.of(context)
                    .textTheme
                    .titleLarge!
                    .copyWith(color: Colors.black, fontWeight: FontWeight.w700),
                slant: 14,
                horizontalPadding: 18,
                verticalPadding: 10,
                elevation: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlantedLabel extends StatelessWidget {
  const _SlantedLabel({
    required this.text,
    required this.textStyle,
    this.slant = 12,
    this.horizontalPadding = 16,
    this.verticalPadding = 8,
    this.elevation = 4,
  });

  final String text;
  final TextStyle textStyle;
  final double slant;
  final double horizontalPadding;
  final double verticalPadding;
  final double elevation;

  @override
  Widget build(BuildContext context) {
    final child = ClipPath(
      clipper: _ParallelogramClipper(slant),
      child: Container(
        color: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: verticalPadding,
        ),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textStyle,
        ),
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.25),
          blurRadius: elevation,
          offset: const Offset(0, 2),
        )
      ]),
      child: child,
    );
  }
}

class _ParallelogramClipper extends CustomClipper<Path> {
  _ParallelogramClipper(this.slant);
  final double slant;

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final s = slant.clamp(0.0, w / 3);

    final p = Path()
      ..moveTo(s, 0) 
      ..lineTo(w - s, 0) 
      ..lineTo(w, h) 
      ..lineTo(0, h) 
      ..close();
    return p;
  }

  @override
  bool shouldReclip(covariant _ParallelogramClipper oldClipper) =>
      oldClipper.slant != slant;
}
