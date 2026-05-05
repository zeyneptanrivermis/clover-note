import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class HubSelectItem<T> {
  final T value;
  final String label;
  final IconData? icon;
  final Color? color;

  const HubSelectItem({
    required this.value,
    required this.label,
    this.icon,
    this.color,
  });
}

class HubSelect<T> extends StatefulWidget {
  final List<HubSelectItem<T>> items;
  final T? value;
  final String? label;
  final String hint;
  final ValueChanged<T> onChanged;
  final bool isFullWidth;

  const HubSelect({
    super.key,
    required this.items,
    this.value,
    this.label,
    this.hint = 'Seçiniz',
    required this.onChanged,
    this.isFullWidth = true,
  });

  @override
  State<HubSelect<T>> createState() => _HubSelectState<T>();
}

class _HubSelectState<T> extends State<HubSelect<T>> {
  bool _isOpen = false;
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  void _toggleDropdown() {
    if (_isOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isOpen = true);
  }

  void _closeDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    setState(() => _isOpen = false);
  }

  OverlayEntry _createOverlayEntry() {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    var size = renderBox.size;

    return OverlayEntry(
      builder: (context) => Stack(
        children: [
          GestureDetector(
            onTap: _closeDropdown,
            behavior: HitTestBehavior.opaque,
            child: Container(color: Colors.transparent),
          ),
          Positioned(
            width: size.width,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: Offset(0, size.height + 8),
              child: Material(
                elevation: 8,
                color: Theme.of(context).brightness == Brightness.dark 
                    ? AppColors.darkSurface 
                    : Colors.white,
                borderRadius: BorderRadius.circular(16),
                shadowColor: Colors.black.withOpacity(0.2),
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 300),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Theme.of(context).brightness == Brightness.dark 
                          ? AppColors.n800 
                          : AppColors.brandPrimary.withOpacity(0.2),
                      width: 1.5,
                    ),
                  ),
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shrinkWrap: true,
                    itemCount: widget.items.length,
                    separatorBuilder: (context, index) => const SizedBox.shrink(),
                    itemBuilder: (context, index) {
                      final item = widget.items[index];
                      final isSelected = widget.value == item.value;
                      
                      final isDark = Theme.of(context).brightness == Brightness.dark;
                      
                      // Zebra striping colors
                      final zebraColor = index.isEven 
                          ? (isDark ? AppColors.darkSurface : Colors.white)
                          : (isDark ? AppColors.n900.withOpacity(0.3) : AppColors.n50.withOpacity(0.5));

                      return InkWell(
                        onTap: () {
                          widget.onChanged(item.value);
                          _closeDropdown();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          color: isSelected 
                              ? AppColors.brandPrimary.withOpacity(0.08) 
                              : zebraColor,
                          child: Row(
                            children: [
                              
                              Expanded(
                                child: Text(
                                  item.label,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                    color: AppColors.n900,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                const Icon(Icons.check_rounded, color: AppColors.brandPrimary, size: 18),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedItem = widget.value == null
        ? null
        : widget.items.firstWhere(
            (item) => item.value == widget.value,
            orElse: () => HubSelectItem(value: widget.value as T, label: widget.hint),
          );

    return CompositedTransformTarget(
      link: _layerLink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.label != null) ...[
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                widget.label![0].toUpperCase() + widget.label!.substring(1).toLowerCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: _isOpen ? AppColors.brandPrimary : AppColors.n400,
                ),
              ),
            ),
          ],
          GestureDetector(
            onTap: _toggleDropdown,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.n0,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: _isOpen 
                      ? AppColors.brandPrimary 
                      : (isDark ? AppColors.n800 : AppColors.brandPrimary.withOpacity(0.2)),
                  width: 1.5,
                ),
                boxShadow: [
                  if (!_isOpen)
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      selectedItem?.label ?? widget.hint,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: widget.value != null 
                            ? AppColors.n900
                            : AppColors.n400,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    duration: const Duration(milliseconds: 200),
                    turns: _isOpen ? 0.5 : 0,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: _isOpen ? AppColors.brandPrimary : AppColors.n400,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
