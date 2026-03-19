import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:studymaterial/Components/Categories.dart';
import 'package:studymaterial/Components/MyFolders.dart';

import 'RecentlyAdded.dart';
import 'SearchPage.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  Future<void> _refresh() async {
    // Add your refresh logic here. For example, fetching new data from a server.
    // Simulate a network call with a delay
    await Future.delayed(Duration(seconds: 2));
    print('Refreshed');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('File Management'),
          actions: [
            Container(
              padding: const EdgeInsets.only(right: 16.0), // Optional padding for better alignment
              child: IconButton(
                iconSize: 32.0, // Increase the size of the icon
                icon: const Icon(Icons.search),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SearchPage()),
                  );
                  // Handle search icon press
                  print('Search icon pressed');
                },
              ),
            ),
          ],
        ),
        body: SafeArea(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: const SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(), // Ensure the scroll view can always be pulled to refresh
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Categories(),
                    MyFolders(),
                    RecentlyAdded(),
                  ],
                ),
              ),
            ),
            ),
        );
    }
}
