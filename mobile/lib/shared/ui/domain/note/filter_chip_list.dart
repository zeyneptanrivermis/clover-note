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
  int _selectedIndex = 0;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialValue != null 
        ? widget.filters.indexOf(widget.initialValue!) 
        : 0;
    if (_selectedIndex == -1) _selectedIndex = 0;
    _initialized = true;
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
    if (!_initialized) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width - 32,
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isDark ? AppColors.black : AppColors.white,
          borderRadius: BorderRadius.circular(32),
          border: isDark 
              ? null 
              : Border.all(color: AppColors.n100, width: 1),
          boxShadow: [
            BoxShadow(
              color: isDark 
                  ? Colors.black.withOpacity(0.3) 
                  : Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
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
                      horizontal: isSelected ? 18 : 12,
                      vertical: 8,
                    ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.brandPrimary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppColors.brandPrimary.withOpacity(0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                )
                              ]
                            : null,
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Row(
                            children: [
                              if (icon != null)
                                Icon(
                                  icon,
                                  size: 18,
                                  color: isSelected
                                      ? AppColors.white
                                      : AppColors.brandPrimary.withOpacity(0.7),
                                ),
                              if (isSelected) ...[
                                if (icon != null) const SizedBox(width: 8),
                                Text(
                                  label,
                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}











