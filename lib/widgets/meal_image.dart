import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hostel_bite/utils/app_colors.dart';

class MealImage extends StatelessWidget {
  final String imagePath;
  final double width;
  final double height;

  const MealImage({
    super.key,
    required this.imagePath,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    Widget placeholder() {
      return Container(
        width: width,
        height: height,
        color: AppColors.peach,
        child: const Icon(
          Icons.fastfood,
          color: AppColors.orange,
        ),
      );
    }

    if (imagePath.isEmpty) {
      return placeholder();
    }

    if (imagePath.startsWith('http://') ||
        imagePath.startsWith('https://')) {
      return Image.network(
        imagePath,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder(),
      );
    }

    if (imagePath.startsWith('assets/')) {
      return Image.asset(
        imagePath,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder(),
      );
    }
    if (!imagePath.contains('/') && imagePath.contains('.')) {
      return Image.asset(
        'assets/images/$imagePath',
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder(),
      );
    }

    final file = File(imagePath);

    if (file.existsSync()) {
      return Image.file(
        file,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder(),
      );
    }

    return placeholder();
  }
}