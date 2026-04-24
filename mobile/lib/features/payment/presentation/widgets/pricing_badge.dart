import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class PricingBadge extends StatelessWidget {
  final String formattedPrice;
  final bool small;

  const PricingBadge({
    super.key,
    required this.formattedPrice,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 6 : 8,
        vertical: small ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.warningPrimary.withOpacity(0.12),
        borderRadius: BorderRadius.circular(small ? 6 : 8),
        border: Border.all(color: AppColors.warningPrimary.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lock_rounded,
            size: small ? 10 : 12,
            color: AppColors.warningPrimary,
          ),
          SizedBox(width: small ? 3 : 4),
          Text(
            formattedPrice,
            style: TextStyle(
              fontSize: small ? 9 : 11,
              fontWeight: FontWeight.w700,
              color: AppColors.warningPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
