// //after modify ui enhancedimport 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final List<Map<String, String>> faqs = const [
    {
      "question": "How do I capture a new tree?",
      "answer":
          "Use the tree capture section to take photos and record attributes. The app automatically geo-tags the location.",
    },
    {
      "question": "Can I work offline?",
      "answer":
          "Yes! Tree data is saved offline and synced automatically when you reconnect.",
    },
    {
      "question": "How do I update my profile?",
      "answer": "Navigate to settings > edit profile and save changes.",
    },
    {
      "question": "Who do I contact for support?",
      "answer": "Use the contact support form in the settings.",
    },
    {
      "question": "How can I sync my data manually?",
      "answer":
          "Use the sync option available in settings to sync your data manually at any time.",
    },
    {
      "question": "What should I do if the app crashes?",
      "answer":
          "Try restarting the app. If the problem persists, contact support via the feedback form.",
    },
    {
      "question": "How do I reset my password?",
      "answer":
          "Navigate to settings > change password to update your password securely.",
    },
    {
      "question": "How to manage notification preferences?",
      "answer":
          "Go to settings > notifications screen to customize your notification preferences.",
    },
    {
      "question": "Is my data stored securely?",
      "answer":
          "Yes, all data is encrypted and stored securely on your device and synced safely to the server.",
    },
    {
      "question": "Can I export my data?",
      "answer":
          "Currently, exporting is not supported, but it is planned for future releases.",
    },
  ];

  String _searchQuery = "";

  List<Map<String, String>> get filteredFaqs {
    if (_searchQuery.isEmpty) return faqs;
    return faqs.where((faq) {
      final q = faq["question"]!.toLowerCase();
      final a = faq["answer"]!.toLowerCase();
      final s = _searchQuery.toLowerCase();
      return q.contains(s) || a.contains(s);
    }).toList();
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied to clipboard!')),
    );
  }

  void _shareFaq(Map<String, String> faq) {
    final content = '''Q: ${faq["question"]}
A: ${faq["answer"]}''';
    // Integrate share plugin or share_plus for real sharing functionality.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sharing FAQ...\n$content')),
    );
  }

  void _contactSupport() {
    // Implement your contact support logic here, e.g., launch email, navigate to a form
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Contact Support clicked!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Help & Support",
          style: GoogleFonts.poppins(
            color: const Color(0xFF2E7D32),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white.withOpacity(0.92),
        iconTheme: const IconThemeData(color: Color(0xFF2E7D32)),
        elevation: 3,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8F5E9), Color(0xFFC8F2CF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Search FAQs...",
                  hintStyle: GoogleFonts.poppins(color: Colors.grey[600]),
                  prefixIcon: Icon(Icons.search, color: Colors.green[700]),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.9),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 16, horizontal: 22),
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.trim();
                  });
                },
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                itemCount: filteredFaqs.length + 1,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, index) {
                  if (index == filteredFaqs.length) {
                    // Add 'Other Issues?' support card
                    return Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                      elevation: 6,
                      shadowColor: Colors.green.withOpacity(0.3),
                      child: ListTile(
                        leading: Icon(Icons.contact_support,
                            color: Colors.green.shade700, size: 32),
                        title: Text(
                          'Other Issues?',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            color: const Color(0xFF2E7D32),
                          ),
                        ),
                        subtitle: Text(
                          'Contact our support team for assistance.',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        trailing: ElevatedButton(
                          onPressed: _contactSupport,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade700,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                            padding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 16),
                            textStyle: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          child: const Text('Contact'),
                        ),
                      ),
                    );
                  }
                  final faq = filteredFaqs[index];
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    elevation: 6,
                    shadowColor: Colors.green.withOpacity(0.3),
                    child: ExpansionTile(
                      title: Text(
                        faq["question"] ?? "",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                          color: const Color(0xFF2E7D32),
                        ),
                      ),
                      childrenPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      children: [
                        Text(
                          faq["answer"] ?? "",
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: Colors.grey[800],
                            height: 1.4,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                tooltip: 'Copy Answer',
                                icon: const Icon(Icons.copy_rounded,
                                    color: Color(0xFF2E7D32)),
                                onPressed: () =>
                                    _copyToClipboard(faq["answer"]!),
                              ),
                              IconButton(
                                tooltip: 'Share FAQ',
                                icon: const Icon(Icons.share_rounded,
                                    color: Color(0xFF2E7D32)),
                                onPressed: () => _shareFaq(faq),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
