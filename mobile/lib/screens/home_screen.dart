import 'package:flutter/material.dart'; // Importe les widgets Material de Flutter
import 'package:provider/provider.dart'; // Importe Provider pour lire et écouter l'état global
import '../providers/contact_provider.dart'; // Importe le provider gérant la liste et la recherche des contacts
import '../providers/locale_provider.dart'; // Importe le provider gérant la langue de l'application
import '../services/api_service.dart'; // Importe ApiService pour effacer le jeton à la déconnexion
import '../widgets/contact_card.dart'; // Importe le widget d'affichage d'une carte de contact
import 'add_contact_screen.dart'; // Importe l'écran d'ajout / modification d'un contact
import 'contact_detail_screen.dart'; // Importe l'écran de détail d'un contact
import 'login_screen.dart'; // Importe l'écran de connexion

class HomeScreen extends StatelessWidget { // Écran principal affichant la barre de recherche et la liste des contacts
  const HomeScreen({super.key}); // Constructeur constant

  void _logout(BuildContext context) { // Déconnecte l'utilisateur et revient à l'écran de connexion
    ApiService.clearToken(); // Supprime le jeton d'authentification en mémoire
    context.read<ContactProvider>().logout(); // Réinitialise l'état des contacts dans le provider
    Navigator.of(context).pushReplacement( // Remplace HomeScreen par LoginScreen pour empêcher le retour arrière
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) { // Construit l'interface de HomeScreen
    final provider = context.watch<ContactProvider>(); // Écoute les changements de ContactProvider (liste, chargement, erreur, recherche)
    final locale = context.watch<LocaleProvider>(); // Écoute les changements de langue pour traduire les textes
    final items = provider.contacts; // Récupère la liste des contacts (filtrée si une recherche est active)

    return Scaffold( // Structure visuelle principale de la page
      appBar: AppBar( // Barre supérieure
        title: Text(locale.tr('myContacts')), // Titre traduit ("Mes contacts")
        actions: [ // Boutons d'action à droite dans l'AppBar
          TextButton( // Bouton pour changer la langue (FR / AR / EN)
            onPressed: () => context.read<LocaleProvider>().toggleLanguage(),
            child: Text(locale.tr('toggleLang')), // Libellé du bouton de langue
          ),
          IconButton( // Bouton pour recharger les contacts depuis l'API
            tooltip: locale.tr('refresh'), // Infobulle traduite
            icon: const Icon(Icons.refresh), // Icône actualiser
            onPressed: () => context.read<ContactProvider>().loadContacts(), // Relance le chargement des contacts
          ),
          IconButton( // Bouton de déconnexion
            tooltip: locale.tr('logout'), // Infobulle traduite
            icon: const Icon(Icons.logout), // Icône déconnexion
            onPressed: () => _logout(context), // Appelle la méthode _logout
          ),
        ],
      ),
      body: Column( // Disposition verticale : barre de recherche en haut + liste en dessous
        children: [
          Padding( // Marge autour du champ de recherche
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: TextField( // Champ de recherche en temps réel
              onChanged: (value) => // Met à jour le filtre de recherche à chaque frappe
                  context.read<ContactProvider>().setSearchQuery(value),
              decoration: InputDecoration(
                hintText: locale.tr('searchHint'), // Texte indicatif traduit
                prefixIcon: const Icon(Icons.search), // Icône loupe à gauche du champ
                border: const OutlineInputBorder(), // Bordure rectangulaire
              ),
            ),
          ),
          Expanded( // Prend tout l'espace vertical restant pour la liste ou les états vides/erreur/chargement
            child: Builder(
              builder: (context) {
                if (provider.isLoading) { // Affiche un indicateur de chargement pendant la requête réseau
                  return const Center(child: CircularProgressIndicator());
                }
                if (provider.errorMessage != null && items.isEmpty) { // Affiche l'erreur si la liste est vide
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(provider.errorMessage!), // Message d'erreur retourné par le provider
                    ),
                  );
                }
                if (items.isEmpty) { // Si aucun contact n'est à afficher
                  final emptyMsg = provider.searchQuery.trim().isNotEmpty // Distingue "aucun résultat de recherche" et "aucun contact"
                      ? locale.tr('noSearchMatch')
                      : locale.tr('noContacts');
                  return Center(child: Text(emptyMsg)); // Message centré
                }
                return ListView.builder( // Liste performante des contacts
                  itemCount: items.length, // Nombre d'éléments à afficher
                  itemBuilder: (context, index) { // Construit la carte de chaque contact
                    final contact = items[index]; // Contact courant
                    return ContactCard(
                      contact: contact, // Données du contact
                      onTap: () { // Ouvre l'écran de détail au clic sur la carte
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ContactDetailScreen(contact: contact),
                          ),
                        );
                      },
                      onEdit: () { // Ouvre l'écran d'édition avec le contact existant
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                AddContactScreen(existingContact: contact),
                          ),
                        );
                      },
                      onDelete: () async { // Supprime le contact et affiche une notification si réussi
                        if (contact.id == null) return; // Sécurité si l'ID est absent
                        final deleted = await context
                            .read<ContactProvider>()
                            .deleteContact(contact.id!); // Appelle la suppression côté API et provider
                        if (deleted && context.mounted) { // Vérifie que le widget est toujours actif avant d'afficher la SnackBar
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(locale.tr('contactDeleted'))), // Message de confirmation traduit
                          );
                        }
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton( // Bouton flottant "+" pour ajouter un contact
        onPressed: () { // Navigue vers l'écran d'ajout de contact
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddContactScreen()),
          );
        },
        child: const Icon(Icons.add), // Icône plus (+)
      ),
    );
  }
}