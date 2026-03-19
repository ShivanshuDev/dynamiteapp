import 'package:flutter/material.dart';

class AddCategory extends StatefulWidget {
  const AddCategory({Key? key}) : super(key: key);

  @override
  _AddCategoryState createState() => _AddCategoryState();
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

class _AddCategoryState extends State<AddCategory> {
  final TextEditingController _categoryNameController = TextEditingController();
  String _selectedCategoryIcon = 'Folder'; // Default selected icon
  String _selectedCategoryColor = 'Red'; // Default selected color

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

  @override
  void dispose() {
    _categoryNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Category'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextFormField(
                controller: _categoryNameController,
                decoration: const InputDecoration(
                  labelText: 'Category Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16.0),
              DropdownButtonFormField<String>(
                value: _selectedCategoryIcon,
                onChanged: (newValue) {
                  setState(() {
                    _selectedCategoryIcon = newValue!;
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
                value: _selectedCategoryColor,
                onChanged: (newValue) {
                  setState(() {
                    _selectedCategoryColor = newValue!;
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
                      onPressed: () {
                        // Handle save button press
                        String categoryName = _categoryNameController.text;
                        Category selectedCategory = _categories.firstWhere(
                                (cat) => cat.name == _selectedCategoryIcon);
                        CategoryColor selectedColor = _categoryColors.firstWhere(
                                (color) => color.name == _selectedCategoryColor);
                        print('Category Name: $categoryName');
                        print('Selected Icon: ${selectedCategory.iconData}');
                        print('Selected Color: ${selectedColor.color}');
                        // Perform save operation or navigate away
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue, // Background color
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                      ),
                      child: const Text('Save', style: TextStyle(fontSize: 20, color: Colors.white70)),
                    ),
                  ),

                  const SizedBox(height: 8.0),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // Handle close button press
                        Navigator.of(context).pop(); // Close the form
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent, // Background color
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                      ),
                      child: const Text('Close', style: TextStyle(fontSize: 20, color: Colors.white70)),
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
    home: AddCategory(),
  ));
}

