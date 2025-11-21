import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gemma_multimodal_app/themes/app_sizes.dart';
import 'package:gemma_multimodal_app/themes/app_radius.dart';

class SelectedImagePreview extends StatelessWidget {
  final File imageFile;
  final VoidCallback onRemove;

  const SelectedImagePreview({
    super.key,
    required this.imageFile,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSizes.p16,
        right: AppSizes.p16,
        bottom: AppSizes.p8,
      ),
      child: Stack(
        alignment: Alignment.topRight,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Image.file(
              imageFile,
              width: 100,
              height: 100,
              fit: BoxFit.cover,
            ),
          ),
          InkWell(
            onTap: onRemove,
            child: Container(
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.close,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
