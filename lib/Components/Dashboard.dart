import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:studymaterial/Components/Categories.dart';
import 'package:studymaterial/Components/MyFolders.dart';
import 'package:studymaterial/Components/ProfilePage.dart';

import 'package:provider/provider.dart';
import '../Providers/ThemeProvider.dart';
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
