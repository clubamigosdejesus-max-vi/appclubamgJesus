import 'package:flutter/material.dart';

class SafeNetworkImage extends StatelessWidget {
  final String? url;
  final double? height;
  final double? width;
  final BoxFit? fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  const SafeNetworkImage(
    this.url, {
    Key? key,
    this.height,
    this.width,
    this.fit,
    this.placeholder,
    this.errorWidget,
  }) : super(key: key);

  bool _isValidUrl(String? u) {
    if (u == null) return false;
    final uri = Uri.tryParse(u);
    if (uri == null) return false;
    return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
  }

  @override
  Widget build(BuildContext context) {
    if (!_isValidUrl(url)) {
      return errorWidget ?? Container(color: Colors.grey.shade200, height: height, width: width, child: const Center(child: Icon(Icons.broken_image)));
    }

    return Image.network(
      url!,
      height: height,
      width: width,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return placeholder ?? Container(
          height: height,
          width: width,
          color: Colors.grey.shade100,
          child: const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))),
        );
      },
      errorBuilder: (_, __, ___) => errorWidget ?? Container(color: Colors.grey.shade200, height: height, width: width, child: const Center(child: Icon(Icons.broken_image))),
    );
  }
}
