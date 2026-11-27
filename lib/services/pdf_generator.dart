import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/cv_data.dart';

enum CvTemplate { classic, modern }

class CvColorOption {
  final String name;
  final int argb;

  const CvColorOption(this.name, this.argb);
}

const List<CvColorOption> cvColorOptions = [
  CvColorOption('Navy', 0xFF1E3A8A),
  CvColorOption('Charcoal', 0xFF1F2937),
  CvColorOption('Emerald', 0xFF065F46),
  CvColorOption('Burgundy', 0xFF881337),
];

class PdfGenerator {
  static Future<Uint8List> generate(
    CvData data, {
    required CvTemplate template,
    required int accentArgb,
  }) async {
    final doc = pw.Document();
    final accent = PdfColor.fromInt(accentArgb);
    final regularFont = pw.Font.helvetica();
    final boldFont = pw.Font.helveticaBold();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 34, vertical: 30),
        theme: pw.ThemeData.withFont(base: regularFont, bold: boldFont),
        build: (context) {
          if (template == CvTemplate.modern) {
            return _buildModernLayout(data, accent);
          }
          return _buildClassicLayout(data, accent);
        },
      ),
    );

    return doc.save();
  }

  static List<pw.Widget> _buildClassicLayout(CvData data, PdfColor accent) {
    final contactParts = [
      if (data.phone.trim().isNotEmpty) data.phone.trim(),
      if (data.email.trim().isNotEmpty) data.email.trim(),
      if (data.location.trim().isNotEmpty) data.location.trim(),
    ];

    return [
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            data.fullName.isEmpty ? 'YOUR NAME' : data.fullName.toUpperCase(),
            style: pw.TextStyle(
              fontSize: 22,
              fontWeight: pw.FontWeight.bold,
              color: accent,
              letterSpacing: 1.0,
            ),
          ),
          if (data.jobTitle.trim().isNotEmpty) ...[
            pw.SizedBox(height: 3),
            pw.Text(
              data.jobTitle.trim(),
              style: const pw.TextStyle(
                fontSize: 12,
                color: PdfColors.grey800,
              ),
            ),
          ],
          if (contactParts.isNotEmpty) ...[
            pw.SizedBox(height: 6),
            pw.Text(
              contactParts.join('  |  '),
              style: const pw.TextStyle(
                fontSize: 9.5,
                color: PdfColors.grey700,
              ),
            ),
          ],
          pw.SizedBox(height: 8),
          pw.Divider(color: accent, thickness: 1.5),
        ],
      ),
      if (data.summary.trim().isNotEmpty) ...[
        pw.SizedBox(height: 10),
        _sectionHeader('PROFESSIONAL SUMMARY', accent),
        pw.Text(
          data.summary.trim(),
          style: const pw.TextStyle(fontSize: 10, lineSpacing: 2.5),
        ),
      ],
      if (data.experiences.isNotEmpty) ...[
        pw.SizedBox(height: 14),
        _sectionHeader('WORK EXPERIENCE', accent),
        ...data.experiences.map((exp) => _buildExperienceBlock(exp)),
      ],
      if (data.skills.isNotEmpty) ...[
        pw.SizedBox(height: 12),
        _sectionHeader('CORE SKILLS', accent),
        pw.Wrap(
          spacing: 6,
          runSpacing: 6,
          children: data.skills
              .map(
                (skill) => pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.grey100,
                    border: pw.Border.all(color: PdfColors.grey400, width: 0.6),
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: pw.Text(skill, style: const pw.TextStyle(fontSize: 9.2)),
                ),
              )
              .toList(),
        ),
      ],
      if (data.education.isNotEmpty) ...[
        pw.SizedBox(height: 14),
        _sectionHeader('EDUCATION', accent),
        ...data.education.map(
          (edu) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 6),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        edu.degree,
                        style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text(
                        edu.institution,
                        style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey700),
                      ),
                    ],
                  ),
                ),
                pw.Text(
                  edu.year,
                  style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey700),
                ),
              ],
            ),
          ),
        ),
      ],
      if (data.certifications.isNotEmpty) ...[
        pw.SizedBox(height: 12),
        _sectionHeader('CERTIFICATIONS', accent),
        ...data.certifications.map(
          (c) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 3),
            child: pw.Text('•  $c', style: const pw.TextStyle(fontSize: 9.8)),
          ),
        ),
      ],
      if (data.languages.isNotEmpty) ...[
        pw.SizedBox(height: 12),
        _sectionHeader('LANGUAGES', accent),
        pw.Text(
          data.languages.join('  •  '),
          style: const pw.TextStyle(fontSize: 9.8),
        ),
      ],
    ];
  }

  static List<pw.Widget> _buildModernLayout(CvData data, PdfColor accent) {
    final contactParts = [
      if (data.phone.trim().isNotEmpty) data.phone.trim(),
      if (data.email.trim().isNotEmpty) data.email.trim(),
      if (data.location.trim().isNotEmpty) data.location.trim(),
    ];

    return [
      pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.all(16),
        decoration: pw.BoxDecoration(
          color: accent,
          borderRadius: pw.BorderRadius.circular(6),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              data.fullName.isEmpty ? 'YOUR NAME' : data.fullName.toUpperCase(),
              style: pw.TextStyle(
                fontSize: 21,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
                letterSpacing: 0.8,
              ),
            ),
            if (data.jobTitle.trim().isNotEmpty) ...[
              pw.SizedBox(height: 3),
              pw.Text(
                data.jobTitle.trim(),
                style: const pw.TextStyle(fontSize: 11.5, color: PdfColors.grey200),
              ),
            ],
            if (contactParts.isNotEmpty) ...[
              pw.SizedBox(height: 6),
              pw.Text(
                contactParts.join('  •  '),
                style: const pw.TextStyle(fontSize: 9.2, color: PdfColors.white),
              ),
            ],
          ],
        ),
      ),
      if (data.summary.trim().isNotEmpty) ...[
        pw.SizedBox(height: 14),
        _sectionHeader('PROFILE', accent),
        pw.Text(
          data.summary.trim(),
          style: const pw.TextStyle(fontSize: 10, lineSpacing: 2.5),
        ),
      ],
      if (data.experiences.isNotEmpty) ...[
        pw.SizedBox(height: 14),
        _sectionHeader('EXPERIENCE', accent),
        ...data.experiences.map((exp) => _buildExperienceBlock(exp)),
      ],
      if (data.skills.isNotEmpty) ...[
        pw.SizedBox(height: 12),
        _sectionHeader('SKILLS', accent),
        pw.Text(
          data.skills.join('  •  '),
          style: const pw.TextStyle(fontSize: 9.8, lineSpacing: 2.5),
        ),
      ],
      if (data.education.isNotEmpty) ...[
        pw.SizedBox(height: 14),
        _sectionHeader('EDUCATION', accent),
        ...data.education.map(
          (edu) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 6),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Expanded(
                  child: pw.Text(
                    '${edu.degree} — ${edu.institution}',
                    style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                  ),
                ),
                pw.Text(
                  edu.year,
                  style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey700),
                ),
              ],
            ),
          ),
        ),
      ],
      if (data.certifications.isNotEmpty || data.languages.isNotEmpty) ...[
        pw.SizedBox(height: 12),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            if (data.certifications.isNotEmpty)
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _sectionHeader('CERTIFICATIONS', accent),
                    ...data.certifications.map(
                      (c) => pw.Text('•  $c', style: const pw.TextStyle(fontSize: 9.5)),
                    ),
                  ],
                ),
              ),
            if (data.certifications.isNotEmpty && data.languages.isNotEmpty)
              pw.SizedBox(width: 16),
            if (data.languages.isNotEmpty)
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _sectionHeader('LANGUAGES', accent),
                    pw.Text(
                      data.languages.join(', '),
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    ];
  }

  static pw.Widget _sectionHeader(String title, PdfColor accent) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: accent,
              letterSpacing: 0.6,
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Container(height: 0.8, color: PdfColors.grey300),
        ],
      ),
    );
  }

  static pw.Widget _buildExperienceBlock(WorkExperience exp) {
    final subtitle = [
      if (exp.company.trim().isNotEmpty) exp.company.trim(),
      if (exp.location.trim().isNotEmpty) exp.location.trim(),
    ].join(' | ');

    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Text(
                  exp.role,
                  style: pw.TextStyle(fontSize: 10.8, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.Text(
                exp.period,
                style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey700),
              ),
            ],
          ),
          if (subtitle.isNotEmpty)
            pw.Text(
              subtitle,
              style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey700),
            ),
          if (exp.highlights.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            ...exp.highlights.map(
              (bullet) => pw.Padding(
                padding: const pw.EdgeInsets.only(left: 6, bottom: 2),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('•  ', style: const pw.TextStyle(fontSize: 9.5)),
                    pw.Expanded(
                      child: pw.Text(
                        bullet,
                        style: const pw.TextStyle(fontSize: 9.6, lineSpacing: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
