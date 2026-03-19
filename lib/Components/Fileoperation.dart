// import 'dart:io';
// import 'package:file_picker/file_picker.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:open_file/open_file.dart';
// import '../Services/DatabaseHelper.dart';
//
// class FileManager {
//   Future<void> pickFile() async {
//     FilePickerResult? result = await FilePicker.platform.pickFiles();
//
//     if (result != null) {
//       File file = File(result.files.single.path!);
//       await _saveFilePath(file.path);
//     }
//   }
//
//   Future<void> _saveFilePath(String filePath) async {
//     await DatabaseHelper.instance.insertFile(filePath);
//   }
//
//   Future<List<Map<String, dynamic>>> getSavedFiles() async {
//     return await DatabaseHelper.instance.getFiles();
//   }
//
//   Future<void> deleteFile(int id) async {
//     await DatabaseHelper.instance.deleteFile(id);
//   }
//
//   Future<void> openFile(String filePath) async {
//     await OpenFile.open(filePath);
//   }
//
//   Future<String> _getLocalPath() async {
//     final directory = await getApplicationDocumentsDirectory();
//     return directory.path;
//   }
//
//   Future<File> writeToFile(String fileName, String content) async {
//     final path = await _getLocalPath();
//     final file = File('$path/$fileName');
//     return file.writeAsString(content);
//   }
//
//   Future<String> readFromFile(String fileName) async {
//     try {
//       final path = await _getLocalPath();
//       final file = File('$path/$fileName');
//       return await file.readAsString();
//     } catch (e) {
//       return 'Error reading file: $e';
//     }
//   }
//
//   Future<void> deleteLocalFile(String fileName) async {
//     final path = await _getLocalPath();
//     final file = File('$path/$fileName');
//     if (await file.exists()) {
//       await file.delete();
//     }
//   }
// }
