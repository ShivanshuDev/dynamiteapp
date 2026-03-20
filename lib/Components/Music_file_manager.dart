import 'package:flutter_svg/svg.dart';
import 'package:open_file/open_file.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert';

class MusicFileManager extends StatefulWidget {
  @override
  _MusicFileManagerState createState() => _MusicFileManagerState();
}

class _MusicFileManagerState extends State<MusicFileManager> {
  List<Map<String, String>> _files = [];
  List<Map<String, String>> _audioFiles = [];

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _files = (prefs.getStringList('files') ?? []).map((e) {
        if (e.startsWith('{')) {
          var map = jsonDecode(e);
          return {"name": map['name'].toString(), "path": map['path'].toString()};
        } else {
          List<String> parts = e.split('|');
          return {"name": parts[0], "path": parts[1]};
        }
      }).toList();
      _audioFiles = _files.where((file) => _isAudioFile(File(file["path"]!))).toList();
    });
  }

  Future<void> _saveFile(String name, String path) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _files.add({"name": name, "path": path});
      prefs.setStringList('files', _files.map((file) => jsonEncode(file)).toList());
      _audioFiles = _files.where((file) => _isAudioFile(File(file["path"]!))).toList();
    });
  }

  Future<void> _deleteFile(String path) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _files.removeWhere((file) => file["path"] == path);
      prefs.setStringList('files', _files.map((file) => jsonEncode(file)).toList());
      _audioFiles = _files.where((file) => _isAudioFile(File(file["path"]!))).toList();
    });
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'aac', 'flac'], // Only allow audio file types
    );
    if (result != null) {
      // Filter out non-audio files that might have been mistakenly selected
      File file = File(result.files.single.path!);
      if (_isAudioFile(file)) {
        _showNameInputDialog(file.path);
      } else {
        // Notify user that selected file is not supported
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Selected file is not a supported audio format')),
        );
      }
    }
  }

  bool _isAudioFile(File file) {
    String extension = file.path.split('.').last.toLowerCase();
    return ['mp3', 'wav', 'aac', 'flac'].contains(extension);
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
        title: Text('Music File Manager'),
      ),
      body: _audioFiles.isEmpty
          ? Center(
        child: SizedBox(height: 300, width: 400, child: SvgPicture.asset('lib/Images/NoFile.svg'))
      )
          : ListView.builder(
        itemCount: _audioFiles.length,
        itemBuilder: (context, index) {
          String name = _audioFiles[index]["name"]!;
          String path = _audioFiles[index]["path"]!;
          return ListTile(
            title: Text(name),
            trailing: IconButton(
              icon: Icon(Icons.delete),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: const Text('Confirm Delete'),
                      content: const Text('Are you sure you want to delete this item?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            _deleteFile(path);
                          },
                          child: const Text('Delete', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    );
                  },
                );
              },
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
    home: MusicFileManager(),
  ));
}

