import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecentlyAdded extends StatefulWidget {
  const RecentlyAdded({super.key});

  @override
  State<RecentlyAdded> createState() => _RecentlyAddedState();
}

class _RecentlyAddedState extends State<RecentlyAdded> {
  List<Map<String, String>> _files = [];
  StreamController<List<Map<String, String>>> _streamController =
  StreamController.broadcast();

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  @override
  void dispose() {
    _streamController.close();
    super.dispose();
  }

  Future<void> _loadFiles() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _files = (prefs.getStringList('files') ?? []).map((e) {
        List<String> parts = e.split('|');
        return {"name": parts[0], "path": parts[1]};
      }).toList();
      _files.sort((a, b) => b['path']!.compareTo(a['path']!)); // Sort by latest added
      if (_files.length > 5) {
        _files = _files.sublist(0, 5); // Keep only the 5 most recent files
      }
    });
    _streamController.add(_files); // Notify listeners of updated files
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

  Color _getColorForFileType(String path) {
    if (path.endsWith('.jpg') || path.endsWith('.png')) {
      return Colors.blue; // Image file
    } else if (path.endsWith('.mp3')) {
      return Colors.purple; // Audio file
    } else if (path.endsWith('.mp4')) {
      return Colors.red; // Video file
    } else {
      return Colors.black; // Default color for other file types
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return SizedBox(
      height: screenHeight * 0.4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent',
                  style: TextStyle(fontSize: screenWidth > 600 ? 22 : 20, fontWeight: FontWeight.bold),
                ),
                // Padding(
                //   padding: const EdgeInsets.only(right: 20.0),
                //   child: GestureDetector(
                //     onTap: () {
                //       print('View All tapped');
                //       // You can navigate to another screen or perform any action here
                //     },
                //     child: const Text(
                //       'View All',
                //       style: TextStyle(
                //         fontSize: 18,
                //         color: Colors.blue, // Optional: Make the text look like a link
                //       ),
                //     ),
                //   ),
                // ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, String>>>(
              stream: _streamController.stream,
              initialData: _files,
              builder: (context, snapshot) {
                List<Map<String, String>> files = snapshot.data ?? [];
                return SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: files.map((file) {
                        String name = file["name"]!;
                        String path = file["path"]!;
                        Color tileColor = _getColorForFileType(path);
                        IconData leadingIcon = Icons.insert_drive_file;

                        if (path.endsWith('.jpg') || path.endsWith('.png')) {
                          leadingIcon = Icons.image;
                        } else if (path.endsWith('.mp3')) {
                          leadingIcon = Icons.music_note;
                        } else if (path.endsWith('.mp4')) {
                          leadingIcon = Icons.videocam;
                        }

                        return Container(
                          margin: EdgeInsets.symmetric(vertical: 5),
                          decoration: BoxDecoration(
                            color: tileColor.withOpacity(0.2),
                            border: Border.all(color: tileColor),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ListTile(
                            leading: Icon(leadingIcon, color: tileColor),
                            title: Text(name),
                            onTap: () {
                              _openFile(path); // Handle tap on the ListTile
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: Scaffold(
      appBar: AppBar(title: Text('Recently Added Files')),
      body: RecentlyAdded(),
    ),
  ));
}

