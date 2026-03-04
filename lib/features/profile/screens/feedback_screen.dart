//after modify ui
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _feedbackCtl = TextEditingController();
  bool _submitting = false;
  static const int _maxChars = 500;

  String get _charsLeft {
    final left = _maxChars - _feedbackCtl.text.length;
    return '${left >= 0 ? left : 0} characters left';
  }

  Future<void> _submitFeedback() async {
    if (_feedbackCtl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please enter feedback first")));
      return;
    }

    setState(() => _submitting = true);

    // TODO: Send feedback to backend

    await Future.delayed(const Duration(seconds: 2));

    setState(() => _submitting = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Feedback submitted")));

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Feedback",
            style: GoogleFonts.poppins(
                color: const Color(0xFF2E7D32), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white.withOpacity(0.92),
        iconTheme: const IconThemeData(color: Color(0xFF2E7D32)),
        elevation: 3,
      ),
      body: Container(
        decoration: const BoxDecoration(
            gradient: LinearGradient(
          colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _feedbackCtl,
                  maxLines: 7,
                  maxLength: _maxChars,
                  decoration: InputDecoration(
                    hintText:
                        "Write your feedback, bugs, or suggestions here...",
                    filled: true,
                    fillColor: Colors.white70,
                    counterText: _charsLeft,
                    counterStyle: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _submitting ? null : _submitFeedback,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 36, vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    textStyle: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700, fontSize: 18),
                    elevation: 10,
                  ),
                  child: _submitting
                      ? const SizedBox(
                          height: 26,
                          width: 26,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 3,
                          ),
                        )
                      : const Text("Submit Feedback"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
