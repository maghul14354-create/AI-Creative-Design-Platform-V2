import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const SheenApp());

class SheenApp extends StatefulWidget {
  const SheenApp({super.key});

  @override
  State<SheenApp> createState() => _SheenAppState();
}

class _SheenAppState extends State<SheenApp> {
  ThemeMode _themeMode = ThemeMode.system;
  Color _accent = const Color(0xFF6750A4);

  void _setTheme(ThemeMode mode) => setState(() => _themeMode = mode);
  void _setAccent(Color color) => setState(() => _accent = color);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SHEEN APK',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _accent, brightness: Brightness.light),
        scaffoldBackgroundColor: const Color(0xFFF7F7FA),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _accent, brightness: Brightness.dark),
      ),
      home: SheenHomePage(
        themeMode: _themeMode,
        onThemeChanged: _setTheme,
        accent: _accent,
        onAccentChanged: _setAccent,
      ),
    );
  }
}

class SheenHomePage extends StatefulWidget {
  const SheenHomePage({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
    required this.accent,
    required this.onAccentChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  final Color accent;
  final ValueChanged<Color> onAccentChanged;

  @override
  State<SheenHomePage> createState() => _SheenHomePageState();
}

class _SheenHomePageState extends State<SheenHomePage> {
  static const _storageKey = 'sheen_projects_v1';
  final List<DesignProject> _projects = [];
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final restored = decoded
          .map((item) => DesignProject.fromJson(item as Map<String, dynamic>))
          .toList();
      if (!mounted) return;
      setState(() {
        _projects
          ..clear()
          ..addAll(restored);
      });
    } catch (_) {
      // Keep the app usable if an older or damaged local project record exists.
    }
  }

  Future<void> _saveProjects() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_projects.map((project) => project.toJson()).toList()),
    );
  }

  Future<void> _newProject() async {
    final result = await showDialog<DesignProject>(
      context: context,
      builder: (context) => const NewProjectDialog(),
    );
    if (result == null || !mounted) return;
    setState(() => _projects.insert(0, result));
    await _saveProjects();
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => EditorPage(project: result),
    ));
    await _saveProjects();
    if (mounted) setState(() {});
  }

  Future<void> _openProject(DesignProject project) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => EditorPage(project: project),
    ));
    await _saveProjects();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _homeContent(),
      _toolsContent(),
      SettingsPage(
        themeMode: widget.themeMode,
        onThemeChanged: widget.onThemeChanged,
        accent: widget.accent,
        onAccentChanged: widget.onAccentChanged,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome_rounded),
            SizedBox(width: 8),
            Text('SHEEN APK', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'مشروع جديد',
            onPressed: _newProject,
            icon: const Icon(Icons.add_box_outlined),
          ),
        ],
      ),
      body: IndexedStack(index: _tab, children: pages),
      floatingActionButton: _tab == 0
          ? FloatingActionButton.extended(
              onPressed: _newProject,
              icon: const Icon(Icons.add),
              label: const Text('مشروع جديد'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view), label: 'الأدوات'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'الإعدادات'),
        ],
      ),
    );
  }

  Widget _homeContent() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [widget.accent, widget.accent.withValues(alpha: 0.72)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('أفكارك تبدأ هنا', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('أنشئ تصاميمك، أضف النصوص والعناصر، وطوّر فكرتك خطوة بخطوة.', style: TextStyle(color: Colors.white, height: 1.5)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: Text('مشاريعك', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold))),
            TextButton.icon(onPressed: _newProject, icon: const Icon(Icons.add), label: const Text('جديد')),
          ],
        ),
        if (_projects.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 18),
              child: Column(
                children: [
                  Icon(Icons.dashboard_customize_outlined, size: 48, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 12),
                  const Text('لا توجد مشاريع بعد', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  const Text('أنشئ مشروعك الأول لتجربة مساحة التصميم.', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton.icon(onPressed: _newProject, icon: const Icon(Icons.add), label: const Text('إنشاء مشروع')),
                ],
              ),
            ),
          )
        else
          ..._projects.map((project) => Card(
                child: ListTile(
                  leading: Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: project.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: const Icon(Icons.image_outlined),
                  ),
                  title: Text(project.name),
                  subtitle: Text('${project.width} × ${project.height} px'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openProject(project),
                ),
              )),
        const SizedBox(height: 18),
        Text('اختصارات', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _shortcut(Icons.text_fields, 'إضافة نص', () => _newProject()),
            _shortcut(Icons.auto_awesome, 'أدوات الذكاء الاصطناعي', () => setState(() => _tab = 1)),
            _shortcut(Icons.palette_outlined, 'الألوان', () => setState(() => _tab = 2)),
          ],
        ),
      ],
    );
  }

  Widget _shortcut(IconData icon, String label, VoidCallback onTap) => ActionChip(
        avatar: Icon(icon, size: 18),
        label: Text(label),
        onPressed: onTap,
      );

  Widget _toolsContent() {
    final items = [
      (Icons.text_fields, 'النصوص', 'إضافة النصوص وتعديلها داخل مساحة التصميم.'),
      (Icons.image_outlined, 'الصور', 'إضافة الصور ستُستكمل في المرحلة التالية.'),
      (Icons.category_outlined, 'الأشكال والملصقات', 'مكتبة العناصر قيد التطوير.'),
      (Icons.auto_awesome, 'الذكاء الاصطناعي', 'إعداد الربط بمفاتيح API يأتي لاحقًا.'),
      (Icons.layers_outlined, 'الطبقات', 'إدارة الطبقات المتقدمة قيد التطوير.'),
      (Icons.view_in_ar_outlined, 'النص ثلاثي الأبعاد', 'تأثيرات 3D متقدمة ضمن المراحل اللاحقة.'),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('أدوات SHEEN', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...items.map((item) => Card(
              child: ListTile(
                leading: CircleAvatar(child: Icon(item.$1)),
                title: Text(item.$2),
                subtitle: Text(item.$3),
                trailing: const Icon(Icons.chevron_left),
                onTap: item.$2 == 'النصوص' ? _newProject : null,
              ),
            )),
      ],
    );
  }
}

