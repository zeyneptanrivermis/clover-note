import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class FilterChipList extends StatefulWidget {
  final List<String> filters;
  final Function(String) onSelected;

  final String? initialValue;
  final List<IconData>? icons;

  const FilterChipList({
    super.key,
    required this.filters,
    required this.onSelected,
    this.initialValue,
    this.icons,
  });

  @override
  State<FilterChipList> createState() => _FilterChipListState();
}

class _FilterChipListState extends State<FilterChipList> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialValue != null 
        ? widget.filters.indexOf(widget.initialValue!) 
        : 0;
    if (_selectedIndex == -1) _selectedIndex = 0;
  }

  @override
  void didUpdateWidget(FilterChipList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue && widget.initialValue != null) {
      final index = widget.filters.indexOf(widget.initialValue!);
      if (index != -1) {
        setState(() {
          _selectedIndex = index;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isDark ? AppColors.black : AppColors.n900,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(widget.filters.length, (index) {
              final isSelected = _selectedIndex == index;
              final label = widget.filters[index];
              final icon = widget.icons != null && widget.icons!.length > index
                  ? widget.icons![index]
                  : null;

              return GestureDetector(
                onTap: () {
                  setState(() => _selectedIndex = index);
                  widget.onSelected(label);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: EdgeInsets.symmetric(
                    horizontal: isSelected ? 20 : 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? (isDark ? AppColors.darkMatte : AppColors.n0)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      if (icon != null)
                        Icon(
                          icon,
                          size: 18,
                          color: isSelected
                              ? (isDark ? AppColors.n0 : AppColors.brandPrimary)
                              : AppColors.n400,
                        ),
                      if (isSelected) ...[
                        if (icon != null) const SizedBox(width: 8),
                        Text(
                          label,
                          style: TextStyle(
                            color: isDark ? AppColors.n0 : AppColors.brandPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}











