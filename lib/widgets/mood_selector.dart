import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../utils/constants.dart';
import '../utils/mood_icons.dart';

class MoodSelector extends StatefulWidget {
  final String? selectedMood;
  final Function(String) onMoodSelected;

  const MoodSelector({
    super.key,
    this.selectedMood,
    required this.onMoodSelected,
  });

  @override
  State<MoodSelector> createState() => _MoodSelectorState();
}

class _MoodSelectorState extends State<MoodSelector> {
  String? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.selectedMood;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'এখন কেমন লাগছে?',
          style: AppTextStyles.inputLabel,
        ),
        const SizedBox(height: AppConstants.spaceL),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: AppConstants.moodKeys.map((mood) {
            final isSelected = _selected == mood;
            final moodColor = AppColors.getMoodColor(mood);
            final accentColor = AppColors.getMoodAccent(mood);

            return GestureDetector(
              onTap: () {
                setState(() => _selected = mood);
                widget.onMoodSelected(mood);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.paddingM,
                  vertical: AppConstants.paddingL,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? moodColor : AppColors.grey50,
                  borderRadius:
                  BorderRadius.circular(AppConstants.radiusL),
                  border: Border.all(
                    color:
                    isSelected ? accentColor : AppColors.grey200,
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                    BoxShadow(
                      color: accentColor
                          .withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                      : null,
                ),
                child: Column(
                  children: [
                    Icon(
                      MoodIcons.getIcon(mood),
                      size: isSelected ? 36 : 28,
                      color: isSelected
                          ? accentColor
                          : AppColors.grey500,
                    ),
                    const SizedBox(height: AppConstants.spaceS),
                    Text(
                      AppConstants.moodLabels[mood] ?? '',
                      style: AppTextStyles.caption.copyWith(
                        color: isSelected
                            ? AppColors.grey800
                            : AppColors.grey500,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}