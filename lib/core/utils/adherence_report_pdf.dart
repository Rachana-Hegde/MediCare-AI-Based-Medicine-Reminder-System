import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class AdherenceReportPdf {
  static Future<Uint8List> generate({
    required Map<String, dynamic> patient,
    required Map<String, dynamic> doctor,
    required List<Map<String, dynamic>> logs,
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          _header(),
          pw.SizedBox(height: 20),

          _sectionTitle('Patient Details'),
          _twoColumnRow(
            'Name:',
            patient['name'],
            'Age:',
            patient['age'].toString(),
          ),
          _twoColumnRow('Gender:', patient['gender'], '', ''),

          pw.SizedBox(height: 16),

          _sectionTitle('Doctor Details'),
          _twoColumnRow('Doctor:', doctor['name'], 'Email:', doctor['email']),

          pw.SizedBox(height: 16),

          _sectionTitle('Report Period'),
          pw.Text(
            '${_fmtDate(fromDate)}   to   ${_fmtDate(toDate)}',
            style: const pw.TextStyle(fontSize: 11),
          ),

          pw.SizedBox(height: 20),

          _sectionTitle('Medication Adherence'),
          pw.SizedBox(height: 8),

          _logsTable(logs),

          pw.SizedBox(height: 30),

          _footer(),
        ],
      ),
    );

    return pdf.save();
  }

  // ===================== UI PARTS =====================

  static pw.Widget _header() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'MediCare+ Reports',
          style: pw.TextStyle(
            fontSize: 18,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.blueGrey900,
          ),
        ),
        pw.Text(
          'Patient Adherence Report',
          style: pw.TextStyle(fontSize: 14, color: PdfColors.grey700),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'Generated on ${_fmtDate(DateTime.now())}',
          style: const pw.TextStyle(fontSize: 10),
        ),
        pw.Divider(),
      ],
    );
  }

  static pw.Widget _sectionTitle(String title) {
    return pw.Text(
      title,
      style: pw.TextStyle(
        fontSize: 13,
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.blueGrey800,
      ),
    );
  }

  static pw.Widget _twoColumnRow(String l1, String v1, String l2, String v2) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        children: [
          pw.Expanded(child: pw.Text('$l1 $v1')),
          pw.Expanded(child: pw.Text('$l2 $v2')),
        ],
      ),
    );
  }

  static pw.Widget _logsTable(List<Map<String, dynamic>> logs) {
    return pw.Table.fromTextArray(
      headerStyle: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white,
      ),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey700),
      cellAlignment: pw.Alignment.centerLeft,
      cellStyle: const pw.TextStyle(fontSize: 10),
      headers: const ['Medicine', 'Scheduled', 'Taken', 'Status'],
      data: logs.map((log) {
        return [
          log['medicineName'],
          log['scheduledTime'],
          log['takenTime'] ?? '-',
          log['status'].toString().toUpperCase(),
        ];
      }).toList(),
    );
  }

  static pw.Widget _footer() {
    return pw.Center(
      child: pw.Text(
        'This is a system-generated medical report.',
        style: pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
      ),
    );
  }

  static String _fmtDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
