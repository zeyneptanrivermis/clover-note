import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/ui/widgets/search_input.dart';
import '../../../../shared/ui/widgets/filter_chip_list.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';
import '../widgets/feed_post_card.dart';
import '../../../../shared/ui/widgets/advanced_filters_sheet.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        const SliverToBoxAdapter(
          child: SizedBox(height: 64),
        ), // Global header space
        // Search Bar
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
          sliver: SliverToBoxAdapter(
            child: SearchInput(
              hintText: 'Ders notlarını, depoları arayın...',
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

        // Filters
        SliverToBoxAdapter(
          child: FilterChipList(
            filters: const ['Sizin İçin', 'Takip Et', 'Topluluklar', 'Popüler'],
            onSelected: (val) {
              if (val == 'Topluluklar') {
                MainWrapper.globalKey.currentState?.switchToTab(3);
              }
            },
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 16)),

        // Feed List
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Mockup Item 1: Note
              const FeedPostCard(
                userName: 'Matematik Topluluğu',
                userUniversity: 'UCLA',
                tag: 'Not',
                tagColor: AppColors.lightPrimary,
                title: 'İleri Kalkülüs - 4. Hafta Notları',
                description:
                    'Çok değişkenli entegrasyon ve vektör alanları için kapsamlı bir rehber. Vizeler ve finaller için mükemmel!',
                timeAgo: '2 saat önce',
                likes: '1.2b',
                bookmarks: '45',
                hasPdf: true,
                pdfPages: '15',
              ),

              // Mockup Item: Handwritten Note
              const FeedPostCard(
                userName: 'Alex Rivera',
                userUniversity: 'UT Austin',
                tag: 'El Yazısı',
                tagColor: Colors.indigo,
                title: 'İleri Kalkülüs - 4. Hafta Notları',
                description:
                    'Çok değişkenli entegrasyon ve vektör alanları için kapsamlı bir rehber. Vizeler ve finaller için mükemmel!',
                timeAgo: '1 saat önce',
                likes: '1.2b',
                bookmarks: '56',
                isHandwritten: true,
                hasPdf: true,
                pdfPages: '8',
              ),

              // Mockup Item 2: Poll
              const FeedPostCard(
                userName: 'Bilgisayar Bilimleri 101',
                userUniversity: 'Stanford',
                tag: 'Anket',
                tagColor: Colors.purple,
                title:
                    'Bitirme projesi için hangi programlama diline odaklanmalıyız?',
                description:
                    'Oyunuzu kullanın! Gelecek grup ödevi için Python, JavaScript ve C++ arasında karar vermemiz gerekiyor.',
                timeAgo: '4 saat önce',
                likes: '82',
                bookmarks: '12',
              ),

              // Mockup Item 3: Question
              const FeedPostCard(
                userName: 'Psikoloji Çalışma Grubu',
                userUniversity: 'Harvard',
                tag: 'Soru',
                tagColor: Colors.orange,
                title:
                    'Biri Bilişsel Çelişkiyi basit terimlerle açıklayabilir mi?',
                description:
                    'Yarınki kısa sınav için temel kavramda zorlanıyorum. Basit benzetmeler harika olurdu!',
                timeAgo: '6 saat önce',
                likes: '214',
                bookmarks: '8',
              ),
              const SizedBox(height: 120), // Bottom padding
            ]),
          ),
        ),
      ],
    );
  }
}
