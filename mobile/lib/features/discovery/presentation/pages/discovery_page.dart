import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/ui/widgets/search_input.dart';
import '../../../../shared/ui/widgets/filter_chip_list.dart';
import '../../../../shared/ui/widgets/discovery_note_card.dart';
import '../../../../shared/ui/widgets/advanced_filters_sheet.dart';
import '../../../../shared/ui/widgets/section_header.dart';

class DiscoveryPage extends StatelessWidget {
  const DiscoveryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        const SliverToBoxAdapter(
          child: SizedBox(height: 64),
        ), // Global header space
        // Search
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          sliver: SliverToBoxAdapter(
            child: SearchInput(
              hintText: 'Dersleri, hocaları arayın...',
              onFilterTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const AdvancedFiltersSheet(),
                );
              },
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),

        // Universities Section
        const SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          sliver: SliverToBoxAdapter(
            child: SectionHeader(title: 'ÜNİVERSİTELER'),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        SliverToBoxAdapter(
          child: FilterChipList(
            filters: const [
              'Stanford University',
              'MIT',
              'Harvard',
              'UCLA',
              'Oxford',
            ],
            onSelected: (val) {},
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),

        // Departments Section
        const SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          sliver: SliverToBoxAdapter(
            child: SectionHeader(title: 'BÖLÜMLER'),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: [
                _buildDepartmentChip(Icons.computer, 'Bilgisayar Bilimleri'),
                const SizedBox(width: 8),
                _buildDepartmentChip(Icons.science, 'Biyoloji'),
                const SizedBox(width: 8),
                _buildDepartmentChip(Icons.attach_money, 'Ekonomi'),
                const SizedBox(width: 8),
                _buildDepartmentChip(Icons.calculate, 'Matematik'),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),

        // Info Banner
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          sliver: SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: AppColors.lightPrimary.withOpacity(0.1),
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: AppColors.lightPrimary,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          color: AppColors.lightSubtle,
                          fontSize: 13,
                          height: 1.4,
                        ),
                        children: [
                          TextSpan(
                            text: 'Şu anda en yüksek puanlı notlar gösteriliyor: ',
                          ),
                          TextSpan(
                            text: 'Bilgisayar Bilimleri',
                            style: TextStyle(
                              color: AppColors.lightPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextSpan(text: ', üniversite: '),
                          TextSpan(
                            text: 'Stanford.',
                            style: TextStyle(
                              color: AppColors.lightPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),

        // Grid
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.7,
            ),
            delegate: SliverChildListDelegate([
              const DiscoveryNoteCard(
                title: 'Algoritmalar - 4. Hafta: Sıralama',
                author: 'Alex Chen',
                rating: '4.9',
                reviews: '128',
                tag: 'DİJİTAL',
                color: AppColors.lightPrimary,
              ),
              const DiscoveryNoteCard(
                title: 'Hücre Biyolojisi: Mitoz',
                author: 'Sarah Y.',
                rating: '4.7',
                reviews: '84',
                tag: 'EL YAZISI',
                color: AppColors.darkPrimary,
              ),
              const DiscoveryNoteCard(
                title: 'Makroekonomi: Arz',
                author: 'Mike D.',
                rating: '4.8',
                reviews: '210',
                tag: 'DİJİTAL',
                color: AppColors.lightPrimary,
              ),
              const DiscoveryNoteCard(
                title: 'Veri Yapıları: Karma (Hash)',
                author: 'Can Y.',
                rating: '4.9',
                reviews: '45',
                tag: 'DİJİTAL',
                color: AppColors.darkPrimary,
              ),
            ]),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 120)),
      ],
    );
  }

  Widget _buildDepartmentChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.lightSubtle),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.lightSubtle,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
