import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:open_file/open_file.dart';

class SearchPage extends StatefulWidget {
  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  List<Map<String, dynamic>> _allFiles = [];
  List<Map<String, dynamic>> _filteredFiles = [];
  String _searchQuery = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? storedFiles = prefs.getStringList('files');

    if (storedFiles != null) {
      _allFiles = storedFiles.map((data) {
        var parts = data.split('|');
        return {
          'name': parts[0],
          'path': parts[1],
        };
      }).toList();
    }
  }

  Future<void> _filterFiles() async {
    setState(() {
      _isLoading = true; // Show loader
    });

    // Simulate a delay for loading
    await Future.delayed(Duration(seconds: 1));

    setState(() {
      if (_searchQuery.isEmpty) {
        _filteredFiles = []; // No results if search query is empty
      } else {
        _filteredFiles = _allFiles.where((file) {
          final lowerCaseQuery = _searchQuery.toLowerCase();
          return file['name'].toLowerCase().contains(lowerCaseQuery) ||
              file['path'].toLowerCase().contains(lowerCaseQuery); // Check both name and path
        }).toList();
      }
      _isLoading = false; // Hide loader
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text("Search Files"),
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(60.0),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value; // Update search query
                        });
                      },
                      decoration: InputDecoration(
                        labelText: "Search by file name or path",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: Container(
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        color: Colors.blue, // Background color
                        border: Border.all(color: Colors.grey, width: 1.0), // Border
                        borderRadius: BorderRadius.circular(8.0), // Rounded corners
                      ),
                      child: IconButton(
                        icon: Icon(Icons.search, color: Colors.white), // Icon color
                        onPressed: _filterFiles, // Trigger search
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
        body: _isLoading
            ? Center(child: CircularProgressIndicator()) // Show loader
            : _filteredFiles.isEmpty
            ? Center(child: SizedBox(height: 300, width: 400, child: SvgPicture.asset('lib/Images/noSearch.svg'))) // Show message if no results
            : ListView.builder(
            itemCount: _filteredFiles.length,
            itemBuilder: (context, index) {
              var item = _filteredFiles[index];
              return ListTile(
                contentPadding: EdgeInsets.all(8.0),
                title: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey, width: 1.0),
                    borderRadius: BorderRadius.circular(8.0), // Optional: rounded corners
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(8.0), // Padding inside the border
                    child: Row(
                      children: [
                        Icon(Icons.file_present),
                        SizedBox(width: 8.0), // Space between icon and text
                        Expanded(
                          child: Text(
                            item['name'],
                            style: TextStyle(fontSize: 16.0),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                onTap: () => _openFile(item['path']),
              );
            },
            ),
        );
    }
}
