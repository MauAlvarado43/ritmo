import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../data/api.dart';

/// Keeps a picture on the phone by its path: the signature in the address changes every day.
class CachedImage extends StatelessWidget {
  const CachedImage(this.url, {super.key, this.fit = BoxFit.cover, this.fallback});
  final String url;
  final BoxFit fit;
  final Widget? fallback;
  @override
  Widget build(BuildContext context) => CachedNetworkImage(
    imageUrl: Api.url(url)!,
    cacheKey: url.split('?').first,
    fit: fit,
    fadeInDuration: const Duration(milliseconds: 160),
    placeholder: (_, _) => fallback ?? const SizedBox.shrink(),
    errorWidget: (_, _, _) => fallback ?? const SizedBox.shrink(),
  );
}
