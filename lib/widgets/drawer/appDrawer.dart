import 'package:aayuemployeetracking/routes/appRoutes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:aayuemployeetracking/utils/appColors.dart';
import 'package:aayuemployeetracking/controllers/auth/authSessionController.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      width: 290,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            const Padding(
              padding: EdgeInsets.fromLTRB(22, 30, 22, 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AYU Employee',
                    style: TextStyle(
                      color: AppColors.textOnBright,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'EMPLOYEE MANAGEMENT',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 10,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),

            const Divider(color: Color(0xFFEEEEEE)),

            // MENU TITLE
            // const Padding(
            //   padding: EdgeInsets.fromLTRB(22, 20, 22, 10),
            //   child: Text(
            //     'MENU',
            //     style: TextStyle(
            //       color: Colors.grey,
            //       fontSize: 11,
            //       fontWeight: FontWeight.w600,
            //       letterSpacing: 1,
            //     ),
            //   ),
            // ),

            // MENU ITEMS
            _drawerItem(title: 'Home', route: Approutes.home),

            // _drawerItem(title: 'My assigned Tasks', route: Approutes.assignedTasks),
            _drawerItem(
              title: 'Change Password',
              route: Approutes.changePassword,
            ),
            // _drawerItem(title: 'My Profile', route: '/profile'),

            // _drawerItem(title: 'Attendance', route: '/attendance'),

            // _drawerItem(title: 'Leave Management', route: '/leave'),

            // _drawerItem(title: 'Settings', route: '/settings'),
            const Spacer(),

            const Divider(color: Color(0xFFEEEEEE)),

            // LOGOUT
            InkWell(
              onTap: () {
                Get.dialog(
                  AlertDialog(
                    title: const Text('Logout?'),
                    content: const Text('Are you sure to logout?'),
                    actions: [
                      TextButton(
                        onPressed: () => Get.back(),
                        child: const Text('Close'),
                      ),
                      TextButton(
                        onPressed: () async {
                          await AuthSessionController().logout();
                        },
                        child: const Text(
                          'Logout',
                          style: TextStyle(color: AppColors.danger),
                        ),
                      ),
                    ],
                  ),
                );
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 22, vertical: 18),
                child: Text(
                  'Logout',
                  style: TextStyle(
                    color: AppColors.danger,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.fromLTRB(22, 0, 22, 20),
              child: Text(
                'Version 1.0.0',
                style: TextStyle(color: Colors.grey, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem({required String title, required String route}) {
    final bool selected = Get.currentRoute == route;
    // print("${Get.currentRoute} ROUTE");
    // print("${route} SELECTED");

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          Get.back();

          if (!selected) {
            Get.toNamed(route);
          }
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFEFF6FF) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            title,
            style: TextStyle(
              color: selected ? AppColors.primary : AppColors.textOnBright,
              fontSize: 14,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
