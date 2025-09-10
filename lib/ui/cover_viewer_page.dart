import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class GalleryItem {
  final String url;
  final String? title;
  const GalleryItem({required this.url, this.title});
}

class GalleryArgs {
  final List<GalleryItem> items;
  final int initialIndex;
  const GalleryArgs({required this.items, required this.initialIndex});
}

class CoverViewerPage extends StatefulWidget {
  const CoverViewerPage({super.key, required this.args});
  final GalleryArgs args;

  @override
  State<CoverViewerPage> createState() => _CoverViewerPageState();
}

class _CoverViewerPageState extends State<CoverViewerPage> {
  static const _bg = Color(0xFF0E141A);

  late final PageController _controller = PageController(
    initialPage: widget.args.initialIndex,
    viewportFraction: 0.88, 
  );

  late int _index = widget.args.initialIndex;
  double _page = 0;

  @override
  void initState() {
    super.initState();
    _page = widget.args.initialIndex.toDouble();
    _controller.addListener(() {
      final p = _controller.page;
      if (p != null && mounted) {
        setState(() => _page = p);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.args.items;

    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            onPageChanged: (i) => setState(() => _index = i),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final it = items[i];

              final delta = (_page - i).abs();
              final dim = (delta.clamp(0.0, 1.0)) * 0.45; 

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      InteractiveViewer(
                        minScale: 1,
                        maxScale: 3,
                        child: Image.network(
                          it.url,
                          fit: BoxFit.contain, 
                          errorBuilder: (c, e, s) => _errorBox(),
                          loadingBuilder: (c, child, progress) {
                            if (progress == null) return child;
                            return const Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            );
                          },
                        ),
                      ),
                      IgnorePointer(
                        child: Container(
                          color: Colors.black.withOpacity(dim),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          Positioned(
            right: 12,
            top: MediaQuery.of(context).padding.top + 6,
            child: IconButton(
              style: IconButton.styleFrom(
                backgroundColor: Colors.black.withOpacity(0.45),
              ),
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => context.pop(),
              tooltip: 'Close',
            ),
          ),

          Positioned(
            left: 8,
            top: 0,
            bottom: 0,
            child: _NavArrow(
              enabled: _index > 0,
              icon: Icons.chevron_left,
              onTap: () => _controller.previousPage(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
              ),
            ),
          ),

          Positioned(
            right: 8,
            top: 0,
            bottom: 0,
            child: _NavArrow(
              enabled: _index < items.length - 1,
              icon: Icons.chevron_right,
              onTap: () => _controller.nextPage(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
              ),
            ),
          ),

          Positioned(
            left: 20,
            right: 20,
            bottom: MediaQuery.of(context).padding.bottom + 18,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (items[_index].title != null &&
                    items[_index].title!.isNotEmpty)
                  Text(
                    items[_index].title!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      shadows: [
                        Shadow(
                          color: Colors.black54,
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 6),
                Text(
                  '${_index + 1}/${items.length}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    shadows: [
                      Shadow(
                        color: Colors.black54,
                        blurRadius: 3,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorBox() {
    return Container(
      color: Colors.black,
      alignment: Alignment.center,
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.broken_image_outlined, color: Colors.white30, size: 40),
          SizedBox(height: 6),
          Text(
            'Image not available\n(from Marvel API)',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _NavArrow extends StatelessWidget {
  const _NavArrow({
    required this.enabled,
    required this.icon,
    required this.onTap,
  });

  final bool enabled;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = enabled ? Colors.white : Colors.white24;
    return Center(
      child: InkResponse(
        onTap: enabled ? onTap : null,
        radius: 28,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.35),
            shape: BoxShape.circle,
          ),
          padding: const EdgeInsets.all(6),
          child: Icon(icon, color: color, size: 32),
        ),
      ),
    );
  }
}
