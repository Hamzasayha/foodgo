import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/menu.dart';
import '../home_view_model.dart';
import '../../order/order_view.dart';
import 'product_card.dart';

class GridviewCard extends StatelessWidget {
  const GridviewCard({super.key, required this.items});
  final List<Burger> items;
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    return SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 250,
        mainAxisExtent: 222,
        crossAxisSpacing: 12,
        mainAxisSpacing: 14,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) => ProductCard(
        burger: items[i],
        isFavorite: vm.favorites.contains(items[i].id),
        onFavorite: () => vm.toggleFavorite(items[i].id),
        onTap: () => openOrder(context, items[i]),
      ),
    );
  }
}
