import 'package:flutter/material.dart';
import 'Dashboard.dart';
import 'NoteList.dart';
import 'ProfilePage.dart';

class NavigationExample extends StatefulWidget {
  const NavigationExample({super.key});

  @override
  State<NavigationExample> createState() => _NavigationExampleState();
}

class _NavigationExampleState extends State<NavigationExample> {
  int currentPageIndex = 0;
  int previousPageIndex = 0;

  final List<Color> appBarColors = [
    Colors.green,       // Notes
    Colors.green,      // Files
    Colors.green,     // Profile
  ];

  final List<String> appBarTitles = [
    'My Notes',
    'File Management',
    'Profile & Settings',
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isTablet ? 'File Management System' : 'File Management',
          style: TextStyle(fontSize: isTablet ? 22 : 18, color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: appBarColors[currentPageIndex],
        leading: currentPageIndex == 2 // Profile page
            ? IconButton(
                icon: Icon(Icons.arrow_back, size: isTablet ? 30 : 24, color: Colors.white),
                onPressed: () {
                  setState(() {
                    currentPageIndex = previousPageIndex;
                  });
                },
              )
            : null,
        automaticallyImplyLeading: false, 
      ),
      bottomNavigationBar: NavigationBar(
        onDestinationSelected: (int index) {
          setState(() {
            previousPageIndex = currentPageIndex;
            currentPageIndex = index;
          });
        },
        indicatorColor: Colors.amber,
        selectedIndex: currentPageIndex,
        destinations: const <Widget>[
          // NavigationDestination(
          //   selectedIcon: Icon(Icons.home),
          //   icon: Icon(Icons.home_outlined),
          //   label: 'Home',
          // ),
          NavigationDestination(
            icon: Badge(child: Icon(Icons.note_alt_sharp)),
            label: 'Notes',
          ),
          // NavigationDestination(
          //   icon: Badge(
          //     label: Text('2'),
          //     child: Icon(Icons.messenger_sharp),
          //   ),
          //   label: 'Messages',
          // ),
          NavigationDestination(
            selectedIcon: Icon(Icons.folder),
            icon: Icon(Icons.folder_outlined),
            label: 'Files',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.person),
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
      body: [
        NoteList(),
        const Dashboard(),
        const ProfilePage(),
      ][currentPageIndex],
    );
  }
}

class Badge extends StatelessWidget {
  final Widget child;
  final Widget? label;

  const Badge({Key? key, required this.child, this.label}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
        alignment: Alignment.center,
        children: [
        child,
        if (label != null)
    Positioned(
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(6),
        ),
        constraints: const BoxConstraints(
          minWidth: 12,
          minHeight: 12,
        ),
        child: label,
      ),
    ),
    ],
    );
    }
}