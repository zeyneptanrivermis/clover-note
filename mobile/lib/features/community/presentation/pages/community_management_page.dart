import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';

class CommunityManagementPage extends StatefulWidget {
  const CommunityManagementPage({super.key});

  @override
  State<CommunityManagementPage> createState() =>
      _CommunityManagementPageState();
}

class _CommunityManagementPageState extends State<CommunityManagementPage> {
  int _currentTabIndex = 0; // 0: Members, 1: Content, 2: Settings

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: AppColors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? AppColors.n0 : AppColors.n950,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'TOPLULUK YÃ–NETÄ°MÄ°',
          style: GoogleFonts.lexend(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: isDark ? AppColors.n0 : AppColors.n950,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.help_outline,
              color: isDark ? AppColors.white70 : AppColors.black54,
            ),
            onPressed: () {},
          ),
        ],
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          // Tab Switcher
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: CustomTabSwitcher(
              tabs: const ['Ãœyeler', 'Ä°Ã§erik', 'Ayarlar'],
              onTabChanged: (index) {
                setState(() {
                  _currentTabIndex = index;
                });
              },
            ),
          ),
          const SizedBox(height: 24),

          // Content based on Tab
          Expanded(child: _buildTabContent(isDark)),
        ],
      ),
    );
  }

  Widget _buildTabContent(bool isDark) {
    switch (_currentTabIndex) {
      case 0:
        return _buildMembersTab(isDark);
      case 1:
        return _buildContentTab(isDark);
      case 2:
        return _buildSettingsTab(isDark);
      default:
        return const SizedBox();
    }
  }

  Widget _buildMembersTab(bool isDark) {
    return Column(
      children: [
        // Action Buttons
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: Icons.person_add_outlined,
                  label: 'Ãœye Davet Et',
                  color: AppColors.brandPrimary,
                  isDark: isDark,
                  onTap: () {},
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.gavel_outlined,
                  label: 'YasaklÄ± Listesi',
                  color: AppColors.errorPrimary,
                  isDark: isDark,
                  onTap: () {},
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Members List Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ÃœYELER (1,240)',
                style: GoogleFonts.lexend(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: isDark ? AppColors.white38 : AppColors.black38,
                ),
              ),
              Icon(
                Icons.search,
                size: 18,
                color: isDark ? AppColors.white38 : AppColors.black38,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Members List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: 10,
            itemBuilder: (context, index) {
              return _buildMemberTile(
                name: index == 0 ? 'Dr. Sarah Chen' : 'Ã–ÄŸrenci $index',
                role: index == 0 ? 'ModeratÃ¶r' : 'Ãœye',
                isDark: isDark,
                showMenu:
                    index !=
                    0, // Don't show menu for self (assuming Sarah is admin)
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildContentTab(bool isDark) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      children: [
        _buildSectionHeader('ONAY BEKLEYENLER', isDark),
        const SizedBox(height: 12),
        _buildContentItem(
          title: 'Yeni Not: Kuantum DolanÄ±klÄ±ÄŸÄ±',
          author: 'Alex Rivera',
          type: 'Not',
          isDark: isDark,
        ),
        const SizedBox(height: 32),
        _buildSectionHeader('SON SABÄ°TLENENLER', isDark),
        const SizedBox(height: 12),
        _buildContentItem(
          title: 'SÄ±nav HazÄ±rlÄ±ÄŸÄ±: SchrÃ¶dinger Denklemi',
          author: 'ModeratÃ¶r',
          type: 'Duyuru',
          isPinned: true,
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _buildSettingsTab(bool isDark) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      children: [
        _buildSectionHeader('TOPLULUK GÃ–RÃœNÃœRLÃœÄÃœ', isDark),
        _buildSettingToggle(
          title: 'AÃ§Ä±k Topluluk',
          subtitle: 'Herkes bulabilir ve katÄ±labilir',
          value: true,
          isDark: isDark,
        ),
        const SizedBox(height: 24),
        _buildSectionHeader('YETKÄ°LER', isDark),
        _buildSettingToggle(
          title: 'Ãœyeler paylaÅŸÄ±m yapabilir',
          subtitle: 'Normal Ã¼yelerin gÃ¶nderi oluÅŸturmasÄ±na izin ver',
          value: true,
          isDark: isDark,
        ),
        _buildSettingToggle(
          title: 'ModeratÃ¶r OnayÄ±',
          subtitle: 'Yeni gÃ¶nderiler onay gerektirir',
          value: false,
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: GoogleFonts.lexend(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.0,
          color: isDark ? AppColors.white38 : AppColors.black38,
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.lexend(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberTile({
    required String name,
    required String role,
    required bool isDark,
    bool showMenu = true,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.n0.withOpacity(0.02) : AppColors.n0,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppColors.white.withOpacity(0.05)
              : AppColors.black.withOpacity(0.05),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=$name'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.lexend(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.white : AppColors.black,
                  ),
                ),
                Text(
                  role,
                  style: GoogleFonts.lexend(
                    fontSize: 12,
                    color: role == 'ModeratÃ¶r'
                        ? AppColors.brandPrimary
                        : (isDark ? AppColors.n400 : AppColors.n400),
                  ),
                ),
              ],
            ),
          ),
          if (showMenu)
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert,
                size: 20,
                color: isDark ? AppColors.white38 : AppColors.black38,
              ),
              itemBuilder: (context) => <PopupMenuEntry<String>>[
                const PopupMenuItem(
                  value: 'promote',
                  child: Text('ModeratÃ¶rlÃ¼ÄŸe YÃ¼kselt'),
                ),
                const PopupMenuItem(
                  value: 'ban',
                  child: Text(
                    'Topluluktan Yasakla',
                    style: TextStyle(color: AppColors.errorPrimary),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildContentItem({
    required String title,
    required String author,
    required String type,
    bool isPinned = false,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.n0.withOpacity(0.02) : AppColors.n0,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppColors.white.withOpacity(0.05)
              : AppColors.black.withOpacity(0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (isPinned ? AppColors.warningPrimary : AppColors.brandPrimary)
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  type.toUpperCase(),
                  style: GoogleFonts.lexend(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isPinned ? AppColors.warningPrimary : AppColors.brandPrimary,
                  ),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: Icon(
                      isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                      size: 18,
                      color: isPinned
                          ? AppColors.warningPrimary
                          : (isDark ? AppColors.n400 : AppColors.n400),
                    ),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline,
                      size: 18,
                      color: AppColors.errorPrimary.withOpacity(0.7),
                    ),
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.lexend(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.white : AppColors.black,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'tarafÄ±ndan $author',
            style: GoogleFonts.lexend(
              fontSize: 12,
              color: isDark ? AppColors.white38 : AppColors.black38,
            ),
          ),
          if (!isPinned) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.errorPrimary,
                      side: const BorderSide(color: AppColors.errorPrimary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Reddet',
                      style: GoogleFonts.lexend(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.successPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Onayla',
                      style: GoogleFonts.lexend(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.n0,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSettingToggle({
    required String title,
    required String subtitle,
    required bool value,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.lexend(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.white : AppColors.black,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.lexend(
                    fontSize: 12,
                    color: isDark ? AppColors.white38 : AppColors.black38,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: (v) {},
            activeColor: AppColors.brandPrimary,
          ),
        ],
      ),
    );
  }
}









