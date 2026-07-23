import 'package:flutter/material.dart';
import 'package:grammar_qa_app/core/utils/app_colors.dart';
import 'package:grammar_qa_app/features/lessons/domain/entities/lesson_entity.dart';

/// 📚 بطاقة عرض الدرس الواحد
///
/// تعرض: العنوان، المدة، النقاط، وأيقونة الدرس
/// عند الضغط: الانتقال لشاشة تفاصيل الدرس
class LessonCard extends StatelessWidget {
  const LessonCard({
    required this.lesson,
    required this.levelColor,
    required this.onTap,
    super.key,
  });
  final LessonEntity lesson;
  final Color levelColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        color: AppColors.cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: AppColors.borderGold,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // ✅ أيقونة الدرس
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: levelColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.menu_book,
                    color: levelColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),

                // ✅ معلومات الدرس
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // العنوان
                      Text(
                        lesson.title,
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),

                      // المدة والنقاط
                      Row(
                        children: [
                          _InfoChip(
                            icon: Icons.timer,
                            label: '${lesson.duration} دقيقة',
                          ),
                          const SizedBox(width: 12),
                          _InfoChip(
                            icon: Icons.star,
                            label: '${lesson.points} نقطة',
                            iconColor: Colors.amber.withValues(alpha: 0.7),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ✅ سهم الانتقال
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white70,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      );
}

/// 🏷️ شريحة معلومات صغيرة (مدة / نقاط)
class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    this.iconColor,
  });
  final IconData icon;
  final String label;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: iconColor ?? Colors.white.withValues(alpha: 0.5),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontFamily: 'Cairo',
              fontSize: 12,
            ),
          ),
        ],
      );
}
