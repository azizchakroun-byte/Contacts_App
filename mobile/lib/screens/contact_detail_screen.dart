import 'package:flutter/material.dart'; // Importe les widgets Material de Flutter
import 'package:provider/provider.dart'; // Importe Provider pour accéder aux providers et écouter l'état
import '../models/contact.dart'; // Importe le modèle Contact
import '../providers/contact_provider.dart'; // Importe le provider gérant la liste et la suppression des contacts
import '../providers/locale_provider.dart'; // Importe le provider gérant la langue de l'application
import 'add_contact_screen.dart'; // Importe l'écran d'édition permettant de modifier le contact

class ContactDetailScreen extends StatelessWidget { // Écran affichant les détails complets d'un contact sélectionné
  final Contact contact; // Contact initial passé lors de la navigation

  const ContactDetailScreen({super.key, required this.contact}); // Constructeur exigeant le contact à afficher

  @override
  Widget build(BuildContext context) { // Construit l'interface de la page de détail
    final locale = context.watch<LocaleProvider>(); // Écoute les changements de langue pour traduire les textes
    final latestContact = context.watch<ContactProvider>().contacts.firstWhere( // Récupère la version la plus récente du contact dans le provider (ex. après modification)
          (c) => c.id != null && c.id == contact.id, // Compare l'ID du contact
          orElse: () => contact, // Repli sur le contact initial s'il n'est plus trouvé dans la liste
        );

    return Scaffold( // Structure de base d'une page Material
      appBar: AppBar( // Barre supérieure
        title: Text(locale.tr('detailTitle')), // Titre traduit de l'écran de détail
        actions: [ // Boutons d'action à droite dans l'AppBar
          IconButton( // Bouton pour modifier le contact
            tooltip: locale.tr('edit'), // Infobulle traduite
            icon: const Icon(Icons.edit), // Icône crayon
            onPressed: () { // Ouvre AddContactScreen pré-rempli avec latestContact
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AddContactScreen(existingContact: latestContact),
                ),
              );
            },
          ),
          if (latestContact.id != null) // Affiche le bouton supprimer uniquement si le contact a un ID valide
            IconButton( // Bouton pour supprimer le contact
              tooltip: locale.tr('delete'), // Infobulle traduite
              icon: const Icon(Icons.delete), // Icône corbeille
              onPressed: () async { // Supprime le contact via ContactProvider puis ferme l'écran si succès
                final deleted = await context
                    .read<ContactProvider>()
                    .deleteContact(latestContact.id!);
                if (deleted && context.mounted) { // Vérifie que le widget est toujours monté avant de pop
                  Navigator.of(context).pop(true); // Retourne à l'écran précédent en signalant la suppression
                }
              },
            ),
        ],
      ),
      body: Padding( // Ajoute une marge intérieure de 20 px autour des informations du contact
        padding: const EdgeInsets.all(20),
        child: Column( // Affiche les champs du contact verticalement
          crossAxisAlignment: CrossAxisAlignment.start, // Aligne les libellés et valeurs au début de la ligne (LTR ou RTL)
          children: [
            Text( // Libellé "Nom"
              locale.tr('name'),
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 4), // Petit espace vertical entre le libellé et la valeur
            Text( // Valeur du nom du contact
              latestContact.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const Divider(height: 28), // Ligne de séparation horizontale avec espacement
            Text( // Libellé "Téléphone"
              locale.tr('phone'),
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 4), // Petit espace vertical
            Text( // Valeur du numéro de téléphone
              latestContact.phone,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (latestContact.email != null && // Affiche la section e-mail uniquement si un e-mail non vide existe
                latestContact.email!.trim().isNotEmpty) ...[
              const Divider(height: 28), // Séparateur avant l'e-mail
              Text( // Libellé e-mail optionnel
                locale.tr('emailOptional'),
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 4), // Petit espace vertical
              Text( // Valeur de l'adresse e-mail
                latestContact.email!,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}