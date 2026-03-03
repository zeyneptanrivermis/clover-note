import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/ui/widgets/custom_tab_switcher.dart';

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
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? Colors.white : Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'TOPLULUK YÖNETİMİ',
          style: GoogleFonts.lexend(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.help_outline,
              color: isDark ? Colors.white70 : Colors.black54,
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
              tabs: const ['Üyeler', 'İçerik', 'Ayarlar'],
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
                  label: 'Üye Davet Et',
                  color: const Color(0xFF6366F1),
                  isDark: isDark,
                  onTap: () {},
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.gavel_outlined,
                  label: 'Yasaklı Listesi',
                  color: Colors.redAccent,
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
                'ÜYELER (1,240)',
                style: GoogleFonts.lexend(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: isDark ? Colors.white38 : Colors.black38,
                ),
              ),
              Icon(
                Icons.search,
                size: 18,
                color: isDark ? Colors.white38 : Colors.black38,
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
                name: index == 0 ? 'Dr. Sarah Chen' : 'Öğrenci $index',
                role: index == 0 ? 'Moderatör' : 'Üye',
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
          title: 'Yeni Not: Kuantum Dolanıklığı',
          author: 'Alex Rivera',
          type: 'Not',
          isDark: isDark,
        ),
        const SizedBox(height: 32),
        _buildSectionHeader('SON SABİTLENENLER', isDark),
        const SizedBox(height: 12),
        _buildContentItem(
          title: 'Sınav Hazırlığı: Schrödinger Denklemi',
          author: 'Moderatör',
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
        _buildSectionHeader('TOPLULUK GÖRÜNÜRLÜĞÜ', isDark),
        _buildSettingToggle(
          title: 'Açık Topluluk',
          subtitle: 'Herkes bulabilir ve katılabilir',
          value: true,
          isDark: isDark,
        ),
        const SizedBox(height: 24),
        _buildSectionHeader('YETKİLER', isDark),
        _buildSettingToggle(
          title: 'Üyeler paylaşım yapabilir',
          subtitle: 'Normal üyelerin gönderi oluşturmasına izin ver',
          value: true,
          isDark: isDark,
        ),
        _buildSettingToggle(
          title: 'Moderatör Onayı',
          subtitle: 'Yeni gönderiler onay gerektirir',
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
          color: isDark ? Colors.white38 : Colors.black38,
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
        color: isDark ? Colors.white.withOpacity(0.02) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.05)
              : Colors.black.withOpacity(0.05),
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
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                Text(
                  role,
                  style: GoogleFonts.lexend(
                    fontSize: 12,
                    color: role == 'Moderatör'
                        ? const Color(0xFF6366F1)
                        : (isDark ? Colors.white38 : Colors.black38),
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
                color: isDark ? Colors.white38 : Colors.black38,
              ),
              itemBuilder: (context) => <PopupMenuEntry<String>>[
                const PopupMenuItem(
                  value: 'promote',
                  child: Text('Moderatörlüğe Yükselt'),
                ),
                const PopupMenuItem(
                  value: 'ban',
                  child: Text(
                    'Topluluktan Yasakla',
                    style: TextStyle(color: Colors.red),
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
        color: isDark ? Colors.white.withOpacity(0.02) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.05)
              : Colors.black.withOpacity(0.05),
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
                  color: (isPinned ? Colors.orange : const Color(0xFF6366F1))
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  type.toUpperCase(),
                  style: GoogleFonts.lexend(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isPinned ? Colors.orange : const Color(0xFF6366F1),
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
                          ? Colors.orange
                          : (isDark ? Colors.white38 : Colors.black38),
                    ),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline,
                      size: 18,
                      color: Colors.redAccent.withOpacity(0.7),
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
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'tarafından $author',
            style: GoogleFonts.lexend(
              fontSize: 12,
              color: isDark ? Colors.white38 : Colors.black38,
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
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(color: Colors.redAccent),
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
                      backgroundColor: AppColors.success,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Onayla',
                      style: GoogleFonts.lexend(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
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
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.lexend(
                    fontSize: 12,
                    color: isDark ? Colors.white38 : Colors.black38,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: (v) {},
            activeColor: const Color(0xFF6366F1),
          ),
        ],
      ),
    );
  }
}
