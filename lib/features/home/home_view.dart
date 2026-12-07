import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/custom_bottom_nav_bar.dart';
import '../../core/constants/custom_fab.dart';
import '../../data/menu.dart';
import '../account/account_view_model.dart';
import '../account/account_views.dart';
import 'home_view_model.dart';
import '../order/order_view.dart';

import 'widgets/gridview_card.dart';
import 'widgets/customelistview.dart';
import 'widgets/filter_button.dart';
import 'widgets/search_bar.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int tab = 0;
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => ChatViewModel(),
    child: Scaffold(
      body: SafeArea(
        minimum: const EdgeInsets.only(bottom: 34),
        child: IndexedStack(
          index: tab,
          children: [
            _catalog(false),
            const ProfileView(),
            const ChatView(),
            _catalog(true),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Tooltip(
        message: 'Build a burger',
        child: CustomFab(
          onPressed: () => openOrder(context, menu.first, custom: true),
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: tab,
        onTap: (value) {
          FocusManager.instance.primaryFocus?.unfocus();
          setState(() => tab = value);
        },
      ),
    ),
  );

  Widget _catalog(bool saved) {
    final vm = context.watch<HomeViewModel>();
    final items = vm.products(saved);
    return CustomScrollView(
      key: PageStorageKey(saved),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (saved)
                  Text(
                    'Favorites',
                    style: Theme.of(context).textTheme.headlineMedium,
                  )
                else ...[
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Foodgo',
                          style: AppTextStyles.headingLarge,
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'My profile',
                        onPressed: () => setState(() => tab = 1),
                        icon: const Icon(Icons.person_outline),
                      ),
                    ],
                  ),
                  const Text(
                    'Order your favourite food!',
                    style: TextStyle(
                      fontSize: 17,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Searchfield(
                          controller: search,
                          onChanged: vm.search,
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilterButton(
                        onPressed: () async {
                          final sort = await showModalBottomSheet<MenuSort>(
                            showDragHandle: true,
                            context: context,
                            builder: (ctx) => SafeArea(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (final e in MenuSort.values)
                                    ListTile(
                                      title: Text(switch (e) {
                                        MenuSort.featured => 'Featured',
                                        MenuSort.price => 'Lowest price',
                                        MenuSort.rating => 'Highest rated',
                                      }),
                                      trailing: vm.sort == e
                                          ? const Icon(Icons.check)
                                          : null,
                                      onTap: () => Navigator.pop(ctx, e),
                                    ),
                                ],
                              ),
                            ),
                          );
                          if (sort != null) vm.changeSort(sort);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Customelistview(),
                ],
              ],
            ),
          ),
        ),
        if (items.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                saved
                    ? 'Tap a heart on a burger to save it here.'
                    : 'No burgers match this search.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 48),
          sliver: GridviewCard(items: items),
        ),
      ],
    );
  }
}
