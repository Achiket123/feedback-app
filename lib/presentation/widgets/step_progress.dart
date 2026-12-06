import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

enum _StepVisual { done, current, upcoming }

/// Numbered step indicator for the three form steps: User, Issue, Media.
/// The Thank You screen is step 3 and hides this widget.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.currentStep});

  /// 0 = User Details, 1 = Bug Description, 2 = Media Collection.
  final int currentStep;

  static const List<String> _labels = <String>['User', 'Issue', 'Media'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (var i = 0; i < _labels.length; i++) ...<Widget>[
          _StepDot(
            index: i,
            label: _labels[i],
            visual: i < currentStep
                ? _StepVisual.done
                : i == currentStep
                    ? _StepVisual.current
                    : _StepVisual.upcoming,
          ),
          if (i < _labels.length - 1)
            Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                color: i < currentStep
                    ? AppColors.primary
                    : AppColors.border,
              ),
            ),
        ],
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.index,
    required this.label,
    required this.visual,
  });

  final int index;
  final String label;
  final _StepVisual visual;

  @override
  Widget build(BuildContext context) {
    final Color circleColor;
    final Color contentColor;
    switch (visual) {
      case _StepVisual.done:
        circleColor = AppColors.primary;
        contentColor = Colors.white;
      case _StepVisual.current:
        circleColor = AppColors.primary;
        contentColor = Colors.white;
      case _StepVisual.upcoming:
        circleColor = AppColors.inputFill;
        contentColor = AppColors.textMuted;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 36,
          width: 36,
          decoration: BoxDecoration(
            color: circleColor,
            shape: BoxShape.circle,
            border: visual == _StepVisual.upcoming
                ? Border.all(color: AppColors.border)
                : null,
            boxShadow: visual == _StepVisual.current
                ? <BoxShadow>[
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: visual == _StepVisual.done
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : Text(
                    '${index + 1}',
                    style: AppTextStyles.label.copyWith(color: contentColor),
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: visual == _StepVisual.upcoming
                ? AppColors.textMuted
                : AppColors.textPrimary,
            fontWeight: visual == _StepVisual.current
                ? FontWeight.w600
                : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
