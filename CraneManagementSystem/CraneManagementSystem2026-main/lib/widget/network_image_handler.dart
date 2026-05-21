import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:shimmer/shimmer.dart';

class NetworkImageHandler extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;
  final double? height;
  final double? width;
  final String placeholderAsset; // Local placeholder image path

  const NetworkImageHandler({
    Key? key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.height,
    this.width,
    this.placeholderAsset = 'assets/images/ic_app_logo_splash.png',
  }) : super(key: key);

  bool _isValidUrl(String url) {
    return Uri.tryParse(url)?.hasAbsolutePath ?? false;
  }

  String _fixImageUrl(String url) {
    if (url.contains("//")) {
      return url.replaceAll("//", "/").replaceFirst(":/", "://");
    }
    return url;
  }

  @override
  Widget build(BuildContext context) {
    String validImageUrl = _isValidUrl(imageUrl) ? _fixImageUrl(imageUrl) : '';

    return CachedNetworkImage(
      imageUrl: validImageUrl,
      height: height,
      width: width,
      fit: fit,
      errorWidget: (context, url, error) {
        debugPrint('⚠️ Image load failed: $url - Error: $error');
        return Image.network(
          "https://t4.ftcdn.net/jpg/04/70/29/97/360_F_470299797_UD0eoVMMSUbHCcNJCdv2t8B2g1GVqYgs.jpg",
          height: height,
          width: width,
          fit: fit,
        );
      },
      imageBuilder: (context, imageProvider) {
        return Image(image: imageProvider, fit: fit, height: height, width: width);
      },
      progressIndicatorBuilder: (context, url, downloadProgress) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(color: Colors.white, height: height, width: width),
        );
      },
    );
  }
}
