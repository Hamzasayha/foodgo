import 'package:flutter/material.dart';
import 'package:foodgo/core/constants/app_colors.dart';

class CustomBottomNavBar extends StatelessWidget {
  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      color: AppColors.primary, // red
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      height: 65,
      padding: EdgeInsets.zero,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(icon: Icons.home_rounded, index: 0),
          _navItem(icon: Icons.person_outline_rounded, index: 1),
          const SizedBox(width: 40), // gap for the notch/FAB
          _navItem(icon: Icons.chat_bubble_outline_rounded, index: 2),
          _navItem(icon: Icons.favorite_border_rounded, index: 3),
        ],
      ),
    );
  }

  Widget _navItem({required IconData icon, required int index}) {
    final bool isSelected = currentIndex == index;
    return IconButton(
      tooltip: const ['Home', 'Profile', 'Chat', 'Favorites'][index],
      onPressed: () => onTap(index),
      icon: Icon(
        icon,
        color: isSelected ? Colors.white : Colors.white70,
        size: 26,
      ),
    );
  }
}
