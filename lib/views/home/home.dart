import 'package:aayuemployeetracking/controllers/auth/authController.dart';
import 'package:aayuemployeetracking/controllers/storage/storageController.dart';
import 'package:aayuemployeetracking/models/auth/authModel.dart';
import 'package:aayuemployeetracking/routes/appRoutes.dart';
import 'package:aayuemployeetracking/utils/appColors.dart';
import 'package:aayuemployeetracking/utils/appSize.dart';
import 'package:aayuemployeetracking/widgets/drawer/appDrawer.dart';
import 'package:aayuemployeetracking/widgets/skeletons/dashboard_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_devlog/flutter_devlog.dart';
import 'package:get/get.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<Authcontroller>(
      initState: (_) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Get.find<Authcontroller>().authMe();
        });
      },
      builder: (controller) {
        return Scaffold(
          backgroundColor: AppColors.bgMidBright,
          body: RefreshIndicator(
            onRefresh: () async {
              await controller.authMe();
            },
            child: Padding(
              padding:  EdgeInsets.all(Appsize.globalMainPadding),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  width: double.infinity,
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return const DashboardSkeleton();
                    }
              
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/images/dash.webp',
                            fit: BoxFit.contain,
                          ),
                          SizedBox(height: Appsize.mVGap,),
                          UserCard(userData: controller.currentUser.value?.data),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class UserCard extends StatelessWidget {
  final Data? userData;

  const UserCard({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(
    color: AppColors.glassBorder,
    width: .5,
  ),

      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile header
          Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.person_outline,
                  color: AppColors.secondary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          userData?.fullName ?? 'No Name',
                          style: const TextStyle(
                            color: AppColors.textOnBright,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Get.toNamed(
                              Approutes.updateProfile,
                              arguments: {
                                'fullName': userData?.fullName ?? 'No Name',
                                'email': userData?.email ?? 'No Email',
                                'userName': userData?.userName ?? "No Username",
                              },
                            );
                          },
                          icon: Icon(Icons.edit),
                          color: AppColors.secondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      userData?.email ?? 'No Email',
                      style: const TextStyle(
                        color: AppColors.textOnBright,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),
          Divider(color: AppColors.glassBorder),
          const SizedBox(height: 12),

          // Username
          _infoRow(Icons.alternate_email, 'Username', userData?.userName),

          const SizedBox(height: 16),

          // Tenant ID
          _infoRow(Icons.business_outlined, 'Tenant ID', userData?.tenantId),

          const SizedBox(height: 20),
          Divider(color: AppColors.glassBorder),
          const SizedBox(height: 12),

          // View Permissions
          Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                color: AppColors.secondary,
                size: 20,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'User Permissions',
                  style: TextStyle(
                    color: AppColors.textOnBright,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (dialogContext) {
                      return AlertDialog(
                        backgroundColor: AppColors.bgMidBright,
                        title: const Text(
                          'Your Permissions',
                          style: TextStyle(color: AppColors.textOnBright),
                        ),
                        content: SizedBox(
                          width: double.maxFinite,
                          child: userData?.permissions.isEmpty ?? true
                              ? const Text(
                                  'No permissions available.',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                )
                              : ListView.separated(
                                  shrinkWrap: true,
                                  itemCount: userData?.permissions.length ?? 0,
                                  separatorBuilder: (_, __) =>
                                      Divider(color: AppColors.glassBorder),
                                  itemBuilder: (context, index) {
                                    return ListTile(
                                      dense: true,
                                      contentPadding: EdgeInsets.zero,
                                      leading: const Icon(
                                        Icons.check_circle_outline,
                                        color: AppColors.success,
                                      ),
                                      title: Text(
                                        userData?.permissions[index] ?? '',
                                        style: const TextStyle(
                                          color: AppColors.textOnBright,
                                          fontSize: 13,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: const Text('Close'),
                          ),
                        ],
                      );
                    },
                  );
                },
                icon: const Icon(Icons.visibility_outlined, size: 17),
                label: const Text('View Permissions'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Reusable information row
  Widget _infoRow(IconData icon, String title, String? value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textOnBright, size: 19),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textOnBright,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value ?? 'N/A',
                style: const TextStyle(
                  color: AppColors.textOnBright,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
