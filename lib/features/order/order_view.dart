import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../data/local_repository.dart';
import '../../data/menu.dart';
import 'order_view_model.dart';
import 'extra_picker.dart';

void openOrder(BuildContext context, Burger burger, {bool custom = false}) {
  final repository = context.read<LocalRepository>();
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => ChangeNotifierProvider(
        create: (_) => OrderViewModel(burger, repository),
        child: OrderView(custom: custom),
      ),
    ),
  );
}

enum _Step { details, customize, checkout, success }

class OrderView extends StatefulWidget {
  const OrderView({super.key, required this.custom});
  final bool custom;
  @override
  State<OrderView> createState() => _OrderState();
}

class _OrderState extends State<OrderView> {
  late _Step step = widget.custom ? _Step.customize : _Step.details;
  _Step beforeCheckout = _Step.details;
  void go(_Step next) => setState(() => step = next);
  bool get atStart =>
      step == _Step.details ||
      (widget.custom && step == _Step.customize) ||
      step == _Step.success;
  void back() {
    if (atStart) {
      Navigator.pop(context);
      return;
    }
    go(step == _Step.checkout ? beforeCheckout : _Step.details);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OrderViewModel>();
    final meal = vm.meal;
    if (step == _Step.success) {
      return Scaffold(
        backgroundColor: const Color(0xFFFFF8F8),
        body: Center(
          child: Card(
            margin: const EdgeInsets.all(32),
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 38,
                    backgroundColor: AppColors.primary,
                    child: Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 50,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Success!',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Order #${vm.receipt!.number} is saved on this device.\nEstimated delivery: 20–30 minutes.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 22),
                  FilledButton(
                    onPressed: back,
                    child: const Text('Go back to menu'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    final checkout = step == _Step.checkout;
    return PopScope(
      canPop: atStart && !vm.submitting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !vm.submitting) back();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: vm.submitting ? null : back),
          title: Text(switch (step) {
            _Step.customize => 'Customize your burger',
            _Step.checkout => 'Order summary',
            _ => 'Burger details',
          }),
        ),
        body: ListView(
          key: ValueKey(step),
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
          children: checkout
              ? _summary(vm)
              : [
                  SizedBox(
                    height: step == _Step.details ? 235 : 155,
                    child: Image.asset(vm.burger.image),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${vm.burger.name} · ${vm.burger.variety}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (step == _Step.details) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Colors.orange,
                          size: 19,
                        ),
                        Text(' ${vm.burger.rating}   ·   20–30 min'),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      vm.burger.description,
                      style: const TextStyle(
                        height: 1.55,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Text('Spicy', style: _label),
                  Slider(
                    value: vm.heat.toDouble(),
                    max: 4,
                    divisions: 4,
                    label: ['Mild', 'Light', 'Medium', 'Spicy', 'Hot'][vm.heat],
                    onChanged: vm.spice,
                  ),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Mild', style: TextStyle(color: Colors.green)),
                      Text('Hot', style: TextStyle(color: AppColors.primary)),
                    ],
                  ),
                  Row(
                    children: [
                      const Expanded(child: Text('Portion', style: _label)),
                      IconButton(
                        tooltip: 'Fewer portions',
                        onPressed: vm.quantity > 1
                            ? () => vm.portion(-1)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('${vm.quantity}'),
                      IconButton(
                        tooltip: 'More portions',
                        onPressed: vm.quantity < 20
                            ? () => vm.portion(1)
                            : null,
                        icon: const Icon(
                          Icons.add_circle,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  if (step == _Step.details)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => go(_Step.customize),
                        icon: const Icon(Icons.tune),
                        label: const Text('Customize toppings and sides'),
                      ),
                    )
                  else ...[
                    _options('Toppings', toppings, vm),
                    _options('Side options', sides, vm),
                  ],
                ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(checkout ? 'Total price' : 'Meal total'),
                      Text(
                        money(checkout ? meal.total : meal.subtotal),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 25,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.textPrimary,
                  ),
                  onPressed: vm.submitting
                      ? null
                      : () async {
                          if (!checkout) {
                            beforeCheckout = step;
                            go(_Step.checkout);
                            return;
                          }
                          try {
                            await vm.checkout();
                            if (mounted) go(_Step.success);
                          } catch (_) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Could not save your order. Please try again.',
                                  ),
                                ),
                              );
                            }
                          }
                        },
                  child: Text(
                    checkout
                        ? (vm.submitting ? 'Saving…' : 'Pay now')
                        : 'Order now',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static const _label = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
  Widget _options(String label, Map<String, int> options, OrderViewModel vm) =>
      ExtraPicker(
        title: label,
        options: options,
        selected: vm.meal.extras,
        onToggle: vm.toggle,
      );
  Widget _line(String name, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      children: [
        Expanded(child: Text(name)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );
  List<Widget> _summary(OrderViewModel vm) {
    final meal = vm.meal;
    return [
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Image.asset(vm.burger.image, width: 62),
        title: Text(vm.burger.variety),
        subtitle: Text(
          '${meal.quantity} portion(s) · Heat ${meal.heat}/4${meal.extras.isEmpty ? "" : "\n${meal.extras.join(", ")}"}',
        ),
      ),
      const Divider(),
      _line('Order', money(meal.subtotal)),
      _line('Taxes (8%)', money(meal.tax)),
      _line('Delivery fee', money(meal.delivery)),
      const Divider(),
      _line('Total', money(meal.total)),
      _line('Estimated delivery', '20–30 min'),
      const SizedBox(height: 24),
      const Text('Payment methods', style: _label),
      const SizedBox(height: 6),
      const Text('Demo checkout · No charge will be made.'),
      const SizedBox(height: 12),
      for (final entry in [
        ('Credit card', 'Mastercard •••• 4821'),
        ('Debit card', 'Visa •••• 9016'),
      ])
        Card(
          color: vm.payment == entry.$1
              ? AppColors.textPrimary
              : const Color(0xFFF6F4F4),
          child: ListTile(
            textColor: vm.payment == entry.$1 ? Colors.white : null,
            iconColor: vm.payment == entry.$1 ? Colors.white : null,
            leading: const Icon(Icons.credit_card),
            title: Text(entry.$1),
            subtitle: Text(entry.$2),
            trailing: Icon(
              vm.payment == entry.$1
                  ? Icons.check_circle
                  : Icons.circle_outlined,
            ),
            onTap: vm.submitting ? null : () => vm.payWith(entry.$1),
          ),
        ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        title: const Text('Remember payment method'),
        value: vm.remember,
        onChanged: vm.submitting ? null : (v) => vm.rememberPayment(v!),
      ),
    ];
  }
}
