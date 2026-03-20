import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class AddFolder extends StatefulWidget {
  final String? parentName;
  const AddFolder({Key? key, this.parentName}) : super(key: key);

  @override
  _AddFolderState createState() => _AddFolderState();
}

class Category {
  final String name;
  final IconData iconData;

  Category(this.name, this.iconData);
}

class CategoryColor {
  final String name;
  final Color color;

  CategoryColor(this.name, this.color);
}

class _AddFolderState extends State<AddFolder> {
  final TextEditingController _folderNameController = TextEditingController();
  String _selectedFolderIcon = 'Folder'; // Default selected icon
  String _selectedFolderColor = 'Red'; // Default selected color

  final List<Category> _categories = [
    Category('Folder', Icons.folder),
    Category('Image', Icons.image),
    Category('Video', Icons.video_library),
    Category('Audio', Icons.audiotrack),
  ];

  final List<CategoryColor> _categoryColors = [
    CategoryColor('Red', Colors.red),
    CategoryColor('Blue', Colors.blue),
    CategoryColor('Green', Colors.green),
    CategoryColor('Orange', Colors.orange),
  ];

  Future<void> _saveFolder() async {
    String categoryName = _folderNameController.text;

    if (categoryName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Folder name cannot be empty!'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    Category selectedCategory = _categories.firstWhere((cat) => cat.name == _selectedFolderIcon);
    CategoryColor selectedColor = _categoryColors.firstWhere((color) => color.name == _selectedFolderColor);

    // Example of saving to SharedPreferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? folderData = prefs.getStringList('folderData');
    if (folderData == null) {
      folderData = [];
    }
    
    // Save as JSON string
    Map<String, dynamic> folderMap = {
      'name': categoryName,
      'icon': selectedCategory.name,
      'color': selectedColor.name,
      'parent': widget.parentName ?? '',
    };
    folderData.add(jsonEncode(folderMap));
    await prefs.setStringList('folderData', folderData);

    // Optionally, show a snackbar or dialog to indicate success
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Folder saved successfully!'),
        duration: Duration(seconds: 2),
      ),
    );

    // Navigate back to previous screen
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _folderNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add folder for category'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextFormField(
                controller: _folderNameController,
                decoration: const InputDecoration(
                  labelText: 'Folder Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16.0),
              DropdownButtonFormField<String>(
                value: _selectedFolderIcon,
                onChanged: (newValue) {
                  setState(() {
                    _selectedFolderIcon = newValue!;
                  });
                },
                items: _categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category.name,
                    child: Row(
                      children: [
                        Icon(category.iconData),
                        const SizedBox(width: 8.0),
                        Text(category.name),
                      ],
                    ),
                  );
                }).toList(),
                decoration: const InputDecoration(
                  labelText: 'Category Icon',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16.0),
              DropdownButtonFormField<String>(
                value: _selectedFolderColor,
                onChanged: (newValue) {
                  setState(() {
                    _selectedFolderColor = newValue!;
                  });
                },
                items: _categoryColors.map((categoryColor) {
                  return DropdownMenuItem<String>(
                    value: categoryColor.name,
                    child: Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          color: categoryColor.color,
                        ),
                        const SizedBox(width: 8.0),
                        Text(categoryColor.name),
                      ],
                    ),
                  );
                }).toList(),
                decoration: const InputDecoration(
                  labelText: 'Category Color',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16.0),
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveFolder,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                      ),
                      child: const Text(
                        'Save',
                        style: TextStyle(fontSize: 20, color: Colors.white70),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Close the form
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                      ),
                      child: const Text(
                        'Close',
                        style: TextStyle(fontSize: 20, color: Colors.white70),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() {
  runApp(const MaterialApp(
    home: AddFolder(),
  ));
}

