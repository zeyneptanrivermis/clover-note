import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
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
    final headingColor = isDark ? AppColors.darkHeading : AppColors.lightHeading;
    final subtleColor = isDark ? AppColors.darkSubtle : AppColors.lightSubtle;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: const CustomAppBar(),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: const SizedBox(height: 16),
          ),
          
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 24),
                _buildSectionLabel('TOPLULUK', subtleColor),
                const SizedBox(height: 16),
                _buildNavItem(
                  context,
                  isDark: isDark,
                  headingColor: headingColor,
                  subtleColor: subtleColor,
                  icon: Icons.groups_rounded,
                  title: 'Topluluk Oluştur',
                  subtitle: 'Yeni bir grup ve etkileşim başlat',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateCommunityPage())),
                ),
                _buildNavItem(
                  context,
                  isDark: isDark,
                  headingColor: headingColor,
                  subtleColor: subtleColor,
                  icon: Icons.campaign_rounded,
                  title: 'Haber Yayınla',
                  subtitle: 'Önemli duyuruları anında paylaş',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateNewsPage())),
                ),
                _buildNavItem(
                  context,
                  isDark: isDark,
                  headingColor: headingColor,
                  subtleColor: subtleColor,
                  icon: Icons.bar_chart_rounded,
                  title: 'Anket Başlat',
                  subtitle: 'Hızlıca geri bildirim ve oy topla',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CreatePollPage())),
                ),
                _buildNavItem(
                  context,
                  isDark: isDark,
                  headingColor: headingColor,
                  subtleColor: subtleColor,
                  icon: Icons.help_center_rounded,
                  title: 'Soru Sor',
                  subtitle: 'Topluluğa danış, hızlı yanıt al',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateQAPage())),
                ),
                
                const SizedBox(height: 32),
                _buildSectionLabel('DEPO', subtleColor),
                const SizedBox(height: 16),
                _buildNavItem(
                  context,
                  isDark: isDark,
                  headingColor: headingColor,
                  subtleColor: subtleColor,
                  icon: Icons.folder_rounded,
                  title: 'Depo Oluştur',
                  subtitle: 'Tüm dokümanlarını organize et',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateRepositoryPage())),
                ),
                _buildNavItem(
                  context,
                  isDark: isDark,
                  headingColor: headingColor,
                  subtleColor: subtleColor,
                  icon: Icons.note_add_rounded,
                  title: 'Not Ekle',
                  subtitle: 'Dosya yükle veya yeni bir not yaz',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddNotePage())),
                ),
                const SizedBox(height: 120),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 2,
        isHubOpen: true,
        onTap: (index) {
          if (index != 2) onClose();
        },
        onAddTap: onClose,
      ),
    );
  }

  Widget _buildSectionLabel(String label, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: TextStyle(
          color: color.withOpacity(0.4),
          fontSize: 11,
          fontWeight: FontWeight.w900,
          letterSpacing: 2.0,
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required bool isDark,
    required Color headingColor,
    required Color subtleColor,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final cardColor = isDark ? AppColors.darkSurface : AppColors.white;
    final Color effectiveIconColor = AppColors.brandPrimary;
    final Color effectiveBgColor = effectiveIconColor.withOpacity(0.1);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? AppColors.darkBorder.withOpacity(0.3) : AppColors.lightBorder.withOpacity(0.4),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.15 : 0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: effectiveBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: effectiveIconColor, size: 22),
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
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: subtleColor.withOpacity(0.6),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: headingColor.withOpacity(0.15),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}








