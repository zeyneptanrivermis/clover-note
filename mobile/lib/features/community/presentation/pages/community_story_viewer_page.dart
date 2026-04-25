import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class CommunityStoryViewerPage extends StatefulWidget {
  final String storyUrl;
  final String communityName;
  final String? communityAvatarUrl;

  const CommunityStoryViewerPage({
    super.key,
    required this.storyUrl,
    required this.communityName,
    this.communityAvatarUrl,
  });

  @override
  State<CommunityStoryViewerPage> createState() => _CommunityStoryViewerPageState();
}

class _CommunityStoryViewerPageState extends State<CommunityStoryViewerPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;
  Timer? _timer;
  bool _isPaused = false;

  static const _storyDuration = Duration(seconds: 8);

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(vsync: this, duration: _storyDuration);
    _startProgress();
  }

  void _startProgress() {
    _progressController.forward(from: 0);
    _timer = Timer(_storyDuration, () {
      if (mounted) Navigator.pop(context);
    });
  }

  void _pause() {
    if (_isPaused) return;
    _isPaused = true;
    _progressController.stop();
    _timer?.cancel();
  }

  void _resume() {
    if (!_isPaused) return;
    _isPaused = false;
    final remaining = _storyDuration * (1 - _progressController.value);
    _progressController.forward();
    _timer = Timer(remaining, () {
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: GestureDetector(
        onLongPressStart: (_) => _pause(),
        onLongPressEnd: (_) => _resume(),
        onTapUp: (_) => Navigator.pop(context),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              widget.storyUrl,
              fit: BoxFit.contain,
              loadingBuilder: (_, child, progress) {
                if (progress == null) return child;
                return const Center(child: CircularProgressIndicator(color: AppColors.white));
              },
              errorBuilder: (_, __, ___) => const Center(
                child: Icon(Icons.broken_image, color: AppColors.white38, size: 64),
              ),
            ),
            // Top gradient
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 120,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.black.withOpacity(0.6), AppColors.transparent],
                  ),
                ),
              ),
            ),
            // Progress bar
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 12,
              right: 12,
              child: AnimatedBuilder(
                animation: _progressController,
                builder: (_, __) => LinearProgressIndicator(
                  value: _progressController.value,
                  backgroundColor: AppColors.white.withOpacity(0.3),
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.white),
                  minHeight: 2,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Community info row
            Positioned(
              top: MediaQuery.of(context).padding.top + 20,
              left: 12,
              right: 48,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.white10,
                    backgroundImage: (widget.communityAvatarUrl?.isNotEmpty ?? false)
                        ? NetworkImage(widget.communityAvatarUrl!)
                        : null,
                    child: (widget.communityAvatarUrl?.isEmpty ?? true)
                        ? const Icon(Icons.group, color: AppColors.white, size: 18)
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.communityName,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            // Close button
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.close, color: AppColors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
