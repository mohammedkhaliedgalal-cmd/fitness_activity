import 'package:flutter/material.dart';

import '../app_translations.dart';
import '../language_controller.dart';

import 'activity_screen.dart';
import 'journey_screen.dart';
import 'map_screen.dart';
import 'my_workouts_screen.dart';

class HomeNavigationItem {
  final String titleKey;
  final String subtitleKey;
  final IconData icon;
  final Widget destination;

  const HomeNavigationItem({
    required this.titleKey,
    required this.subtitleKey,
    required this.icon,
    required this.destination,
  });
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static final List<HomeNavigationItem> _navigationItems = [
    HomeNavigationItem(
      titleKey: 'activity',
      subtitleKey: 'activity_subtitle',
      icon: Icons.directions_walk,
      destination: ActivityScreen(),
    ),
    HomeNavigationItem(
      titleKey: 'my_workouts',
      subtitleKey: 'workouts_subtitle',
      icon: Icons.fitness_center,
      destination: MyWorkoutsScreen(),
    ),
    HomeNavigationItem(
      titleKey: 'journey',
      subtitleKey: 'journey_subtitle',
      icon: Icons.flag_outlined,
      destination: JourneyScreen(),
    ),
    HomeNavigationItem(
      titleKey: 'map',
      subtitleKey: 'map_subtitle',
      icon: Icons.map_outlined,
      destination: MapScreen(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: LanguageController.locale,
      builder: (context, locale, child) {
        final languageCode = locale.languageCode;

        String t(String key) {
          return AppTranslations.text(languageCode, key);
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF7F8FA),
          appBar: AppBar(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            elevation: 0,
            centerTitle: true,
            title: Text(
              t('home'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const HomeHeaderImage(
                  imagePath: 'assets/images/Home.jpg',
                ),
                const SizedBox(height: 18),
                HomeWelcomeText(
                  title: t('welcome_back'),
                  subtitle: t('keep_moving'),
                ),
                const SizedBox(height: 18),
                NavigationCardList(
                  items: _navigationItems,
                  translate: t,
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}

class HomeHeaderImage extends StatelessWidget {
  final String imagePath;

  const HomeHeaderImage({
    super.key,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 220,
        height: 130,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset(
            imagePath,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F1F3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.home_outlined,
                  size: 50,
                  color: Colors.grey,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class HomeWelcomeText extends StatelessWidget {
  final String title;
  final String subtitle;

  const HomeWelcomeText({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

class NavigationCardList extends StatelessWidget {
  final List<HomeNavigationItem> items;
  final String Function(String key) translate;

  const NavigationCardList({
    super.key,
    required this.items,
    required this.translate,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (context, index) {
        return const SizedBox(height: 11);
      },
      itemBuilder: (context, index) {
        return HomeNavigationCard(
          item: items[index],
          translate: translate,
        );
      },
    );
  }
}

class HomeNavigationCard extends StatelessWidget {
  final HomeNavigationItem item;
  final String Function(String key) translate;

  const HomeNavigationCard({
    super.key,
    required this.item,
    required this.translate,
  });

  void _navigateToDestination(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => item.destination,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => _navigateToDestination(context),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F1F3),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  item.icon,
                  size: 24,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      translate(item.titleKey),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      translate(item.subtitleKey),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios,
                size: 15,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
