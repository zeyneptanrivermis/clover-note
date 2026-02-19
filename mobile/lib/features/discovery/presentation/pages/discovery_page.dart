import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/ui/widgets/custom_app_bar.dart';
import '../../../../shared/ui/widgets/search_input.dart';
import '../../../../shared/ui/widgets/filter_chip_list.dart';
import '../../../../shared/ui/widgets/discovery_note_card.dart';
import '../../../../shared/ui/widgets/section_header.dart'; // Reusing logic or creating similar headers

class DiscoveryPage extends StatelessWidget {
  const DiscoveryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDarkPrimary,
      appBar: const CustomAppBar(title: 'Keşfet'),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // Search
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SearchInput(hintText: 'Konu, profesör veya anahtar kelime ara...'),
              ),
              const SizedBox(height: 24),

              // Universities Section
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SectionHeader(title: 'ÜNİVERSİTELER'),
              ),
              const SizedBox(height: 12),
              FilterChipList(
                filters: const ['Stanford Üniversitesi', 'ODTÜ', 'İTÜ', 'Boğaziçi', 'Harvard'],
                onSelected: (val) {},
              ),
              const SizedBox(height: 24),

              // Departments Section
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SectionHeader(title: 'BÖLÜMLER'),
              ),
              const SizedBox(height: 12),
              // Using slightly different styling or icons for departments if needed, 
              // but FilterChipList works well for horizontal scrolling chips
              SizedBox(
                height: 40,
                child: ListView(
                   scrollDirection: Axis.horizontal,
                   padding: const EdgeInsets.symmetric(horizontal: 16),
                   children: [
                       _buildDepartmentChip(Icons.computer, 'Bilgisayar Müh.'),
                       const SizedBox(width: 8),
                       _buildDepartmentChip(Icons.science, 'Biyoloji'),
                       const SizedBox(width: 8),
                       _buildDepartmentChip(Icons.attach_money, 'Ekonomi'),
                       const SizedBox(width: 8),
                       _buildDepartmentChip(Icons.calculate, 'Matematik'),
                   ],
                ),
              ),
              const SizedBox(height: 24),
              
              // Info Banner
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B).withOpacity(0.5), // Darker shade
                  border: Border.all(color: AppColors.primaryBlue.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.primaryBlue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: RichText(
                        text: const TextSpan(
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                          children: [
                            TextSpan(text: 'Bilgisayar Mühendisliği bölümü için en yüksek puanlı notlar listeleniyor '),
                            TextSpan(text: 'CS106B', style: TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold)),
                            TextSpan(text: ' Stanford.'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Grid
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.65, // Adjust card height
                  children: [
                    const DiscoveryNoteCard(
                      title: 'Algoritmalara Giriş - 4. Hafta: Sıralama',
                      author: 'Alex Chen',
                      rating: '4.9',
                      reviews: '128',
                      tag: 'DİJİTAL', // TYPED
                      color: Color(0xFF4DB6AC), // Teal
                    ),
                    const DiscoveryNoteCard(
                      title: 'Hücresel Biyoloji: Mitoz & Mayoz',
                      author: 'Zeynep Yılmaz',
                      rating: '4.7',
                      reviews: '84',
                      tag: 'EL YAZISI', // HANDWRITTEN
                      color: Color(0xFF4FC3F7), // Light Blue
                    ),
                    const DiscoveryNoteCard(
                      title: 'Makroekonomi: Arz & Talep',
                      author: 'Mehmet Demir',
                      rating: '4.8',
                      reviews: '210',
                      tag: 'DİJİTAL',
                      color: Color(0xFF90CAF9),
                    ),
                    const DiscoveryNoteCard(
                      title: 'Veri Yapıları: Hash Tabloları',
                      author: 'Can Yıldız',
                      rating: '4.9',
                      reviews: '45',
                      tag: 'DİJİTAL',
                      color: Color(0xFFFFCC80),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDepartmentChip(IconData icon, String label) {
     return Container(
         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
         decoration: BoxDecoration(
             color: AppColors.bgDarkSecondary,
             borderRadius: BorderRadius.circular(20),
             border: Border.all(color: AppColors.borderColor),
         ),
         child: Row(
             children: [
                 Icon(icon, size: 16, color: AppColors.textSecondary),
                 const SizedBox(width: 8),
                 Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
             ],
         ),
     );
  }
}
