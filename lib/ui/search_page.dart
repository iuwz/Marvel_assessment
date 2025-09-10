import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../logic/providers.dart';
import '../theme.dart';
import 'widgets.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final _scroll = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });

    _scroll.addListener(() {
      final st = ref.read(searchProvider);
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200 &&
          !st.isLoading &&
          st.hasMore &&
          st.query.isNotEmpty) {
        ref.read(searchProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _scroll.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onQueryChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 150), () {
      ref.read(searchProvider.notifier).updateQuery(q);
    });
  }

  void _onSubmit(String q) {
    _debounce?.cancel();
    ref.read(searchProvider.notifier).updateQuery(q);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0E141A),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              color: const Color(0xFF0E141A),
              padding:
                  const EdgeInsets.only(left: kEdgePadding, right: 8, top: 6),
              child: Row(
                children: [
                  Expanded(
                    child: CupertinoSearchTextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      autofocus: true,
                      placeholder: 'Search…',
                      placeholderStyle: const TextStyle(
                          color: Color(0xFF8E8E93), fontSize: 16),
                      style:
                          const TextStyle(color: Colors.black87, fontSize: 16),
                      backgroundColor: Colors.white,
                      prefixIcon: const Icon(Icons.search,
                          color: Colors.black54, size: 20),
                      suffixIcon: const Icon(Icons.close_rounded,
                          color: Colors.black38, size: 20),
                      onSuffixTap: () {
                        _controller.clear();
                        ref.read(searchProvider.notifier).updateQuery('');
                        _focusNode.requestFocus();
                      },
                      prefixInsets:
                          const EdgeInsetsDirectional.fromSTEB(8, 0, 6, 0),
                      suffixInsets:
                          const EdgeInsetsDirectional.fromSTEB(6, 0, 8, 0),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 10),
                      onChanged: _onQueryChanged, 
                      onSubmitted: _onSubmit, 
                      autocorrect: false,
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => context.pop(),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        color: Color(0xFFFF3B30), 
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(child: _buildBody(context, state)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SearchState state) {
    if (_controller.text.isEmpty) {
      return const _HintOverlay(text: 'Type a character name');
    }

    if (state.isLoading && state.items.isEmpty) {
      return const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    if (!state.isLoading && state.items.isEmpty) {
      return const _HintOverlay(text: 'No results found');
    }

    return ListView.separated(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(
          kEdgePadding, 8, kEdgePadding, kEdgePadding),
      itemBuilder: (context, i) {
        final isLoader = i >= state.items.length;
        if (isLoader) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }

        final item = state.items[i];
        return InkWell(
          onTap: () {
            final heroThumb =
                item.thumb?.url(variant: 'landscape_incredible') ?? '';
            final loc = Uri(
              path: '/character/${item.id}',
              queryParameters: {
                'name': item.name,
                if (heroThumb.isNotEmpty) 'thumb': heroThumb,
              },
            ).toString();
            context.push(loc);
          },
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              color: const Color(0xFF222930),
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: item.thumb != null
                        ? NetworkThumb(
                            url: item.thumb!.url(variant: 'portrait_medium'),
                            fit: BoxFit.cover,
                          )
                        : Container(
                            color: const Color(0xFF121A21),
                            child: const Icon(Icons.person_outline,
                                color: Colors.white30),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemCount: state.items.length + (state.isLoading ? 1 : 0),
    );
  }
}

class _HintOverlay extends StatelessWidget {
  const _HintOverlay({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .bodyLarge
            ?.copyWith(color: Colors.white54),
      ),
    );
  }
}
