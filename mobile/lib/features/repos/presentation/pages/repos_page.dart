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
    return Scaffold(
      backgroundColor: AppColors.bgDarkPrimary,
      appBar: const CustomAppBar(title: 'Depom'),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            // Search & Filter
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Expanded(
                    child: SearchInput(hintText: 'Depolarda ara...'),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.bgDarkSecondary,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderColor),
                    ),
                    child: const Icon(Icons.tune, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Tab Switcher
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CustomTabSwitcher(
                tabs: const ['Bana Ait', 'Paylaşılanlar'],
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
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  const RepoCard(
                    title: 'CS101: Veri Yapıları',
                    isPrivate: true,
                    noteCount: 12,
                    collaborators: [
                      'https://i.pravatar.cc/150?u=1',
                      'https://i.pravatar.cc/150?u=2',
                    ],
                    folderColor: AppColors.primaryBlue,
                  ),
                  const RepoCard(
                    title: 'UI/UX Vaka Sınavları',
                    isShared: true,
                    noteCount: 45,
                    collaborators: [
                      'https://i.pravatar.cc/150?u=3',
                      'https://i.pravatar.cc/150?u=4',
                    ],
                    folderColor: AppColors.statusSuccess, // Greenish folder
                  ),
                  const RepoCard(
                    title: 'Modern Tarih Dökümanları',
                    isPrivate: true,
                    noteCount: 8,
                    collaborators: [
                      'https://i.pravatar.cc/150?u=5',
                    ],
                    folderColor: Color(0xFFFF8C00), // Orange
                  ),
                  const RepoCard(
                    title: 'Arşiv: Proje Alpha',
                    isArchived: true,
                    noteCount: 0,
                    collaborators: [
                      'https://i.pravatar.cc/150?u=6',
                    ],
                    folderColor: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 100), // Bottom padding
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
