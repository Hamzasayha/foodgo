class Burger {
  const Burger(
    this.id,
    this.name,
    this.variety,
    this.category,
    this.cents,
    this.rating,
    this.image,
    this.description,
  );
  final String id, name, variety, category, image, description;
  final int cents;
  final double rating;
}

const menu = [
  Burger(
    'cheese',
    'Cheeseburger',
    "Wendy’s Burger",
    'Classic',
    830,
    4.9,
    'assets/images/b2.png',
    'A toasted sesame bun holds a juicy beef patty, melting cheddar and crisp lettuce. Finished with pickles and our house burger sauce.',
  ),
  Burger(
    'veggie',
    'Hamburger',
    'Veggie Burger',
    'Sliders',
    810,
    4.8,
    'assets/images/b2.png',
    'A golden vegetable patty with garden lettuce, sliced tomato and a tangy herb dressing.',
  ),
  Burger(
    'chicken',
    'Hamburger',
    'Chicken Burger',
    'Classic',
    1330,
    4.6,
    'assets/images/b2.png',
    'Tender chicken with shredded lettuce and creamy mayonnaise in a soft toasted bun.',
  ),
  Burger(
    'fried',
    'Hamburger',
    'Fried Chicken Burger',
    'Combos',
    1830,
    4.5,
    'assets/images/b2.png',
    'Crispy chicken, crunchy pickles and a smoky pepper sauce. Served with a side of fries.',
  ),
];
const toppings = {'Tomato': 50, 'Onions': 35, 'Pickles': 40, 'Cheddar': 100};
const sides = {'Fries': 250, 'Salad': 200, 'Nuggets': 300};
String money(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';

class Meal {
  Meal(this.burger, this.quantity, this.heat, Set<String> extras)
    : extras = Set.unmodifiable(extras);
  final Burger burger;
  final int quantity, heat;
  final Set<String> extras;
  int get subtotal =>
      quantity *
      (burger.cents +
          extras.fold<int>(0, (sum, e) => sum + (toppings[e] ?? sides[e]!)));
  int get tax => (subtotal * .08).round();
  int get delivery => 340;
  int get total => subtotal + tax + delivery;
}
