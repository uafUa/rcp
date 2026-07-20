import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pastry_recipe_app/models/nav_item.dart';
import 'package:pastry_recipe_app/widgets/mobile_bottom_nav.dart';

void main() {
  testWidgets('mobile navigation exposes and selects primary sections',
      (tester) async {
    int? selectedIndex;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: MobileBottomNav(
            currentIndex: 0,
            items: navItems,
            onTap: (index) => selectedIndex = index,
          ),
        ),
      ),
    );

    expect(find.text('Recipes'), findsOneWidget);
    expect(find.text('Shopping List'), findsOneWidget);
    expect(find.text('Ingredients'), findsOneWidget);

    await tester.tap(find.text('Shopping List'));
    expect(selectedIndex, 1);
  });
}
