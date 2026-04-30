import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class FilterChipList extends StatefulWidget {
  final List<String> filters;
  final Function(String) onSelected;

  final String? initialValue;

  const FilterChipList({
    super.key,
    required this.filters,
    required this.onSelected,
    this.initialValue,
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

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: widget.filters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = _selectedIndex == index;
          return Center(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedIndex = index;
                });
                widget.onSelected(widget.filters[index]);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected 
                      ? AppColors.lightPrimary 
                      : (isDark ? AppColors.darkSurface : AppColors.white),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.lightPrimary
                        : (isDark ? AppColors.darkBorder.withOpacity(0.5) : AppColors.lightBorder),
                    width: 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.lightPrimary.withOpacity(0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: AppColors.black.withOpacity(0.02),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child: Text(
                  widget.filters[index],
                  style: TextStyle(
                    color: isSelected
                        ? AppColors.white
                        : AppColors.lightSubtle, // slate-500
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}











