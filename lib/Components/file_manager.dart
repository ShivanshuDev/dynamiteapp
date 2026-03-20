import 'package:flutter_svg/svg.dart';
import 'package:open_file/open_file.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';

class FileManager extends StatefulWidget {
  @override
  _FileManagerState createState() => _FileManagerState();
}

class _FileManagerState extends State<FileManager> {
  List<Map<String, String>> _files = [];
  List<Map<String, String>> _documentFiles = [];

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _files = (prefs.getStringList('files') ?? []).map((e) {
        List<String> parts = e.split('|');
        return {"name": parts[0], "path": parts[1]};
      }).toList();
      _documentFiles = _files.where((file) => _isDocumentFile(File(file["path"]!))).toList();
    });
  }

  Future<void> _saveFile(String name, String path) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _files.add({"name": name, "path": path});
      prefs.setStringList('files', _files.map((file) => '${file["name"]}|${file["path"]}').toList());
      _documentFiles = _files.where((file) => _isDocumentFile(File(file["path"]!))).toList();
    });
  }

  Future<void> _deleteFile(String path) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _files.removeWhere((file) => file["path"] == path);
      prefs.setStringList('files', _files.map((file) => '${file["name"]}|${file["path"]}').toList());
      _documentFiles = _files.where((file) => _isDocumentFile(File(file["path"]!))).toList();
    });
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx'], // Specify allowed file extensions
    );
    if (result != null) {
      File file = File(result.files.single.path!);
      if (_isDocumentFile(file)) {
        _showNameInputDialog(file.path);
      } else {
        // Notify user that selected file is not supported
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Selected file is not a supported document format')),
        );
      }
    }
  }

  bool _isDocumentFile(File file) {
    String extension = file.path.split('.').last.toLowerCase();
    return ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx'].contains(extension);
  }

  Future<void> _showNameInputDialog(String filePath) async {
    String customName = "";
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Enter File Name"),
          content: TextField(
            onChanged: (value) {
              customName = value;
            },
            decoration: InputDecoration(hintText: "File Name"),
          ),
          actions: <Widget>[
            TextButton(
              child: Text("Cancel"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text("Save"),
              onPressed: () {
                if (customName.isNotEmpty) {
                  _saveFile(customName, filePath);
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _openFile(String path) async {
    try {
      final result = await OpenFile.open(path);
      if (result.type != ResultType.done) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not open file: $path')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: File may no longer exist')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('File Manager'),
      ),
      body: _documentFiles.isEmpty
          ? Center(
        child: Column(
          children: [
            SizedBox(height: 300, width: 400, child: SvgPicture.asset('lib/Images/NoFile.svg'))
          ],
        ),
      )
          : ListView.builder(
        itemCount: _documentFiles.length,
        itemBuilder: (context, index) {
          String name = _documentFiles[index]["name"]!;
          String path = _documentFiles[index]["path"]!;
          return ListTile(
            title: Text(name),
            trailing: IconButton(
              icon: Icon(Icons.delete),
              onPressed: () => _deleteFile(path),
            ),
            onTap: () => _openFile(path),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _pickFile,
        child: Icon(Icons.add),
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: FileManager(),
  ));
}

