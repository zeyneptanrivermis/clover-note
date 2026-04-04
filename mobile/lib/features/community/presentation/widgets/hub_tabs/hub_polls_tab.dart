import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class HubPollsTab extends StatelessWidget {
  final bool isDark;
  const HubPollsTab({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      children: [
        // Active Poll 1
        _buildActivePollCard(
          'Next Study Session Topic?',
          '2 days left',
          [
            _PollOption('Heisenberg Uncertainty', 0.65, isVoted: true),
            _PollOption('SchrÃ¶dinger Equation', 0.25),
            _PollOption('Bell\'s Theorem', 0.10),
          ],
          248,
          theme,
        ),
        const SizedBox(height: 16),

        // Active Poll 2 (Not voted)
        _buildActivePollCard(
          'Difficulty of Assignment 4?',
          '5 hours left',
          [
            _PollOption('Too Easy', 0),
            _PollOption('Just Right', 0),
            _PollOption('Help, I\'m lost!', 0),
          ],
          82,
          theme,
          isVoted: false,
        ),
        const SizedBox(height: 16),

        // Closed Poll
        _buildClosedPollCard(
          'Best resource for Path Integrals?',
          'Ended 3 days ago',
          [
            _PollOption('Sakurai Textbook', 0.15),
            _PollOption('Feynman\'s Lectures', 0.58, isWinner: true),
          ],
          312,
          theme,
        ),
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildActivePollCard(
    String question,
    String timer,
    List<_PollOption> options,
    int totalVotes,
    ThemeData theme, {
    bool isVoted = true,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.green.withOpacity(0.1)
                          : const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'ACTIVE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.timer_outlined,
                    size: 14,
                    color: isDark
                        ? AppColors.darkSubtle
                        : AppColors.lightSubtle,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    timer,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.darkSubtle
                          : AppColors.lightSubtle,
                    ),
                  ),
                ],
              ),
              Icon(
                Icons.share_outlined,
                size: 20,
                color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            question,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.white : AppColors.brandPrimary,
            ),
          ),
          const SizedBox(height: 20),
          ...options.map((opt) => _buildOption(opt, isVoted)),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$totalVotes votes total',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                ),
              ),
              if (isVoted)
                _buildAvatarStack()
              else
                const Text(
                  'Vote to see results',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.lightPrimary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOption(_PollOption opt, bool isVoted) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Stack(
        children: [
          if (isVoted)
            LayoutBuilder(
              builder: (context, constraints) {
                return Container(
                  height: 48,
                  width: constraints.maxWidth * opt.percentage,
                  decoration: BoxDecoration(
                    color: opt.isVoted
                        ? (isDark
                              ? AppColors.lightPrimary.withOpacity(0.3)
                              : AppColors.brandLight)
                        : (isDark
                              ? AppColors.darkBackground
                              : AppColors.grey100),
                    borderRadius: BorderRadius.circular(12),
                  ),
                );
              },
            ),
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: opt.isVoted
                    ? AppColors.lightPrimary.withOpacity(0.5)
                    : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    if (opt.isVoted)
                      const Icon(
                        Icons.check_circle,
                        size: 18,
                        color: AppColors.lightPrimary,
                      ),
                    if (opt.isVoted) const SizedBox(width: 8),
                    Text(
                      opt.label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: opt.isVoted
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: opt.isVoted
                            ? AppColors.lightPrimary
                            : (isDark
                                  ? AppColors.darkBody
                                  : AppColors.lightBody),
                      ),
                    ),
                  ],
                ),
                if (isVoted)
                  Text(
                    '${(opt.percentage * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: opt.isVoted
                          ? AppColors.lightPrimary
                          : (isDark
                                ? AppColors.darkSubtle
                                : AppColors.lightSubtle),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClosedPollCard(
    String question,
    String meta,
    List<_PollOption> options,
    int totalVotes,
    ThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurface.withOpacity(0.5)
            : AppColors.grey50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Opacity(
        opacity: 0.8,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.grey800 : AppColors.grey200,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'CLOSED',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                Text(meta, style: const TextStyle(fontSize: 11)),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              question,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ...options.map((opt) => _buildClosedOption(opt)),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'Final results based on $totalVotes participants',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClosedOption(_PollOption opt) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              return Container(
                height: 48,
                width: constraints.maxWidth * opt.percentage,
                decoration: BoxDecoration(
                  color: opt.isWinner
                      ? (isDark
                            ? AppColors.lightPrimary.withOpacity(0.2)
                            : const Color(0xFFF1F5FF))
                      : (isDark
                            ? AppColors.darkBackground.withOpacity(0.5)
                            : Colors.grey[200]),
                  borderRadius: BorderRadius.circular(12),
                ),
              );
            },
          ),
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: opt.isWinner
                    ? AppColors.lightPrimary.withOpacity(0.3)
                    : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    if (opt.isWinner)
                      const Icon(
                        Icons.emoji_events,
                        size: 18,
                        color: AppColors.lightGreen,
                      ),
                    if (opt.isWinner) const SizedBox(width: 8),
                    Text(
                      opt.label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: opt.isWinner
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${(opt.percentage * 100).toInt()}%',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarStack() {
    return SizedBox(
      width: 60,
      height: 24,
      child: Stack(
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: AppColors.lightPrimary,
          ),
          Positioned(
            left: 14,
            child: CircleAvatar(
              radius: 12,
            backgroundColor: AppColors.successPrimary,
            ),
          ),
          Positioned(
            left: 28,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? AppColors.darkBackground : AppColors.white,
                  width: 2,
                ),
              ),
              child: const Center(
                child: Text(
                  '+24',
                  style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PollOption {
  final String label;
  final double percentage;
  final bool isVoted;
  final bool isWinner;
  _PollOption(
    this.label,
    this.percentage, {
    this.isVoted = false,
    this.isWinner = false,
  });
}










