import 'package:flutter/material.dart';
import '../../../data/menu.dart';
import '../../../core/constants/app_colors.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.burger,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
  });
  final Burger burger;
  final bool isFavorite;
  final VoidCallback onTap, onFavorite;
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    elevation: 2,
    shadowColor: Colors.black26,
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 6, 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Center(
                child: Image.asset(burger.image, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              burger.name,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(burger.variety, maxLines: 1, overflow: TextOverflow.ellipsis),
            Row(
              children: [
                const Icon(Icons.star_rounded, size: 17, color: Colors.orange),
                Text(' ${burger.rating}'),
                const Spacer(),
                IconButton(
                  tooltip: isFavorite ? 'Remove favorite' : 'Save favorite',
                  onPressed: onFavorite,
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? AppColors.primary : null,
                    size: 21,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
