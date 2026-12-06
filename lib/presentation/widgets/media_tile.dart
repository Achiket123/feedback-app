import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../bloc/feedback/feedback_draft.dart';

/// One attached media item in the Media Collection grid. Images show a
/// thumbnail; videos show a play badge. The close button removes the item.
class MediaTile extends StatelessWidget {
  const MediaTile({
    super.key,
    required this.draft,
    required this.onRemove,
  });

  final MediaDraft draft;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isImage = draft.type == 'image';
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.md),
          child: isImage
              ? Image.file(
                  File(draft.path),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.inputFill,
                    child: const Icon(
                      Icons.broken_image_outlined,
                      color: AppColors.textMuted,
                    ),
                  ),
                )
              : Container(
                  color: AppColors.primarySoft,
                  child: const Center(
                    child: Icon(
                      Icons.play_circle_fill,
                      size: 40,
                      color: AppColors.primary,
                    ),
                  ),
                ),
        ),
        Positioned(
          top: 6,
          right: 6,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 16, color: Colors.white),
            ),
          ),
        ),
        if (!isImage)
          Positioned(
            left: 6,
            bottom: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'VIDEO',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
