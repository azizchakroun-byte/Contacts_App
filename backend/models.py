from sqlalchemy import Column, ForeignKey, Integer, String # Types de colonnes et clé étrangère SQLAlchemy
from sqlalchemy.orm import relationship # Permet de définir les relations entre tables ORM
from database import Base # Classe de base déclarative dont héritent les modèles


class User(Base): # Modèle ORM représentant la table "users" en base de données
    __tablename__ = "users" # Nom de la table dans la base de données

    id = Column(Integer, primary_key=True, index=True) # Clé primaire entière auto-incrémentée, indexée pour la recherche
    email = Column(String, unique=True, index=True, nullable=False) # Adresse e-mail unique et obligatoire
    hashed_password = Column(String, nullable=False) # Mot de passe haché (jamais stocké en clair), obligatoire

    # Relation un-vers-plusieurs : un utilisateur possède plusieurs contacts ; supprimer l'utilisateur supprime ses contacts
    contacts = relationship("Contact", back_populates="owner", cascade="all, delete-orphan")


class Contact(Base): # Modèle ORM représentant la table "contacts" en base de données
    __tablename__ = "contacts" # Nom de la table dans la base de données

    id = Column(Integer, primary_key=True, index=True) # Clé primaire entière unique de chaque contact
    name = Column(String, nullable=False) # Nom complet du contact, obligatoire
    phone = Column(String, nullable=False) # Numéro de téléphone du contact, obligatoire
    email = Column(String, nullable=True) # Adresse e-mail du contact, facultative (peut être NULL)
    owner_id = Column(Integer, ForeignKey("users.id"), nullable=False) # Clé étrangère pointant vers l'utilisateur propriétaire (users.id)

    owner = relationship("User", back_populates="contacts") # Relation inverse permettant d'accéder à l'objet User propriétaire depuis un Contact