import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'AllFIleTypeManage.dart';
import 'ImageFileManager.dart';
import 'LinkManager.dart';
import 'Music_file_manager.dart';
import 'TextManagement.dart';
import 'file_manager.dart';

class Categories extends StatefulWidget {
  const Categories({super.key});

  @override
  State<Categories> createState() => _CategoriesState();
}

class _CategoriesState extends State<Categories> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return SizedBox(
      height: screenWidth > 600 ? 240 : 200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 15),
            child: Text(
              'Categories',
              style: TextStyle(fontSize: screenWidth > 600 ? 22 : 20, fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildCategoryItem(
                    context,
                    icon: Icons.ac_unit,
                    color: Colors.amber,
                    label: 'All Files',
                    destination: AllFileTypes(),
                  ),
                  _buildCategoryItem(
                    context,
                    icon: Icons.music_note,
                    color: Colors.deepOrange,
                    label: 'Music',
                    destination: MusicFileManager(),
                  ),
                  _buildCategoryItem(
                    context,
                    icon: Icons.file_copy_sharp,
                    color: Colors.purple,
                    label: 'Docs',
                    destination: FileManager(),
                  ),
                  _buildCategoryItem(
                    context,
                    icon: Icons.image,
                    color: Colors.blue,
                    label: 'Image',
                    destination: ImageFileManager(),
                  ),
                  _buildCategoryItem(
                    context,
                    icon: Icons.link,
                    color: Colors.grey,
                    label: 'Links',
                    destination: LinkManager(),
                  ),
                  _buildCategoryItem(
                    context,
                    icon: Icons.text_fields,
                    color: Colors.brown,
                    label: 'Text',
                    destination: TextManagement(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(BuildContext context,
      {required IconData icon,
        required Color color,
        required String label,
        required Widget destination}) {
    final screenWidth = MediaQuery.of(context).size.width;
    final itemSize = screenWidth > 600 ? 100.0 : 80.0;
    final iconSize = screenWidth > 600 ? 60.0 : 50.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => destination),
              );
            },
            child: Column(
              children: [
                Container(
                  height: itemSize,
                  width: itemSize,
                  decoration: BoxDecoration(
                    color: const Color.fromRGBO(225, 234, 247, 1),
                    borderRadius: BorderRadius.circular(screenWidth > 600 ? 20.0 : 16.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    icon,
                    size: iconSize,
                    color: color,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: screenWidth > 600 ? 15 : 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: Categories(),
  ));
}

