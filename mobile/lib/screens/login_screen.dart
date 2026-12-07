import 'package:flutter/material.dart'; // Importe les widgets Material de Flutter
import 'package:provider/provider.dart'; // Importe Provider pour gérer l'état et les traductions
import '../providers/contact_provider.dart'; // Importe le provider des contacts
import '../providers/locale_provider.dart'; // Importe le provider de langue
import '../services/api_service.dart'; // Importe le service d'appel API (login / signup)
import 'home_screen.dart'; // Importe l'écran d'accueil affiché après connexion

class LoginScreen extends StatefulWidget { // Écran avec état pour gérer le formulaire et le chargement
  const LoginScreen({super.key}); // Constructeur constant

  @override
  State<LoginScreen> createState() => _LoginScreenState(); // Crée l'état associé à LoginScreen
}

class _LoginScreenState extends State<LoginScreen> { // État interne de l'écran de connexion
  final _formKey = GlobalKey<FormState>(); // Clé permettant de valider tous les champs du formulaire
  final _emailController = TextEditingController(); // Contrôleur du champ e-mail
  final _passwordController = TextEditingController(); // Contrôleur du champ mot de passe
  bool _isSignup = false; // false = mode connexion, true = mode inscription
  bool _isSubmitting = false; // Indique si une requête réseau est en cours
  String? _errorText; // Stocke le message d'erreur affiché à l'utilisateur si besoin

  @override
  void dispose() { // Libère la mémoire des contrôleurs quand l'écran est fermé
    _emailController.dispose(); // Libère le contrôleur e-mail
    _passwordController.dispose(); // Libère le contrôleur mot de passe
    super.dispose(); // Appelle dispose() de la classe parente
  }

