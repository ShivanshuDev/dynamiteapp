import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'RichTextEditorScreen.dart';

class TextManagement extends StatefulWidget {
  @override
  _TextManagementState createState() => _TextManagementState();
}

class _TextManagementState extends State<TextManagement> {
  List<Map<String, dynamic>> _texts = [];

  @override
  void initState() {
    super.initState();
    _loadTexts();
  }

  Future<void> _loadTexts() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      final List<String> textFiles = prefs.getStringList('textFiles') ?? [];
      setState(() {
        _texts = textFiles.map((e) {
          try {
            if (e.startsWith('{')) {
              var map = jsonDecode(e);
              return {
                "name": map['name']?.toString() ?? 'Unnamed',
                "content": map['content']?.toString() ?? '',
                "fontSize": (map['fontSize'] as num?)?.toDouble() ?? 14.0,
                "fontColor": map['fontColor'] as int? ?? 0xFF000000,
                "isBold": map['isBold'] as bool? ?? false,
                "isItalic": map['isItalic'] as bool? ?? false,
                "isUnderline": map['isUnderline'] as bool? ?? false,
                "path": map['path']?.toString() ?? '',
              };
            } else {
              List<String> parts = e.split('|');
              return {
                "name": parts.isNotEmpty ? parts[0] : 'Unnamed',
                "content": parts.length > 1 ? parts[1] : '',
                "fontSize": 14.0,
                "fontColor": 0xFF000000,
                "isBold": false,
                "isItalic": false,
                "isUnderline": false,
                "path": parts.isNotEmpty ? '${parts[0]}.txt' : '',
              };
            }
          } catch (e) {
            return {
              "name": 'Error Loading',
              "content": 'Error decoding JSON',
              "fontSize": 14.0,
              "fontColor": 0xFF000000,
              "isBold": false,
              "isItalic": false,
              "isUnderline": false,
              "path": '',
            };
          }
        }).toList();
      });
    } catch (e) {
      print('Error loading texts: $e');
    }
  }

  Future<void> _saveText(String name, String content, double fontSize, int fontColor, bool isBold, bool isItalic, bool isUnderline) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String path = '$name.txt';
    final newItem = {
      "name": name,
      "content": content,
      "fontSize": fontSize,
      "fontColor": fontColor,
      "isBold": isBold,
      "isItalic": isItalic,
      "isUnderline": isUnderline,
      "path": path,
    };
    
    setState(() {
      _texts = List.from(_texts)..add(newItem);
    });
    
    await prefs.setStringList('textFiles', _texts.map((text) => jsonEncode(text)).toList());
  }

  Future<void> _deleteText(int index) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _texts.removeAt(index);
      prefs.setStringList('textFiles', _texts.map((text) => jsonEncode(text)).toList());
    });
  }

  Future<void> _editText(int index, String name, String content, double fontSize, int fontColor, bool isBold, bool isItalic, bool isUnderline) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String path = '$name.txt';
    setState(() {
      _texts[index] = {
        "name": name,
        "content": content,
        "fontSize": fontSize,
        "fontColor": fontColor,
        "isBold": isBold,
        "isItalic": isItalic,
        "isUnderline": isUnderline,
        "path": path,
      };
      prefs.setStringList('textFiles', _texts.map((text) => jsonEncode(text)).toList());
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Text Management'),
      ),
      body: _texts.isEmpty
          ? Center(
          child: SizedBox(height: 300, width: 400, child: SvgPicture.asset('lib/Images/NoFile.svg')))
          : ListView.builder(
        itemCount: _texts.length,
        itemBuilder: (context, index) {
          Map<String, dynamic> textData = _texts[index];
          return ListTile(
            title: Text(
              textData["name"], // Display the name
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: (textData["fontSize"] as double).clamp(12.0, 24.0),
                color: Color(textData["fontColor"] ?? 0xFF000000),
                fontWeight: textData["isBold"] ? FontWeight.bold : FontWeight.normal,
                fontStyle: (textData["isItalic"] ?? false) ? FontStyle.italic : FontStyle.normal,
                decoration: (textData["isUnderline"] ?? false) ? TextDecoration.underline : TextDecoration.none,
              ),
            ),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => RichTextEditorScreen(
                title: textData["name"],
                content: textData["content"],
                initialFontSize: textData["fontSize"],
                initialFontColor: textData["fontColor"] ?? 0xFF000000,
                initialIsBold: textData["isBold"],
                initialIsItalic: textData["isItalic"] ?? false,
                initialIsUnderline: textData["isUnderline"] ?? false,
                onSave: (title, content, _, size, color, bold, italic, underline) => 
                    _editText(index, title, content, size, color, bold, italic, underline),
              )));
            },
            trailing: IconButton(
              icon: Icon(Icons.delete),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: const Text('Confirm Delete'),
                      content: const Text('Are you sure you want to delete this item?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            _deleteText(index);
                          },
                          child: const Text('Delete', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => RichTextEditorScreen(
            title: '',
            content: '',
            onSave: (title, content, _, size, color, bold, italic, underline) => 
                _saveText(title, content, size, color, bold, italic, underline),
          )));
        }, // Open dialog to add new text
        child: Icon(Icons.add),
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
      home: TextManagement(),
  ));
}