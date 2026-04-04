import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class HubNotesTab extends StatelessWidget {
  final bool isDark;
  const HubNotesTab({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(
            children: [
              _buildFilterChip('All Notes', active: true),
              _buildFilterChip('Exams'),
              _buildFilterChip('Lecture Notes'),
              _buildFilterChip('Projects'),
            ],
          ),
        ),

        // Notes Grid
        Expanded(
          child: GridView.count(
            physics: const BouncingScrollPhysics(),
            crossAxisCount: 2,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.7,
            children: [
              _buildNoteCard(
                'SchrÃ¶dinger Equation Derivation',
                'Dr. Sarah Chen',
                'https://lh3.googleusercontent.com/aida-public/AB6AXuDmgGoRzOkJb5YWPFC-SrgjX5yEwqq0k_yttaWmUhJVFpIoVIKGOmXk-dElQjBJPhVKZ_A_VuAdytE4tOvjzy2tM5qervEBmTZ36Ct1KoTWdZGwO_Qg2n7yW4a54r_4jt_Nl28awEBM-qg67xAnaKdRGSXTPSwzB_1-FDlDgjzA8XVRXstqf7omPNSul5VUULXBX6GMl2CF8H9LeKWsDNxclNfiFkQ96esQXMC6acPflNhxslyFxpZ__rJtEEfUQ3Uxyw9b3tpD7dz4',
                '245',
                '1.2k',
                theme,
              ),
              _buildNoteCard(
                'Heisenberg Uncertainty Principle',
                'Alex Rivera',
                'https://lh3.googleusercontent.com/aida-public/AB6AXuBAPOkmvB7SqZ7gBqNgqDjA_B8EzKBgBMw1Qv9JP3Z5uSFCETN74YY7jZ9z1ZlQxGiIbtI9sVNILXzgKjNd2Pg9cQ_uCAik9cE9JCliJpaoAPDb7HmUDn4Yz2ed7Lweygdvkg9xoyHfvnM9Ge__7MBXkqJL8-rKg-9lfFzEUiCxnho8tYMBnt7Mo0YzBKOwimJ_CvkdlHEqpJUDEWEpP5FJfryJi2liimcDt0pd1yQpzslHYYXczwFVnmzUoMFSe5KTBOjJ7arR-3QE',
                '189',
                '856',
                theme,
              ),
              _buildNoteCard(
                'Wave-Particle Duality Basics',
                'Mike K.',
                null,
                '56',
                '210',
                theme,
                isPlaceholder: true,
              ),
              _buildNoteCard(
                'Midterm Review Sheet - Unit 1',
                'Dr. Sarah Chen',
                'https://lh3.googleusercontent.com/aida-public/AB6AXuDmgGoRzOkJb5YWPFC-SrgjX5yEwqq0k_yttaWmUhJVFpIoVIKGOmXk-dElQjBJPhVKZ_A_VuAdytE4tOvjzy2tM5qervEBmTZ36Ct1KoTWdZGwO_Qg2n7yW4a54r_4jt_Nl28awEBM-qg67xAnaKdRGSXTPSwzB_1-FDlDgjzA8XVRXstqf7omPNSul5VUULXBX6GMl2CF8H9LeKWsDNxclNfiFkQ96esQXMC6acPflNhxslyFxpZ__rJtEEfUQ3Uxyw9b3tpD7dz4',
                '532',
                '3.4k',
                theme,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, {bool active = false}) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: active
            ? AppColors.lightPrimary
            : (isDark ? AppColors.darkSurface : AppColors.white),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: active
              ? AppColors.lightPrimary
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: active
              ? AppColors.white
              : (isDark ? AppColors.darkBody : AppColors.lightBody),
        ),
      ),
    );
  }

  Widget _buildNoteCard(
    String title,
    String author,
    String? imageUrl,
    String likes,
    String downloads,
    ThemeData theme, {
    bool isPlaceholder = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(isDark ? 0.2 : 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  if (imageUrl != null)
                    Image.network(
                      imageUrl,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    )
                  else if (isPlaceholder)
                    Container(
                      color: isDark
                          ? AppColors.lightPrimary.withOpacity(0.1)
                          : const Color(0xFFF1F5FF),
                      child: Center(
                        child: Icon(
                          Icons.description,
                          size: 40,
                          color: isDark
                              ? AppColors.lightPrimary
                              : AppColors.lightPrimary.withOpacity(0.5),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'PDF',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.white : AppColors.lightHeading,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 8,
                        child: Icon(Icons.person, size: 8),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          author,
                          style: TextStyle(
                            fontSize: 10,
                            color: isDark
                                ? AppColors.darkSubtle
                                : AppColors.lightSubtle,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStat(Icons.favorite, likes),
                      _buildStat(Icons.download, downloads),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(IconData icon, String label) {
    return Row(
      children: [
        Icon(
          icon,
          size: 14,
          color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
          ),
        ),
      ],
    );
  }
}









