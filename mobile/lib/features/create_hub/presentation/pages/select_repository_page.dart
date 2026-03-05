import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/widgets/custom_app_bar.dart';
import 'package:mobile/shared/ui/widgets/custom_bottom_nav_bar.dart';
import 'package:mobile/features/navigation/presentation/pages/main_wrapper.dart';
import 'add_note_page.dart';
import 'create_repository_page.dart';

class SelectRepositoryPage extends StatelessWidget {
  const SelectRepositoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final headingColor = isDark ? AppColors.darkHeading : AppColors.lightHeading;
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final subtleColor = isDark ? AppColors.darkSubtle : AppColors.lightSubtle;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;

    final List<Map<String, String>> repositories = [
      {'name': 'Advanced Physics 101', 'sub': 'Physics Department'},
      {'name': 'Calculus II - Spring 24', 'sub': 'Mathematics'},
      {'name': 'Organic Chemistry', 'sub': 'Chemistry Lab'},
      {'name': 'Linear Algebra', 'sub': 'Mathematics'},
    ];

    return Scaffold(
      backgroundColor: bgColor,
      appBar: const CustomAppBar(),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: -1,
        isHubOpen: false,
        onTap: (index) {
          Navigator.popUntil(context, (route) => route.isFirst);
          MainWrapper.globalKey.currentState?.switchToTab(index);
        },
        onAddTap: () {
          Navigator.popUntil(context, (route) => route.isFirst);
          MainWrapper.globalKey.currentState?.openHub();
        },
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Depo Seç',
                  style: TextStyle(
                    color: headingColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Notun hangi depoya kaydedileceğini belirleyin',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: subtleColor,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: headingColor.withOpacity(0.05)),
              ),
              child: TextField(
                style: TextStyle(color: headingColor),
                decoration: InputDecoration(
                  hintText: 'Depolarda ara...',
                  hintStyle: TextStyle(color: subtleColor.withOpacity(0.5)),
                  border: InputBorder.none,
                  icon: Icon(Icons.search, color: subtleColor.withOpacity(0.5), size: 20),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: repositories.length,
              itemBuilder: (context, index) {
                final repo = repositories[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddNotePage(
                            selectedRepository: repo['name'],
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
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
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.teal.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.folder_rounded, color: Colors.teal, size: 24),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  repo['name']!,
                                  style: TextStyle(
                                    color: headingColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  repo['sub']!,
                                  style: TextStyle(
                                    color: subtleColor,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, color: subtleColor.withOpacity(0.3)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Divider(),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CreateRepositoryPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_circle_outline, color: Colors.teal),
                  label: const Text(
                    'Yeni Depo Oluştur',
                    style: TextStyle(
                      color: Colors.teal,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
