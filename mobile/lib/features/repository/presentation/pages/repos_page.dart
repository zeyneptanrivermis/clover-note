import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/ui/widgets/custom_app_bar.dart';
import '../../../../shared/ui/widgets/search_input.dart';
import '../../../../shared/ui/widgets/custom_tab_switcher.dart';
import '../../../../shared/ui/widgets/repo_card.dart';

class ReposPage extends StatefulWidget {
  const ReposPage({super.key});

  @override
  State<ReposPage> createState() => _ReposPageState();
}

class _ReposPageState extends State<ReposPage> {
  int _currentTabIndex = 0; // Owned

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 100), // Padding for global header
        // Search & Filter
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              const Expanded(
                child: SearchInput(hintText: 'Depolarda ara...'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Tab Switcher
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: CustomTabSwitcher(
            tabs: const ['Sahip Olduğum', 'Paylaşılan'],
            onTabChanged: (index) {
              setState(() {
                _currentTabIndex = index;
              });
            },
          ),
        ),
        const SizedBox(height: 24),

        // Repo List
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            physics: const BouncingScrollPhysics(),
            children: [
              const RepoCard(
                title: 'CS101: Data Structures',
                isPrivate: true,
                noteCount: 12,
                collaborators: [
                  'https://i.pravatar.cc/150?u=1',
                  'https://i.pravatar.cc/150?u=2',
                ],
                folderColor: AppColors.lightPrimary,
              ),
              const RepoCard(
                title: 'UI/UX Case Studies',
                isShared: true,
                noteCount: 45,
                collaborators: [
                  'https://i.pravatar.cc/150?u=3',
                  'https://i.pravatar.cc/150?u=4',
                ],
                folderColor: AppColors.success, // Emerald
              ),
              const RepoCard(
                title: 'Modern History Docs',
                isPrivate: true,
                noteCount: 8,
                collaborators: ['https://i.pravatar.cc/150?u=5'],
                folderColor: AppColors.warning, // Amber
              ),
              const RepoCard(
                title: 'Archive: Project Alpha',
                isArchived: true,
                noteCount: 0,
                collaborators: ['https://i.pravatar.cc/150?u=6'],
                folderColor: AppColors.lightSubtle, // slate-400
              ),
              const SizedBox(height: 120), // Bottom padding
            ],
          ),
        ),
      ],
    );
  }
}
