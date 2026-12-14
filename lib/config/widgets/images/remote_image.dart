import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/placeholders/app_spinner.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class RemoteImage extends StatelessWidget {
  const RemoteImage({
    super.key,
    required this.url,
    required this.fallbackIcon,
    required this.fallbackIconSize,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.isLoading = false,
    this.showLoader = false,
    this.showSpinner = true,
  });

  final String? url;
  final IconData fallbackIcon;
  final double fallbackIconSize;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final bool isLoading;
  final bool showLoader;
  final bool showSpinner;

  static const double _thumbnailExtent = AppSizes.s96;
  static const double _thumbnailHeadroom = 2;
  static const String _assetPrefix = 'assets/';

  static ImageProvider providerOf(
    BuildContext context,
    String url, {
    bool isThumbnail = false,
  }) {
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final extent = isThumbnail
        ? _thumbnailExtent * _thumbnailHeadroom
        : MediaQuery.sizeOf(context).width;
    final ImageProvider source = url.startsWith(_assetPrefix)
        ? AssetImage(url)
        : CachedNetworkImageProvider(url);
    return ResizeImage(
      source,
      width: (extent * devicePixelRatio).round(),
      policy: ResizeImagePolicy.fit,
    );
  }

  static Future<void> precache(
    BuildContext context,
    Iterable<String> urls, {
    bool isThumbnail = false,
  }) => Future.wait([
    for (final url in urls.toSet())
      precacheImage(
        providerOf(context, url, isThumbnail: isThumbnail),
        context,
        onError: (error, stackTrace) {},
      ),
  ]);

  @override
  Widget build(BuildContext context) {
    final url = this.url;

    if (isLoading) return _Loader(showSpinner: showSpinner);

    if (url == null) {
      return _Fallback(icon: fallbackIcon, size: fallbackIconSize);
    }

    return LayoutBuilder(
      builder: (context, constraints) => Image(
        image: providerOf(
          context,
          url,
          isThumbnail: constraints.biggest.longestSide <= _thumbnailExtent,
        ),
        fit: fit,
        alignment: alignment,
        gaplessPlayback: true,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : showLoader
            ? _Loader(showSpinner: showSpinner)
            : _Fallback(icon: fallbackIcon, size: fallbackIconSize),
        errorBuilder: (context, error, stackTrace) =>
            _Fallback(icon: fallbackIcon, size: fallbackIconSize),
      ),
    );
  }
}

class _Loader extends StatelessWidget {
  const _Loader({required this.showSpinner});

  final bool showSpinner;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.backgroundElevated,
      child: showSpinner
          ? const Center(
              child: AppSpinner(size: AppSizes.s18, strokeWidth: AppSizes.s2),
            )
          : null,
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.icon, required this.size});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.backgroundElevated,
      child: Center(
        child: AppGlyph(icon, size: size, color: context.colors.textTertiary),
      ),
    );
  }
}
