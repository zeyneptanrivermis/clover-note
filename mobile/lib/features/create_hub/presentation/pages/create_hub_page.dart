import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/widgets/custom_app_bar.dart';
import 'package:mobile/shared/ui/widgets/custom_bottom_nav_bar.dart';
import 'add_note_page.dart';
import 'create_community_page.dart';
import 'create_news_page.dart';
import 'create_poll_page.dart';
import 'create_qa_page.dart';
import 'create_repository_page.dart';
import 'select_repository_page.dart';

class CreateHubPage extends StatelessWidget {
  final VoidCallback onClose;

  const CreateHubPage({super.key, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final bgColor = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final headingColor = isDark ? AppColors.darkHeading : AppColors.lightHeading;
    final bodyColor = isDark ? AppColors.darkBody : AppColors.lightBody;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final subtleColor = isDark ? AppColors.darkSubtle : AppColors.lightSubtle;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: const CustomAppBar(),

      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                const SizedBox(height: 16),
                _buildSectionLabel('TOPLULUK', subtleColor),
                const SizedBox(height: 16),
                _buildNavItem(
                  context,
                  cardColor: cardColor,
                  headingColor: headingColor,
                  subtleColor: subtleColor,
                  icon: Icons.groups_rounded,
                  title: 'Topluluk Oluştur',
                  subtitle: 'Yeni bir grup başlat',
                  iconColor: const Color(0xFF606CF8),
                  iconBg: const Color(0xFF606CF8).withOpacity(0.1),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateCommunityPage())),
                ),
                _buildNavItem(
                  context,
                  cardColor: cardColor,
                  headingColor: headingColor,
                  subtleColor: subtleColor,
                  icon: Icons.campaign_rounded,
                  title: 'Haber Yayınla',
                  subtitle: 'Bir duyuru paylaş',
                  iconColor: const Color(0xFFF8B54D),
                  iconBg: const Color(0xFFF8B54D).withOpacity(0.1),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateNewsPage())),
                ),
                _buildNavItem(
                  context,
                  cardColor: cardColor,
                  headingColor: headingColor,
                  subtleColor: subtleColor,
                  icon: Icons.bar_chart_rounded,
                  title: 'Anket Başlat',
                  subtitle: 'Geri bildirim iste',
                  iconColor: const Color(0xFF12B76A),
                  iconBg: const Color(0xFF12B76A).withOpacity(0.1),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CreatePollPage())),
                ),
                _buildNavItem(
                  context,
                  cardColor: cardColor,
                  headingColor: headingColor,
                  subtleColor: subtleColor,
                  icon: Icons.help_center_rounded,
                  title: 'Soru Sor',
                  subtitle: 'Yanıt al',
                  iconColor: const Color(0xFFEE46BC),
                  iconBg: const Color(0xFFEE46BC).withOpacity(0.1),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateQAPage())),
                ),
                
                const SizedBox(height: 32),
                _buildSectionLabel('DEPO', subtleColor),
                const SizedBox(height: 16),
                _buildNavItem(
                  context,
                  cardColor: cardColor,
                  headingColor: headingColor,
                  subtleColor: subtleColor,
                  icon: Icons.folder_rounded,
                  title: 'Depo Oluştur',
                  subtitle: 'Dokümanlarını düzenle',
                  iconColor: Colors.teal.shade400,
                  iconBg: Colors.teal.shade400.withOpacity(0.1),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateRepositoryPage())),
                ),
                _buildNavItem(
                  context,
                  cardColor: cardColor,
                  headingColor: headingColor,
                  subtleColor: subtleColor,
                  icon: Icons.note_add_rounded,
                  title: 'Not Ekle',
                  subtitle: 'Dosya yükle veya not yaz',
                  iconColor: Colors.teal.shade400,
                  iconBg: Colors.teal.shade400.withOpacity(0.1),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SelectRepositoryPage())),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 2, // Assuming index 2 is for Create Hub
        isHubOpen: true,
        onTap: (index) {
          if (index != 2) onClose();
          // Logic to navigate to other tabs should be here or handled by parent
        },
        onAddTap: onClose,
      ),
    );
  }

  Widget _buildSectionLabel(String label, Color color) {
    return Text(
      label,
      style: TextStyle(
        color: color.withOpacity(0.5),
        fontSize: 12,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required Color cardColor,
    required Color headingColor,
    required Color subtleColor,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required Color iconBg,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: headingColor.withOpacity(0.05)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: headingColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: subtleColor,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: headingColor.withOpacity(0.1), size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
