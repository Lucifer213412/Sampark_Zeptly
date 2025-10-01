import 'dart:io';
import 'package:flutter/material.dart';

class Showimage extends StatelessWidget {
  final String imageUrl;
  const Showimage({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final isNetworkImage =
        imageUrl.startsWith('http://') || imageUrl.startsWith('https://');

    return Scaffold(
      body: SafeArea(
        child: isNetworkImage
            ? Padding(
                padding: const EdgeInsets.all(8.0),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(8.0),
                child: Image.file(
                  File(imageUrl),
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
      ),
    );
  }
}
