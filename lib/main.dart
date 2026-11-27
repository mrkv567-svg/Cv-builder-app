import 'package:flutter/material.dart';
import 'models/cv_data.dart';
import 'screens/editor_screen.dart';
import 'screens/preview_screen.dart';
import 'services/pdf_generator.dart';
import 'services/storage_service.dart';

void main() {
  runApp(const CvBuilderApp());
}

class CvBuilderApp extends StatelessWidget {
  const CvBuilderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CV Builder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1E3A8A),
      ),
      home: const CvBuilderHome(),
    );
  }
}

class CvBuilderHome extends StatefulWidget {
  const CvBuilderHome({super.key});

  @override
  State<CvBuilderHome> createState() => _CvBuilderHomeState();
}

class _CvBuilderHomeState extends State<CvBuilderHome> {
  final StorageService _storage = StorageService();
  CvData _cvData = CvData.sample();
  CvTemplate _template = CvTemplate.classic;
  int _accentArgb = 0xFF1E3A8A;
  int _currentTab = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialState();
  }

  Future<void> _loadInitialState() async {
    final data = await _storage.loadCvData();
    final templateStr = await _storage.loadTemplate();
    final color = await _storage.loadAccentColor();
    if (!mounted) return;
    setState(() {
      _cvData = data;
      _template = templateStr == 'modern' ? CvTemplate.modern : CvTemplate.classic;
      _accentArgb = color;
      _loading = false;
    });
  }

  void _updateCvData(CvData updated) {
    setState(() => _cvData = updated);
    _storage.saveCvData(updated);
  }

  void _updateTemplate(CvTemplate template) {
    setState(() => _template = template);
    _storage.saveTemplate(template == CvTemplate.modern ? 'modern' : 'classic');
  }

  void _updateColor(int argb) {
    setState(() => _accentArgb = argb);
    _storage.saveAccentColor(argb);
  }

  Future<void> _handleMenuAction(String action) async {
    if (action == 'sample') {
      _updateCvData(CvData.sample());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sample CV loaded')),
        );
      }
    } else if (action == 'clear') {
      _updateCvData(CvData.empty());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('CV fields cleared')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CV Builder'),
        actions: [
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'sample', child: Text('Load Sample CV')),
              PopupMenuItem(value: 'clear', child: Text('Clear All Fields')),
            ],
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _currentTab == 0
              ? EditorScreen(
                  cvData: _cvData,
                  onChanged: _updateCvData,
                )
              : PreviewScreen(
                  cvData: _cvData,
                  selectedTemplate: _template,
                  selectedColorArgb: _accentArgb,
                  onTemplateChanged: _updateTemplate,
                  onColorChanged: _updateColor,
                ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTab,
        onDestinationSelected: (index) => setState(() => _currentTab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.edit_document),
            label: 'Edit CV',
          ),
          NavigationDestination(
            icon: Icon(Icons.picture_as_pdf_outlined),
            label: 'Preview & PDF',
          ),
        ],
      ),
    );
  }
}
