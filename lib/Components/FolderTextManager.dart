
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Models/FileModel.dart';
import '../Providers/FileProvider.dart';
import 'RichTextEditorScreen.dart';
import 'dart:convert';

class FolderTextManagement extends StatefulWidget {
  final String folderName;

  const FolderTextManagement({Key? key, required this.folderName})
      : super(key: key);

  @override
  _FolderTextManagementState createState() => _FolderTextManagementState();
}

class _FolderTextManagementState extends State<FolderTextManagement> {
  late TextEditingController _textController;
  late TextEditingController _filePathController;
  bool _isBold = false;
  bool _isItalic = false;
  bool _isUnderlined = false;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    _filePathController = TextEditingController();
    _loadTexts();
  }

  Future<void> _loadTexts() async {
    await Provider.of<FileProvider>(context, listen: false).loadFiles(widget.folderName);
  }

  TextStyle _getCurrentTextStyle() {
    return TextStyle(
      fontSize: 16,
      fontWeight: _isBold ? FontWeight.bold : FontWeight.normal,
      fontStyle: _isItalic ? FontStyle.italic : FontStyle.normal,
      decoration: _isUnderlined ? TextDecoration.underline : TextDecoration.none,
    );
  }

  Future<void> _saveFile(String name, String content, String filePath, double fontSize, int fontColor, bool isBold, bool isItalic, bool isUnderline) async {
    final metadata = {
      'content': content,
      'filePath': filePath,
      'fontSize': fontSize,
      'fontColor': fontColor,
      'isBold': isBold,
      'isItalic': isItalic,
      'isUnderline': isUnderline,
    };

    Provider.of<FileProvider>(context, listen: false).addFile(
      FileModel(
        name: name,
        path: jsonEncode(metadata),
        type: 'text',
      ),
      widget.folderName,
    );
  }

  Future<void> _deleteText(String name) async {
    await Provider.of<FileProvider>(context, listen: false)
        .deleteFile(name, widget.folderName);
  }

  void _toggleBold() {
    setState(() {
      _isBold = !_isBold;
    });
  }

  void _toggleItalic() {
    setState(() {
      _isItalic = !_isItalic;
    });
  }

  void _toggleUnderline() {
    setState(() {
      _isUnderlined = !_isUnderlined;
    });
  }

  void _insertBullet() {
    _insertListItem('• ');
  }

  void _insertNumberedList() {
    final currentText = _textController.text;
    final lines = currentText.split('\n');
    final numberedLines = lines
        .asMap()
        .entries
        .map((entry) => '${entry.key + 1}. ${entry.value}')
        .join('\n');
    _textController.text = numberedLines;
    _textController.selection = TextSelection.fromPosition(TextPosition(offset: _textController.text.length));
  }

  void _insertChecklist() {
    _insertListItem('✓ ');
  }

  void _insertListItem(String prefix) {
    final selection = _textController.selection;
    final text = _textController.text;
    final before = text.substring(0, selection.start);
    final after = text.substring(selection.end);
    final newText = '$before\n$prefix$after';
    _textController.text = newText;
    final newPosition = selection.start + prefix.length + 1;
    _textController.selection = TextSelection.fromPosition(TextPosition(offset: newPosition));
  }



  @override
  void dispose() {
    _textController.dispose();
    _filePathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Text Management - ${widget.folderName}'),
        centerTitle: true,
      ),
      body: Consumer<FileProvider>(
        builder: (context, fileProvider, child) {
          final textFiles = fileProvider.files
              .where((file) => file.type == 'text')
              .toList();
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: textFiles.isEmpty
                ? Center(
              child: Text(
                'No text files available',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
                : ListView.builder(
              itemCount: textFiles.length,
              itemBuilder: (context, index) {
                final textFile = textFiles[index];
                return Card(
                  elevation: 3,
                  margin: EdgeInsets.symmetric(vertical: 8.0),
                  child: ListTile(
                    title: Text(
                      textFile.name,
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    onTap: () {
                      String content = '';
                      String filePath = '';
                      double fontSize = 16.0;
                      int fontColor = 0xFF000000;
                      bool isBold = false;
                      bool isItalic = false;
                      bool isUnderline = false;

                      try {
                        if (textFile.path.startsWith('{')) {
                          final data = jsonDecode(textFile.path);
                          content = data['content'] ?? '';
                          filePath = data['filePath'] ?? '';
                          fontSize = (data['fontSize'] as num?)?.toDouble() ?? 16.0;
                          fontColor = data['fontColor'] as int? ?? 0xFF000000;
                          isBold = data['isBold'] as bool? ?? false;
                          isItalic = data['isItalic'] as bool? ?? false;
                          isUnderline = data['isUnderline'] as bool? ?? false;
                        } else {
                          final splitData = textFile.path.split('||');
                          content = splitData[0];
                          filePath = splitData.length > 1 ? splitData[1] : '';
                        }
                      } catch (e) {
                        content = textFile.path;
                      }

                      Navigator.push(context, MaterialPageRoute(builder: (_) => RichTextEditorScreen(
                        title: textFile.name,
                        content: content,
                        filePath: filePath,
                        showFilePath: true,
                        initialFontSize: fontSize,
                        initialFontColor: fontColor,
                        initialIsBold: isBold,
                        initialIsItalic: isItalic,
                        initialIsUnderline: isUnderline,
                        onSave: (newTitle, newContent, newFilePath, size, color, bold, italic, underline) {
                           Provider.of<FileProvider>(context, listen: false).deleteFile(textFile.path, widget.folderName);
                           _saveFile(newTitle, newContent, newFilePath ?? '', size, color, bold, italic, underline);
                        },
                      )));
                    },
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmDelete(textFile),
                      tooltip: "Delete",
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => RichTextEditorScreen(
            title: '',
            content: '',
            showFilePath: true,
            onSave: (title, content, filePath, size, color, bold, italic, underline) {
               _saveFile(title, content, filePath ?? '', size, color, bold, italic, underline);
            },
          )));
        },
        child: Icon(Icons.add),
        tooltip: 'Add Text File',
      ),
    );
  }

  void _confirmDelete(FileModel textFile) {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text("Delete '${textFile.name}'?"),
            content: Text("Are you sure you want to delete this file?"),
            actions: [
              TextButton(
                child: Text("Cancel"),
                onPressed: () => Navigator.of(context).pop(),
              ),
              TextButton(
                child: Text("Delete", style: TextStyle(color: Colors.red)),
                onPressed: () {
                  _deleteText(textFile.path);
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
          },
        );
    }
}
