import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:reorderables/reorderables.dart';
import '../Models/NoteModel.dart';
import '../Providers/CreateNoteProviders.dart';
import 'dart:convert';

class NoteEditor extends StatefulWidget {
  final Note? note;
  final int? index;

  const NoteEditor({Key? key, this.note, this.index}) : super(key: key);

  @override
  _NoteEditorState createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  Color _titleBgColor = Colors.white;
  Color _contentBgColor = Colors.white;
  double _fontSize = 16.0;
  Color _fontColor = Colors.black;
  bool _isBold = false;
  bool _isItalic = false;
  bool _isUnderline = false;
  List<String> _images = [];
  List<String> _audio = [];
  List<String> _links = [];
  bool _isReadOnly = false;

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.note?.title ?? '';
    
    String contentText = '';
    if (widget.note?.content != null && widget.note!.content.isNotEmpty) {
      if (widget.note!.content.startsWith('[')) {
        try {
          // Attempt to extract plain text from Quill JSON
          final List<dynamic> delta = jsonDecode(widget.note!.content);
          for (var op in delta) {
            if (op is Map && op.containsKey('insert')) {
              contentText += op['insert'].toString();
            }
          }
        } catch (e) {
          contentText = widget.note!.content;
        }
      } else {
        contentText = widget.note!.content;
      }
    }
    _contentController.text = contentText;

    _titleBgColor = widget.note != null ? Color(widget.note!.titleBgColor) : Colors.white;
    _contentBgColor = widget.note != null ? Color(widget.note!.contentBgColor) : Colors.white;
    
    _fontSize = widget.note?.fontSize ?? 16.0;
    _fontColor = Color(widget.note?.fontColor ?? 0xFF000000);
    _isBold = widget.note?.isBold ?? false;
    _isItalic = widget.note?.isItalic ?? false;
    _isUnderline = widget.note?.isUnderline ?? false;

