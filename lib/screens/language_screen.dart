
import 'package:flutter/material.dart';

import '../app_translations.dart';
import '../language_controller.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  static const List<String> languages = [
    'English',
    'Arabic',
    'French',
    'Spanish',
    'German',
    'Italian',
    'Turkish',
    'Russian',
    'Chinese',
    'Japanese',
  ];

  late String selectedLanguage;

  String get languageCode =>
      LanguageController.locale.value.languageCode;

  // تم تصحيح ترتيب معاملات الترجمة.
  String t(String key) =>
      AppTranslations.text(languageCode, key);

  @override
  void initState() {
    super.initState();

    final currentLocale = LanguageController.locale.value;

    selectedLanguage = LanguageController.languages.entries
        .firstWhere(
          (entry) =>
              entry.value.languageCode ==
              currentLocale.languageCode,
          orElse: () => const MapEntry(
            'English',
            Locale('en'),
          ),
        )
        .key;
  }

  void _saveLanguage() {
    LanguageController.changeLanguage(selectedLanguage);

    if (!mounted) return;

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${t('language')}: '
          '${t(selectedLanguage.toLowerCase())}',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(t('language')),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              t('choose_language'),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              t('select_language'),
              style: TextStyle(
                fontSize: 14,
                color: isDark
                    ? Colors.white70
                    : Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 20),

            ...languages.map((language) {
              final isSelected =
                  selectedLanguage == language;
              final key = language.toLowerCase();

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(t(key)),
                  trailing: isSelected
                      ? const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                        )
                      : const Icon(
                          Icons.circle_outlined,
                        ),
                  selected: isSelected,
                  onTap: () {
                    setState(() {
                      selectedLanguage = language;
                    });
                  },
                ),
              );
            }),

            const SizedBox(height: 16),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _saveLanguage,
                child: Text(t('save_language')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
