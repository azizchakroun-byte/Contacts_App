import 'package:flutter/material.dart'; // Importe MaterialApp, Directionality et les widgets de base
import 'package:provider/provider.dart'; // Importe MultiProvider et ChangeNotifierProvider
import 'providers/contact_provider.dart'; // Importe ContactProvider
import 'providers/locale_provider.dart'; // Importe LocaleProvider
import 'screens/login_screen.dart'; // Importe l'écran initial LoginScreen

void main() { // Point d'entrée principal de l'application Flutter
  WidgetsFlutterBinding.ensureInitialized(); // Initialise les liaisons moteur Flutter avant runApp
  runApp( // Lance l'application racine
    MultiProvider( // Fournit plusieurs providers à toute l'arborescence de widgets
      providers: [ // Liste des providers enregistrés
        ChangeNotifierProvider(create: (_) => LocaleProvider()), // Provider de langue (FR/AR/EN)
        ChangeNotifierProvider(create: (_) => ContactProvider()), // Provider des contacts et de l'auth
      ],
      child: const ContactsApp(), // Widget racine de l'application
    ),
  );
}

class ContactsApp extends StatelessWidget { // Widget racine configurant le thème et la direction du texte
  const ContactsApp({super.key}); // Constructeur constant

  @override
  Widget build(BuildContext context) { // Construit MaterialApp
    final locale = context.watch<LocaleProvider>(); // Écoute les changements de langue
    return MaterialApp( // Configuration principale de l'application Material
      title: locale.tr('appTitle'), // Titre de l'application traduit
      debugShowCheckedModeBanner: false, // Masque le bandeau "DEBUG" en haut à droite
      theme: ThemeData( // Thème visuel global
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal), // Palette générée à partir de la couleur teal
        useMaterial3: true, // Active Material Design 3
      ),
      builder: (context, child) { // Enveloppe l'application pour gérer le sens de lecture LTR / RTL
        return Directionality( // Force la direction du texte selon la langue
          textDirection:
              locale.isArabic ? TextDirection.rtl : TextDirection.ltr, // Droite à gauche pour l'arabe, gauche à droite sinon
          child: child ?? const SizedBox.shrink(), // Affiche l'écran courant ou un widget vide de secours
        );
      },
      home: const LoginScreen(), // Premier écran affiché au lancement de l'application
    );
  }
}