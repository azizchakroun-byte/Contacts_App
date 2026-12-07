import 'package:path/path.dart'; // Permet de construire proprement le chemin du fichier de base de données (join)
import 'package:sqflite/sqflite.dart'; // Bibliothèque SQLite pour le stockage local sur mobile
import '../models/contact.dart'; // Importe le modèle Contact (fromMap / toMap)

class LocalDatabase { // Classe singleton gérant la base de données locale SQLite
  LocalDatabase._(); // Constructeur privé pour empêcher l'instanciation directe depuis l'extérieur
  static final LocalDatabase instance = LocalDatabase._(); // Instance unique partagée dans toute l'application

  static Database? _database; // Référence mise en cache vers la base SQLite ouverte

  Future<Database> get database async { // Retourne la base déjà ouverte ou l'initialise au premier accès
    if (_database != null) return _database!; // Réutilise la connexion existante si disponible
    _database = await _initDatabase(); // Ouvre et initialise la base de données
    return _database!; // Retourne l'instance Database prête à l'emploi
  }

  Future<Database> _initDatabase() async { // Crée ou ouvre le fichier SQLite contacts_local.db
    final dbPath = await getDatabasesPath(); // Récupère le dossier standard des bases SQLite sur l'appareil
    final fullPath = join(dbPath, 'contacts_local.db'); // Construit le chemin complet du fichier SQLite
    return openDatabase( // Ouvre la base et exécute onCreate si elle n'existe pas encore
      fullPath, // Chemin du fichier .db
      version: 1, // Version du schéma de la base de données
      onCreate: (db, version) async { // Exécuté uniquement lors de la création initiale de la base
        await db.execute('''
          CREATE TABLE contacts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            phone TEXT NOT NULL,
            email TEXT
          )
        '''); // Crée la table contacts avec id auto-incrémenté, name et phone obligatoires, et email facultatif
      },
    );
  }

  Future<List<Contact>> getAllContacts() async { // Récupère tous les contacts locaux triés du plus récent au plus ancien
    final db = await database; // Obtient l'instance de la base de données
    final rows = await db.query('contacts', orderBy: 'id DESC'); // Sélectionne toutes les lignes de la table contacts
    return rows.map(Contact.fromMap).toList(); // Convertit chaque ligne SQLite en objet Contact
  }

  Future<void> replaceAllContacts(List<Contact> contacts) async { // Remplace tout le contenu local par la liste reçue du serveur
    final db = await database; // Obtient l'instance de la base de données
    await db.transaction((txn) async { // Exécute suppression + réinsertion dans une transaction atomique
      await txn.delete('contacts'); // Vide la table contacts avant synchronisation
      for (final c in contacts) { // Parcourt chaque contact provenant de l'API
        await txn.insert('contacts', c.toMap()); // Insère le contact dans la table locale
      }
    });
  }

  Future<int> insertContact(Contact contact) async { // Insère un contact en base locale et retourne son id
    final db = await database; // Obtient l'instance de la base de données
    return db.insert('contacts', contact.toMap()); // Insère les valeurs du contact et retourne l'identifiant généré
  }

  Future<int> updateContact(Contact contact) async { // Met à jour un contact existant en base locale selon son id
    final db = await database; // Obtient l'instance de la base de données
    if (contact.id == null) return 0; // Ne fait rien si le contact n'a pas d'identifiant
    return db.update( // Met à jour la ligne correspondante dans la table contacts
      'contacts',
      contact.toMap(), // Nouvelles valeurs du contact
      where: 'id = ?', // Filtre sur la colonne id (paramètre sécurisé)
      whereArgs: [contact.id], // Valeur de l'id ciblé
    );
  }

  Future<int> deleteContact(int id) async { // Supprime un contact de la base locale selon son id
    final db = await database; // Obtient l'instance de la base de données
    return db.delete('contacts', where: 'id = ?', whereArgs: [id]); // Supprime la ligne où id correspond et retourne le nombre de lignes supprimées
  }

  Future<void> clearAll() async { // Supprime tous les enregistrements de la table contacts
    final db = await database; // Obtient l'instance de la base de données
    await db.delete('contacts'); // Vide la table contacts
  }
}