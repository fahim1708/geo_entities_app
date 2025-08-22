import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ImagePreviewScreen extends StatelessWidget {
  final String imageUrl;
  final String title;
  const ImagePreviewScreen({required this.title, required this.imageUrl, Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: CachedNetworkImage(
            imageUrl: imageUrl, placeholder: (_, __) => CircularProgressIndicator()),
      ),
    );
  }
}
