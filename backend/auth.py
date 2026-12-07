from datetime import datetime, timedelta, timezone # Gestion des dates/heures avec fuseau horaire UTC et durée d'expiration
import os # Accès aux variables d'environnement système (ex. JWT_SECRET_KEY)
from fastapi import Depends, HTTPException, status # Injection de dépendances, erreurs HTTP et codes de statut
from fastapi.security import OAuth2PasswordBearer # Récupère le jeton Bearer depuis l'en-tête Authorization
import jwt # Bibliothèque PyJWT pour encoder et décoder les jetons JWT
from pwdlib import PasswordHash # Hachage et vérification sécurisés des mots de passe
from sqlalchemy.orm import Session # Session ORM SQLAlchemy pour interroger la base de données
from database import get_db # Dépendance fournissant une session base de données par requête
from models import User # Modèle utilisateur SQLAlchemy

SECRET_KEY = os.getenv("JWT_SECRET_KEY", "change-this-to-a-long-random-secret-key") # Clé secrète JWT (via variable d'env ou valeur par défaut)
ALGORITHM = "HS256" # Algorithme de signature HMAC-SHA256 utilisé pour les JWT
ACCESS_TOKEN_EXPIRE_MINUTES = 60 * 24 # Durée de validité du jeton en minutes (24 heures)

password_hash = PasswordHash.recommended() # Instance configurée avec l'algorithme de hachage recommandé par pwdlib
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/login") # Indique que l'endpoint d'authentification est /login


def hash_password(plain_password: str) -> str: # Transforme un mot de passe en clair en empreinte sécurisée
    return password_hash.hash(plain_password)


def verify_password(plain_password: str, hashed_password: str) -> bool: # Compare un mot de passe en clair avec son hash
    return password_hash.verify(plain_password, hashed_password)


def create_access_token(subject: str) -> str: # Génère un jeton JWT signé contenant le sujet (ex. ID utilisateur) et l'expiration
    expire = datetime.now(timezone.utc) + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES) # Date/heure UTC d'expiration
    payload = {"sub": subject, "exp": expire} # Charge utile du jeton ("sub" = identifiant sujet, "exp" = expiration)
    return jwt.encode(payload, SECRET_KEY, algorithm=ALGORITHM) # Encode et signe le jeton JWT


def get_current_user( # Dépendance FastAPI qui vérifie le JWT et retourne l'utilisateur authentifié
    token: str = Depends(oauth2_scheme), # Extrait automatiquement le jeton Bearer de la requête
    db: Session = Depends(get_db), # Injecte la session SQLAlchemy active
) -> User:
    credentials_exception = HTTPException( # Exception 401 renvoyée si le jeton est absent, invalide ou expiré
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Could not validate credentials",
        headers={"WWW-Authenticate": "Bearer"},
    )
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM]) # Décode et vérifie la signature et l'expiration du JWT
        user_id: str | None = payload.get("sub") # Récupère l'identifiant stocké dans "sub"
        if user_id is None: # Refuse le jeton s'il ne contient pas de "sub"
            raise credentials_exception
        parsed_user_id = int(user_id) # Convertit l'identifiant en entier
    except (jwt.PyJWTError, ValueError): # Capture toute erreur JWT (signature invalide, expiré, etc.) ou conversion int invalide
        raise credentials_exception

    user = db.query(User).filter(User.id == parsed_user_id).first() # Recherche l'utilisateur correspondant en base de données
    if user is None: # Refuse si l'utilisateur n'existe plus en base
        raise credentials_exception
    return user # Retourne l'objet User authentifié à la route protégée