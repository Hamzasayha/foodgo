import 'package:flutter/material.dart';
import '../home_view_model.dart';
import 'category_card.dart';
import 'package:provider/provider.dart';

class Customelistview extends StatelessWidget {
  const Customelistview({super.key});

  @override
  Widget build(BuildContext context) {
    final homeViewModel = context.watch<HomeViewModel>();
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: homeViewModel.categories.length,
        itemBuilder: (BuildContext context, int index) {
          return CategoryCard(index: index);
        },
      ),
    );
  }
}
