import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/ui/widgets/custom_app_bar.dart';
import '../../../../shared/ui/widgets/custom_bottom_nav_bar.dart';
import '../../../../shared/ui/widgets/search_input.dart';
import '../../../../shared/ui/widgets/filter_chip_list.dart';
import '../../../../features/navigation/main_wrapper.dart'; // Corrected import
import '../widgets/feed_post_card.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDarkPrimary,
      appBar: const CustomAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            // Search Bar
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: SearchInput(hintText: 'Ders notları, kurslar ara...'),
            ),
            const SizedBox(height: 16),
            // Filters
            FilterChipList(
              filters: const ['Sizin İçin', 'Bilgisayar Müh.', 'Biyoloji', 'Fizik', 'Tarih'],
              onSelected: (val) {},
            ),
            const SizedBox(height: 24),
            
            // Feed List
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  // Section Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Bilgisayar Müh. Trendleri',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                           // Navigate to Discovery Tab (Index 1)
                           MainWrapper.globalKey.currentState?.switchToTab(1);
                        },
                        child: const Text('Tümünü gör', style: TextStyle(color: AppColors.primaryBlue)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Posts
                  const FeedPostCard(
                    userName: 'Ali Yılmaz',
                    userUniversity: 'ODTÜ',
                    title: 'Veri Yapıları & Algoritmalar Final Özeti',
                    description: 'Big O, dengeli ağaçlar ve grafik gezinme algoritmaları hakkında kapsamlı özet...',
                    timeAgo: '2G ÖNCE',
                    likes: '1.2b',
                    bookmarks: '482',
                    hasPdf: true,
                    pdfPages: '14',
                  ),
                  
                  const FeedPostCard(
                    userName: 'Ayşe Demir',
                    userUniversity: 'İTÜ',
                    title: 'Organik Kimya: Tepkime Mekanizmaları',
                    description: 'SN1, SN2, E1 ve E2 tepkimeleri için elle çizilmiş görsel diyagramlar. Stereokimya odaklı...',
                    timeAgo: '5S ÖNCE',
                    likes: '856',
                    bookmarks: '210',
                  ),

                  const FeedPostCard(
                    userName: 'Berk Kaya',
                    userUniversity: 'Boğaziçi Üniversitesi',
                    title: 'Makroekonomi: IS-LM Modeline Genel Bakış',
                    description: 'Mali ve parasal politika etkilerinin faiz oranları ve ulusal gelir üzerindeki görsel dökümü...',
                    timeAgo: '3H ÖNCE',
                    likes: '2.1b',
                    bookmarks: '942',
                    hasImage: true,
                  ),
                  
                  // Extra padding at bottom
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
