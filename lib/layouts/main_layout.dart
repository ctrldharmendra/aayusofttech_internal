
import 'package:aayuemployeetracking/views/chats/chat_lists_view.dart';
import 'package:flutter/material.dart';
import 'package:aayuemployeetracking/widgets/CustomBottomNav/CustomBottomNav.dart';
import 'package:aayuemployeetracking/widgets/drawer/appDrawer.dart';
import 'package:aayuemployeetracking/views/home/home.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int currentIndex = 0;

  final GlobalKey<ScaffoldState> scaffoldKey =
      GlobalKey<ScaffoldState>();

  final List<Widget> pages = const [
    Home(),
    Center(child: Text('Attendance Screen')),
    Center(child: Text('Tasks Screen')),
    ChatListView(), 
    Center(child: Text('Leave Screen')), 
    Center(child: Text('More Screen')),
  ];

  final List<String> titles = [
  'Dashboard',
  'Attendance',
  'Tasks',
  'Chat',
  'Leave',
  'More',
];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,

 appBar: AppBar(
  title: Text(titles[currentIndex]),
  leading: IconButton(
    icon: const Icon(Icons.menu),
    onPressed: () {
      scaffoldKey.currentState?.openDrawer();
    },
  ),
),

      drawer: AppDrawer(),

      body: IndexedStack(
        index: currentIndex,
        children: pages,
      ),

      bottomNavigationBar: CustomBottomNav(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
      ),
    );
  }
}