    _images = widget.note?.images ?? [];
    _audio = widget.note?.audio ?? [];
    _links = widget.note?.links ?? [];
  }

  Future<void> _pickColor(Color initialColor, Function(Color) onColorPicked) async {
    Color selectedColor = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Pick a color'),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: initialColor,
              onColorChanged: (Color color) {
                onColorPicked(color);
              },
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Select'),
              onPressed: () {
                Navigator.of(context).pop(initialColor);
              },
            ),
          ],
        );
      },
    );

    if (selectedColor != null) {
      onColorPicked(selectedColor);
    }
  }

  Future<void> _insertImage() async {
    final pickedFile = await ImagePicker().getImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _images.add(pickedFile.path);
      });
    }
  }

  Future<void> _insertAudio() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result != null) {
      setState(() {
        _audio.add(result.files.single.path!);
      });
    }
  }

  Future<void> _insertLink() async {
    final TextEditingController linkController = TextEditingController();
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Insert Link'),
          content: TextField(
            controller: linkController,
            decoration: const InputDecoration(hintText: 'Enter URL'),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Add'),
              onPressed: () {
                setState(() {
                  _links.add(linkController.text);
                });
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _saveNote() {
    final title = _titleController.text;
    final content = _contentController.text;
    final titleBgColor = _titleBgColor.value;
    final contentBgColor = _contentBgColor.value;

    final updatedNote = Note(
      title: title,
      content: content,
      titleBgColor: titleBgColor,
      contentBgColor: contentBgColor,
      images: _images,
      audio: _audio,
      links: _links,
      fontSize: _fontSize,
      fontColor: _fontColor.value,
      isBold: _isBold,
      isItalic: _isItalic,
      isUnderline: _isUnderline,
    );

    if (widget.index != null) {
      Provider.of<NoteProvider>(context, listen: false).updateNote(
        widget.index!,
        updatedNote,
      );
    } else {
      Provider.of<NoteProvider>(context, listen: false).addNote(updatedNote);
    }
    Navigator.pop(context);
  }

  void _deleteNote() {
    if (widget.index != null) {
      Provider.of<NoteProvider>(context, listen: false).deleteNote(widget.index!);
    }
    Navigator.pop(context);
  }

  void _confirmDeleteNote() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content: const Text('Are you sure you want to delete this note?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteNote();
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _openImagePopup(String imagePath) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Image.file(File(imagePath)),
          actions: <Widget>[
            TextButton(
              child: const Text('Close'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _openLink(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('Edit Note'),
          actions: [
            IconButton(
              icon: Icon(_isReadOnly ? Icons.visibility : Icons.edit),
              tooltip: _isReadOnly ? 'Reading Mode' : 'Editing Mode',
              onPressed: () {
                setState(() {
                  _isReadOnly = !_isReadOnly;
                });
              },
            ),
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveNote,
            ),
            if (widget.index != null)
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: _confirmDeleteNote,
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                color: _titleBgColor,
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: TextField(
                  controller: _titleController,
                  style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  children: [
                    ElevatedButton(
                      onPressed: () => _pickColor(_titleBgColor, (color) {
                        setState(() {
                          _titleBgColor = color;
                        });
                      }),
                      child: const Text('Pick Title BG Color'),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () => _pickColor(_contentBgColor, (color) {
                        setState(() {
                          _contentBgColor = color;
                        });
                      }),
                      child: const Text('Pick Content BG Color'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              const SizedBox(height: 5),
              if (!_isReadOnly)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    children: [
                      _buildFormatButton(
                        icon: Icons.format_bold,
                        isSelected: _isBold,
                        onPressed: () => setState(() => _isBold = !_isBold),
                      ),
                      _buildFormatButton(
                        icon: Icons.format_italic,
                        isSelected: _isItalic,
                        onPressed: () => setState(() => _isItalic = !_isItalic),
                      ),
                      _buildFormatButton(
                        icon: Icons.format_underlined,
                        isSelected: _isUnderline,
                        onPressed: () => setState(() => _isUnderline = !_isUnderline),
                      ),
                      const VerticalDivider(),
                      DropdownButton<double>(
                        value: _fontSize,
                        items: [12.0, 14.0, 16.0, 18.0, 20.0, 24.0, 28.0, 32.0]
                            .map((size) => DropdownMenuItem(
                                  value: size,
                                  child: Text(size.toInt().toString()),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _fontSize = value);
                        },
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: Icon(Icons.format_color_text, color: _fontColor),
                        onPressed: () => _pickColor(_fontColor, (color) {
                          setState(() => _fontColor = color);
                        }),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 5),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(8.0),
                  color: _contentBgColor,
                  child: TextField(
                    controller: _contentController,
                    maxLines: null,
                    expands: true,
                    readOnly: _isReadOnly,
                    decoration: const InputDecoration(
                      hintText: 'Start typing...',
                      border: InputBorder.none,
                    ),
                    style: TextStyle(
                      fontSize: _fontSize,
                      color: _fontColor,
                      fontWeight: _isBold ? FontWeight.bold : FontWeight.normal,
                      fontStyle: _isItalic ? FontStyle.italic : FontStyle.normal,
                      decoration: _isUnderline ? TextDecoration.underline : TextDecoration.none,
                    ),
                  ),
                ),
              ),
              if (_images.isNotEmpty || _audio.isNotEmpty || _links.isNotEmpty)
                Container(
                  height: 120,
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, -2))],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Attachments', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 10),
                        ReorderableWrap(
                          spacing: 8.0,
                          runSpacing: 8.0,
                          children: _images
                              .map((image) => GestureDetector(
                                    key: ValueKey(image),
                                    onTap: () => _openImagePopup(image),
                                    child: Image.file(
                                      File(image),
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                    ),
                                  ))
                              .toList(),
                          onReorder: (int oldIndex, int newIndex) {
                            setState(() {
                              final image = _images.removeAt(oldIndex);
                              _images.insert(newIndex, image);
                            });
                          },
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8.0,
                          runSpacing: 8.0,
                          children: _links
                              .map((link) => InkWell(
                                    onTap: () => _openLink(link),
                                    child: Text(
                                      link,
                                      style: const TextStyle(
                                        color: Colors.blue,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.image, size: 20),
                        onPressed: _insertImage,
                        label: const Text('Image'),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.audiotrack, size: 20),
                        onPressed: _insertAudio,
                        label: const Text('Audio'),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.link, size: 20),
                        onPressed: _insertLink,
                        label: const Text('Link'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
    );
  }

  Widget _buildFormatButton({required IconData icon, required bool isSelected, required VoidCallback onPressed}) {
    return IconButton(
      icon: Icon(icon, color: isSelected ? Theme.of(context).primaryColor : null),
      onPressed: onPressed,
    );
  }
}

