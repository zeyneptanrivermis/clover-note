import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class HubSegmentedItem<T> {
  final T value;
  final String label;
  final IconData? icon;

  const HubSegmentedItem({
    required this.value,
    required this.label,
    this.icon,
  });
}

class HubSegmentedControl<T> extends StatelessWidget {
  final T value;
  final List<HubSegmentedItem<T>> items;
  final ValueChanged<T> onChanged;
  final String? label;
  final String? description;

  const HubSegmentedControl({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.label,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              label![0].toUpperCase() + label!.substring(1).toLowerCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                color: AppColors.n400,
              ),
            ),
          ),
        ],
        Container(
          height: 48,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.n50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.n800 : AppColors.brandPrimary.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: Row(
            children: items.map((item) {
              final isSelected = value == item.value;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onChanged(item.value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? (isDark ? AppColors.brandPrimary : Colors.white)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: isSelected ? [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        )
                      ] : null,
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item.label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: AppColors.n900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        if (description != null) ...[
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              description!,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.n400.withOpacity(0.8),
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
