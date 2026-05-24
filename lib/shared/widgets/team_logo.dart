import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class TeamLogo extends StatelessWidget {
  final String? url;
  final double size;

  const TeamLogo({super.key, this.url, this.size = 28});

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return SizedBox(
        width: size,
        height: size,
        child: Icon(Icons.sports_soccer, size: size * 0.7, color: Colors.grey),
      );
    }
    return CachedNetworkImage(
      imageUrl: url!,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorWidget: (_, __, ___) => Icon(Icons.sports_soccer, size: size * 0.7, color: Colors.grey),
      placeholder: (_, __) => SizedBox(width: size, height: size),
    );
  }
}
