
import 'package:flutter/material.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final int chatUnread;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.chatUnread = 0,
  });

  final List<IconData> icons = const [
    Icons.home_rounded,
    Icons.access_time_rounded,
    Icons.assignment_outlined,
    Icons.message,
    Icons.beach_access_outlined,
    Icons.menu_rounded,
  ];

  final List<String> labels = const [
    'Home',
    'Attendance',
    'Tasks',
    'Chats',
    'Leave',
    'More',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 65,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Color(0xFFE5E7EB),
            width: 0.8,
          ),
        ),
      ),
      child: Row(
        children: List.generate(icons.length, (index) {
          final isSelected = currentIndex == index;

          return Expanded(
            child: InkWell(
              onTap: () => onTap(index),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        icons[index],
                        size: 22,
                        color: isSelected
                            ? const Color(0xFF1764E8)
                            : const Color(0xFF9CA3AF),
                      ),
                      if (index == 3 && chatUnread > 0)
                        Positioned(
                          right: -10,
                          top: -5,
                          child: Container(
                            constraints: const BoxConstraints(minWidth: 16),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEF4444),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              chatUnread > 99 ? '99+' : '$chatUnread',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    labels[index],
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isSelected
                          ? const Color(0xFF1764E8)
                          : const Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
