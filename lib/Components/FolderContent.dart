import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:open_file/open_file.dart';
import 'package:file_picker/file_picker.dart';
import 'RichTextEditorScreen.dart';
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Models/FileModel.dart';
import '../Providers/FileProvider.dart';
import '../Pages/AddFolders.dart';
import 'FolderItemViewer.dart';
import 'FolderTextManager.dart';

class FolderContents extends StatefulWidget {
  final String folderName;

  const FolderContents({Key? key, required this.folderName}) : super(key: key);

  @override
  _FolderContentsState createState() => _FolderContentsState();
}

class _FolderContentsState extends State<FolderContents> {
  late Future<void> _loadContentsFuture;
  List<Map<String, dynamic>> _subFolders = [];

  @override
  void initState() {
    super.initState();
    _loadContentsFuture = _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await Future.wait([
      _loadContents(),
      _loadSubFolders(),
    ]);
  }

  Future<void> _loadSubFolders() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? folderData = prefs.getStringList('folderData');

    if (folderData != null) {
      setState(() {
        _subFolders = folderData
            .map((data) {
          if (data.startsWith('{')) {
            var map = jsonDecode(data);
            if (map['parent'] == widget.folderName) {
              return map;
            }
            return null;
          } else {
            var parts = data.split('|');
            if (parts.length >= 4 && parts[3] == widget.folderName) {
              return {
                'name': parts[0],
                'icon': parts[1],
                'color': parts[2],
                'parent': parts[3],
              };
            }
            return null;
          }
        })
        .where((folder) => folder != null)
        .cast<Map<String, dynamic>>()
        .toList();
      });
    }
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
    } else if (fileType == 'text') {
      _openTextFile(pathOrContent);
    } else if (await File(pathOrContent).exists()) {
      await _openLocalFile(pathOrContent);
    } else {
      _showContentDialog(pathOrContent);
    }
  }

  void _openTextFile(String path) {
    String content = '';
    String filePath = '';
    double fontSize = 16.0;
    int fontColor = 0xFF000000;
    bool isBold = false;
    bool isItalic = false;
    bool isUnderline = false;

    try {
      if (path.startsWith('{')) {
        final data = jsonDecode(path);
        content = data['content'] ?? '';
        filePath = data['filePath'] ?? '';
        fontSize = (data['fontSize'] as num?)?.toDouble() ?? 16.0;
        fontColor = data['fontColor'] as int? ?? 0xFF000000;
        isBold = data['isBold'] as bool? ?? false;
        isItalic = data['isItalic'] as bool? ?? false;
        isUnderline = data['isUnderline'] as bool? ?? false;
      } else {
        final splitData = path.split('||');
        content = splitData[0];
        filePath = splitData.length > 1 ? splitData[1] : '';
      }
    } catch (e) {
      content = path;
    }

    Navigator.push(context, MaterialPageRoute(builder: (_) => RichTextEditorScreen(
      title: 'View Text', // Ideally pass the actual file name
      content: content,
      filePath: filePath,
      showFilePath: true,
      initialFontSize: fontSize,
      initialFontColor: fontColor,
      initialIsBold: isBold,
      initialIsItalic: isItalic,
      initialIsUnderline: isUnderline,
      onSave: (newTitle, newContent, newFilePath, size, color, bold, italic, underline) {
        // Find the file model with this path and update it
        final fileProvider = Provider.of<FileProvider>(context, listen: false);
        final fileModel = fileProvider.files.firstWhere((f) => f.path == path);
        
        fileProvider.deleteFile(path, widget.folderName);
        
        final metadata = {
          'content': newContent,
          'filePath': newFilePath ?? '',
          'fontSize': size,
          'fontColor': color,
          'isBold': bold,
          'isItalic': italic,
          'isUnderline': underline,
        };
        
        fileProvider.addFile(
          FileModel(name: newTitle, path: jsonEncode(metadata), type: 'text'),
          widget.folderName,
        );
      },
    )));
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
      case 'folder':
        return Icons.folder;
      default:
        return Icons.insert_drive_file;
    }
  }

  IconData _getFolderIcon(String iconName) {
    switch (iconName) {
      case 'Folder':
        return Icons.folder;
      case 'Image':
        return Icons.image;
      case 'Video':
        return Icons.video_library;
      case 'Audio':
        return Icons.audiotrack;
      default:
        return Icons.folder;
    }
  }

  Color _getFolderColor(String colorName) {
    switch (colorName) {
      case 'Red':
        return Colors.red;
      case 'Blue':
        return Colors.blue;
      case 'Green':
        return Colors.green;
      case 'Orange':
        return Colors.orange;
      default:
        return Colors.grey;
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

  void _confirmDelete(String itemName, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content: Text('Are you sure you want to delete "$itemName"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onConfirm();
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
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
          title: const Text('Select Item Type'),
          content: SingleChildScrollView(
            child: ListBody(
              children: [
                _buildFileTypeOption(Icons.folder_open, 'Add Folder', 
                  null, isFolder: true),
                _buildFileTypeOption(Icons.description, 'Document',
                    FolderItemViewer(folderName: widget.folderName, itemType: 'document')),
                _buildFileTypeOption(Icons.audiotrack, 'Audio',
                    FolderItemViewer(folderName: widget.folderName, itemType: 'audio')),
                _buildFileTypeOption(Icons.photo, 'Photo',
                    FolderItemViewer(folderName: widget.folderName, itemType: 'image')),
                _buildFileTypeOption(Icons.link, 'Link',
                    FolderItemViewer(folderName: widget.folderName, itemType: 'link')),
                _buildFileTypeOption(Icons.text_snippet, 'Text',
                    FolderTextManagement(folderName: widget.folderName)),
              ],
            ),
          ),
        );
      },
    );
  }

  ListTile _buildFileTypeOption(IconData icon, String title, Widget? manager, {bool isFolder = false}) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        Navigator.of(context).pop();
        if (isFolder) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddFolder(parentName: widget.folderName)),
          ).then((_) => _loadSubFolders());
        } else if (manager != null) {
          Navigator.push(context,
              MaterialPageRoute(builder: (context) => manager));
        }
      },
    );
  }

  Future<void> _deleteSubFolder(Map<String, dynamic> folder) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? folderData = prefs.getStringList('folderData');

    if (folderData != null) {
      // Recursive delete logic (same as in MyFolders)
      List<String> foldersToDelete = [folder['name']];
      _findChildFolders(folder['name'], folderData, foldersToDelete);

      // Remove from folderData
      folderData.removeWhere((data) {
        String name;
        if (data.startsWith('{')) {
          name = jsonDecode(data)['name'];
        } else {
          name = data.split('|')[0];
        }
        return foldersToDelete.contains(name);
      });

      await prefs.setStringList('folderData', folderData);

      for (String name in foldersToDelete) {
        await prefs.remove('folder_$name');
      }

      _loadSubFolders();
      _showSnackBar('Folder deleted successfully');
    }
  }

  void _findChildFolders(String parentName, List<String> folderData, List<String> toDelete) {
    for (String data in folderData) {
      String childName = "";
      String parentRef = "";
      if (data.startsWith('{')) {
        var map = jsonDecode(data);
        childName = map['name'] ?? '';
        parentRef = map['parent'] ?? '';
      } else {
        var parts = data.split('|');
        if (parts.length > 3) {
          childName = parts[0];
          parentRef = parts[3];
        }
      }

      if (parentRef == parentName) {
        if (!toDelete.contains(childName) && childName.isNotEmpty) {
          toDelete.add(childName);
          _findChildFolders(childName, folderData, toDelete);
        }
      }
    }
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
            return const Center(child: Text('Error loading contents'));
          } else if (files.isEmpty && _subFolders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   SizedBox(
                    height: 200,
                    width: 300,
                    child: SvgPicture.asset('lib/Images/NoFile.svg'),
                  ),
                  const Text('No items yet'),
                ],
              ),
            );
          } else {
            return ListView(
              children: [
                if (_subFolders.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('Folders', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  ..._subFolders.map((folder) => ListTile(
                    leading: Icon(_getFolderIcon(folder['icon']), color: _getFolderColor(folder['color'])),
                    title: Text(folder['name']),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => FolderContents(folderName: folder['name'])),
                      ).then((_) => _loadSubFolders());
                    },
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmDelete(
                        folder['name'],
                        () => _deleteSubFolder(folder),
                      ),
                    ),
                  )),
                ],
                if (files.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('Files', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  ...files.map((item) => ListTile(
                    leading: Icon(_getFileTypeIcon(item.type)),
                    title: Text(item.name),
                    onTap: () => _openFile(item.path, item.type),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmDelete(
                        item.name,
                        () => _deleteFile(item.path),
                      ),
                    ),
                  )),
                ],
              ],
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showFileTypeSelectionDialog,
        child: const Icon(Icons.add),
        tooltip: 'Add Item',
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
