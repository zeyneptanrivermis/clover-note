import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class HubTextField extends StatefulWidget {
  final TextEditingController controller;
  final String? label;
  final String? hint;
  final int? maxLines;
  final int? minLines;
  final IconData? prefixIcon;
  final TextStyle? style;
  final TextInputType? keyboardType;
  final double bottomSpacing;

  const HubTextField({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.maxLines = 1,
    this.minLines,
    this.prefixIcon,
    this.style,
    this.keyboardType,
    this.bottomSpacing = 24,
  });

  @override
  State<HubTextField> createState() => _HubTextFieldState();
}

class _HubTextFieldState extends State<HubTextField> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (mounted) setState(() => _isFocused = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              widget.label![0].toUpperCase() + widget.label!.substring(1).toLowerCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                color: _isFocused ? AppColors.brandPrimary : AppColors.n400,
              ),
            ),
          ),
        ],
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
          ),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.n0,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: _isFocused 
                  ? AppColors.brandPrimary 
                  : (isDark ? AppColors.n800 : AppColors.brandPrimary.withOpacity(0.2)),
              width: 1.5,
            ),
            boxShadow: [
              if (!_isFocused)
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: TextField(
            controller: widget.controller,
            focusNode: _focusNode,
            maxLines: widget.maxLines,
            minLines: widget.minLines,
            keyboardType: widget.keyboardType,
            style: widget.style?.copyWith(color: AppColors.n900) ?? const TextStyle(fontSize: 15, color: AppColors.n900),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: TextStyle(
                color: AppColors.n400.withOpacity(0.7), 
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        if (widget.bottomSpacing > 0) SizedBox(height: widget.bottomSpacing),
      ],
    );
  }
}