  Future<void> _submit() async { // Valide le formulaire et envoie la requête login ou signup
    final locale = context.read<LocaleProvider>(); // Accède aux traductions sans réécouter l'arbre de widgets
    if (!_formKey.currentState!.validate()) { // Vérifie les règles de validation des champs
      return; // Arrête l'envoi si un champ est invalide
    }

    final email = _emailController.text.trim(); // Récupère l'e-mail sans espaces au début/à la fin
    final password = _passwordController.text; // Récupère le mot de passe saisi

    setState(() { // Passe l'écran en état de soumission et efface l'ancienne erreur
      _isSubmitting = true; // Désactive les boutons pendant l'appel réseau
      _errorText = null; // Réinitialise l'erreur précédente
    });

    try { // Tente l'appel à l'API FastAPI
      final ok = _isSignup // Choisit signup ou login selon le mode actif
          ? await ApiService.signup(email, password) // Appelle l'inscription
          : await ApiService.login(email, password); // Appelle la connexion

      if (!mounted) return; // Vérifie que l'écran est toujours monté avant de toucher au state

      if (!ok) { // Si l'API a refusé la connexion ou l'inscription
        setState(() { // Affiche le message d'échec traduit
          _errorText = _isSignup
              ? locale.tr('signupFailed')
              : locale.tr('loginFailed');
        });
        return; // Ne navigue pas vers HomeScreen
      }

      await context.read<ContactProvider>().loadContacts(); // Charge les contacts de l'utilisateur connecté
      if (!mounted) return; // Vérifie encore que l'écran est monté après l'attente réseau

      Navigator.of(context).pushReplacement( // Remplace LoginScreen par HomeScreen
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (e) { // Capture les erreurs réseau (timeout, serveur injoignable, etc.)
      if (!mounted) return;
      setState(() => _errorText = '${locale.tr('connectionError')}: $e'); // Affiche le détail de l'erreur
    } finally { // Exécuté à la fin dans tous les cas
      if (mounted) {
        setState(() => _isSubmitting = false); // Réactive les champs et boutons
      }
    }
  }

  @override
  Widget build(BuildContext context) { // Construit l'interface graphique de LoginScreen
    final locale = context.watch<LocaleProvider>(); // Écoute les changements de langue pour mettre à jour les textes

    return Scaffold( // Structure de base d'une page Material
      appBar: AppBar( // Barre du haut
        title: Text(locale.tr(_isSignup ? 'signupTitle' : 'loginTitle')), // Titre selon connexion ou inscription
        actions: [ // Bouton à droite pour changer de langue
          TextButton(
            onPressed: _isSubmitting // Désactivé pendant l'envoi de la requête
                ? null
                : () => context.read<LocaleProvider>().toggleLanguage(), // Bascule vers la langue suivante
            child: Text(locale.tr('toggleLang')), // Libellé du bouton de langue
          ),
        ],
      ),
      body: Padding( // Ajoute une marge intérieure de 16 px autour du formulaire
        padding: const EdgeInsets.all(16),
        child: Form( // Conteneur du formulaire lié à _formKey
          key: _formKey,
          child: Column( // Aligne les éléments verticalement
            mainAxisAlignment: MainAxisAlignment.center, // Centre le formulaire au milieu de l'écran
            children: [
              TextFormField( // Champ de saisie de l'e-mail avec validation
                controller: _emailController, // Relie le champ au contrôleur e-mail
                keyboardType: TextInputType.emailAddress, // Affiche le clavier adapté aux e-mails
                decoration: InputDecoration(
                  labelText: locale.tr('email'), // Libellé "E-mail" traduit
                  border: const OutlineInputBorder(), // Bordure rectangulaire autour du champ
                ),
                validator: (value) { // Règles de contrôle de la saisie e-mail
                  final v = (value ?? '').trim();
                  if (v.isEmpty) return locale.tr('emptyCredentials'); // Champ vide
                  if (!v.contains('@')) return locale.tr('invalidEmail'); // Format e-mail basique invalide
                  return null; // Valide
                },
              ),
              const SizedBox(height: 12), // Espace vertical de 12 px entre les deux champs
              TextFormField( // Champ de saisie du mot de passe avec validation
                controller: _passwordController, // Relie le champ au contrôleur mot de passe
                obscureText: true, // Masque les caractères saisis par des points
                decoration: InputDecoration(
                  labelText: locale.tr('password'), // Libellé "Mot de passe" traduit
                  border: const OutlineInputBorder(), // Bordure rectangulaire
                ),
                validator: (value) { // Règles de contrôle du mot de passe
                  final v = value ?? '';
                  if (v.isEmpty) return locale.tr('emptyCredentials'); // Mot de passe vide
                  if (v.length < 4) return locale.tr('shortPassword'); // Trop court (moins de 4 caractères)
                  return null; // Valide
                },
              ),
              if (_errorText != null) ...[ // Affiche le bloc d'erreur uniquement si _errorText n'est pas null
                const SizedBox(height: 12), // Espace au-dessus du message d'erreur
                Text(
                  _errorText!, // Texte de l'erreur
                  style: TextStyle(color: Theme.of(context).colorScheme.error), // Couleur d'erreur du thème
                ),
              ],
              const SizedBox(height: 16), // Espace avant le bouton principal
              SizedBox( // Force le bouton à prendre toute la largeur disponible
                width: double.infinity,
                child: FilledButton( // Bouton principal plein
                  onPressed: _isSubmitting ? null : _submit, // Bloque un double clic pendant la requête
                  child: Text(
                    _isSubmitting // Affiche "Veuillez patienter..." pendant l'appel réseau
                        ? locale.tr('pleaseWait')
                        : locale.tr(_isSignup ? 'signupButton' : 'loginButton'), // Texte selon le mode actif
                  ),
                ),
              ),
              TextButton( // Bouton secondaire pour passer de Connexion à Inscription et inversement
                onPressed: _isSubmitting
                    ? null
                    : () => setState(() {
                          _isSignup = !_isSignup; // Inverse le mode connexion / inscription
                          _errorText = null; // Efface toute erreur précédente lors du changement de mode
                        }),
                child: Text(
                  locale.tr(_isSignup ? 'switchToLogin' : 'switchToSignup'), // Texte du lien de bascule
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}