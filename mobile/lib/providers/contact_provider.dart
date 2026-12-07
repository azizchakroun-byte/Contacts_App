import 'package:flutter/foundation.dart'; // Fournit ChangeNotifier pour notifier les widgets lors d'un changement d'état
import '../models/contact.dart'; // Importe le modèle Contact
import '../repositories/contact_repository.dart'; // Importe le repository gérant la synchronisation API + base locale

class ContactProvider extends ChangeNotifier { // Provider gérant l'état des contacts, la recherche, le chargement et les erreurs
  final ContactRepository _repository; // Instance du repository utilisée pour les opérations sur les contacts

  ContactProvider({ContactRepository? repository}) // Permet d'injecter un repository ou d'en créer un par défaut
      : _repository = repository ?? ContactRepository();

  List<Contact> _contacts = []; // Liste complète des contacts chargés
  String _searchQuery = ''; // Texte actuel saisi dans la barre de recherche
  bool _isLoading = false; // Indique si un chargement des contacts est en cours
  String? _errorMessage; // Contient le dernier message d'erreur éventuel

  List<Contact> get contacts { // Retourne tous les contacts ou ceux filtrés par _searchQuery
    if (_searchQuery.trim().isEmpty) { // Si aucune recherche n'est active
      return List.unmodifiable(_contacts); // Retourne une vue non modifiable de toute la liste
    }
    final q = _searchQuery.toLowerCase().trim(); // Normalise la requête de recherche en minuscules
    return List.unmodifiable( // Retourne la liste filtrée sans permettre de la modifier directement
      _contacts.where((c) { // Filtre chaque contact selon le nom, le téléphone ou l'e-mail
        final matchName = c.name.toLowerCase().contains(q); // Correspondance sur le nom
        final matchPhone = c.phone.toLowerCase().contains(q); // Correspondance sur le téléphone
        final matchEmail = (c.email ?? '').toLowerCase().contains(q); // Correspondance sur l'e-mail si présent
        return matchName || matchPhone || matchEmail; // Garde le contact si au moins un champ correspond
      }),
    );
  }

  String get searchQuery => _searchQuery; // Accesseur en lecture du texte de recherche
  bool get isLoading => _isLoading; // Accesseur en lecture de l'état de chargement
  String? get errorMessage => _errorMessage; // Accesseur en lecture du message d'erreur

  void setSearchQuery(String value) { // Met à jour le filtre de recherche et rafraîchit l'interface
    _searchQuery = value; // Enregistre la nouvelle valeur de recherche
    notifyListeners(); // Notifie les widgets abonnés (comme HomeScreen)
  }

  Future<void> loadContacts() async { // Charge les contacts depuis le repository (API avec repli SQLite)
    _isLoading = true; // Active l'indicateur de chargement
    _errorMessage = null; // Efface l'erreur précédente
    notifyListeners(); // Met à jour l'interface pour afficher le chargement

    try { // Tente de récupérer les contacts
      _contacts = await _repository.getContacts(); // Met à jour la liste interne
    } catch (e) { // En cas d'erreur inattendue
      _errorMessage = e.toString(); // Enregistre le message d'erreur
    } finally { // Exécuté dans tous les cas
      _isLoading = false; // Désactive l'indicateur de chargement
      notifyListeners(); // Notifie l'interface du résultat
    }
  }

  Future<bool> addContact({ // Ajoute un contact et l'insère en tête de liste si réussi
    required String name, // Nom obligatoire
    required String phone, // Téléphone obligatoire
    String? email, // E-mail optionnel
  }) async {
    _errorMessage = null; // Réinitialise les erreurs
    try { // Tente l'ajout via le repository
      final created = await _repository.addContact( // Crée le contact sur l'API / en local
        name: name,
        phone: phone,
        email: email,
      );
      _contacts = [created, ..._contacts]; // Place le nouveau contact en début de liste
      notifyListeners(); // Rafraîchit l'affichage
      return true; // Indique que l'ajout a réussi
    } catch (e) { // En cas d'échec
      _errorMessage = e.toString(); // Sauvegarde l'erreur
      notifyListeners(); // Met à jour l'interface
      return false; // Indique l'échec
    }
  }

  Future<bool> updateContact({ // Modifie un contact existant et met à jour la liste
    required int id, // Identifiant du contact
    required String name, // Nouveau nom
    required String phone, // Nouveau téléphone
    String? email, // Nouvel e-mail optionnel
  }) async {
    _errorMessage = null; // Réinitialise les erreurs
    try { // Tente la mise à jour via le repository
      final updated = await _repository.updateContact( // Envoie la modification
        id: id,
        name: name,
        phone: phone,
        email: email,
      );
      _contacts = _contacts.map((c) => c.id == id ? updated : c).toList(); // Remplace l'ancien contact par la version mise à jour
      notifyListeners(); // Rafraîchit l'affichage
      return true; // Indique que la modification a réussi
    } catch (e) { // En cas d'échec
      _errorMessage = e.toString(); // Sauvegarde l'erreur
      notifyListeners(); // Met à jour l'interface
      return false; // Indique l'échec
    }
  }

  Future<bool> deleteContact(int id) async { // Supprime un contact par son ID et met à jour la liste
    _errorMessage = null; // Réinitialise les erreurs
    try { // Tente la suppression via le repository
      await _repository.deleteContact(id); // Supprime côté serveur (si possible) et en local
      _contacts = _contacts.where((c) => c.id != id).toList(); // Retire le contact de la liste en mémoire
      notifyListeners(); // Rafraîchit l'affichage
      return true; // Indique que la suppression a réussi
    } catch (e) { // En cas d'échec
      _errorMessage = e.toString(); // Sauvegarde l'erreur
      notifyListeners(); // Met à jour l'interface
      return false; // Indique l'échec
    }
  }

  void logout() { // Réinitialise l'état de l'utilisateur lors de la déconnexion
    _contacts = []; // Vide la liste des contacts
    _searchQuery = ''; // Efface la recherche en cours
    _errorMessage = null; // Efface les messages d'erreur
    notifyListeners(); // Notifie les widgets abonnés
  }
}