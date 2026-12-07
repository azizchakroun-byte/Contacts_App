class Contact { // Modèle immuable représentant un contact (API FastAPI + base locale SQLite)
  final int? id; // Identifiant unique (null avant création en base ou sur l'API)
  final String name; // Nom complet obligatoire du contact
  final String phone; // Numéro de téléphone obligatoire du contact
  final String? email; // Adresse e-mail facultative du contact

  const Contact({ // Constructeur constant de Contact
    this.id, // ID optionnel
    required this.name, // Nom requis
    required this.phone, // Téléphone requis
    this.email, // E-mail optionnel
  });

  factory Contact.fromJson(Map<String, dynamic> json) { // Crée un Contact à partir d'une réponse JSON de l'API
    return Contact(
      id: json['id'] as int?, // Récupère l'ID renvoyé par le serveur (ou null)
      name: json['name'] as String, // Récupère le nom en tant que String
      phone: json['phone'] as String, // Récupère le téléphone en tant que String
      email: json['email'] as String?, // Récupère l'e-mail en tant que String?
    );
  }

  factory Contact.fromMap(Map<String, dynamic> map) { // Crée un Contact à partir d'une ligne SQLite (LocalDatabase)
    return Contact(
      id: map['id'] as int?, // Récupère l'ID de la table locale
      name: map['name'] as String, // Récupère la colonne name
      phone: map['phone'] as String, // Récupère la colonne phone
      email: map['email'] as String?, // Récupère la colonne email
    );
  }

  Map<String, dynamic> toJson() { // Convertit le Contact en Map JSON pour l'envoi vers FastAPI
    return {
      if (id != null) 'id': id, // Inclut 'id' uniquement s'il est non null
      'name': name, // Champ name
      'phone': phone, // Champ phone
      'email': email, // Champ email (peut être null)
    };
  }

  Map<String, dynamic> toMap() { // Convertit le Contact en Map pour l'insertion/mise à jour dans SQLite
    return {
      if (id != null) 'id': id, // Inclut 'id' uniquement s'il est non null (laisse SQLite auto-incrémenter sinon)
      'name': name, // Colonne name
      'phone': phone, // Colonne phone
      'email': email, // Colonne email
    };
  }

  Contact copyWith({ // Retourne une nouvelle copie du Contact avec certains champs modifiés
    int? id, // Nouvel ID optionnel
    String? name, // Nouveau nom optionnel
    String? phone, // Nouveau téléphone optionnel
    String? email, // Nouvel e-mail optionnel
  }) {
    return Contact(
      id: id ?? this.id, // Conserve l'ID actuel si non précisé
      name: name ?? this.name, // Conserve le nom actuel si non précisé
      phone: phone ?? this.phone, // Conserve le téléphone actuel si non précisé
      email: email ?? this.email, // Conserve l'e-mail actuel si non précisé
    );
  }
}