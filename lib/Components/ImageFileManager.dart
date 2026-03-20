import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_file/open_file.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'dart:convert'; // Added for jsonDecode/jsonEncode

class ImageFileManager extends StatefulWidget {
  @override
  _ImageFileManagerState createState() => _ImageFileManagerState();
}

class _ImageFileManagerState extends State<ImageFileManager> {
  List<Map<String, String>> _files = [];
  List<Map<String, String>> _imageFiles = [];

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
      _imageFiles = _files.where((file) => _isImageFile(File(file["path"]!))).toList();
    });
  }

  Future<void> _saveFile(String name, String path) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _files.add({"name": name, "path": path});
      prefs.setStringList('files', _files.map((file) => jsonEncode(file)).toList());
      _imageFiles = _files.where((file) => _isImageFile(File(file["path"]!))).toList();
    });
  }

  Future<void> _deleteFile(String path) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _files.removeWhere((file) => file["path"] == path);
      prefs.setStringList('files', _files.map((file) => jsonEncode(file)).toList());
      _imageFiles = _files.where((file) => _isImageFile(File(file["path"]!))).toList();
    });
  }

  Future<void> _pickAndProcessImage() async {
    final ImagePicker _picker = ImagePicker();
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      File file = File(image.path);
      if (_isImageFile(file)) {
        await _updateMediaStore(file);
        _showNameInputDialog(file.path);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Selected file is not a supported image format')),
        );
      }
    }
  }

  bool _isImageFile(File file) {
    String extension = file.path.split('.').last.toLowerCase();
    return ['jpg', 'jpeg', 'png', 'gif'].contains(extension);
  }

  Future<void> _updateMediaStore(File file) async {
    if (await Permission.storage.request().isGranted) {
      await ImageGallerySaver.saveFile(file.path);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Image updated in gallery')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Permission to write to external storage is required')),
      );
    }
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
        title: Text('Image File Manager'),
      ),
      body: _imageFiles.isEmpty
          ? Center(
        child: SizedBox(
          height: 300,
          width: 400,
          child: SvgPicture.asset('lib/Images/NoFile.svg'),
        ),
      )
          : ListView.builder(
        itemCount: _imageFiles.length,
        itemBuilder: (context, index) {
          String name = _imageFiles[index]["name"]!;
          String path = _imageFiles[index]["path"]!;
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
        onPressed: _pickAndProcessImage,
        child: Icon(Icons.add),
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
      home: ImageFileManager(),
  ));
}
