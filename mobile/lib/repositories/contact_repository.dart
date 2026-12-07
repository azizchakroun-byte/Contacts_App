import '../database/local_database.dart'; // Importe la base de données locale SQLite pour le mode hors ligne
import '../models/contact.dart'; // Importe le modèle Contact
import '../services/api_service.dart'; // Importe ApiService pour communiquer avec le backend

class ContactRepository { // Gère la synchronisation entre l'API distante et la base locale
  final LocalDatabase _localDb; // Instance de la base locale

  ContactRepository({LocalDatabase? localDb}) // Permet d'injecter une base locale ou d'utiliser l'instance singleton
      : _localDb = localDb ?? LocalDatabase.instance;

  Future<List<Contact>> getContacts({bool allowOfflineFallback = true}) async { // Récupère les contacts depuis l'API avec repli local optionnel
    try {
      final rawList = await ApiService.fetchContacts(); // Appelle l'API pour récupérer les contacts à jour
      final remoteContacts = rawList.map(Contact.fromJson).toList(); // Convertit les données JSON en objets Contact
      await _localDb.replaceAllContacts(remoteContacts); // Synchronise la base locale avec les données du serveur
      return remoteContacts; // Retourne la liste fraîche du serveur
    } catch (_) { // En cas d'erreur réseau ou serveur indisponible
      if (allowOfflineFallback) { // Si le mode hors ligne est autorisé
        return _localDb.getAllContacts(); // Retourne les contacts enregistrés en local
      }
      rethrow; // Sinon, relance l'erreur
    }
  }

  Future<Contact> addContact({ // Ajoute un contact sur l'API puis en local (ou en local seul si hors ligne)
    required String name, // Nom du contact
    required String phone, // Téléphone du contact
    String? email, // E-mail optionnel
  }) async {
    try {
      final createdRaw = await ApiService.createContact( // Envoie le nouveau contact au backend
        name: name,
        phone: phone,
        email: email,
      );
      final created = Contact.fromJson(createdRaw); // Construit le contact avec l'ID attribué par le serveur
      await _localDb.insertContact(created); // Enregistre aussi le contact en base locale
      return created; // Retourne le contact créé
    } catch (_) { // Si le serveur est inaccessible
      final localId = await _localDb.insertContact( // Insère directement le contact en base locale
        Contact(name: name, phone: phone, email: email),
      );
      return Contact(id: localId, name: name, phone: phone, email: email); // Retourne le contact avec son ID local temporaire
    }
  }

  Future<Contact> updateContact({ // Met à jour un contact sur l'API et en base locale
    required int id, // Identifiant du contact
    required String name, // Nouveau nom
    required String phone, // Nouveau téléphone
    String? email, // Nouvel e-mail optionnel
  }) async {
    final updatedLocal = Contact(id: id, name: name, phone: phone, email: email); // Objet contact mis à jour en local
    try {
      final updatedRaw = await ApiService.updateContact( // Envoie la mise à jour au backend
        id: id,
        name: name,
        phone: phone,
        email: email,
      );
      final updated = Contact.fromJson(updatedRaw); // Convertit la réponse du serveur en Contact
      await _localDb.updateContact(updated); // Met à jour l'enregistrement local
      return updated; // Retourne le contact mis à jour
    } catch (_) { // En cas d'erreur réseau
      await _localDb.updateContact(updatedLocal); // Sauvegarde quand même la modification en local
      return updatedLocal; // Retourne la version mise à jour localement
    }
  }

  Future<void> deleteContact(int id) async { // Supprime un contact côté serveur (si possible) et en local
    try {
      await ApiService.deleteContact(id); // Demande la suppression à l'API
    } catch (_) {
      // Ignore l'erreur réseau pour garder la suppression locale fonctionnelle hors ligne
    }
    await _localDb.deleteContact(id); // Supprime le contact de la base locale
  }
}