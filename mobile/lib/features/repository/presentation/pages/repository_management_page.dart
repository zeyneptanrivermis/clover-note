import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';

class RepositoryManagementPage extends StatefulWidget {
  final String repoName;
  const RepositoryManagementPage({super.key, required this.repoName});

  @override
  State<RepositoryManagementPage> createState() =>
      _RepositoryManagementPageState();
}

class _RepositoryManagementPageState extends State<RepositoryManagementPage> {
  final List<Map<String, String>> _contributors = [
    {
      'name': 'Alex Rivera',
      'role': 'Sahip',
      'avatar': 'https://i.pravatar.cc/150?u=alex',
    },
    {
      'name': 'Jordan Smith',
      'role': 'EditÃ¶r',
      'avatar': 'https://i.pravatar.cc/150?u=jordan',
    },
    {
      'name': 'Kelly Moore',
      'role': 'GÃ¶rÃ¼ntÃ¼leyici',
      'avatar': 'https://i.pravatar.cc/150?u=kelly',
    },
  ];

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
            color: isDark ? AppColors.white : AppColors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'DEPO YÃ–NETÄ°MÄ°',
          style: GoogleFonts.lexend(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: isDark ? AppColors.white : AppColors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Repo Info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withOpacity(0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF6366F1).withOpacity(0.1),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.folder_shared_outlined,
                    color: Color(0xFF6366F1),
                    size: 32,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.repoName,
                          style: GoogleFonts.lexend(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.white : AppColors.black,
                          ),
                        ),
                        Text(
                          'OrtaklaÅŸa Depo',
                          style: GoogleFonts.lexend(
                            fontSize: 12,
                            color: isDark ? AppColors.white38 : AppColors.black38,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Contributors Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'KATILIMCILAR',
                  style: GoogleFonts.lexend(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    color: isDark ? AppColors.white38 : AppColors.black38,
                  ),
                ),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.add,
                    size: 16,
                    color: Color(0xFF6366F1),
                  ),
                  label: Text(
                    'Ekle',
                    style: GoogleFonts.lexend(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF6366F1),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _contributors.length,
              itemBuilder: (context, index) {
                final contributor = _contributors[index];
                return _buildContributorTile(
                  name: contributor['name']!,
                  role: contributor['role']!,
                  avatar: contributor['avatar']!,
                  isDark: isDark,
                  isOwner: contributor['role'] == 'Sahip',
                );
              },
            ),

            const SizedBox(height: 32),
            _buildSectionHeader('GENEL AYARLAR', isDark),
            const SizedBox(height: 12),
            _buildSettingOption(
              icon: Icons.lock_outline,
              title: 'Gizli Depo',
              description: 'Sadece katÄ±lÄ±mcÄ±lar bu depoyu gÃ¶rebilir',
              value: true,
              isDark: isDark,
            ),
            _buildSettingOption(
              icon: Icons.history_outlined,
              title: 'Aktivite KayÄ±tlarÄ±',
              description: 'DeÄŸiÅŸiklikleri ve katkÄ±larÄ± takip edin',
              value: false,
              isDark: isDark,
            ),
            const SizedBox(height: 32),
            _buildDangerZone(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Text(
      title,
      style: GoogleFonts.lexend(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.0,
        color: isDark ? AppColors.white38 : AppColors.black38,
      ),
    );
  }

  Widget _buildContributorTile({
    required String name,
    required String role,
    required String avatar,
    required bool isDark,
    bool isOwner = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.white.withOpacity(0.02) : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppColors.white.withOpacity(0.05)
              : AppColors.black.withOpacity(0.05),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 18, backgroundImage: NetworkImage(avatar)),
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
                    color: isOwner
                        ? const Color(0xFF6366F1)
                        : (isDark ? AppColors.white38 : AppColors.black38),
                  ),
                ),
              ],
            ),
          ),
          if (!isOwner)
            PopupMenuButton<String>(
              icon: Icon(
                Icons.keyboard_arrow_down,
                size: 18,
                color: isDark ? AppColors.white38 : AppColors.black38,
              ),
              itemBuilder: (context) => <PopupMenuEntry<String>>[
                const PopupMenuItem(value: 'viewer', child: Text('GÃ¶rÃ¼ntÃ¼leyici')),
                const PopupMenuItem(value: 'editor', child: Text('EditÃ¶r')),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'remove',
                  child: Text('KaldÄ±r', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildSettingOption({
    required IconData icon,
    required String title,
    required String description,
    required bool value,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Icon(icon, size: 20, color: isDark ? AppColors.white38 : AppColors.black38),
          const SizedBox(width: 16),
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
                  description,
                  style: GoogleFonts.lexend(
                    fontSize: 11,
                    color: isDark ? AppColors.white38 : AppColors.black38,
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

  Widget _buildDangerZone(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('TEHLÄ°KELÄ° ALAN', isDark),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.redAccent.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.redAccent.withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Depoyu ArÅŸivle',
                style: GoogleFonts.lexend(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.redAccent,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Bu depoyu herkes iÃ§in salt okunur yapÄ±n.',
                style: GoogleFonts.lexend(
                  fontSize: 12,
                  color: Colors.redAccent.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'ArÅŸivle',
                  style: GoogleFonts.lexend(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}









