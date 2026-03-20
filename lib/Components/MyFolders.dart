import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../Pages/AddFolders.dart';
import '../Providers/FileProvider.dart';
import 'FolderContent.dart';

class MyFolders extends StatefulWidget {
  const MyFolders({Key? key}) : super(key: key);

  @override
  State<MyFolders> createState() => _MyFoldersState();
}

class _MyFoldersState extends State<MyFolders> {
  List<Map<String, dynamic>> _folders = [];

  @override
  void initState() {
    super.initState();
    _loadFolders();
  }

  Future<void> _loadFolders() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? folderData = prefs.getStringList('folderData');

    print('folderData $folderData');

    if (folderData != null) {
      setState(() {
        _folders = folderData
            .map((data) {
          if (data.startsWith('{')) {
            return jsonDecode(data);
          } else {
            var parts = data.split('|');
            if (parts.length >= 3) {
              return {
                'name': parts[0],
                'icon': parts[1],
                'color': parts[2],
                'parent': parts.length > 3 ? parts[3] : '',
              };
            }
            return null;
          }
        })
        .where((folder) => folder != null && (folder['parent'] == null || folder['parent'] == ''))
        .cast<Map<String, dynamic>>()
        .toList();
      });
    }
  }

  IconData _getIcon(String iconName) {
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

  Color _getColor(String colorName) {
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

  void _showDeleteDialog(BuildContext context, Map<String, dynamic> folder) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Folder'),
          content: Text('Are you sure you want to delete the folder "${folder['name']}" and all its contents?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                _deleteFolder(folder);
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteFolder(Map<String, dynamic> folder) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? folderData = prefs.getStringList('folderData');

    if (folderData != null) {
      // Find all folders to delete (recursively)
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

      // Delete items for each folder
      for (String folderName in foldersToDelete) {
        await prefs.remove('folder_$folderName');
      }

      _loadFolders(); // Refresh the folder list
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

  Future<int> _getFolderItemCount(String folderName) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? folderItems = prefs.getStringList('folder_$folderName');
    return folderItems?.length ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return SizedBox(
        height: isTablet ? 360 : 300,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'My Folders',
                      style: TextStyle(fontSize: isTablet ? 22 : 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 20.0, top: 10),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AddFolder()),
                    ).then((_) => _loadFolders()); // Reload folders after adding a new one
                  },
                  child: Container(
                    height: 40.0,
                    width: 140.0,
                    decoration: BoxDecoration(
                      color: const Color.fromRGBO(167, 242, 190, 1), // Background color
                      borderRadius: BorderRadius.circular(16.0), // Border radius
                    ),
                    child: Center(
                      child: Text(
                        '+ Add Folder',
                        style: TextStyle(
                          fontSize: isTablet ? 16 : 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black, 
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: _folders.map((folder) {
                        return FutureBuilder<int>(
                          future: _getFolderItemCount(folder['name']),
                          builder: (context, snapshot) {
                            int itemCount = snapshot.data ?? 0;
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => FolderContents(folderName: folder['name']),
                                    ),
                                  );
                                },
                                onLongPress: () {
                                  _showDeleteDialog(context, folder);
                                },
                                child: Container(
                                  height: isTablet ? 220.0 : 180.0,
                                  width: isTablet ? 160.0 : 130.0,
                                  decoration: BoxDecoration(
                                    color: _getColor(folder['color']).withOpacity(0.1), // Background color
                                    borderRadius: BorderRadius.circular(isTablet ? 20.0 : 16.0), // Border radius
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(15.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Icon(_getIcon(folder['icon']), size: isTablet ? 80 : 60, color: _getColor(folder['color'])),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              folder['name'],
                                              style: TextStyle(fontSize: isTablet ? 20 : 16, fontWeight: FontWeight.bold),
                                            ),
                                            Text(
                                              '$itemCount Items',
                                              style: TextStyle(fontSize: isTablet ? 15 : 13, color: Colors.grey[700]),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ),
                ),
              )
            ],
            ),
        );
    }
}
