import 'package:aayuemployeetracking/controllers/chats/chat_controllers.dart';
import 'package:aayuemployeetracking/views/attendence/attendence_view.dart';
import 'package:aayuemployeetracking/views/chats/chat_lists_view.dart';
import 'package:aayuemployeetracking/views/leave/leave_view.dart';
import 'package:aayuemployeetracking/views/tasks/assigned_tasks_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aayuemployeetracking/widgets/CustomBottomNav/CustomBottomNav.dart';
import 'package:aayuemployeetracking/widgets/drawer/appDrawer.dart';
import 'package:aayuemployeetracking/views/home/home.dart';
import 'package:aayuemployeetracking/views/more/more_view.dart';
import 'package:aayuemployeetracking/utils/app_theme.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int currentIndex = 0;

  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  final List<Widget> pages = const [
    Home(),
    AttendenceView(),
    AssignedTasksView(),
    ChatListView(),
    LeaveView(),
    MoreView(),
  ];

  // A tab is built only after the user opens it for the first time.
  // This stops the tasks API call from running at login.
  final List<bool> visited = [true, false, false, false, false, false];

  final List<String> titles = [
    'Dashboard',
    'Attendance',
    'Tasks',
    'Chat',
    'Leave',
    'More',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<ChatControllers>()) {
        Get.find<ChatControllers>().start();
      }
    });
  }

  @override
  void dispose() {
    if (Get.isRegistered<ChatControllers>()) {
      Get.find<ChatControllers>().stop();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: context.colors.background,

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
        children: List.generate(
          pages.length,
          (index) => visited[index] ? pages[index] : const SizedBox.shrink(),
        ),
      ),

      bottomNavigationBar: Obx(() {
        final unread = Get.isRegistered<ChatControllers>()
            ? Get.find<ChatControllers>().totalUnread
            : 0;
        return CustomBottomNav(
          currentIndex: currentIndex,
          chatUnread: unread,
          onTap: (index) {
            setState(() {
              currentIndex = index;
              visited[index] = true;
            });
          },
        );
      }),
    );
  }
}
