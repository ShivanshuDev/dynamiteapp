import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _texts = (prefs.getStringList('texts') ?? []).map((e) {
        return Map<String, dynamic>.from(jsonDecode(e));
      }).toList();
    });
  }

  Future<void> _saveText(String name, String content, double fontSize, bool isBold, String fontStyle) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String path = '$name.txt';
    setState(() {
      _texts.add({
        "name": name,
        "content": content,
        "fontSize": fontSize,
        "isBold": isBold,
        "fontStyle": fontStyle,
        "path": path,
      });
      print('_texts $_texts');
      prefs.setStringList('texts', _texts.map((text) => jsonEncode(text)).toList());
    });
  }

  Future<void> _deleteText(int index) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _texts.removeAt(index);
      prefs.setStringList('texts', _texts.map((text) => jsonEncode(text)).toList());
    });
  }

  Future<void> _showTextInputDialog({Map<String, dynamic>? textData}) async {
    String name = textData?["name"] ?? "";
    String content = textData?["content"] ?? "";
    double fontSize = textData?["fontSize"] ?? 14.0;
    bool isBold = textData?["isBold"] ?? false;
    String fontStyle = textData?["fontStyle"] ?? 'Normal';

    TextEditingController nameController = TextEditingController(text: name);
    TextEditingController contentController = TextEditingController(text: content);

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(textData == null ? "Enter Text Details" : "Edit Text Details"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(hintText: "Text Name"),
                ),
                TextField(
                  controller: contentController,
                  maxLines: 10,
                  decoration: InputDecoration(hintText: "Text Content"),
                  inputFormatters: [LengthLimitingTextInputFormatter(1000)],
                ),
                Row(
                  children: [
                    Text('Font Size: '),
                    Expanded(
                      child: Slider(
                        min: 10,
                        max: 30,
                        value: fontSize,
                        onChanged: (value) {
                          setState(() {
                            fontSize = value;
                          });
                        },
                      ),
                    ),
                    Text(fontSize.toStringAsFixed(0)),
                  ],
                ),
                Row(
                  children: [
                    Text('Bold: '),
                    Checkbox(
                      value: isBold,
                      onChanged: (value) {
                        setState(() {
                          isBold = value!;
                        });
                      },
                    ),
                  ],
                ),
                DropdownButton<String>(
                  value: fontStyle,
                  items: <String>['Normal', 'Italic'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      fontStyle = value!;
                    });
                  },
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text("Cancel"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text("Save"),
              onPressed: () {
                if (nameController.text.isNotEmpty && contentController.text.isNotEmpty) {
                  if (textData == null) {
                    _saveText(nameController.text, contentController.text, fontSize, isBold, fontStyle);
                  } else {
                    _editText(textData, nameController.text, contentController.text, fontSize, isBold, fontStyle);
                  }
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _editText(Map<String, dynamic> textData, String name, String content, double fontSize, bool isBold, String fontStyle) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int index = _texts.indexOf(textData);
    String path = '$name.txt';
    setState(() {
      _texts[index] = {
        "name": name,
        "content": content,
        "fontSize": fontSize,
        "isBold": isBold,
        "fontStyle": fontStyle,
        "path": path,
      };
      prefs.setStringList('texts', _texts.map((text) => jsonEncode(text)).toList());
    });
  }

  Future<void> _showContentDialog(String content, double fontSize, bool isBold, String fontStyle) async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Text Content"),
          content: SingleChildScrollView(
            child: Text(
              content,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                fontStyle: fontStyle == 'Italic' ? FontStyle.italic : FontStyle.normal,
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text("Close"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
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
              style: TextStyle(
                fontSize: textData["fontSize"],
                fontWeight: textData["isBold"] ? FontWeight.bold : FontWeight.normal,
                fontStyle: textData["fontStyle"] == 'Italic' ? FontStyle.italic : FontStyle.normal,
              ),
            ),
            onTap: () {
              _showContentDialog(textData["content"], textData["fontSize"], textData["isBold"], textData["fontStyle"]); // Show content on tap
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
        onPressed: () => _showTextInputDialog(), // Open dialog to add new text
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