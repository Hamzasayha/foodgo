import 'package:flutter/material.dart';
import 'package:foodgo/core/constants/app_colors.dart';
import '../home_view_model.dart';
import 'package:provider/provider.dart';

class CategoryCard extends StatelessWidget {
  final int index;
  const CategoryCard({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final homeviewModel = context.watch<HomeViewModel>();
    final isSelected = homeviewModel.selectedCategoryIndex == index;
    return GestureDetector(
      onTap: () {
        homeviewModel.changeCategory(index);
      },
      child: Container(
        height: 50,
        margin: const EdgeInsets.only(right: 14, bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            homeviewModel.categories[index],
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}
