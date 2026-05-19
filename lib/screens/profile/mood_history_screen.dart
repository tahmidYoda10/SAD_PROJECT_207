import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../services/database_service.dart';
import '../../models/mood_history_model.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/constants.dart';
import '../../utils/mood_icons.dart';

class MoodHistoryScreen extends StatefulWidget {
  const MoodHistoryScreen({super.key});

  @override
  State<MoodHistoryScreen> createState() => _MoodHistoryScreenState();
}

class _MoodHistoryScreenState extends State<MoodHistoryScreen> {
  final DatabaseService _databaseService = DatabaseService();
  late Future<List<MoodHistoryModel>> _moodHistoryFuture;
  int _selectedDays = 7;
  String? _userId;

  @override
  void initState() {
    super.initState();
    final authProvider = context.read<AuthProvider>();
    _userId = authProvider.currentUser?.userId;
    _loadHistory();
  }

  void _loadHistory() {
    if (_userId == null) return;
    setState(() {
      _moodHistoryFuture = _databaseService.getMoodHistory(
        _userId!,
        days: _selectedDays,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.grey50,
      appBar: AppBar(
        backgroundColor: AppColors.primaryWhite,
        elevation: 0,
        toolbarHeight: 70,
        leading: Container(
          margin: const EdgeInsets.only(left: 8),
          child: IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.grey50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.grey200, width: 1),
              ),
              child: const Icon(Iconsax.arrow_left, size: 20),
            ),
            color: AppColors.black,
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Mood History',
              style: AppTextStyles.h5.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            Text(
              'Track your emotional journey',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.grey500,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.grey100,
                  AppColors.grey200.withOpacity(0.5),
                  AppColors.grey100,
                ],
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 680),
            color: AppColors.primaryWhite,
            child: Column(
              children: [
                // ── Filter Buttons ──
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: AppColors.primaryWhite,
                    border: Border(
                      bottom: BorderSide(color: AppColors.grey100, width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _FilterBtn(
                          label: '1 Week',
                          isSelected: _selectedDays == 7,
                          onTap: () {
                            setState(() => _selectedDays = 7);
                            _loadHistory();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _FilterBtn(
                          label: '1 Month',
                          isSelected: _selectedDays == 30,
                          onTap: () {
                            setState(() => _selectedDays = 30);
                            _loadHistory();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _FilterBtn(
                          label: '3 Months',
                          isSelected: _selectedDays == 90,
                          onTap: () {
                            setState(() => _selectedDays = 90);
                            _loadHistory();
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // ── History List ──
                Expanded(
                  child: FutureBuilder<List<MoodHistoryModel>>(
                    future: _moodHistoryFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                width: 40,
                                height: 40,
                                child: CircularProgressIndicator(
                                  color: AppColors.primaryLime,
                                  strokeWidth: 3,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Loading mood history...',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.grey500,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: AppColors.error.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Iconsax.close_circle,
                                  size: 48,
                                  color: AppColors.error,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Failed to load data',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return _buildEmptyState();
                      }

                      final moods = snapshot.data!;

                      // Group by date
                      final grouped = <DateTime, List<MoodHistoryModel>>{};
                      for (var mood in moods) {
                        final date = DateTime(
                          mood.timestamp.year,
                          mood.timestamp.month,
                          mood.timestamp.day,
                        );
                        grouped.putIfAbsent(date, () => []).add(mood);
                      }

                      final dates = grouped.keys.toList()
                        ..sort((a, b) => b.compareTo(a));

                      return ListView.builder(
                        itemCount: dates.length,
                        padding: const EdgeInsets.all(16),
                        itemBuilder: (context, index) {
                          final date = dates[index];
                          final dayMoods = grouped[date]!;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // ── Date Header ──
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 3,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryLime,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      DateFormat('MMMM d, yyyy', 'en_US')
                                          .format(date),
                                      style: AppTextStyles.bodySmall.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.grey700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Container(
                                        height: 1,
                                        color: AppColors.grey100,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.grey100,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '${dayMoods.length} ${dayMoods.length == 1 ? 'entry' : 'entries'}',
                                        style: AppTextStyles.caption.copyWith(
                                          fontSize: 11,
                                          color: AppColors.grey500,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // ── Mood Items ──
                              ...dayMoods.map((mood) {
                                final bg = AppColors.getMoodColor(mood.mood);
                                final accent = AppColors.getMoodAccent(mood.mood);
                                final label =
                                    AppConstants.moodLabels[mood.mood] ?? mood.mood;

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: bg,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: accent.withOpacity(0.3),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: accent.withOpacity(0.08),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      // Mood icon
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: accent.withOpacity(0.15),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          MoodIcons.getIcon(mood.mood),
                                          size: 26,
                                          color: accent,
                                        ),
                                      ),
                                      const SizedBox(width: 14),

                                      // Mood info
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              label,
                                              style: AppTextStyles.bodyMedium.copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.grey800,
                                                fontSize: 15,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                Icon(
                                                  Iconsax.clock,
                                                  size: 12,
                                                  color: AppColors.grey500,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  DateFormat('hh:mm a')
                                                      .format(mood.timestamp),
                                                  style:
                                                      AppTextStyles.caption.copyWith(
                                                    color: AppColors.grey600,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            if (mood.postId != null)
                                              Padding(
                                                padding:
                                                    const EdgeInsets.only(top: 6),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.primaryLime
                                                        .withOpacity(0.15),
                                                    borderRadius:
                                                        BorderRadius.circular(6),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                        Iconsax.document_text,
                                                        size: 11,
                                                        color: AppColors.primaryLime,
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        'Linked to post',
                                                        style: AppTextStyles.caption
                                                            .copyWith(
                                                          color:
                                                              AppColors.primaryLime,
                                                          fontSize: 11,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),

                              const SizedBox(height: 8),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.moodCalm.withOpacity(0.4),
                    AppColors.moodCalm.withOpacity(0.2),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.moodCalm.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Iconsax.chart,
                size: 56,
                color: AppColors.primaryLime,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'No Data Yet',
              style: AppTextStyles.h3.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Select a mood when creating posts to track your emotional journey here.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.grey500,
                height: 1.6,
                fontSize: 15,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Filter Button ──
class _FilterBtn extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterBtn({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    AppColors.primaryLime,
                    AppColors.primaryLime.withOpacity(0.85),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isSelected ? null : AppColors.grey100,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primaryLime.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Center(
          child: Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: isSelected ? AppColors.primaryWhite : AppColors.grey600,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}