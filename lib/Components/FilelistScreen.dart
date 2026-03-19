// import 'package:flutter/material.dart';
// import 'Fileoperation.dart';
//
// class FileListScreen extends StatefulWidget {
//   @override
//   _FileListScreenState createState() => _FileListScreenState();
// }
//
// class _FileListScreenState extends State<FileListScreen> {
//   final FileManager _fileManager = FileManager();
//
//   @override
//   void initState() {
//     super.initState();
//     _loadFiles();
//   }
//
//   List<Map<String, dynamic>> _files = [];
//
//   Future<void> _loadFiles() async {
//     final files = await _fileManager.getSavedFiles();
//     setState(() {
//       _files = files;
//     });
//   }
//
//   Future<void> _deleteFile(int id) async {
//     await _fileManager.deleteFile(id);
//     _loadFiles();
//   }
//
//   Future<void> _openFile(String filePath) async {
//     await _fileManager.openFile(filePath);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('File Manager'),
//         actions: [
//           IconButton(
//             icon: Icon(Icons.add),
//             onPressed: () async {
//               await _fileManager.pickFile();
//               _loadFiles();
//             },
//           ),
//         ],
//       ),
//       body: ListView.builder(
//         itemCount: _files.length,
//         itemBuilder: (context, index) {
//           final file = _files[index];
//           return ListTile(
//             title: Text(file['filePath']),
//             trailing: IconButton(
//               icon: Icon(Icons.delete),
//               onPressed: () => _deleteFile(file['id']),
//             ),
//             onTap: () => _openFile(file['filePath']),
//           );
//         },
//       ),
//     );
//   }
// }
//
// void main() {
//   runApp(MaterialApp(
//     home: FileListScreen(),
//   ));
// }
