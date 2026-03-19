import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Models/FileModel.dart';

class FileProvider with ChangeNotifier {
  List<FileModel> _files = [];

  List<FileModel> get files => _files;

  Future<void> loadFiles(String folderName) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print('Loading files for folder: $folderName');

    List<String>? storedFiles = prefs.getStringList('folder_$folderName');
    if (storedFiles != null) {
      print('from if $storedFiles');
      _files = storedFiles.map((data) {
        var parts = data.split('|');
        if (parts.length >= 3) {
          return FileModel(name: parts[0], path: parts[1], type: parts[2]);
        } else {
          return null;
        }
      }).where((file) => file != null).cast<FileModel>().toList();
    } else {
      print('from else');
      _files = [];
    }

    print('Loaded files: $_files');
    notifyListeners();
  }

  Future<void> deleteFile(String path, String folderName) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _files.removeWhere((file) => file.path == path);

    List<String> updatedFiles = _files.map((file) => '${file.name}|${file.path}|${file.type}').toList();
    await prefs.setStringList('folder_$folderName', updatedFiles);

    print('File deleted: $path');
    notifyListeners();
  }

  Future<void> addFile(FileModel file, String folderName) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _files.add(file);

    List<String> updatedFiles = _files.map((f) => '${f.name}|${f.path}|${f.type}').toList();
    await prefs.setStringList('folder_$folderName', updatedFiles);

    notifyListeners();
    }
}
