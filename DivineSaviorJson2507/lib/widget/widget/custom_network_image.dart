import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:divine_savior_2507/widget/widget/custom_loader.dart';
import 'package:flutter/material.dart';

class CustomNetworkImage extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;
  final String loader;
  final double? height;
  final double? width;

  const CustomNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.loader = "1",
    this.height,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return Image.asset("assets/images/ic_pharma.png", fit: fit);
    }

    if (imageUrl.startsWith("http")) {
      // Handle Network Images
      return Center(
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          height: height,
          width: width,
          fit: fit,
          placeholder: (context, url) => loader == "1" ? _placeholder() : _placeholder2(),
          errorWidget: (context, url, error) => _errorWidget(),
          memCacheWidth: 500,
          memCacheHeight: 500,
        ),
      );
    } else {
      // Handle Local File Images
      return Image.file(
        File(imageUrl),
        height: height,
        width: width,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Image.asset('assets/images/no_image.png', width: width, fit: fit);
        },
      );
    }
  }

  Widget _placeholder() {
    return const Center(child: SizedBox(width: 35, height: 35, child: CustomLoader()));
  }

  Widget _placeholder2() {
    return const Center(child: SizedBox(width: 40, height: 40, child: CircularProgressIndicator()));
  }

  Widget _errorWidget() {
    return const Center(child: Icon(Icons.broken_image, color: Colors.grey, size: 40));
  }
}
