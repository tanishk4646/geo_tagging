import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:open_filex/open_filex.dart';

class ReportDownloadScreen extends StatelessWidget {
  const ReportDownloadScreen({super.key});

  // Dummy report data
  final List<Map<String, dynamic>> reportData = const [
    {"species": "Neem", "density": 25, "health": "Good", "survival": "90%"},
    {"species": "Mango", "density": 18, "health": "Average", "survival": "75%"},
    {"species": "Banyan", "density": 12, "health": "Poor", "survival": "60%"},
  ];

  // Save CSV
  Future<void> _downloadCSV(BuildContext context) async {
    try {
      List<List<dynamic>> rows = [
        ["Species", "Density", "Health", "Survival"]
      ];
      for (var r in reportData) {
        rows.add([r["species"], r["density"], r["health"], r["survival"]]);
      }

      String csv = const ListToCsvConverter().convert(rows);
      final dir = await getApplicationDocumentsDirectory();
      final file = File("${dir.path}/report.csv");
      await file.writeAsString(csv);

      await OpenFilex.open(file.path);
      _showSuccess(context, "CSV saved at ${file.path}");
    } catch (e) {
      _showError(context, e);
    }
  }

  // Save PDF
  Future<void> _downloadPDF(BuildContext context) async {
    try {
      final pdf = pw.Document();
      pdf.addPage(
        pw.Page(
          build: (pw.Context ctx) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text("Tree Report Summary",
                    style: pw.TextStyle(
                        fontSize: 20, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 12),
                pw.Table.fromTextArray(
                  headers: ["Species", "Density", "Health", "Survival"],
                  data: reportData
                      .map((r) => [
                            r["species"],
                            r["density"],
                            r["health"],
                            r["survival"]
                          ])
                      .toList(),
                )
              ],
            );
          },
        ),
      );

      final dir = await getApplicationDocumentsDirectory();
      final file = File("${dir.path}/report.pdf");
      await file.writeAsBytes(await pdf.save());

      await OpenFilex.open(file.path);
      _showSuccess(context, "PDF saved at ${file.path}");
    } catch (e) {
      _showError(context, e);
    }
  }

  // Save Excel
  Future<void> _downloadExcel(BuildContext context) async {
    try {
      var excel = Excel.createExcel();
      Sheet sheet = excel['Summary']; // make sure sheet exists

      // Add headers row (wrapped in TextCellValue)
      sheet.appendRow([
        TextCellValue("Species"),
        TextCellValue("Density"),
        TextCellValue("Health"),
        TextCellValue("Survival")
      ]);

      // Add data rows (numbers as IntCellValue, text as TextCellValue)
      for (var r in reportData) {
        sheet.appendRow([
          TextCellValue(r["species"].toString()),
          IntCellValue(r["density"] as int),
          TextCellValue(r["health"].toString()),
          TextCellValue(r["survival"].toString())
        ]);
      }

      final dir = await getExternalStorageDirectory();
      final file = File("${dir!.path}/report.xlsx");
      await file.writeAsBytes(excel.encode()!);

      await OpenFilex.open(file.path); // Auto open
      _showSuccess(context, "Excel saved at ${file.path}");
    } catch (e) {
      _showError(context, e);
    }
  }

  void _showSuccess(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("✅ $msg")),
    );
  }

  void _showError(BuildContext context, Object e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("❌ Error: $e")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reports = [
      {
        "title": "CSV Report",
        "action": () => _downloadCSV(context),
        "icon": Icons.description,
        "color": Colors.green
      },
      {
        "title": "PDF Report",
        "action": () => _downloadPDF(context),
        "icon": Icons.picture_as_pdf,
        "color": Colors.red
      },
      {
        "title": "Excel Report",
        "action": () => _downloadExcel(context),
        "icon": Icons.table_chart,
        "color": Colors.blue
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Download Reports"),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient:
                LinearGradient(colors: [Color(0xFF2ecc71), Color(0xFF1abc9c)]),
          ),
        ),
      ),
      backgroundColor: const Color(0xFFF5F5F5),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: reports.length,
        itemBuilder: (context, index) {
          final r = reports[index];
          return Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 5,
            margin: const EdgeInsets.only(bottom: 16),
            child: ListTile(
              leading: Icon(r["icon"] as IconData,
                  color: r["color"] as Color, size: 40),
              title: Text(
                r["title"] as String,
                style: const TextStyle(
                    fontFamily: "Poppins", fontWeight: FontWeight.bold),
              ),
              subtitle: const Text(
                  "Download tree density, species & survival report"),
              trailing: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: r["color"] as Color,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: r["action"] as void Function(),
                child: const Text("Download"),
              ),
            ),
          );
        },
      ),
    );
  }
}
