import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'menu.dart';

typedef Profile = ({String name, String email, String address});

class Receipt {
  const Receipt(this.number, this.meal, this.total, this.payment);
  final int number, total;
  final String meal, payment;
  Map<String, dynamic> toJson() => {
    'number': number,
    'meal': meal,
    'total': total,
    'payment': payment,
  };
  factory Receipt.fromJson(Map<String, dynamic> j) =>
      Receipt(j['number'], j['meal'], j['total'], j['payment']);
}

class LocalRepository {
  LocalRepository(this._prefs);
  final SharedPreferences _prefs;
  Set<String> get favorites =>
      (_prefs.getStringList('favorites') ?? []).toSet();
  Future<bool> saveFavorites(Set<String> ids) =>
      _prefs.setStringList('favorites', ids.toList());
  Profile get profile {
    final values = _prefs.getStringList('profile') ?? ['Guest', '', ''];
    return (name: values[0], email: values[1], address: values[2]);
  }

  Future<bool> saveProfile(Profile p) =>
      _prefs.setStringList('profile', [p.name, p.email, p.address]);
  List<Receipt> get history => (_prefs.getStringList('orders') ?? [])
      .map((s) => Receipt.fromJson(jsonDecode(s)))
      .toList();
  String get payment => _prefs.getString('payment') ?? 'Credit card';
  Future<bool> setPayment(String? value) => value == null
      ? _prefs.remove('payment')
      : _prefs.setString('payment', value);
  Future<Receipt> placeOrder(Meal meal, String method) async {
    final orders = history;
    final receipt = Receipt(
      orders.length + 1,
      '${meal.quantity} × ${meal.burger.variety} · Heat ${meal.heat}/4'
      '${meal.extras.isEmpty ? '' : '\n${meal.extras.join(', ')}'}',
      meal.total,
      method,
    );
    final saved = await _prefs.setStringList(
      'orders',
      [...orders, receipt].map((r) => jsonEncode(r.toJson())).toList(),
    );
    if (!saved) throw StateError('Order could not be saved');
    return receipt;
  }
}
