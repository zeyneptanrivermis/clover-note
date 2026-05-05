import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class PasswordStrengthMeter extends StatelessWidget {
  final String password;

  const PasswordStrengthMeter({super.key, required this.password});

  int _calculateStrength(String password) {
    if (password.isEmpty) return 0;
    int score = 0;
    if (password.length >= 6) score++;
    if (password.length >= 8) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) score++;
    
    // Cap at 4
    if (score > 4) score = 4;
    // Ensure at least 1 if not empty but very weak
    if (score == 0 && password.isNotEmpty) score = 1;
    
    return score;
  }

  Color _getColor(int strength) {
    switch (strength) {
      case 1:
        return AppColors.statusError;
      case 2:
        return AppColors.statusWarning;
      case 3:
        return const Color(0xFF6FAF87); // Lighter brand green
      case 4:
        return AppColors.brandPrimary;
      default:
        return AppColors.n200;
    }
  }

  String _getText(int strength) {
    switch (strength) {
      case 1:
        return 'WEAK';
      case 2:
        return 'FAIR';
      case 3:
        return 'GOOD';
      case 4:
        return 'STRONG';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final strength = _calculateStrength(password);
    final color = _getColor(strength);
    final text = _getText(strength);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Row(
                children: List.generate(4, (index) {
                  return Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: index < strength ? color : AppColors.n200,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
            ),
            if (text.isNotEmpty)
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(left: 12.0),
                  child: Text(
                    text,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}








