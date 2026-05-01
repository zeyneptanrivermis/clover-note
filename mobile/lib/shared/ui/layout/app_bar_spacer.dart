import 'package:flutter/material.dart';

/// CustomAppBar (52px bar + 16px total margin) + SafeArea.top
/// Bu widget, her sayfanın başına upper menu'nun altında yeterli boşluk bırakır.
class AppBarSpacer extends StatelessWidget {
  const AppBarSpacer({super.key});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    // AppBar: 52px height + 8px top margin + 8px bottom margin = 68px  
    // + status bar (topPadding) = total
    // + status bar (topPadding) = total + 16px breathing room
    return SizedBox(height: topPadding + 68 + 16);
  }
}

/// Sliver versiyonu — SliverToBoxAdapter içinde kullan
class SliverAppBarSpacer extends StatelessWidget {
  const SliverAppBarSpacer({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(child: AppBarSpacer());
  }
}
