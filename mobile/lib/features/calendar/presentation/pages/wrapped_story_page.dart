import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../widgets/wrapped/wrapped_intro_screen.dart';
import '../widgets/wrapped/wrapped_community_screen.dart';
import '../widgets/wrapped/wrapped_content_screen.dart';
import '../widgets/wrapped/wrapped_summary_screen.dart';

class WrappedStoryPage extends StatefulWidget {
  const WrappedStoryPage({super.key});

  @override
  State<WrappedStoryPage> createState() => _WrappedStoryPageState();
}

class _WrappedStoryPageState extends State<WrappedStoryPage> with SingleTickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animationController;
  int _currentIndex = 0;
  final int _storyCount = 4;
  final Duration _storyDuration = const Duration(seconds: 5);

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _animationController = AnimationController(vsync: this, duration: _storyDuration);
    
    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _nextStory();
      }
    });
    
    _startStory();
  }

  void _startStory() {
    _animationController.stop();
    _animationController.reset();
    _animationController.forward();
  }

  void _nextStory() {
    if (_currentIndex < _storyCount - 1) {
      setState(() {
        _currentIndex++;
      });
      _pageController.animateToPage(
        _currentIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _startStory();
    } else {
      Navigator.of(context).pop();
    }
  }

  void _previousStory() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
      _pageController.animateToPage(
        _currentIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _startStory();
    } else {
      _startStory();
    }
  }

  void _onTapDown(TapDownDetails details) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double tapPosition = details.globalPosition.dx;
    if (tapPosition < screenWidth / 3) {
      _previousStory();
    } else {
      _nextStory();
    }
  }

  void _pauseStory() {
    _animationController.stop();
  }

  void _resumeStory() {
    _animationController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: GestureDetector(
        onTapDown: _onTapDown,
        onLongPressStart: (_) => _pauseStory(),
        onLongPressEnd: (_) => _resumeStory(),
        child: Stack(
          children: [
            PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(), // Disable manual swipe
              children: [
                WrappedIntroScreen(isDark: isDark),
                WrappedCommunityScreen(isDark: isDark),
                WrappedContentScreen(isDark: isDark),
                WrappedSummaryScreen(isDark: isDark),
              ],
            ),
            // Progress Bars
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              left: 16,
              right: 16,
              child: Row(
                children: List.generate(_storyCount, (index) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.0),
                      child: _buildProgressBar(index, isDark),
                    ),
                  );
                }),
              ),
            ),
            // Close button
            Positioned(
              top: MediaQuery.of(context).padding.top + 32,
              right: 16,
              child: IconButton(
                icon: const Icon(Icons.close, color: AppColors.white, size: 28),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            // Brand Logo
            Positioned(
              top: MediaQuery.of(context).padding.top + 32,
              left: 20,
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.note_alt, size: 14, color: AppColors.white),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'CloverNote',
                    style: TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar(int index, bool isDark) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        double value = 0.0;
        if (index < _currentIndex) {
          value = 1.0;
        } else if (index == _currentIndex) {
          value = _animationController.value;
        }

        return Container(
          height: 3,
          decoration: BoxDecoration(
            color: AppColors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: value,
              backgroundColor: AppColors.transparent,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.white),
            ),
          ),
        );
      },
    );
  }
}










