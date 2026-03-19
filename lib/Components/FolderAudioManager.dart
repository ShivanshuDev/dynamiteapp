import 'package:flutter_svg/svg.dart';
import 'package:open_file/open_file.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../Models/FileModel.dart';
import '../Providers/FileProvider.dart';

class FolderMusicFileManager extends StatefulWidget {
  final String folderName;

  const FolderMusicFileManager({Key? key, required this.folderName}) : super(key: key);

  @override
  _FolderMusicFileManagerState createState() => _FolderMusicFileManagerState();
}

class _FolderMusicFileManagerState extends State<FolderMusicFileManager> {
  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    await Provider.of<FileProvider>(context, listen: false).loadFiles(widget.folderName);
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'aac', 'flac'], // Only allow audio file types
    );
    if (result != null) {
      File file = File(result.files.single.path!);
      if (_isAudioFile(file)) {
        _showNameInputDialog(file.path);
      } else {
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
                  Provider.of<FileProvider>(context, listen: false).addFile(
                    FileModel(name: customName, path: filePath, type: 'audio'),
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open file: $path')),
      );
    }
  }

  Future<void> _deleteFile(String path) async {
    await Provider.of<FileProvider>(context, listen: false).deleteFile(path, widget.folderName);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('File deleted successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text('Music File Manager - ${widget.folderName}'),
        ),
        body: Consumer<FileProvider>(
          builder: (context, fileProvider, child) {
            final audioFiles = fileProvider.files.where((file) => file.type == 'audio').toList();
            return audioFiles.isEmpty
                ? Center(
                child: SizedBox(height: 300, width: 400, child: SvgPicture.asset('lib/Images/NoFile.svg'))
            )
                : ListView.builder(
              itemCount: audioFiles.length,
              itemBuilder: (context, index) {
                String name = audioFiles[index].name;
                String path = audioFiles[index].path;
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
