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
    return SizedBox(
      height: 180,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 15),
            child: Text(
              'Categories',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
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
    return Padding(
      padding: const EdgeInsets.all(8.0),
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
                  height: 80.0,
                  width: 80.0,
                  decoration: BoxDecoration(
                    color: Color.fromRGBO(225, 234, 247, 1),
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  child: Icon(
                    icon,
                    size: 50,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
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

