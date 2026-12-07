from sqlalchemy import create_engine # Crée le moteur de connexion à la base de données SQLAlchemy
from sqlalchemy.orm import declarative_base, sessionmaker # Base déclarative pour les modèles ORM et fabrique de sessions DB

SQLALCHEMY_DATABASE_URL = "sqlite:///./contacts.db" # URL de la base SQLite locale nommée contacts.db dans le dossier courant

engine = create_engine( # Initialise le moteur SQLAlchemy vers contacts.db
    SQLALCHEMY_DATABASE_URL,
    connect_args={"check_same_thread": False}, # Autorise l'accès à la connexion SQLite depuis plusieurs threads (requis avec FastAPI)
)

SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine) # Fabrique de sessions (validations manuelles, pas de commit auto)
Base = declarative_base() # Classe mère dont héritent les modèles de tables SQLAlchemy (User, Contact, etc.)


def get_db(): # Dépendance FastAPI fournissant une session base de données par requête HTTP
    db = SessionLocal() # Ouvre une nouvelle session SQLAlchemy
    try:
        yield db # Fournit la session à l'endpoint pendant le traitement de la requête
    finally:
        db.close() # Ferme proprement la session une fois la requête terminée (succès ou erreur)