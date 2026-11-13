
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../language_controller.dart';
import 'language_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notifications = true;
  bool sound = true;
  bool music = true;
  bool darkMode = false;

  bool _loading = true;
  bool _signingOut = false;

  final AudioPlayer _musicPlayer = AudioPlayer();

  static const String _musicFile =
      'audio/Albumaty.Com_lyl_almhmdy_bghyr_alyk_mn_alaywn (1).mp3';

  static const Map<String, Map<String, String>> _translations = {
    'en': {
      'settings': 'Settings',
      'customize': 'Customize your fitness app experience.',
      'notifications': 'Notifications',
      'receive_notifications': 'Receive workout notifications',
      'sound': 'Sound',
      'sound_on': 'App sounds are enabled',
      'sound_off': 'App sounds are disabled',
      'music': 'Music',
      'music_on': 'Workout music is playing',
      'music_off': 'Workout music is disabled',
      'dark_mode': 'Dark Mode',
      'dark_on': 'Dark appearance is enabled',
      'dark_off': 'Use dark appearance',
      'language': 'Language',
      'privacy': 'Privacy',
      'privacy_sub': 'Manage your privacy settings',
      'about': 'About',
      'about_sub': 'About Fitness Activity',
      'privacy_message': 'Privacy settings are available here.',
      'about_message': 'Fitness Activity\n\nVersion 1.0.0',
      'sign_out': 'Sign Out',
      'sign_out_message': 'Are you sure you want to sign out?',
      'cancel': 'Cancel',
      'sign_out_error': 'Could not sign out. Please try again.',
      'ok': 'OK',
    },
    'ar': {
      'settings': 'الإعدادات',
      'customize': 'خصص تجربة تطبيق اللياقة البدنية.',
      'notifications': 'الإشعارات',
      'receive_notifications': 'استقبل إشعارات التمارين',
      'sound': 'الصوت',
      'sound_on': 'أصوات التطبيق مفعّلة',
      'sound_off': 'أصوات التطبيق متوقفة',
      'music': 'الموسيقى',
      'music_on': 'موسيقى التمرين تعمل',
      'music_off': 'موسيقى التمرين متوقفة',
      'dark_mode': 'الوضع الداكن',
      'dark_on': 'المظهر الداكن مفعّل',
      'dark_off': 'استخدم المظهر الداكن',
      'language': 'اللغة',
      'privacy': 'الخصوصية',
      'privacy_sub': 'إدارة إعدادات الخصوصية',
      'about': 'حول التطبيق',
      'about_sub': 'حول تطبيق Fitness Activity',
      'privacy_message': 'إعدادات الخصوصية متاحة هنا.',
      'about_message': 'Fitness Activity\n\nالإصدار 1.0.0',
      'sign_out': 'تسجيل الخروج',
      'sign_out_message': 'هل أنت متأكد أنك تريد تسجيل الخروج؟',
      'cancel': 'إلغاء',
      'sign_out_error': 'تعذر تسجيل الخروج. حاول مرة أخرى.',
      'ok': 'حسنًا',
    },
    'fr': {
      'settings': 'Paramètres',
      'customize': 'Personnalisez votre application de fitness.',
      'notifications': 'Notifications',
      'receive_notifications': 'Recevoir les notifications d’entraînement',
      'sound': 'Son',
      'sound_on': 'Les sons sont activés',
      'sound_off': 'Les sons sont désactivés',
      'music': 'Musique',
      'music_on': 'La musique d’entraînement est active',
      'music_off': 'La musique est désactivée',
      'dark_mode': 'Mode sombre',
      'dark_on': 'Le mode sombre est activé',
      'dark_off': 'Utiliser le mode sombre',
      'language': 'Langue',
      'privacy': 'Confidentialité',
      'privacy_sub': 'Gérer vos paramètres de confidentialité',
      'about': 'À propos',
      'about_sub': 'À propos de Fitness Activity',
      'privacy_message': 'Les paramètres de confidentialité sont disponibles ici.',
      'about_message': 'Fitness Activity\n\nVersion 1.0.0',
      'ok': 'OK',
    },
    'es': {
      'settings': 'Configuración',
      'customize': 'Personaliza tu aplicación de fitness.',
      'notifications': 'Notificaciones',
      'receive_notifications': 'Recibir avisos de entrenamiento',
      'sound': 'Sonido',
      'sound_on': 'Los sonidos están activados',
      'sound_off': 'Los sonidos están desactivados',
      'music': 'Música',
      'music_on': 'La música de entrenamiento está activa',
      'music_off': 'La música está desactivada',
      'dark_mode': 'Modo oscuro',
      'dark_on': 'El modo oscuro está activado',
      'dark_off': 'Usar modo oscuro',
      'language': 'Idioma',
      'privacy': 'Privacidad',
      'privacy_sub': 'Gestionar la privacidad',
      'about': 'Acerca de',
      'about_sub': 'Acerca de Fitness Activity',
      'privacy_message': 'Aquí están los ajustes de privacidad.',
      'about_message': 'Fitness Activity\n\nVersión 1.0.0',
      'ok': 'Aceptar',
    },
    'de': {
      'settings': 'Einstellungen',
      'customize': 'Passe deine Fitness-App an.',
      'notifications': 'Benachrichtigungen',
      'receive_notifications': 'Trainingserinnerungen erhalten',
      'sound': 'Ton',
      'sound_on': 'App-Töne sind aktiviert',
      'sound_off': 'App-Töne sind deaktiviert',
      'music': 'Musik',
      'music_on': 'Trainingsmusik läuft',
      'music_off': 'Trainingsmusik ist deaktiviert',
      'dark_mode': 'Dunkelmodus',
      'dark_on': 'Dunkles Design ist aktiviert',
      'dark_off': 'Dunkles Design verwenden',
      'language': 'Sprache',
      'privacy': 'Datenschutz',
      'privacy_sub': 'Datenschutzeinstellungen verwalten',
      'about': 'Über',
      'about_sub': 'Über Fitness Activity',
      'privacy_message': 'Datenschutzeinstellungen sind hier verfügbar.',
      'about_message': 'Fitness Activity\n\nVersion 1.0.0',
      'ok': 'OK',
    },
    'it': {
      'settings': 'Impostazioni',
      'customize': 'Personalizza la tua app fitness.',
      'notifications': 'Notifiche',
      'receive_notifications': 'Ricevi notifiche degli allenamenti',
      'sound': 'Suono',
      'sound_on': 'I suoni sono attivi',
      'sound_off': 'I suoni sono disattivati',
      'music': 'Musica',
      'music_on': 'La musica di allenamento è attiva',
      'music_off': 'La musica è disattivata',
      'dark_mode': 'Modalità scura',
      'dark_on': 'La modalità scura è attiva',
      'dark_off': 'Usa la modalità scura',
      'language': 'Lingua',
      'privacy': 'Privacy',
      'privacy_sub': 'Gestisci le impostazioni della privacy',
      'about': 'Informazioni',
      'about_sub': 'Informazioni su Fitness Activity',
      'privacy_message': 'Le impostazioni della privacy sono disponibili qui.',
      'about_message': 'Fitness Activity\n\nVersione 1.0.0',
      'ok': 'OK',
    },
    'tr': {
      'settings': 'Ayarlar',
      'customize': 'Fitness uygulamanı kişiselleştir.',
      'notifications': 'Bildirimler',
      'receive_notifications': 'Antrenman bildirimlerini al',
      'sound': 'Ses',
      'sound_on': 'Uygulama sesleri açık',
      'sound_off': 'Uygulama sesleri kapalı',
      'music': 'Müzik',
      'music_on': 'Antrenman müziği çalıyor',
      'music_off': 'Antrenman müziği kapalı',
      'dark_mode': 'Karanlık Mod',
      'dark_on': 'Karanlık görünüm açık',
      'dark_off': 'Karanlık görünümü kullan',
      'language': 'Dil',
      'privacy': 'Gizlilik',
      'privacy_sub': 'Gizlilik ayarlarını yönet',
      'about': 'Hakkında',
      'about_sub': 'Fitness Activity hakkında',
      'privacy_message': 'Gizlilik ayarları burada bulunur.',
      'about_message': 'Fitness Activity\n\nSürüm 1.0.0',
      'ok': 'Tamam',
    },
    'ru': {
      'settings': 'Настройки',
      'customize': 'Настройте приложение для фитнеса.',
      'notifications': 'Уведомления',
      'receive_notifications': 'Получать уведомления о тренировках',
      'sound': 'Звук',
      'sound_on': 'Звуки приложения включены',
      'sound_off': 'Звуки приложения выключены',
      'music': 'Музыка',
      'music_on': 'Музыка для тренировок играет',
      'music_off': 'Музыка выключена',
      'dark_mode': 'Тёмный режим',
      'dark_on': 'Тёмная тема включена',
      'dark_off': 'Использовать тёмную тему',
      'language': 'Язык',
      'privacy': 'Конфиденциальность',
      'privacy_sub': 'Настройки конфиденциальности',
      'about': 'О приложении',
      'about_sub': 'О Fitness Activity',
      'privacy_message': 'Настройки конфиденциальности доступны здесь.',
      'about_message': 'Fitness Activity\n\nVersion 1.0.0',
      'ok': 'ОК',
    },
    'zh': {
      'settings': '设置',
      'customize': '自定义你的健身应用体验。',
      'notifications': '通知',
      'receive_notifications': '接收训练通知',
      'sound': '声音',
      'sound_on': '应用声音已开启',
      'sound_off': '应用声音已关闭',
      'music': '音乐',
      'music_on': '训练音乐正在播放',
      'music_off': '训练音乐已关闭',
      'dark_mode': '深色模式',
      'dark_on': '深色外观已启用',
      'dark_off': '使用深色外观',
      'language': '语言',
      'privacy': '隐私',
      'privacy_sub': '管理隐私设置',
      'about': '关于',
      'about_sub': '关于 Fitness Activity',
      'privacy_message': '你可以在这里查看隐私设置。',
      'about_message': 'Fitness Activity\n\n版本 1.0.0',
      'ok': '确定',
    },
    'ja': {
      'settings': '設定',
      'customize': 'フィットネスアプリをカスタマイズします。',
      'notifications': '通知',
      'receive_notifications': 'ワークアウト通知を受け取る',
      'sound': 'サウンド',
      'sound_on': 'アプリの音が有効です',
      'sound_off': 'アプリの音が無効です',
      'music': '音楽',
      'music_on': 'ワークアウト音楽を再生中',
      'music_off': '音楽は無効です',
      'dark_mode': 'ダークモード',
      'dark_on': 'ダーク表示が有効です',
      'dark_off': 'ダーク表示を使用',
      'language': '言語',
      'privacy': 'プライバシー',
      'privacy_sub': 'プライバシー設定を管理',
      'about': 'アプリについて',
      'about_sub': 'Fitness Activityについて',
      'privacy_message': 'プライバシー設定はこちらです。',
      'about_message': 'Fitness Activity\n\nバージョン 1.0.0',
      'ok': 'OK',
    },
  };

  String get _languageCode =>
      LanguageController.locale.value.languageCode;

  String t(String key) {
    return _translations[_languageCode]?[key] ??
        _translations['en']![key] ??
        key;
  }

  String get _languageName {
    return LanguageController.languages.entries
        .firstWhere(
          (entry) =>
              entry.value.languageCode == _languageCode,
          orElse: () => const MapEntry('English', Locale('en')),
        )
        .key;
  }

  @override
  void initState() {
    super.initState();
    LanguageController.locale.addListener(_onLanguageChanged);
    _loadSettings();
  }

  void _onLanguageChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      setState(() {
        notifications = prefs.getBool('settings_notifications') ?? true;
        sound = prefs.getBool('settings_sound') ?? true;
        music = prefs.getBool('settings_music') ?? true;
        darkMode = prefs.getBool('settings_dark_mode') ?? false;
        _loading = false;
      });

      if (music) {
        await _startMusic();
      }
    } catch (e) {
      debugPrint('Settings loading error: $e');

      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _saveBool(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (e) {
      debugPrint('Settings saving error: $e');
    }
  }

  Future<void> _startMusic() async {
    if (!music) return;

    try {
      await _musicPlayer.stop();
      await _musicPlayer.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer.setVolume(sound ? 1.0 : 0.0);
      await _musicPlayer.play(AssetSource(_musicFile));
    } catch (e) {
      debugPrint('Music error: $e');
    }
  }

  Future<void> _stopMusic() async {
    try {
      await _musicPlayer.stop();
    } catch (e) {
      debugPrint('Music stop error: $e');
    }
  }

  Future<void> _toggleNotifications(bool value) async {
    setState(() => notifications = value);
    await _saveBool('settings_notifications', value);
  }

  Future<void> _toggleSound(bool value) async {
    setState(() => sound = value);
    await _saveBool('settings_sound', value);

    try {
      await _musicPlayer.setVolume(value ? 1.0 : 0.0);
    } catch (e) {
      debugPrint('Sound error: $e');
    }
  }

  Future<void> _toggleMusic(bool value) async {
    setState(() => music = value);
    await _saveBool('settings_music', value);

    if (value) {
      await _startMusic();
    } else {
      await _stopMusic();
    }
  }

  Future<void> _toggleDarkMode(bool value) async {
    setState(() => darkMode = value);
    await _saveBool('settings_dark_mode', value);
  }

  void _showMessage(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              t('ok'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut() async {
    if (_signingOut) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(t('sign_out')),
        content: Text(t('sign_out_message')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              t('sign_out'),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _signingOut = true);

    try {
      await _stopMusic();
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      debugPrint('Firebase sign out error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t('sign_out_error')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _signingOut = false);
      }
    }
  }

  @override
  void dispose() {
    LanguageController.locale.removeListener(_onLanguageChanged);
    _musicPlayer.stop();
    _musicPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          t('settings'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    width: 220,
                    height: 130,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[900] : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        'assets/images/Setting.jpg',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.settings, size: 45),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    t('settings'),
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t('customize'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 25),
                  _settingsItem(
                    icon: Icons.notifications_none,
                    title: t('notifications'),
                    subtitle: t('receive_notifications'),
                    trailing: Switch(
                      value: notifications,
                      onChanged: _toggleNotifications,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _settingsItem(
                    icon: Icons.volume_up_outlined,
                    title: t('sound'),
                    subtitle: t(sound ? 'sound_on' : 'sound_off'),
                    trailing: Switch(
                      value: sound,
                      onChanged: _toggleSound,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _settingsItem(
                    icon: Icons.music_note_outlined,
                    title: t('music'),
                    subtitle: t(music ? 'music_on' : 'music_off'),
                    trailing: Switch(
                      value: music,
                      onChanged: _toggleMusic,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _settingsItem(
                    icon: Icons.dark_mode_outlined,
                    title: t('dark_mode'),
                    subtitle: t(darkMode ? 'dark_on' : 'dark_off'),
                    trailing: Switch(
                      value: darkMode,
                      onChanged: _toggleDarkMode,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _settingsItem(
                    icon: Icons.language,
                    title: t('language'),
                    subtitle: _languageName,
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LanguageScreen(),
                        ),
                      );
                      if (mounted) setState(() {});
                    },
                  ),
                  const SizedBox(height: 12),
                  _settingsItem(
                    icon: Icons.lock_outline,
                    title: t('privacy'),
                    subtitle: t('privacy_sub'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _showMessage(
                      t('privacy'),
                      t('privacy_message'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _settingsItem(
                    icon: Icons.info_outline,
                    title: t('about'),
                    subtitle: t('about_sub'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _showMessage(
                      t('about'),
                      t('about_message'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _settingsItem(
                    icon: Icons.logout,
                    title: t('sign_out'),
                    subtitle: t('sign_out_message'),
                    trailing: _signingOut
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Colors.red,
                          ),
                    onTap: _signingOut ? null : _signOut,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _settingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF242424) : Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.grey.shade800
                      : const Color(0xFFF0F1F3),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 25),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}