class DesignProject {
  DesignProject({
    required this.name,
    required this.width,
    required this.height,
    required this.background,
    List<CanvasText>? texts,
  }) : texts = texts ?? [];

  final String name;
  final int width;
  final int height;
  final Color background;
  List<CanvasText> texts;

  Map<String, dynamic> toJson() => {
        'name': name,
        'width': width,
        'height': height,
        'background': background.toARGB32(),
        'texts': texts.map((item) => item.toJson()).toList(),\n        'images': images.map((item) => item.toJson()).toList(),
      };

  factory DesignProject.fromJson(Map<String, dynamic> json) => DesignProject(
        name: json['name'] as String? ?? 'تصميم مستعاد',
        width: (json['width'] as num?)?.toInt() ?? 1080,
        height: (json['height'] as num?)?.toInt() ?? 1080,
        background: Color((json['background'] as num?)?.toInt() ?? 0xFFFFFFFF),
        texts: (json['texts'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(CanvasText.fromJson)
            .toList(),
      );
}

class NewProjectDialog extends StatefulWidget {
  const NewProjectDialog({super.key});

  @override
  State<NewProjectDialog> createState() => _NewProjectDialogState();
}

class _NewProjectDialogState extends State<NewProjectDialog> {
  final _name = TextEditingController(text: 'تصميم جديد');
  final _width = TextEditingController(text: '1080');
  final _height = TextEditingController(text: '1080');
  Color _background = Colors.white;

  @override
  void dispose() {
    _name.dispose();
    _width.dispose();
    _height.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('إنشاء مشروع جديد'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _name, decoration: const InputDecoration(labelText: 'اسم المشروع')),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: TextField(controller: _width, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'العرض (px)'))),
              const SizedBox(width: 10),
              Expanded(child: TextField(controller: _height, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الارتفاع (px)'))),
            ]),
            const SizedBox(height: 14),
            Align(alignment: Alignment.centerRight, child: const Text('لون الخلفية')),
            const SizedBox(height: 8),
            Wrap(spacing: 10, children: [
              _colorDot(Colors.white),
              _colorDot(const Color(0xFFF2F4F8)),
              _colorDot(const Color(0xFF10131A)),
              _colorDot(const Color(0xFFE3F2FD)),
              _colorDot(const Color(0xFFFFF3E0)),
              _colorDot(Colors.transparent),
            ]),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        FilledButton(
          onPressed: () {
            final w = int.tryParse(_width.text.trim());
            final h = int.tryParse(_height.text.trim());
            if (w == null || h == null || w < 1 || h < 1 || w > 10000 || h > 10000) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أدخل أبعادًا صحيحة بين 1 و10000 بكسل.')));
              return;
            }
            Navigator.pop(context, DesignProject(
              name: _name.text.trim().isEmpty ? 'تصميم جديد' : _name.text.trim(),
              width: w,
              height: h,
              background: _background,
            ));
          },
          child: const Text('إنشاء'),
        ),
      ],
    );
  }

  Widget _colorDot(Color color) => GestureDetector(
        onTap: () => setState(() => _background = color),
        child: Container(
          width: 28,
          height: 28,
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            color: color == Colors.transparent ? null : color,
            gradient: color == Colors.transparent ? const LinearGradient(colors: [Colors.white, Colors.grey]) : null,
            shape: BoxShape.circle,
            border: Border.all(color: _background == color ? Theme.of(context).colorScheme.primary : Colors.grey),
          ),
          child: _background == color ? const Icon(Icons.check, size: 16) : null,
        ),
      );
}

