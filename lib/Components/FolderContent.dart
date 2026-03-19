import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:open_file/open_file.dart';
import 'package:url_launcher/url_launcher.dart';
import '../Providers/FileProvider.dart';
import 'FolderAudioManager.dart';
import 'FolderDocManager.dart';
import 'FolderImageManager.dart';
import 'FolderLinkManager.dart';
import 'FolderTextManager.dart';

class FolderContents extends StatefulWidget {
  final String folderName;

  const FolderContents({Key? key, required this.folderName}) : super(key: key);

  @override
  _FolderContentsState createState() => _FolderContentsState();
}

class _FolderContentsState extends State<FolderContents> {
  late Future<void> _loadContentsFuture;

  @override
  void initState() {
    super.initState();
    _loadContentsFuture = _loadContents();
  }

  Future<void> _loadContents() async {
    try {
      await Provider.of<FileProvider>(context, listen: false)
          .loadFiles(widget.folderName);
    } catch (error) {
      _showSnackBar('Failed to load files: $error');
    }
  }

  Future<void> _openFile(String pathOrContent, String fileType) async {
    if (fileType == 'link') {
      await _openLink(pathOrContent);
    } else if (await File(pathOrContent).exists()) {
      await _openLocalFile(pathOrContent);
    } else {
      _showContentDialog(pathOrContent);
    }
  }

  Future<void> _openLink(String path) async {
    if (!path.startsWith('http://') && !path.startsWith('https://')) {
      path = 'http://$path';
    }

    final Uri uri = Uri.parse(path);
    if (await canLaunchUrl(uri)) {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) _showSnackBar('Could not launch URL: $path');
    } else {
      _showSnackBar('Invalid URL: $path');
    }
  }

  Future<void> _openLocalFile(String path) async {
    try {
      final file = File(path);
      print('Attempting to open file at path: $path');
      if (!await file.exists()) {
        _showSnackBar('File does not exist: $path');
        return;
      }

      final result = await OpenFile.open(path);
      if (result.type != ResultType.done) {
        _showSnackBar('Could not open file: $path (Error: ${result.message})');
      }
    } catch (e) {
      _showSnackBar('Error opening file: $e');
      print('Error: $e');
    }
  }

  Future<void> _deleteFile(String path) async {
    try {
      await Provider.of<FileProvider>(context, listen: false)
          .deleteFile(path, widget.folderName);
      _showSnackBar('File deleted successfully');
    } catch (error) {
      _showSnackBar('Failed to delete file: $error');
    }
  }

  IconData _getFileTypeIcon(String fileType) {
    switch (fileType) {
      case 'document':
        return Icons.description;
      case 'audio':
        return Icons.audiotrack;
      case 'image':
        return Icons.photo;
      case 'link':
        return Icons.link;
      case 'text':
        return Icons.text_snippet;
      default:
        return Icons.insert_drive_file;
    }
  }

  void _showContentDialog(String content) {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('Text Content'),
            content: SingleChildScrollView(
              child: Text(content),
            ),
            actions: <Widget>[
              TextButton(
                child: Text("Close"),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
          },
        );
    }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _showFileTypeSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select File Type'),
          content: SingleChildScrollView(
            child: ListBody(
              children: [
                _buildFileTypeOption(Icons.description, 'Document',
                    FolderDocManager(folderName: widget.folderName)),
                _buildFileTypeOption(Icons.audiotrack, 'Audio',
                    FolderMusicFileManager(folderName: widget.folderName)),
                _buildFileTypeOption(Icons.photo, 'Photo',
                    FolderImageManager(folderName: widget.folderName)),
                _buildFileTypeOption(Icons.link, 'Link',
                    FolderLinkManager(folderName: widget.folderName)),
                _buildFileTypeOption(Icons.text_snippet, 'Text',
                    FolderTextManagement(folderName: widget.folderName)),
              ],
            ),
          ),
        );
      },
    );
  }

  ListTile _buildFileTypeOption(IconData icon, String title, Widget manager) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        Navigator.of(context).pop();
        Navigator.push(context,
            MaterialPageRoute(builder: (context) => manager));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final files = Provider.of<FileProvider>(context).files;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.folderName),
      ),
      body: FutureBuilder<void>(
        future: _loadContentsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return const Center(child: Text('Error loading files'));
          } else if (files.isEmpty) {
            return Center(
              child: SizedBox(
                height: 300,
                width: 400,
                child: SvgPicture.asset('lib/Images/NoFile.svg'),
              ),
            );
          } else {
            return ListView.builder(
              itemCount: files.length,
              itemBuilder: (context, index) {
                var item = files[index];
                return ListTile(
                  leading: Icon(_getFileTypeIcon(item.type)),
                  title: Text(item.name),
                  onTap: () => _openFile(item.path, item.type),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteFile(item.path),
                  ),
                );
              },
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showFileTypeSelectionDialog,
        child: const Icon(Icons.add),
        tooltip: 'Add File',
      ),
    );
  }
}

void main() {
  runApp(
      ChangeNotifierProvider(
          create: (context) => FileProvider(),
          child: MaterialApp(
            home: FolderContents(folderName: 'My Folder'),
          ),
          ),
      );
}
