import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../models/cv_data.dart';
import '../services/pdf_generator.dart';

class PreviewScreen extends StatelessWidget {
  final CvData cvData;
  final CvTemplate selectedTemplate;
  final int selectedColorArgb;
  final ValueChanged<CvTemplate> onTemplateChanged;
  final ValueChanged<int> onColorChanged;

  const PreviewScreen({
    super.key,
    required this.cvData,
    required this.selectedTemplate,
    required this.selectedColorArgb,
    required this.onTemplateChanged,
    required this.onColorChanged,
  });

  @override
  Widget build(BuildContext context) {
    final fileName = cvData.fullName.trim().isEmpty
        ? 'My_CV.pdf'
        : '${cvData.fullName.trim().replaceAll(' ', '_')}_CV.pdf';

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            border: Border(
              bottom: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: SegmentedButton<CvTemplate>(
                      segments: const [
                        ButtonSegment(
                          value: CvTemplate.classic,
                          label: Text('Classic'),
                          icon: Icon(Icons.article_outlined),
                        ),
                        ButtonSegment(
                          value: CvTemplate.modern,
                          label: Text('Modern'),
                          icon: Icon(Icons.dashboard_outlined),
                        ),
                      ],
                      selected: {selectedTemplate},
                      onSelectionChanged: (set) => onTemplateChanged(set.first),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text('Accent:', style: TextStyle(fontWeight: FontWeight.w500)),
                  const SizedBox(width: 10),
                  ...cvColorOptions.map(
                    (opt) {
                      final isSelected = opt.argb == selectedColorArgb;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: GestureDetector(
                          onTap: () => onColorChanged(opt.argb),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Color(opt.argb),
                              shape: BoxShape.circle,
                              border: isSelected
                                  ? Border.all(
                                      color: Theme.of(context).colorScheme.onSurface,
                                      width: 2.5,
                                    )
                                  : null,
                            ),
                            child: isSelected
                                ? const Icon(Icons.check, size: 16, color: Colors.white)
                                : null,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: PdfPreview(
            build: (format) => PdfGenerator.generate(
              cvData,
              template: selectedTemplate,
              accentArgb: selectedColorArgb,
            ),
            canChangeOrientation: false,
            canChangePageFormat: false,
            allowPrinting: true,
            allowSharing: true,
            pdfFileName: fileName,
          ),
        ),
      ],
    );
  }
}