class EditorPage extends StatefulWidget {
  const EditorPage({super.key, required this.project});
  final DesignProject project;

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class CanvasText {
  CanvasText({required this.text, required this.color, required this.size, required this.position});
  String text;
  Color color;
  double size;
  Offset position;

  Map<String, dynamic> toJson() => {
        'text': text,
        'color': color.toARGB32(),
        'size': size,
        'x': position.dx,
        'y': position.dy,
      };

  factory CanvasText.fromJson(Map<String, dynamic> json) => CanvasText(
        text: json['text'] as String? ?? '',
        color: Color((json['color'] as num?)?.toInt() ?? 0xFF202124),
        size: (json['size'] as num?)?.toDouble() ?? 32,
        position: Offset(
          (json['x'] as num?)?.toDouble() ?? 30,
          (json['y'] as num?)?.toDouble() ?? 30,
        ),
      );
}

class _EditorPageState extends State<EditorPage> {
  final List<CanvasText> _texts = [];
  int? _selected;

  @override
  void initState() {
    super.initState();
    _texts.addAll(widget.project.texts);\n    _images.addAll(widget.project.images);
  }

  @override
  void dispose() {
    widget.project.texts = List<CanvasText>.from(_texts);\n    widget.project.images = List<CanvasImage>.from(_images);
    super.dispose();
  }
  Color _textColor = const Color(0xFF202124);
  double _textSize = 32;
  bool _showGrid = false;

  String _snapshot() => jsonEncode({
    'texts': _texts.map((e) => e.toJson()).toList(),
    'images': _images.map((e) => e.toJson()).toList(),
  });

  void _recordHistory() {
    _undo.add(_snapshot());
    if (_undo.length > 60) _undo.removeAt(0);
    _redo.clear();
  }

  void _restore(String raw) {
    final data = jsonDecode(raw) as Map<String, dynamic>;
    setState(() {
      _texts
        ..clear()
        ..addAll((data['texts'] as List<dynamic>).map((e) => CanvasText.fromJson(e as Map<String, dynamic>)));
      _images
        ..clear()
        ..addAll((data['images'] as List<dynamic>).map((e) => CanvasImage.fromJson(e as Map<String, dynamic>)));
      _selected = null;
      widget.project.texts = List<CanvasText>.from(_texts);
      widget.project.images = List<CanvasImage>.from(_images);
    });
  }

