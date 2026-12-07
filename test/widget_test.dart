import 'package:provider/provider.dart';
import 'package:foodgo/features/account/account_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodgo/data/local_repository.dart';
import 'package:foodgo/data/menu.dart';
import 'package:foodgo/features/order/order_view_model.dart';
import 'package:foodgo/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LocalRepository repo;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repo = LocalRepository(await SharedPreferences.getInstance());
  });
  test(
    'Extras scale per portion and checkout stores a single receipt',
    () async {
      final vm = OrderViewModel(menu.first, repo);
      vm.toggle('Cheddar');
      vm.portion(1);
      expect(vm.meal.subtotal, 1860);
      expect(vm.meal.total, 2349);
      await Future.wait([vm.checkout(), vm.checkout()]);
      expect(repo.history.single.total, 2349);
    },
  );
  testWidgets('Search, save a favorite, edit the profile and chat offline', (
    tester,
  ) async {
    await tester.pumpWidget(MyApp(repository: repo));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'veggie');
    await tester.pump();
    expect(find.text('Veggie Burger'), findsOneWidget);
    await tester.tap(find.byTooltip('Save favorite'));
    await tester.pump();
    await tester.tap(find.byTooltip('Favorites'));
    await tester.pump();
    expect(repo.favorites, {'veggie'});
    expect(find.text('Veggie Burger'), findsOneWidget);
    await tester.tap(find.byTooltip('Profile'));
    await tester.pump();
    await tester.ensureVisible(find.text('Edit profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Nour');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(repo.profile.name, 'Nour');
    await tester.tap(find.byTooltip('Chat'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Where is my order?');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pump();
    expect(find.text('Where is my order?'), findsOneWidget);
    final chat = tester
        .element(find.text('Foodgo support'))
        .read<ChatViewModel>();
    expect(chat.messages.where((message) => !message.user), hasLength(1));
  });
  testWidgets('Order a burger and return to the menu', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MyApp(repository: repo));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cheeseburger').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Order now'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pay now'));
    await tester.pumpAndSettle();
    expect(find.text('Success!'), findsOneWidget);
    expect(repo.history.single.total, 1236);
    await tester.tap(find.text('Go back to menu'));
    await tester.pumpAndSettle();
    expect(find.text('Foodgo'), findsOneWidget);
  });
  testWidgets('Customize a meal and revise it after reviewing the total', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MyApp(repository: repo));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Build a burger'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Tomato'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tomato'));
    await tester.pump();
    expect(find.text(money(880)), findsOneWidget);
    await tester.tap(find.text('Order now'));
    await tester.pumpAndSettle();
    expect(find.text(money(1290)), findsWidgets);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Customize your burger'), findsOneWidget);
    expect(find.text(money(880)), findsOneWidget);
  });
}
