import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/ui/widgets/custom_app_bar.dart';
import '../../../../shared/ui/widgets/custom_bottom_nav_bar.dart';
import '../../../../shared/ui/widgets/custom_tab_switcher.dart';
import '../../../../shared/ui/widgets/compact_note_card.dart';
import '../widgets/profile_info_section.dart';
import '../widgets/profile_stats_row.dart';
import '../widgets/achievement_list.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int _currentNavIndex = 3; // Profile tab
  int _currentTabIndex = 0; // My Notes

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDarkPrimary,
      appBar: CustomAppBar(
        title: 'Profil',
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: AppColors.textSecondary),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.edit, color: AppColors.primaryBlue),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Profile Info
              const ProfileInfoSection(),
              const SizedBox(height: 24),
              
              // Stats
              const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: ProfileStatsRow(),
              ),
              const SizedBox(height: 32),

              // Achievements Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'BAŞARILAR',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text('Tümünü Gör', style: TextStyle(color: AppColors.primaryBlue, fontSize: 12)),
                    ),
                  ],
                ),
              ),
              const AchievementList(),
              const SizedBox(height: 24),

              // Tab Switcher
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: CustomTabSwitcher(
                  tabs: const ['Notlarım', 'Kaydedilenler'],
                  onTabChanged: (index) {
                      setState(() {
                          _currentTabIndex = index;
                      });
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Note List
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 3,
                itemBuilder: (context, index) {
                   if (index == 0) {
                       return const CompactNoteCard(
                           title: 'Kalkülüs III: Çok Değişkenli...',
                           subtitle: 'MAT 202 • 12 sayfa',
                           likes: '428',
                           downloads: '1.2b',
                           hasImage: true,
                       );
                   } else if (index == 1) {
                       return const CompactNoteCard(
                           title: 'Yapay Sinir Ağlarına Giriş',
                           subtitle: 'CS 221 • 8 sayfa',
                           likes: '856',
                           downloads: '3.4b',
                           hasImage: true,
                       );
                   } else {
                       return const CompactNoteCard(
                           title: 'Veri Yapıları & Algoritmalar',
                           subtitle: 'CS 106B • 5 sayfa',
                           likes: '1.1b',
                           downloads: '8.9b',
                           hasImage: true,
                       );
                   }
                },
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}
