import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:open_file/open_file.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Models/FileModel.dart';
import '../Providers/FileProvider.dart';

class FolderDocManager extends StatefulWidget {
  final String folderName;

  const FolderDocManager({Key? key, required this.folderName}) : super(key: key);

  @override
  _FolderDocManagerState createState() => _FolderDocManagerState();
}

class _FolderDocManagerState extends State<FolderDocManager> {
  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  void _loadFiles() {
    Provider.of<FileProvider>(context, listen: false).loadFiles(widget.folderName);
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx'],
    );
    if (result != null) {
      File file = File(result.files.single.path!);
      if (_isDocumentFile(file)) {
        _showNameInputDialog(file.path);
      } else {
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
                  Provider.of<FileProvider>(context, listen: false).addFile(
                    FileModel(name: customName, path: filePath, type: 'document'),
                    widget.folderName,
                  );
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
    final result = await OpenFile.open(path);
    if (result.type != ResultType.done) {
      throw 'Could not open file: $path';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text('File Manager - ${widget.folderName}'),
        ),
        body: Consumer<FileProvider>(
          builder: (context, fileProvider, child) {
            final documentFiles = fileProvider.files.where((file) => file.type == 'document').toList();
            return documentFiles.isEmpty
                ? Center(child: SizedBox(height: 300, width: 400, child: SvgPicture.asset('lib/Images/NoFile.svg')))
                : ListView.builder(
              itemCount: documentFiles.length,
              itemBuilder: (context, index) {
                String name = documentFiles[index].name;
                String path = documentFiles[index].path;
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
                                  Provider.of<FileProvider>(context, listen: false).deleteFile(path, widget.folderName);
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
