import 'package:flutter/material.dart'; // Importe les widgets Material de Flutter
import 'package:provider/provider.dart'; // Importe Provider pour accéder aux providers et écouter l'état
import '../models/contact.dart'; // Importe le modèle Contact
import '../providers/contact_provider.dart'; // Importe le provider gérant l'ajout et la modification des contacts
import '../providers/locale_provider.dart'; // Importe le provider gérant la langue de l'application

class AddContactScreen extends StatefulWidget { // Écran avec état pour ajouter un nouveau contact ou modifier un contact existant
  final Contact? existingContact; // Contact optionnel : si fourni, l'écran passe en mode édition

  const AddContactScreen({super.key, this.existingContact}); // Constructeur acceptant existingContact en option

  bool get isEditing => existingContact != null; // Retourne true si on modifie un contact existant

  @override
  State<AddContactScreen> createState() => _AddContactScreenState(); // Crée l'état associé à AddContactScreen
}

class _AddContactScreenState extends State<AddContactScreen> { // État interne gérant le formulaire et l'enregistrement
  final _formKey = GlobalKey<FormState>(); // Clé permettant de valider les champs du formulaire
  late final TextEditingController _nameController; // Contrôleur du champ nom
  late final TextEditingController _phoneController; // Contrôleur du champ téléphone
  late final TextEditingController _emailController; // Contrôleur du champ e-mail optionnel
  bool _isSaving = false; // Indique si l'enregistrement vers l'API est en cours

  @override
  void initState() { // Initialise les contrôleurs avec les valeurs existantes si en mode édition
    super.initState(); // Appelle initState du parent
    _nameController = TextEditingController(text: widget.existingContact?.name ?? ''); // Pré-remplit le nom ou chaîne vide
    _phoneController = TextEditingController(text: widget.existingContact?.phone ?? ''); // Pré-remplit le téléphone ou chaîne vide
    _emailController = TextEditingController(text: widget.existingContact?.email ?? ''); // Pré-remplit l'e-mail ou chaîne vide
  }

  @override
  void dispose() { // Libère la mémoire des contrôleurs quand l'écran est fermé
    _nameController.dispose(); // Libère le contrôleur nom
    _phoneController.dispose(); // Libère le contrôleur téléphone
    _emailController.dispose(); // Libère le contrôleur e-mail
    super.dispose(); // Appelle dispose du parent
  }

  Future<void> _save() async { // Valide le formulaire et envoie la création ou la mise à jour au backend
    final locale = context.read<LocaleProvider>(); // Accède aux traductions sans écouter les changements ici
    if (!_formKey.currentState!.validate()) { // Vérifie que les champs obligatoires sont valides
      return; // Interrompt l'enregistrement si la validation échoue
    }

    final name = _nameController.text.trim(); // Récupère le nom sans espaces superflus
    final phone = _phoneController.text.trim(); // Récupère le téléphone sans espaces superflus
    final emailText = _emailController.text.trim(); // Récupère l'e-mail nettoyé
    final email = emailText.isEmpty ? null : emailText; // Convertit une chaîne vide en null

    setState(() => _isSaving = true); // Active l'état de sauvegarde et désactive le bouton
    final provider = context.read<ContactProvider>(); // Récupère ContactProvider

    final saved = widget.isEditing && widget.existingContact?.id != null // Choisit updateContact ou addContact selon le mode
        ? await provider.updateContact( // Met à jour le contact existant via son ID
            id: widget.existingContact!.id!,
            name: name,
            phone: phone,
            email: email,
          )
        : await provider.addContact( // Crée un nouveau contact via l'API
            name: name,
            phone: phone,
            email: email,
          );

    if (!mounted) return; // Vérifie que le widget est toujours actif avant de modifier l'état ou naviguer
    setState(() => _isSaving = false); // Réactive le bouton après la réponse de l'API

    if (saved) { // Si l'ajout ou la modification a réussi
      Navigator.of(context).pop(true); // Ferme l'écran et renvoie true à l'écran précédent
    } else { // En cas d'échec côté API ou réseau
      final err = provider.errorMessage ?? locale.tr('failedSaveContact'); // Récupère le message d'erreur approprié
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err))); // Affiche une notification d'erreur en bas
    }
  }

  @override
  Widget build(BuildContext context) { // Construit l'interface utilisateur du formulaire de contact
    final locale = context.watch<LocaleProvider>(); // Écoute les changements de langue pour traduire les textes
    final titleKey = widget.isEditing ? 'editContactTitle' : 'addContactTitle'; // Clé du titre selon ajout ou édition
    final buttonKey = widget.isEditing ? 'updateContact' : 'saveContact'; // Clé du texte du bouton principal

    return Scaffold( // Structure de base d'une page Material
      appBar: AppBar(title: Text(locale.tr(titleKey))), // Barre supérieure avec titre traduit
      body: Padding( // Ajoute une marge intérieure de 16 px autour du formulaire
        padding: const EdgeInsets.all(16),
        child: Form( // Formulaire contrôlé par _formKey
          key: _formKey,
          child: Column( // Dispose les champs et le bouton verticalement
            children: [
              TextFormField( // Champ obligatoire pour le nom du contact
                controller: _nameController, // Relie le champ au contrôleur nom
                decoration: InputDecoration(
                  labelText: locale.tr('name'), // Libellé "Nom" traduit
                  border: const OutlineInputBorder(), // Bordure rectangulaire
                ),
                validator: (value) { // Vérifie que le nom n'est pas vide
                  if ((value ?? '').trim().isEmpty) {
                    return locale.tr('nameRequired'); // Message d'erreur traduit si vide
                  }
                  return null; // Champ valide
                },
              ),
              const SizedBox(height: 12), // Espace vertical de 12 px
              TextFormField( // Champ obligatoire pour le numéro de téléphone
                controller: _phoneController, // Relie le champ au contrôleur téléphone
                keyboardType: TextInputType.phone, // Affiche le clavier téléphone
                decoration: InputDecoration(
                  labelText: locale.tr('phone'), // Libellé "Téléphone" traduit
                  border: const OutlineInputBorder(), // Bordure rectangulaire
                ),
                validator: (value) { // Vérifie que le téléphone n'est pas vide
                  if ((value ?? '').trim().isEmpty) {
                    return locale.tr('phoneRequired'); // Message d'erreur traduit si vide
                  }
                  return null; // Champ valide
                },
              ),
              const SizedBox(height: 12), // Espace vertical de 12 px
              TextFormField( // Champ optionnel pour l'adresse e-mail
                controller: _emailController, // Relie le champ au contrôleur e-mail
                keyboardType: TextInputType.emailAddress, // Clavier adapté aux adresses e-mail
                decoration: InputDecoration(
                  labelText: locale.tr('emailOptional'), // Libellé e-mail optionnel traduit
                  border: const OutlineInputBorder(), // Bordure rectangulaire
                ),
              ),
              const SizedBox(height: 20), // Espace avant le bouton de validation
              SizedBox( // Bouton pleine largeur
                width: double.infinity,
                child: FilledButton( // Bouton principal Material
                  onPressed: _isSaving ? null : _save, // Désactive le bouton pendant l'enregistrement
                  child: Text( // Affiche "Enregistrement..." pendant l'envoi ou le libellé d'action
                    _isSaving ? locale.tr('saving') : locale.tr(buttonKey),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}