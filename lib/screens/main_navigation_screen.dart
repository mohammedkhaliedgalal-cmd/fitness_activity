
import 'package:flutter/material.dart';

import '../app_translations.dart';
import '../language_controller.dart';

import 'auth_screen.dart';
import 'activity_screen.dart';
import 'add_comment_screen.dart';
import 'all_images_screen.dart';
import 'all_screen.dart';
import 'chat_screen.dart';
import 'close_friends_screen.dart';
import 'details_scroll_screen.dart';
import 'duel_screen.dart';
import 'duels_screen.dart';
import 'edit_screen.dart';
import 'home_screen.dart';
import 'journey_screen.dart';
import 'library_play_screen.dart';
import 'library_screen.dart';
import 'live_session_screen.dart';
import 'map_screen.dart';
import 'map_style_screen.dart';
import 'messages_screen.dart';
import 'notifications_screen.dart';
import 'playing_screen.dart';
import 'pricing_screen.dart';
import 'random_screen.dart';
import 'reward_screen.dart';
import 'scroll_1_screen.dart';
import 'scroll_2_screen.dart';
import 'scroll_3_screen.dart';
import 'scroll_4_screen.dart';
import 'scroll_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onDarkModeChanged;

  const MainNavigationScreen({
    super.key,
    required this.isDarkMode,
    required this.onDarkModeChanged,
  });

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState
    extends State<MainNavigationScreen> {
  int currentIndex = 0;

  final List<Widget> screens = const [
    HomeScreen(),
    ActivityScreen(),
    JourneyScreen(),
    MapScreen(),
  ];

  String get languageCode =>
      LanguageController.locale.value.languageCode;

  String t(String key) =>
      AppTranslations.text(languageCode, key);

  @override
  void initState() {
    super.initState();
    LanguageController.locale.addListener(_onLanguageChanged);
  }

  @override
  void dispose() {
    LanguageController.locale.removeListener(_onLanguageChanged);
    super.dispose();
  }

  void _onLanguageChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void openScreen(Widget screen) {
    Navigator.of(context).pop();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => screen,
        ),
      );
    });
  }

  void toggleDarkMode() {
    Navigator.of(context).pop();
    widget.onDarkModeChanged();
  }

  void openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const NotificationsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Fitness Activity',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: openNotifications,
            tooltip: t('notifications'),
            icon: const Icon(
              Icons.notifications_outlined,
            ),
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  25,
                  20,
                  25,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor:
                          isDark ? Colors.white12 : Colors.black12,
                      child: Icon(
                        Icons.fitness_center,
                        size: 30,
                        color:
                            isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Fitness Activity',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t('all_features'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isDark
                            ? Colors.white70
                            : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),

              _buildDrawerSectionTitle(t('account')),
              _buildDrawerItem(
                icon: Icons.person_outline,
                title: t('account'),
                targetScreen: const AuthScreen(),
              ),
              _buildDrawerItem(
                icon: Icons.chat_outlined,
                title: t('chat'),
                targetScreen: const ChatScreen(),
              ),
              _buildDrawerItem(
                icon: Icons.message_outlined,
                title: t('messages'),
                targetScreen: const MessagesScreen(),
              ),
              _buildDrawerItem(
                icon: Icons.notifications_outlined,
                title: t('notifications'),
                targetScreen: const NotificationsScreen(),
              ),
              _buildDrawerItem(
                icon: Icons.search,
                title: t('search'),
                targetScreen: const SearchScreen(),
              ),
              _buildDrawerItem(
                icon: Icons.settings_outlined,
                title: t('settings'),
                targetScreen: const SettingsScreen(),
              ),

              const Divider(),

              _buildDrawerSectionTitle(t('workouts')),
              _buildDrawerItem(
                icon: Icons.fitness_center,
                title: t('library'),
                targetScreen: const LibraryScreen(),
              ),
              _buildDrawerItem(
                icon: Icons.play_circle_outline,
                title: t('library_play'),
                targetScreen: const LibraryPlayScreen(),
              ),
              _buildDrawerItem(
                icon: Icons.music_note,
                title: t('playing'),
                targetScreen: const PlayingScreen(),
              ),
              _buildDrawerItem(
                icon: Icons.shuffle,
                title: t('random'),
                targetScreen: const RandomScreen(),
              ),
              _buildDrawerItem(
                icon: Icons.sports_score,
                title: t('duels'),
                targetScreen: const DuelsScreen(),
              ),
              _buildDrawerItem(
                icon: Icons.sports_mma,
                title: t('duel'),
                targetScreen: const DuelScreen(),
              ),
              _buildDrawerItem(
                icon: Icons.live_tv,
                title: t('live_session'),
                targetScreen: const LiveSessionScreen(),
              ),

              const Divider(),

              _buildDrawerSectionTitle(t('community')),
              _buildDrawerItem(
                icon: Icons.people_outline,
                title: t('close_friends'),
                targetScreen: const CloseFriendsScreen(),
              ),
              _buildDrawerItem(
                icon: Icons.comment_outlined,
                title: t('add_comment'),
                targetScreen: const AddCommentScreen(),
              ),
              _buildDrawerItem(
                icon: Icons.edit_outlined,
                title: t('edit_profile'),
                targetScreen: const EditScreen(),
              ),

              const Divider(),

              _buildDrawerSectionTitle(t('more')),
              _buildDrawerItem(
                icon: Icons.map_outlined,
                title: t('map_style'),
                targetScreen: const MapStyleScreen(),
              ),
              _buildDrawerItem(
                icon: Icons.emoji_events_outlined,
                title: t('reward'),
                targetScreen: const RewardScreen(),
              ),
              _buildDrawerItem(
                icon: Icons.info_outline,
                title: t('workout_details'),
                targetScreen: const DetailsScrollScreen(),
              ),
              _buildDrawerItem(
                icon: Icons.view_list_outlined,
                title: t('workouts'),
                targetScreen: const ScrollScreen(),
              ),
              _buildDrawerItem(
                icon: Icons.list_alt_outlined,
                title: t('exercise_list'),
                targetScreen: const Scroll1Screen(),
              ),
              _buildDrawerItem(
                icon: Icons.show_chart,
                title: t('activity_progress'),
                targetScreen: const Scroll2Screen(),
              ),
              _buildDrawerItem(
                icon: Icons.emoji_events_outlined,
                title: t('achievements'),
                targetScreen: const Scroll3Screen(),
              ),
              _buildDrawerItem(
                icon: Icons.calendar_month_outlined,
                title: t('weekly_activity'),
                targetScreen: const Scroll4Screen(),
              ),
              _buildDrawerItem(
                icon: Icons.apps,
                title: t('all'),
                targetScreen: const AllScreen(),
              ),
              _buildDrawerItem(
                icon: Icons.workspace_premium_outlined,
                title: t('pricing'),
                targetScreen: const PricingScreen(),
              ),

              const Divider(),

              _buildDrawerItem(
                icon: Icons.photo_library_outlined,
                title: t('all_images'),
                targetScreen: const AllImagesScreen(),
              ),

              const Divider(),

              ListTile(
                leading: Icon(
                  isDark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                ),
                title: Text(
                  isDark ? t('light_mode') : t('dark_mode'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Switch(
                  value: isDark,
                  onChanged: (_) => toggleDarkMode(),
                ),
                dense: true,
                onTap: toggleDarkMode,
              ),
            ],
          ),
        ),
      ),
      body: IndexedStack(
        index: currentIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor:
            isDark ? Colors.white : Colors.black,
        unselectedItemColor:
            isDark ? Colors.white60 : Colors.grey,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: t('home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.directions_walk_outlined),
            activeIcon: const Icon(Icons.directions_walk),
            label: t('activity'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.flag_outlined),
            activeIcon: const Icon(Icons.flag),
            label: t('journey'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.map_outlined),
            activeIcon: const Icon(Icons.map),
            label: t('map'),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required Widget targetScreen,
  }) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      leading: Icon(
        icon,
        color: isDark ? Colors.white : Colors.black87,
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      dense: true,
      onTap: () => openScreen(targetScreen),
    );
  }
}
