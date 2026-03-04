//after adding ok buttone
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../controllers/locale_provider.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String _selectedLanguage = "English";
  String _tempSelectedLanguage = "English";

  final Map<String, Locale> _languages = {
    "English": const Locale('en'),
    "Marathi": const Locale('mr'),
    "Hindi": const Locale('hi'),
  };

  @override
  void initState() {
    super.initState();
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    _selectedLanguage = _languages.entries
        .firstWhere((entry) => entry.value == localeProvider.locale,
            orElse: () => const MapEntry('English', Locale('en')))
        .key;
    _tempSelectedLanguage = _selectedLanguage;
  }

  void _onLanguageTap(String language) {
    setState(() {
      _tempSelectedLanguage = language;
    });
  }

  void _applyLanguage() {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    setState(() {
      _selectedLanguage = _tempSelectedLanguage;
      localeProvider.setLocale(_languages[_selectedLanguage]!);
    });
    Navigator.of(context).pop(); // Close language screen after selection
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Language",
          style: GoogleFonts.poppins(
            color: const Color(0xFF2E7D32),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white.withOpacity(0.92),
        iconTheme: const IconThemeData(color: Color(0xFF2E7D32)),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F5E9), Color(0xFFC8E9C9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(24),
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemCount: _languages.length,
                itemBuilder: (_, index) {
                  String language = _languages.keys.elementAt(index);
                  bool selected = language == _tempSelectedLanguage;

                  return Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: selected ? 8 : 3,
                    shadowColor: selected
                        ? Colors.green.shade400
                        : Colors.green.shade100,
                    child: ListTile(
                      title: Text(
                        language,
                        style: GoogleFonts.poppins(
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 18,
                          color: selected
                              ? const Color(0xFF2E7D32)
                              : Colors.black87,
                        ),
                      ),
                      trailing: selected
                          ? Icon(Icons.check_circle,
                              color: const Color(0xFF66BB6A))
                          : null,
                      onTap: () => _onLanguageTap(language),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _tempSelectedLanguage != _selectedLanguage
                      ? _applyLanguage
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                    elevation: 8,
                  ),
                  child: Text(
                    "OK",
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