  void _undoEdit() {
    if (_undo.isEmpty) return;
    _redo.add(_snapshot());
    _restore(_undo.removeLast());
  }

  void _redoEdit() {
    if (_redo.isEmpty) return;
    _undo.add(_snapshot());
    _restore(_redo.removeLast());
  }

  Future<void> _addImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 100);
    if (picked == null || !mounted) return;
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/sheen_media');
    await folder.create(recursive: true);
    final ext = picked.name.contains('.') ? picked.name.split('.').last : 'jpg';
    final target = File('${folder.path}/${DateTime.now().microsecondsSinceEpoch}.$ext');
    await File(picked.path).copy(target.path);
    if (!mounted) return;
    _recordHistory();
    setState(() {
      _images.add(CanvasImage(path: target.path, position: const Offset(40, 40)));
    });
  }

  Future<void> _exportCanvas({required bool jpeg}) async {
    try {
      final boundary = _canvasKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) throw Exception('Canvas unavailable');
      final ui.Image rendered = await boundary.toImage(pixelRatio: 1);
      final data = await rendered.toByteData(format: ui.ImageByteFormat.png);
      rendered.dispose();
      if (data == null) throw Exception('Could not render image');
      Uint8List bytes = data.buffer.asUint8List();
      String extension = 'png';
      if (jpeg) {
        final decoded = img.decodePng(bytes);
        if (decoded == null) throw Exception('Could not encode image');
        bytes = Uint8List.fromList(img.encodeJpg(decoded, quality: 95));
        extension = 'jpg';
      }
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/SHEEN_${DateTime.now().millisecondsSinceEpoch}.$extension');
      await file.writeAsBytes(bytes, flush: true);
      await Share.shareXFiles([XFile(file.path)], text: 'تصميم من SHEEN APK');
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر تصدير التصميم: $error')));
    }
  }

  void _showLayers() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: 360,
          child: ListView(
            children: [
              const ListTile(title: Text('طبقات التصميم', style: TextStyle(fontWeight: FontWeight.bold))),
              ...List.generate(_images.length, (i) => ListTile(
                leading: const Icon(Icons.image_outlined),
                title: Text('صورة ${i + 1}'),
                subtitle: Text(_images[i].path.split('/').last),
                trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () {
                  _recordHistory();
                  setState(() => _images.removeAt(i));
                  Navigator.pop(sheetContext);
                }),
              )),
              ...List.generate(_texts.length, (i) => ListTile(
                leading: const Icon(Icons.text_fields),
                title: Text(_texts[i].text, maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () {
                  _recordHistory();
                  setState(() => _texts.removeAt(i));
                  Navigator.pop(sheetContext);
                }),
                onTap: () { setState(() => _selected = i); Navigator.pop(sheetContext); },
              )),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addText() async {
    final controller = TextEditingController(text: 'اكتب نصك هنا');
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة نص'),
        content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(hintText: 'اكتب النص')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('إضافة')),
        ],
      ),
    );
    controller.dispose();
    if (value == null || value.isEmpty || !mounted) return;
    setState(() {
      _texts.add(CanvasText(text: value, color: _textColor, size: _textSize, position: const Offset(30, 30)));
      _selected = _texts.length - 1;
    });
  }

  Future<void> _editSelectedText() async {
    if (_selected == null || _selected! >= _texts.length) return;
    final item = _texts[_selected!];
    final controller = TextEditingController(text: item.text);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تعديل النص'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('حفظ')),
        ],
      ),
    );
    controller.dispose();
    if (value != null && value.isNotEmpty && mounted) { _recordHistory(); setState(() => item.text = value); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.project.name),
        actions: [
          IconButton(tooltip: 'تراجع', onPressed: _undoEdit, icon: const Icon(Icons.undo)),
          IconButton(tooltip: 'إعادة', onPressed: _redoEdit, icon: const Icon(Icons.redo)),
          IconButton(tooltip: 'تصدير PNG', onPressed: () => _exportCanvas(jpeg: false), icon: const Icon(Icons.download_outlined)),
          PopupMenuButton<String>(
            tooltip: 'تصدير JPG أو الطبقات',
            onSelected: (v) { if (v == 'jpg') _exportCanvas(jpeg: true); if (v == 'layers') _showLayers(); },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'jpg', child: Text('تصدير JPG')),
              PopupMenuItem(value: 'layers', child: Text('إدارة الطبقات')),
            ],
          ),
          IconButton(tooltip: 'الشبكة', onPressed: () => setState(() => _showGrid = !_showGrid), icon: Icon(_showGrid ? Icons.grid_on : Icons.grid_off)),
          IconButton(
            tooltip: 'حفظ',
            onPressed: () {
              widget.project.texts = List<CanvasText>.from(_texts);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم حفظ تغييرات المشروع عند العودة إلى قائمة المشاريع.')),
              );
            },
            icon: const Icon(Icons.save_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              alignment: Alignment.center,
              child: LayoutBuilder(builder: (context, constraints) {
                final maxW = constraints.maxWidth - 28;
                final maxH = constraints.maxHeight - 28;
                final scale = (maxW / widget.project.width).clamp(0.01, 100.0).toDouble();
                final scale2 = (maxH / widget.project.height).clamp(0.01, 100.0).toDouble();
                final fit = scale < scale2 ? scale : scale2;
                final canvasW = widget.project.width * fit;
                final canvasH = widget.project.height * fit;
                return Container(
                  width: canvasW,
                  height: canvasH,
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    color: widget.project.background == Colors.transparent ? Colors.white : widget.project.background,
                    border: Border.all(color: Theme.of(context).dividerColor),
                    boxShadow: const [BoxShadow(blurRadius: 14, color: Color(0x22000000), offset: Offset(0, 5))],
                  ),
                  child: Stack(
                    children: [
                      if (_showGrid)
                        Positioned.fill(child: CustomPaint(painter: GridPainter())),
                      for (int i = 0; i < _images.length; i++)
                        Positioned(
                          left: _images[i].position.dx * fit,
                          top: _images[i].position.dy * fit,
                          child: GestureDetector(
                            onPanStart: (_) => _recordHistory(),
                            onPanUpdate: (details) => setState(() {
                              _images[i].position = Offset(
                                (_images[i].position.dx + details.delta.dx / fit).clamp(0, widget.project.width.toDouble() - 10).toDouble(),
                                (_images[i].position.dy + details.delta.dy / fit).clamp(0, widget.project.height.toDouble() - 10).toDouble(),
                              );
                            }),
                            child: Image.file(File(_images[i].path), width: _images[i].width * fit, fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined)),
                          ),
                        ),
                      for (int i = 0; i < _texts.length; i++)
                        Positioned(
                          left: _texts[i].position.dx * fit,
                          top: _texts[i].position.dy * fit,
                          child: GestureDetector(
                            onTap: () => setState(() => _selected = i),
                            onPanUpdate: (details) => setState(() {
                              _selected = i;
                              _texts[i].position = Offset(
                                (_texts[i].position.dx + details.delta.dx / fit).clamp(0, widget.project.width.toDouble() - 10).toDouble(),
                                (_texts[i].position.dy + details.delta.dy / fit).clamp(0, widget.project.height.toDouble() - 10).toDouble(),
                              );
                            }),
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: _selected == i ? BoxDecoration(border: Border.all(color: Theme.of(context).colorScheme.primary, width: 1.5)) : null,
                              child: Text(_texts[i].text, style: TextStyle(color: _texts[i].color, fontSize: _texts[i].size * fit, fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ),
          ),
          SafeArea(
            top: false,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  _tool(Icons.text_fields, 'إضافة نص', _addText),\n                  _tool(Icons.add_photo_alternate_outlined, 'إضافة صورة', _addImage),
                  _tool(Icons.edit_outlined, 'تعديل النص', _editSelectedText),
                  _tool(Icons.palette_outlined, 'لون النص', _pickTextColor),
                  _tool(Icons.format_size, 'حجم النص', _pickTextSize),
                  _tool(Icons.copy_outlined, 'نسخ', _duplicateSelected),
                  _tool(Icons.delete_outline, 'حذف', _deleteSelected),\n                  _tool(Icons.layers_outlined, 'الطبقات', _showLayers),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tool(IconData icon, String label, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: FilledButton.tonalIcon(onPressed: onTap, icon: Icon(icon, size: 18), label: Text(label)),
      );

  void _pickTextColor() async {
    final colors = [Colors.black, Colors.white, Colors.red, Colors.blue, Colors.green, Colors.orange, Colors.purple, const Color(0xFF6750A4)];
    final chosen = await showModalBottomSheet<Color>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Wrap(spacing: 14, runSpacing: 14, children: colors.map((color) => GestureDetector(
            onTap: () => Navigator.pop(context, color),
            child: Container(width: 42, height: 42, decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: Colors.grey))),
          )).toList()),
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      _textColor = chosen;
      if (_selected != null && _selected! < _texts.length) _texts[_selected!].color = chosen;
    });
  }

  void _pickTextSize() async {
    double value = _selected != null && _selected! < _texts.length ? _texts[_selected!].size : _textSize;
    final chosen = await showDialog<double>(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setLocal) => AlertDialog(
        title: const Text('حجم النص'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('${value.round()} px'),
          Slider(min: 12, max: 120, divisions: 36, value: value.clamp(12, 120).toDouble(), onChanged: (v) => setLocal(() => value = v)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(context, value), child: const Text('تطبيق')),
        ],
      )),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      _textSize = chosen;
      if (_selected != null && _selected! < _texts.length) _texts[_selected!].size = chosen;
    });
  }

  void _duplicateSelected() {
    if (_selected == null || _selected! >= _texts.length) return;
    final old = _texts[_selected!];
    setState(() {
      _texts.add(CanvasText(text: old.text, color: old.color, size: old.size, position: old.position + const Offset(20, 20)));
      _selected = _texts.length - 1;
    });
  }

  void _deleteSelected() {
    if (_selected == null || _selected! >= _texts.length) return;
    setState(() {
      _texts.removeAt(_selected!);
      _selected = null;
    });
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black12..strokeWidth = 0.5;
    const step = 24.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
    required this.accent,
    required this.onAccentChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  final Color accent;
  final ValueChanged<Color> onAccentChanged;

  @override
  Widget build(BuildContext context) {
    const colors = [
      Color(0xFF6750A4),
      Color(0xFF006C60),
      Color(0xFF0061A4),
      Color(0xFFB3261E),
      Color(0xFF8A4F00),
      Color(0xFF7D5260),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('الإعدادات', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Card(
          child: Column(children: [
            ListTile(
              leading: const Icon(Icons.brightness_6_outlined),
              title: const Text('مظهر التطبيق'),
              subtitle: const Text('فاتح أو داكن أو حسب إعدادات الجهاز'),
              trailing: DropdownButton<ThemeMode>(
                value: themeMode,
                onChanged: (value) { if (value != null) onThemeChanged(value); },
                items: const [
                  DropdownMenuItem(value: ThemeMode.system, child: Text('النظام')),
                  DropdownMenuItem(value: ThemeMode.light, child: Text('فاتح')),
                  DropdownMenuItem(value: ThemeMode.dark, child: Text('داكن')),
                ],
              ),
            ),
            const Divider(height: 1),
            const ListTile(
              leading: Icon(Icons.palette_outlined),
              title: const Text('اللون الأساسي'),
              subtitle: const Text('اختر لون هوية SHEEN'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Wrap(
                spacing: 12,
                children: colors.map((color) => GestureDetector(
                  onTap: () => onAccentChanged(color),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(color: accent == color ? Theme.of(context).colorScheme.onSurface : Colors.transparent, width: 3),
                    ),
                    child: accent == color ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                  ),
                )).toList(),
              ),
            ),
          ]),
        ),
        const Card(child: ListTile(leading: Icon(Icons.info_outline), title: Text('حول SHEEN APK'), subtitle: Text('نسخة أولية قيد التطوير — SHEEN APK'))),
      ],
    );
  }
}
