import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';

class LinkManager extends StatefulWidget {
  @override
  _LinkManagerState createState() => _LinkManagerState();
}

class _LinkManagerState extends State<LinkManager> {
  List<Map<String, String>> _links = [];

  @override
  void initState() {
    super.initState();
    _loadLinks();
  }

  Future<void> _loadLinks() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _links = (prefs.getStringList('links') ?? []).map((e) {
        if (e.startsWith('{')) {
          var map = jsonDecode(e);
          return {"name": map['name'].toString(), "url": map['url'].toString()};
        } else {
          List<String> parts = e.split('|');
          return {"name": parts[0], "url": parts[1]};
        }
      }).toList();
    });
  }

  Future<void> _saveLink(String name, String url) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    // The .link extension was previously added to the URL when saving.
    // Now, we will save the URL as is, and handle the .link suffix only for display/opening if it exists from old data.
    setState(() {
      _links.add({"name": name, "url": url});
      prefs.setStringList('links', _links.map((link) => jsonEncode(link)).toList());
    });
  }

  Future<void> _deleteLink(String url) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _links.removeWhere((link) => link["url"] == url);
      prefs.setStringList('links', _links.map((link) => jsonEncode(link)).toList());
    });
  }

  Future<void> _showLinkInputDialog() async {
    String customName = "";
    String customUrl = "";
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Enter Link Details"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                onChanged: (value) {
                  customName = value;
                },
                decoration: InputDecoration(hintText: "Link Name"),
              ),
              TextField(
                onChanged: (value) {
                  customUrl = value;
                },
                decoration: InputDecoration(hintText: "Link URL"),
              ),
            ],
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
                if (customName.isNotEmpty && customUrl.isNotEmpty) {
                  _saveLink(customName, customUrl);
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _openLink(String url) async {
    // Ensure the URL starts with http:// or https://
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'http://$url';
    }
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not launch00090900 $url')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Link Manager'),
      ),
      body: _links.isEmpty
          ? Center(
          child: SizedBox(
              height: 300,
              width: 400,
              child: SvgPicture.asset('lib/Images/NoFile.svg')))
          : ListView.builder(
        itemCount: _links.length,
        itemBuilder: (context, index) {
          String name = _links[index]["name"]!;
          String url = _links[index]["url"]!;
          return ListTile(
            title: Text(name),
            subtitle: Text(url.replaceAll('.link', '')),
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
                            _deleteLink(url);
                          },
                          child: const Text('Delete', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
            onTap: () => _openLink(url.replaceAll('.link', '')),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showLinkInputDialog,
        child: Icon(Icons.add),
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
      home: LinkManager(),
  ));
}
