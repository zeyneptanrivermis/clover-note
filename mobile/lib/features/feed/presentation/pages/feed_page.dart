import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/base/base.dart';
import 'package:mobile/shared/ui/domain/note/note.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';
import '../widgets/feed_post_card.dart';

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
<<<<<<< Updated upstream
        SliverPageLayout(),
=======
        const SliverAppBarSpacer(),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
>>>>>>> Stashed changes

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
              FeedPostCard(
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
                noteId: 'mock-note-1',
              ),

              // Mockup Item: Handwritten Note
              FeedPostCard(
                userName: 'Alex Rivera',
                userUniversity: 'UT Austin',
                tag: 'El Yazısı',
                tagColor: AppColors.brandPrimary,
                title: 'İleri Kalkülüs - 4. Hafta Notları',
                description:
                    'Çok değişkenli entegrasyon ve vektör alanları için kapsamlı bir rehber. Vizeler ve finaller için mükemmel!',
                timeAgo: '1 saat önce',
                likes: '1.2b',
                bookmarks: '56',
                isHandwritten: true,
                hasPdf: true,
                pdfPages: '8',
                noteId: 'mock-note-2',
              ),

              // Mockup Item 2: Poll
              FeedPostCard(
                userName: 'Bilgisayar Bilimleri 101',
                userUniversity: 'Stanford',
                tag: 'Anket',
                tagColor: AppColors.brandPrimary,
                title:
                    'Bitirme projesi için hangi programlama diline odaklanmalıyız?',
                description:
                    'Oyunuzu kullanın! Gelecek grup ödevi için Python, JavaScript ve C++ arasında karar vermemiz gerekiyor.',
                timeAgo: '4 saat önce',
                likes: '82',
                bookmarks: '12',
                noteId: 'mock-poll-1',
              ),

              // Mockup Item 3: Question
              FeedPostCard(
                userName: 'Psikoloji Çalışma Grubu',
                userUniversity: 'Harvard',
                tag: 'Soru',
                tagColor: AppColors.warningPrimary,
                title:
                    'Biri Bilişsel Çelişkiyi basit terimlerle açıklayabilir mi?',
                description:
                    'Yarınki kısa sınav için temel kavramda zorlanıyorum. Basit benzetmeler harika olurdu!',
                timeAgo: '6 saat önce',
                likes: '214',
                bookmarks: '8',
                noteId: 'mock-question-1',
              ),
              const SizedBox(height: 120), // Bottom padding
            ]),
          ),
        ),
      ],
    );
  }
}








