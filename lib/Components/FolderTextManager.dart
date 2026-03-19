
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Models/FileModel.dart';
import '../Providers/FileProvider.dart';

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

  Future<void> _saveText(String name) async {
    final content = _textController.text;
    final filePath = _filePathController.text;
    final combinedData = [content, filePath];

    Provider.of<FileProvider>(context, listen: false).addFile(
      FileModel(
        name: name,
        path: combinedData.join('||'), // Store content and path as a single string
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

  Future<void> _showTextInputDialog({FileModel? textFile}) async {
    String name = textFile?.name ?? '';
    String content = '';
    String filePath = '';

    if (textFile != null) {
      final splitData = textFile.path.split('||');
      content = splitData[0];
      filePath = splitData.length > 1 ? splitData[1] : '';
      _textController.text = content;
      _filePathController.text = filePath;
    } else {
      _textController.clear();
      _filePathController.clear();
    }

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(textFile == null ? "Create New Text File" : "Edit Text File"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: TextEditingController(text: name),
                  decoration: InputDecoration(
                    labelText: "File Name",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    name = value;
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _filePathController,
                  decoration: InputDecoration(
                    labelText: "File Path (Optional)",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                  child: Column(
                    children: [
                      _buildFormattingToolbar(),
                      Divider(),
                      _buildTextEditor(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text("Cancel", style: TextStyle(color: Colors.red)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text("Save"),
              onPressed: () {
                if (name.trim().isNotEmpty && _textController.text.trim().isNotEmpty) {
                  _saveText(name.trim());
                  Navigator.of(context).pop();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("File name and content cannot be empty.")),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildFormattingToolbar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: Icon(
            Icons.format_bold,
            color: _isBold ? Colors.blue : Colors.black,
          ),
          onPressed: _toggleBold,
          tooltip: "Bold",
        ),
        IconButton(
          icon: Icon(
            Icons.format_italic,
            color: _isItalic ? Colors.blue : Colors.black,
          ),
          onPressed: _toggleItalic,
          tooltip: "Italic",
        ),
        IconButton(
          icon: Icon(
            Icons.format_underline,
            color: _isUnderlined ? Colors.blue : Colors.black,
          ),
          onPressed: _toggleUnderline,
          tooltip: "Underline",
        ),
        IconButton(
          icon: Icon(Icons.format_list_bulleted),
          onPressed: _insertBullet,
          tooltip: "Bullet List",
        ),
        IconButton(
          icon: Icon(Icons.format_list_numbered),
          onPressed: _insertNumberedList,
          tooltip: "Numbered List",
        ),
        IconButton(
          icon: Icon(Icons.check_box),
          onPressed: _insertChecklist,
          tooltip: "Checklist",
        ),
      ],
    );
  }

  Widget _buildTextEditor() {
    return Container(
      height: 300, // Adjust height as needed
      padding: EdgeInsets.symmetric(horizontal: 8.0),
      child: SingleChildScrollView(
        child: TextField(
          controller: _textController,
          maxLines: null,
          decoration: InputDecoration(
            hintText: "Enter your text here...",
            border: InputBorder.none,
          ),
          style: _getCurrentTextStyle(),
        ),
      ),
    );
  }

  Future<void> _showContentDialog(String title, String combinedData) async {
    final splitData = combinedData.split('||');
    final content = splitData[0];
    final filePath = splitData.length > 1 ? splitData[1] : '';

    print('content: $content, filePath: $filePath');

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  content,
                  style: TextStyle(fontSize: 16),
                ),
                if (filePath.isNotEmpty) ...[
                  SizedBox(height: 20),
                  Text("File Path:"),
                  Text(
                    filePath,
                    style: TextStyle(color: Colors.blue),
                  ),
                ]
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text("Close"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text("Edit"),
              onPressed: () {
                Navigator.of(context).pop();
                _showTextInputDialog(
                  textFile: FileModel(name: title, path: combinedData, type: 'text'),
                );
              },
            ),
          ],
        );
      },
    );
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
                      _showContentDialog(textFile.name, textFile.path);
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
        onPressed: () => _showTextInputDialog(),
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
