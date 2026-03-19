import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher.dart';
import '../Models/NoteModel.dart';
import '../Providers/CreateNoteProviders.dart';
import 'NoteEditor.dart';

class NoteList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
      ),
      body: Consumer<NoteProvider>(
        builder: (context, noteProvider, child) {
          return ListView.builder(
            itemCount: noteProvider.notes.length,
            itemBuilder: (context, index) {
              final note = noteProvider.notes[index];
              return NoteCard(note: note, index: index);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NoteEditor()),
          );
        },
        child: const Icon(Icons.add),
        tooltip: 'Add Note',
      ),
    );
  }
}

class NoteCard extends StatefulWidget {
  final Note note;
  final int index;

  const NoteCard({required this.note, required this.index});

  @override
  _NoteCardState createState() => _NoteCardState();
}

class _NoteCardState extends State<NoteCard> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final noteProvider = Provider.of<NoteProvider>(context, listen: false);
    return Card(
        elevation: 5,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: InkWell(
            onTap: () {
              setState(() {
                isExpanded = !isExpanded;
              });
            },
            onLongPress: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => NoteEditor(
                    note: widget.note,
                    index: widget.index,
                  ),
                ),
              );
            },
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      color: Color(widget.note.titleBgColor),
                      width: double.infinity,
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        widget.note.title,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (isExpanded)
                      Container(
                        color: Color(widget.note.contentBgColor),
                        width: double.infinity,
                        padding: const EdgeInsets.all(8.0),
                        child: MarkdownBody(
                          data: widget.note.content,
                          onTapLink: (text, href, title) async {
                            if (href != null) {
                              if (await canLaunch(href)) {
                                await launch(href);
                              }
                            }
                          },
                        ),
                      ),
                  ],
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          widget.note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                          color: widget.note.isPinned ? Colors.orange : null,
                        ),
                        onPressed: () {
                          noteProvider.togglePin(widget.index);
                        },
                      ),
                      IconButton(
                        icon: Icon(
                          widget.note.isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: widget.note.isFavorite ? Colors.red : null,
                        ),
                        onPressed: () {
                          noteProvider.toggleFavorite(widget.index);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ),
        );
    }
}
