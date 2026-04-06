import 'package:flutter/material.dart';
import 'custom_app_bar.dart';

class SliverPageLayout extends StatelessWidget {
  const SliverPageLayout({super.key});

  /// Total height needed at the top of a page to clear the CustomAppBar.
  static double topPadding(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    // Standard professional breathing room (16px) added to bar height.
    return statusBarHeight + CustomAppBar.barHeight + 16.0;
  }

  /// Helper for non-sliver layouts (Column, Stack, etc.)
  static Widget box(BuildContext context) {
    return SizedBox(height: topPadding(context));
  }

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: box(context),
    );
  }
}
