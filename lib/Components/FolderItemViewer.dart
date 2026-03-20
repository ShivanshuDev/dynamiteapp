import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:open_file/open_file.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../Models/FileModel.dart';
import '../Providers/FileProvider.dart';

class FolderItemViewer extends StatefulWidget {
  final String folderName;
  final String itemType; // 'document', 'audio', 'image', 'link', etc.

  const FolderItemViewer({Key? key, required this.folderName, required this.itemType}) : super(key: key);

  @override
  _FolderItemViewerState createState() => _FolderItemViewerState();
}

class _FolderItemViewerState extends State<FolderItemViewer> {
  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  void _loadFiles() {
    Provider.of<FileProvider>(context, listen: false).loadFiles(widget.folderName);
  }

  Future<void> _handleAddItem() async {
    if (widget.itemType == 'link') {
      _showLinkInputDialog();
    } else {
      List<String> allowedExtensions = [];
      FileType fileType = FileType.custom;
      
      switch (widget.itemType) {
        case 'document':
          allowedExtensions = ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt'];
          break;
        case 'audio':
          fileType = FileType.audio;
          break;
        case 'image':
          fileType = FileType.image;
          break;
        case 'video':
          fileType = FileType.video;
          break;
      }
      
      FilePickerResult? result;
      if (fileType == FileType.custom) {
        result = await FilePicker.platform.pickFiles(
          type: fileType,
          allowedExtensions: allowedExtensions,
        );
      } else {
        result = await FilePicker.platform.pickFiles(type: fileType);
      }

      if (result != null && result.files.single.path != null) {
        File file = File(result.files.single.path!);
        _showNameInputDialog(file.path);
      }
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
            onChanged: (value) => customName = value,
            decoration: InputDecoration(hintText: "File Name"),
          ),
          actions: <Widget>[
            TextButton(
              child: Text("Cancel"),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text("Save"),
              onPressed: () {
                if (customName.isNotEmpty) {
                  Provider.of<FileProvider>(context, listen: false).addFile(
                    FileModel(name: customName, path: filePath, type: widget.itemType),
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

  Future<void> _showLinkInputDialog() async {
    String customName = "";
    String customUrl = "";
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Enter Link Details"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                onChanged: (value) => customName = value,
                decoration: const InputDecoration(hintText: "Link Name"),
              ),
              TextField(
                onChanged: (value) => customUrl = value,
                decoration: const InputDecoration(hintText: "Link URL"),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: const Text("Cancel"),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text("Save"),
              onPressed: () {
                if (customName.isNotEmpty && customUrl.isNotEmpty) {
                  Provider.of<FileProvider>(context, listen: false).addFile(
                    FileModel(name: customName, path: customUrl, type: 'link'),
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

  Future<void> _openItem(String path) async {
    if (widget.itemType == 'link') {
      String url = path;
      if (!url.startsWith('http://') && !url.startsWith('https://')) {
        url = 'http://$url';
      }
      final Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch $url')),
        );
      }
    } else {
      try {
        final result = await OpenFile.open(path);
        if (result.type != ResultType.done) {
          throw 'Could not open file';
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed: File might no longer exist on your device')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String titleType = widget.itemType[0].toUpperCase() + widget.itemType.substring(1);
    
    return Scaffold(
      appBar: AppBar(
        title: Text('$titleType Manager - ${widget.folderName}'),
      ),
      body: Consumer<FileProvider>(
        builder: (context, fileProvider, child) {
          final items = fileProvider.files.where((file) => file.type == widget.itemType).toList();
          return items.isEmpty
              ? Center(child: SizedBox(height: 300, width: 400, child: SvgPicture.asset('lib/Images/NoFile.svg')))
              : ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              String name = items[index].name;
              String path = items[index].path;
              return ListTile(
                title: Text(name),
                subtitle: widget.itemType == 'link' ? Text(path) : null,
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
                onTap: () => _openItem(path),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _handleAddItem,
        child: Icon(Icons.add),
      ),
    );
  }
}
