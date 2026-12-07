import 'package:flutter/foundation.dart';
import '../../data/menu.dart';
import '../../data/local_repository.dart';

class OrderViewModel extends ChangeNotifier {
  OrderViewModel(this.burger, this.repository) : payment = repository.payment;
  final Burger burger;
  final LocalRepository repository;
  int quantity = 1, heat = 1;
  final _extras = <String>{};
  String payment;
  bool remember = true, submitting = false;
  Receipt? receipt;
  Meal get meal => Meal(burger, quantity, heat, _extras);
  void portion(int change) {
    quantity = (quantity + change).clamp(1, 20);
    notifyListeners();
  }

  void spice(double value) {
    heat = value.round();
    notifyListeners();
  }

  void toggle(String name) {
    if (!_extras.remove(name)) _extras.add(name);
    notifyListeners();
  }

  void payWith(String value) {
    payment = value;
    notifyListeners();
  }

  void rememberPayment(bool value) {
    remember = value;
    notifyListeners();
  }

  Future<void> checkout() async {
    if (submitting || receipt != null) return;
    submitting = true;
    notifyListeners();
    try {
      await repository.setPayment(remember ? payment : null);
      receipt = await repository.placeOrder(meal, payment);
    } finally {
      submitting = false;
      notifyListeners();
    }
  }
}
