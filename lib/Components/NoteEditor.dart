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
import 'package:flutter_markdown/flutter_markdown.dart';

class NoteEditor extends StatefulWidget {
  final Note? note;
  final int? index;

  const NoteEditor({Key? key, this.note, this.index}) : super(key: key);

  @override
  _NoteEditorState createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late Color _titleBgColor;
  late Color _contentBgColor;
  List<String> _images = [];
  List<String> _audio = [];
  List<String> _links = [];
  bool _isPreviewMode = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = TextEditingController(text: widget.note?.content ?? '');
    _titleBgColor = widget.note != null ? Color(widget.note!.titleBgColor) : Colors.white;
    _contentBgColor = widget.note != null ? Color(widget.note!.contentBgColor) : Colors.white;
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

    if (widget.index != null) {
      // Update note
      final updatedNote = Note(
        title: title,
        content: content,
        titleBgColor: titleBgColor,
        contentBgColor: contentBgColor,
        images: _images,
        audio: _audio,
        links: _links,
      );
      Provider.of<NoteProvider>(context, listen: false).updateNote(
        widget.index!,
        updatedNote,
      );
    } else {
      // Add new note
      final newNote = Note(
        title: title,
        content: content,
        titleBgColor: titleBgColor,
        contentBgColor: contentBgColor,
        images: _images,
        audio: _audio,
        links: _links,
      );
      Provider.of<NoteProvider>(context, listen: false).addNote(newNote);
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
              icon: Icon(_isPreviewMode ? Icons.edit : Icons.preview),
              tooltip: _isPreviewMode ? 'Edit' : 'Preview',
              onPressed: () {
                setState(() {
                  _isPreviewMode = !_isPreviewMode;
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
        body: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Container(
                  color: _titleBgColor,
                  child: TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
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
                const SizedBox(height: 10),
                Expanded(
                  child: SingleChildScrollView(
                    child: Container(
                      color: _contentBgColor,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _isPreviewMode
                              ? Container(
                                  padding: const EdgeInsets.all(8.0),
                                  width: double.infinity,
                                  child: MarkdownBody(
                                    data: _contentController.text.isEmpty
                                        ? '*Nothing to preview*'
                                        : _contentController.text,
                                    onTapLink: (text, href, title) {
                                      if (href != null) _openLink(href);
                                    },
                                  ),
                                )
                              : TextField(
                                  controller: _contentController,
                                  maxLines: null,
                                  decoration: const InputDecoration(
                                    labelText: 'Content (Markdown Supported)',
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.all(8.0),
                                  ),
                                ),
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
                                width: 100,
                                height: 100,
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
                                style: TextStyle(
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
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: _insertImage,
                      child: const Text('Insert Image'),
                    ),
                    ElevatedButton(
                      onPressed: _insertAudio,
                      child: const Text('Insert Audio'),
                    ),
                    ElevatedButton(
                      onPressed: _insertLink,
                      child: const Text('Insert Link'),
                    ),
                  ],
                ),
              ],
            ),
            ),
        );
    }
}
