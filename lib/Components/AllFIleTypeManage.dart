import 'package:open_file/open_file.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as p; // for getting file extension
import 'dart:convert';

class AllFileTypes extends StatefulWidget {
  @override
  _AllFileTypesState createState() => _AllFileTypesState();
}

class _AllFileTypesState extends State<AllFileTypes> {
  List<Map<String, String>> _files = [];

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
      _files.sort((a, b) => b['path']!.compareTo(a['path']!)); // Sort by latest added
    });
  }

  Future<void> _saveFile(String name, String path) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _files.add({"name": name, "path": path});
      prefs.setStringList('files', _files.map((file) => jsonEncode(file)).toList());
      _files.sort((a, b) => b['path']!.compareTo(a['path']!)); // Sort by latest added
    });
  }

  Future<void> _deleteFile(String path) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _files.removeWhere((file) => file["path"] == path);
      prefs.setStringList('files', _files.map((file) => jsonEncode(file)).toList());
    });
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

  Future<void> _refreshFiles() async {
    await _loadFiles();
  }

  IconData _getFileIcon(String extension) {
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'txt':
        return Icons.text_fields;
      case 'link':
        return Icons.link;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      default:
        return Icons.insert_drive_file;
    }
  }

  Color _getFileIconColor(String extension) {
    print('extension $extension');
    switch (extension) {
      case 'pdf':
        return Colors.red;
      case 'txt':
        return Colors.black26;
      case 'link':
        return Colors.deepOrangeAccent;
      case 'doc':
      case 'docx':
        return Colors.blue;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Scaffold(
      appBar: AppBar(
        title: Text(isTablet ? 'All Files Manager' : 'All Files'),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshFiles,
        child: _files.isEmpty
            ? Center(
          child: Text('Data not found, please add files to get access'),
        )
            : ListView.builder(
          itemCount: _files.length,
          itemBuilder: (context, index) {
            String name = _files[index]["name"]!;
            String path = _files[index]["path"]!;
            String extension = p.extension(path).replaceFirst('.', '').toLowerCase();
            return Container(
              margin: EdgeInsets.symmetric(
                horizontal: isTablet ? screenWidth * 0.1 : 10, 
                vertical: 5
              ),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black12),
                borderRadius: BorderRadius.circular(10),
                color: Theme.of(context).cardColor,
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getFileIconColor(extension).withOpacity(0.1),
                  child: Icon(
                    _getFileIcon(extension),
                    color: _getFileIconColor(extension),
                  ),
                ),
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
              ),
            );
          },
        ),
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
      home: AllFileTypes(),
  ));
}
