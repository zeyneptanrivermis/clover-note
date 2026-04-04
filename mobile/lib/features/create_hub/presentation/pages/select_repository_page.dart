import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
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

    final List<Map<String, String>> repositories = [];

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
                  'Depo SeÃ§',
                  style: TextStyle(
                    color: headingColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Notun hangi depoya kaydedileceÄŸini belirleyin',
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
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                // Independent Note Option (Special Card)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddNotePage(
                            selectedRepositoryName: 'BaÄŸÄ±msÄ±z Not',
                            selectedRepositoryId: null,
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.teal.withOpacity(0.1), Colors.teal.withOpacity(0.05)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.teal.withOpacity(0.2), width: 1.5),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.teal,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.note_add_rounded, color: AppColors.white, size: 24),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Depodan BaÄŸÄ±msÄ±z PaylaÅŸ',
                                  style: TextStyle(
                                    color: headingColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Herhangi bir depoya baÄŸlamadan genel paylaÅŸÄ±m yapÄ±n',
                                  style: TextStyle(
                                    color: subtleColor,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, color: Colors.teal.withOpacity(0.5)),
                        ],
                      ),
                    ),
                  ),
                ),
                
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text('VEYA DEPO SEÃ‡Ä°N', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),
                ),

                // Repository List
                ...repositories.map((repo) {
                  final index = repositories.indexOf(repo);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddNotePage(
                              selectedRepositoryName: repo['name'],
                              selectedRepositoryId: '45097486-d98c-482d-8e42-53b4742a784$index', 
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
                }).toList(),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: SizedBox(
               width: double.infinity,
               child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddNotePage(
                          selectedRepositoryName: 'BaÄŸÄ±msÄ±z Not',
                          selectedRepositoryId: null,
                        ),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: Colors.teal),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('SeÃ§meden Devam Et (BaÄŸÄ±msÄ±z)', style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
               ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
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
                    'Yeni Depo OluÅŸtur',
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









