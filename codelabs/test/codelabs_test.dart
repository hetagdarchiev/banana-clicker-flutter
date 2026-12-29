// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_codelabs/codelab2.dart' as two;
import 'package:travel_codelabs/codelab3.dart' as three;
import 'package:travel_codelabs/codelab4.dart' as four;
import 'package:travel_codelabs/main.dart' as gallery;

void phone(WidgetTester t, [Size size = const Size(390, 844)]) {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
}

Future<void> tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

Future<void> boot(WidgetTester t, Widget app) async {
  await t.pumpWidget(app);
  await t.pump(const Duration(milliseconds: 1900));
  expect(find.byType(CircularProgressIndicator), findsOneWidget);
  await t.pump(const Duration(milliseconds: 100));
  await t.pumpAndSettle();
  expect(find.byType(CircularProgressIndicator), findsNothing);
  expect(find.byType(BackButton), findsNothing);
}

void main() {
  testWidgets('2. Search, filters and saved mountains', (t) async {
    phone(t);
    await t.pumpWidget(const two.MountsApp());
    await t.pumpAndSettle();
    expect(find.text('Discover'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'hawaii');
    await t.pumpAndSettle();
    expect(find.text('Mauna Loa'), findsOneWidget);
    expect(find.text('Mount Semeru'), findsNothing);
    await tap(t, find.byTooltip('Save Mauna Loa'));
    await tap(t, find.byTooltip('Tag'));
    expect(find.text('Mauna Loa'), findsOneWidget);
    await tap(t, find.byTooltip('Remove Mauna Loa'));
    expect(find.text('No saved mountains yet'), findsOneWidget);
    await tap(t, find.byTooltip('Home'));
    await tap(t, find.text('Beach'));
    expect(find.text('Mauna Loa'), findsOneWidget);
    expect(find.text('Mount Semeru'), findsNothing);
    await tap(t, find.byType(two.MountCard).first);
    expect(find.text(two.mounts[2].description), findsOneWidget);
    await tap(t, find.text('Save mountain'));
    await tap(t, find.byTooltip('Filter by category'));
    await tap(t, find.text('All'));
    expect(find.text('Mount Semeru'), findsOneWidget);
  });

  testWidgets('3. Splash, correct details, demo booking and back', (t) async {
    phone(t);
    await boot(t, const three.MountsApp());
    await t.enterText(find.byType(TextField), 'Hawaii');
    await t.pumpAndSettle();
    await tap(t, find.byType(three.MountCard));
    expect(find.text('About Mauna Loa'), findsOneWidget);
    expect(find.text(three.mounts[2].description), findsOneWidget);
    expect(find.text('4.6'), findsOneWidget);
    await tap(t, find.byTooltip('Add bookmark'));
    await tap(t, find.text('Book Now'));
    await tap(t, find.text('Confirm'));
    expect(find.text('Booked · Demo'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.byTooltip('Remove Mauna Loa'), findsOneWidget);
    expect(
        Navigator.canPop(t.element(find.byType(three.LandingPage))), isFalse);
  });

  testWidgets('4. Favorites, comments and route belong to the selected bridge',
      (t) async {
    phone(t);
    await boot(t, const four.BridgesApp());
    await t.enterText(find.byType(TextField), 'Brooklyn');
    await t.pumpAndSettle();
    await tap(t, find.byType(four.AttractionCard));
    expect(find.text(four.bridges[1].description), findsOneWidget);
    await tap(t, find.byTooltip('Add favorite'));
    await tap(t, find.text('Use Itinerary'));
    await tap(t, find.text('Save itinerary'));
    expect(find.text('Itinerary saved'), findsOneWidget);
    await tap(t, find.text('View Comments'));
    await t.enterText(find.byType(TextField), 'Sunset walk');
    await tap(t, find.byTooltip('Add'));
    expect(find.text('Sunset walk'), findsOneWidget);
    Navigator.of(t.element(find.byType(four.CommentSheet))).pop();
    await t.pumpAndSettle();
    await t.pageBack();
    await t.pumpAndSettle();
    await tap(t, find.byTooltip('Favorites'));
    expect(find.text('Manhattan Bridge'), findsOneWidget);
    expect(find.text('Golden Gate Bridge'), findsNothing);
    await tap(t, find.byTooltip('Profile'));
    expect(find.text(four.bridges[1].stops.join(' → ')), findsOneWidget);
    await tap(t, find.byTooltip('Comments'));
    await tap(t, find.text('Golden Gate Bridge'));
    expect(find.text('No comments yet'), findsOneWidget);
  });

  for (final size in [
    const Size(320, 568),
    const Size(760, 360),
    const Size(1280, 790)
  ]) {
    testWidgets('Switch labs and open cards at $size', (t) async {
      phone(t, size);
      gallery.main();
      await t.pumpAndSettle();
      expect(find.byType(two.LandingPage), findsOneWidget);
      await tap(t, find.text('Кодлаб 3'));
      expect(find.byType(three.LandingPage), findsOneWidget);
      if (find.byType(three.MountCard).evaluate().isEmpty) {
        await t.drag(find.byType(ListView).first, const Offset(0, -180));
        await t.pumpAndSettle();
      }
      await tap(t, find.byType(three.MountCard).first);
      expect(find.byType(three.DetailsPage), findsOneWidget);
      await t.drag(find.byType(ListView).first, const Offset(0, -185));
      await t.pumpAndSettle();
      expect(find.text('About Mount Semeru'), findsOneWidget);
      await tap(t, find.text('Кодлаб 4'));
      expect(find.byType(four.LandingPage), findsOneWidget);
      if (find.byType(four.AttractionCard).evaluate().isEmpty) {
        await t.drag(find.byType(ListView).first, const Offset(0, -180));
        await t.pumpAndSettle();
      }
      await tap(t, find.byType(four.AttractionCard).first);
      expect(find.text('Use Itinerary'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
