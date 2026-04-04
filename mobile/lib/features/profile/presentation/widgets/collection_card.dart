import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class CollectionCard extends StatelessWidget {
  final String title;
  final int noteCount;
  final List<String> previews;
  final bool isDark;
  final VoidCallback onTap;

  const CollectionCard({
    super.key,
    required this.title,
    required this.noteCount,
    required this.previews,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: isDark
                      ? AppColors.white.withOpacity(0.05)
                      : AppColors.lightSurface,
                ),
              ),
              padding: const EdgeInsets.all(12),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: 4,
                itemBuilder: (context, index) {
                  final previewUrl = index < previews.length
                      ? previews[index]
                      : '';
                  return Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkBackground
                          : AppColors.lightBackground,
                      borderRadius: BorderRadius.circular(12),
                      image: previewUrl.isNotEmpty
                          ? DecorationImage(
                              image: NetworkImage(previewUrl),
                              fit: BoxFit.cover,
                              opacity: 0.5,
                            )
                          : null,
                    ),
                    child: previewUrl.isEmpty
                        ? Icon(
                            Icons.description_outlined,
                            size: 16,
                            color: isDark
                                ? AppColors.darkSubtle
                                : AppColors.lightBorder,
                          )
                        : null,
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$noteCount notes',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.lightSubtle,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}









