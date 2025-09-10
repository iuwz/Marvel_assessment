import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

Widget shimmerBox({double? height, double? width, BorderRadius? radius}) {
  return Shimmer.fromColors(
    baseColor: const Color(0xFF1B222A),
    highlightColor: const Color(0xFF2A3440),
    child: Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: radius ?? BorderRadius.circular(12),
      ),
    ),
  );
}

class NetworkThumb extends StatelessWidget {
  const NetworkThumb(
      {super.key, required this.url, this.fit = BoxFit.cover, this.radius = 12});
  final String url;
  final BoxFit fit;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CachedNetworkImage(
        imageUrl: url,
        fit: fit,
        memCacheHeight: 900,
        placeholder: (_, __) => shimmerBox(),
        errorWidget: (_, __, ___) => Container(
          color: const Color(0xFF141A20),
          alignment: Alignment.center,
          child: const Icon(Icons.broken_image_outlined, size: 26),
        ),
      ),
    );
  }
}
