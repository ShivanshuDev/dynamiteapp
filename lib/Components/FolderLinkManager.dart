import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../Models/FileModel.dart';
import '../Providers/FileProvider.dart';

class FolderLinkManager extends StatefulWidget {
  final String folderName;

  const FolderLinkManager({Key? key, required this.folderName}) : super(key: key);

  @override
  _FolderLinkManagerState createState() => _FolderLinkManagerState();
}

class _FolderLinkManagerState extends State<FolderLinkManager> {
  @override
  void initState() {
    super.initState();
    _loadLinks();
  }

  Future<void> _loadLinks() async {
    await Provider.of<FileProvider>(context, listen: false).loadFiles(widget.folderName);
  }

  Future<void> _saveLink(String name, String url) async {
    Provider.of<FileProvider>(context, listen: false).addFile(
      FileModel(
        name: name,
        path: url,
        type: 'link',
      ),
      widget.folderName,
    );
  }

  Future<void> _deleteLink(String url) async {
    await Provider.of<FileProvider>(context, listen: false).deleteFile(url, widget.folderName);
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
                onChanged: (value) {
                  customName = value;
                },
                decoration: const InputDecoration(hintText: "Link Name"),
              ),
              TextField(
                onChanged: (value) {
                  customUrl = value;
                },
                decoration: const InputDecoration(hintText: "Link URL"),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: const Text("Cancel"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text("Save"),
              onPressed: () {
                if (customName.isNotEmpty && customUrl.isNotEmpty) {
                  _saveLink(customName, customUrl);
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _openLink(String url) async {
    print(' ');
    print(' ');
    print(' ');
    print(' ');
    print(' ');
    print('url $url');
    print(' ');
    print(' ');
    print(' ');
    print(' ');
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'http://$url';
    }
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not launch 1111111167 $url')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Link Manager - ${widget.folderName}'),
      ),
      body: Consumer<FileProvider>(
        builder: (context, fileProvider, child) {
          final linkFiles = fileProvider.files.where((file) => file.type == 'link').toList();
          return linkFiles.isEmpty
              ? Center(
              child: SizedBox(
                  height: 300,
                  width: 400,
                  child: SvgPicture.asset('lib/Images/NoFile.svg')))
              : ListView.builder(
            itemCount: linkFiles.length,
            itemBuilder: (context, index) {
              String name = linkFiles[index].name;
              String url = linkFiles[index].path; // The URL is saved in the path for link files
              return ListTile(
                title: Text(name),
                subtitle: Text(url),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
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
                                _deleteLink(url);
                              },
                              child: const Text('Delete', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
                onTap: (){
                  print('url $url');
                  _openLink(url);},
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showLinkInputDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FileProvider()),
      ],
      child: MaterialApp(
        home: const FolderLinkManager(folderName: 'DefaultFolder'),
      ),
    ),
  );
}

