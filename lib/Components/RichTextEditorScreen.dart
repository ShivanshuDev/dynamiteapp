import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'dart:convert';

class RichTextEditorScreen extends StatefulWidget {
  final String title;
  final String content; // JSON delta or plain text
  final String? filePath; // Optional path for FolderTextManager
  final bool showFilePath;
  final Function(String title, String content, String? filePath, double fontSize, int fontColor, bool isBold, bool isItalic, bool isUnderline) onSave;
  final double? initialFontSize;
  final int? initialFontColor;
  final bool? initialIsBold;
  final bool? initialIsItalic;
  final bool? initialIsUnderline;

  const RichTextEditorScreen({
    Key? key,
    required this.title,
    required this.content,
    required this.onSave,
    this.filePath,
    this.showFilePath = false,
    this.initialFontSize,
    this.initialFontColor,
    this.initialIsBold,
    this.initialIsItalic,
    this.initialIsUnderline,
  }) : super(key: key);

  @override
  _RichTextEditorScreenState createState() => _RichTextEditorScreenState();
}

class _RichTextEditorScreenState extends State<RichTextEditorScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _filePathController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  bool _isReadOnly = true;
  double _fontSize = 14.0;
  Color _fontColor = Colors.black;
  bool _isBold = false;
  bool _isItalic = false;
  bool _isUnderline = false;

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.title;
    _filePathController.text = widget.filePath ?? '';
    _isReadOnly = widget.content.isNotEmpty;
    _fontSize = widget.initialFontSize ?? 14.0;
    _fontColor = Color(widget.initialFontColor ?? 0xFF000000);
    _isBold = widget.initialIsBold ?? false;
    _isItalic = widget.initialIsItalic ?? false;
    _isUnderline = widget.initialIsUnderline ?? false;

    String contentText = '';
    if (widget.content.isNotEmpty) {
      if (widget.content.startsWith('[')) {
        try {
          final List<dynamic> delta = jsonDecode(widget.content);
          for (var op in delta) {
            if (op is Map && op.containsKey('insert')) {
              contentText += op['insert'].toString();
            }
          }
        } catch (e) {
          contentText = widget.content;
        }
      } else {
        contentText = widget.content;
      }
    }
    _contentController.text = contentText;
  }

  void _save() {
    String title = _titleController.text.trim();
    if (title.isEmpty) {
      title = 'Untitled';
    }
    final content = _contentController.text;
    widget.onSave(
      title, 
      content, 
      widget.showFilePath ? _filePathController.text.trim() : null,
      _fontSize,
      _fontColor.value,
      _isBold,
      _isItalic,
      _isUnderline,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saving document...')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final horizontalPadding = isTablet ? 32.0 : 16.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Text Editor'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(_isReadOnly ? Icons.edit : Icons.save),
            onPressed: () {
              if (_isReadOnly) {
                setState(() => _isReadOnly = false);
              } else {
                _save();
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 8.0),
              child: TextField(
                controller: _titleController,
                readOnly: _isReadOnly,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  hintText: 'Document Title',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
            ),
            if (!_isReadOnly)
              Container(
                padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: horizontalPadding),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.format_bold, color: _isBold ? Theme.of(context).colorScheme.primary : Colors.grey),
                        onPressed: () => setState(() => _isBold = !_isBold),
                        tooltip: 'Bold',
                      ),
                      IconButton(
                        icon: Icon(Icons.format_italic, color: _isItalic ? Theme.of(context).colorScheme.primary : Colors.grey),
                        onPressed: () => setState(() => _isItalic = !_isItalic),
                        tooltip: 'Italic',
                      ),
                      IconButton(
                        icon: Icon(Icons.format_underlined, color: _isUnderline ? Theme.of(context).colorScheme.primary : Colors.grey),
                        onPressed: () => setState(() => _isUnderline = !_isUnderline),
                        tooltip: 'Underline',
                      ),
                      const SizedBox(height: 30, child: VerticalDivider(width: 20, thickness: 1)),
                      DropdownButton<double>(
                        value: _fontSize,
                        underline: const SizedBox(),
                        icon: const Icon(Icons.arrow_drop_down),
                        onChanged: (double? newValue) {
                          if (newValue != null) {
                            setState(() => _fontSize = newValue);
                          }
                        },
                        items: [10.0, 12.0, 14.0, 16.0, 18.0, 20.0, 24.0, 28.0, 32.0, 48.0, 72.0]
                            .map<DropdownMenuItem<double>>((double value) {
                          return DropdownMenuItem<double>(
                            value: value,
                            child: Text('${value.toInt()}'),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 30, child: VerticalDivider(width: 20, thickness: 1)),
                      IconButton(
                        icon: Icon(Icons.format_color_text, color: _fontColor),
                        onPressed: _pickColor,
                        tooltip: 'Text Color',
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: TextField(
                  controller: _contentController,
                  maxLines: null,
                  expands: true,
                  readOnly: _isReadOnly,
                  textAlignVertical: TextAlignVertical.top,
                  style: TextStyle(
                    fontSize: _fontSize,
                    color: _fontColor,
                    fontWeight: _isBold ? FontWeight.bold : FontWeight.normal,
                    fontStyle: _isItalic ? FontStyle.italic : FontStyle.normal,
                    decoration: _isUnderline ? TextDecoration.underline : TextDecoration.none,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Start typing...',
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickColor() async {
    Color pickerColor = _fontColor;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Pick a color'),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: pickerColor,
              onColorChanged: (Color color) {
                pickerColor = color;
              },
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Select'),
              onPressed: () {
                setState(() => _fontColor = pickerColor);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
