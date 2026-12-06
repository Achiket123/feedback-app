import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/errors/failures.dart';
import '../../core/theme/app_theme.dart';
import '../../di/injection.dart';
import '../../services/storage_service.dart';
import '../bloc/feedback/feedback_bloc.dart';
import '../bloc/feedback/feedback_event.dart';
import '../bloc/feedback/feedback_state.dart';
import '../widgets/media_tile.dart';
import '../widgets/primary_button.dart';

/// Screen 4 — attach screenshots, images or videos related to the issue.
/// Files are copied into the Downloads folder immediately so the stored path
/// never points at a temporary picker file.
class MediaCollectionScreen extends StatelessWidget {
  const MediaCollectionScreen({super.key});

  Future<void> _pickMedia(
    BuildContext context, {
    required bool isVideo,
    required ImageSource source,
  }) async {
    try {
      final picker = ImagePicker();
      final XFile? file = isVideo
          ? await picker.pickVideo(source: source)
          : await picker.pickImage(source: source, imageQuality: 85);
      if (file == null || !context.mounted) {
        return;
      }
      final savedPath = await sl<StorageService>().saveMedia(
        file,
        type: isVideo ? 'video' : 'image',
      );
      if (!context.mounted) {
        return;
      }
      context.read<FeedbackBloc>().add(
            MediaAdded(path: savedPath, type: isVideo ? 'video' : 'image'),
          );
    } on Failure catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not attach that file.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FeedbackBloc, FeedbackState>(
      listener: (context, state) {
        if (state.status == FeedbackStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
      },
      builder: (context, state) {
        final media = state.draft.media;
        final isSaving = state.status == FeedbackStatus.saving;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                'Add screenshots or a video',
                style: AppTextStyles.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'Attach anything that shows the issue. Media is optional — '
                'you can submit without it.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: AppSpacing.lg),
              if (media.isNotEmpty)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: AppSpacing.sm,
                    mainAxisSpacing: AppSpacing.sm,
                  ),
                  itemCount: media.length,
                  itemBuilder: (context, index) {
                    final item = media[index];
                    return MediaTile(
                      draft: item,
                      onRemove: () {
                        context.read<FeedbackBloc>().add(
                              MediaRemoved(item.path),
                            );
                      },
                    );
                  },
                ),
              if (media.isNotEmpty) const SizedBox(height: AppSpacing.lg),
              _MediaActionButton(
                icon: Icons.photo_camera_outlined,
                label: 'Take a photo',
                onPressed: () => _pickMedia(
                  context,
                  isVideo: false,
                  source: ImageSource.camera,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _MediaActionButton(
                icon: Icons.photo_library_outlined,
                label: 'Choose from gallery',
                onPressed: () => _pickMedia(
                  context,
                  isVideo: false,
                  source: ImageSource.gallery,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _MediaActionButton(
                icon: Icons.videocam_outlined,
                label: 'Record or choose a video',
                onPressed: () => _pickMedia(
                  context,
                  isVideo: true,
                  source: ImageSource.camera,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _MediaActionButton(
                icon: Icons.video_library_outlined,
                label: 'Choose a video from gallery',
                onPressed: () => _pickMedia(
                  context,
                  isVideo: true,
                  source: ImageSource.gallery,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: 'Submit feedback',
                isLoading: isSaving,
                onPressed: () {
                  context.read<FeedbackBloc>().add(
                        const FeedbackSubmitted(),
                      );
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: () {
                  context.read<FeedbackBloc>().add(
                        const PreviousStepRequested(),
                      );
                },
                child: const Text('Back'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MediaActionButton extends StatelessWidget {
  const _MediaActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: AppColors.primary),
        label: Text(label),
      ),
    );
  }
}
