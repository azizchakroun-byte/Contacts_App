import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:contacts_app/main.dart';
import 'package:contacts_app/models/contact.dart';
import 'package:contacts_app/providers/contact_provider.dart';
import 'package:contacts_app/providers/locale_provider.dart';
import 'package:contacts_app/widgets/contact_card.dart';

void main() {
  test('Contact serialization roundtrip (fromJson / toJson / copyWith)', () {
    const original = Contact(
      id: 1,
      name: 'Amine Ben Ali',
      phone: '+21622111222',
      email: 'amine@example.com',
    );
    final decoded = Contact.fromJson(original.toJson());
    final updated = decoded.copyWith(name: 'Amine Updated');

    expect(decoded.id, 1);
    expect(decoded.name, 'Amine Ben Ali');
    expect(updated.name, 'Amine Updated');
    expect(updated.phone, '+21622111222');
  });

  test('LocaleProvider toggles cleanly between FR and AR', () {
    final locale = LocaleProvider();
    expect(locale.languageCode, 'fr');
    expect(locale.tr('loginTitle'), 'Connexion');

    locale.toggleLanguage();
    expect(locale.languageCode, 'ar');
    expect(locale.isArabic, isTrue);
    expect(locale.tr('loginTitle'), 'تسجيل الدخول');
  });

  testWidgets('ContactsApp renders LoginScreen and switches FR to AR',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
          ChangeNotifierProvider(create: (_) => ContactProvider()),
        ],
        child: const ContactsApp(),
      ),
    );

    expect(find.text('Connexion'), findsWidgets);
    await tester.tap(find.text('AR'));
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول'), findsWidgets);
  });

  testWidgets('ContactCard displays contact name and triggers callbacks',
      (WidgetTester tester) async {
    var tapped = false;
    var edited = false;
    var deleted = false;

    const sample = Contact(
      id: 5,
      name: 'Nadia Tounsi',
      phone: '+21655000111',
      email: 'nadia@example.com',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ContactCard(
            contact: sample,
            onTap: () => tapped = true,
            onEdit: () => edited = true,
            onDelete: () => deleted = true,
          ),
        ),
      ),
    );

    expect(find.text('Nadia Tounsi'), findsOneWidget);
    await tester.tap(find.text('Nadia Tounsi'));
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.tap(find.byIcon(Icons.delete_outline));

    expect(tapped, isTrue);
    expect(edited, isTrue);
    expect(deleted, isTrue);
  });
}
