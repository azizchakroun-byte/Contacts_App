from fastapi import Depends, FastAPI, HTTPException, status # Composants principaux FastAPI : dépendances, erreurs HTTP et codes de statut
from fastapi.middleware.cors import CORSMiddleware # Middleware permettant les requêtes cross-origin (CORS)
from fastapi.security import OAuth2PasswordRequestForm # Formulaire standard OAuth2 (username + password) pour /login
from pydantic import BaseModel, ConfigDict, EmailStr # Validation des données entrantes/sortantes et validation d'e-mail
from sqlalchemy.orm import Session # Session ORM SQLAlchemy pour les requêtes base de données
from auth import create_access_token, get_current_user, hash_password, verify_password # Fonctions JWT et mots de passe
from database import Base, engine, get_db # Base ORM, moteur SQLite et dépendance de session DB
from models import Contact, User # Modèles SQLAlchemy des tables contacts et users

Base.metadata.create_all(bind=engine) # Crée automatiquement les tables en base si elles n'existent pas encore

app = FastAPI(title="Contacts API with JWT") # Initialise l'application FastAPI avec son titre de documentation

app.add_middleware( # Configure CORS pour autoriser l'application Flutter à appeler l'API
    CORSMiddleware,
    allow_origins=["*"], # Autorise toutes les origines (pratique en développement local)
    allow_credentials=True, # Autorise l'envoi des informations d'identification/en-têtes
    allow_methods=["*"], # Autorise toutes les méthodes HTTP (GET, POST, PUT, DELETE, etc.)
    allow_headers=["*"], # Autorise tous les en-têtes HTTP (dont Authorization)
)


class SignupRequest(BaseModel): # Schéma de validation pour la création de compte (/signup)
    email: EmailStr # Adresse e-mail valide obligatoire
    password: str # Mot de passe obligatoire


class TokenResponse(BaseModel): # Schéma de réponse retournant le jeton d'accès JWT
    access_token: str # Jeton JWT signé
    token_type: str = "bearer" # Type de jeton standard OAuth2 ("bearer")


class ContactCreate(BaseModel): # Schéma de validation pour créer un contact (POST /contacts)
    name: str # Nom obligatoire
    phone: str # Téléphone obligatoire
    email: str | None = None # E-mail optionnel


class ContactUpdate(BaseModel): # Schéma de validation pour modifier un contact (PUT /contacts/{contact_id})
    name: str | None = None # Nouveau nom optionnel
    phone: str | None = None # Nouveau téléphone optionnel
    email: str | None = None # Nouvel e-mail optionnel


class ContactResponse(BaseModel): # Schéma de sortie renvoyé par l'API pour un contact
    id: int # Identifiant unique du contact
    name: str # Nom du contact
    phone: str # Téléphone du contact
    email: str | None = None # E-mail éventuel du contact

    model_config = ConfigDict(from_attributes=True) # Permet de construire ContactResponse directement depuis un objet ORM SQLAlchemy


@app.post("/signup", response_model=TokenResponse, status_code=status.HTTP_201_CREATED) # Route d'inscription (retourne HTTP 201)
def signup(payload: SignupRequest, db: Session = Depends(get_db)):
    existing = db.query(User).filter(User.email == payload.email).first() # Vérifie si l'e-mail existe déjà en base
    if existing: # Refuse l'inscription si l'adresse est déjà utilisée
        raise HTTPException(status_code=400, detail="Email already registered")

    user = User( # Crée le nouvel utilisateur avec mot de passe haché
        email=payload.email,
        hashed_password=hash_password(payload.password),
    )
    db.add(user) # Ajoute l'utilisateur à la session SQLAlchemy
    db.commit() # Valide l'insertion en base de données
    db.refresh(user) # Recharge l'utilisateur pour obtenir son id généré

    token = create_access_token(subject=str(user.id)) # Génère un jeton JWT lié à l'identifiant de l'utilisateur
    return {"access_token": token, "token_type": "bearer"} # Retourne le jeton à l'application Flutter


@app.post("/login", response_model=TokenResponse) # Route de connexion authentifiant l'utilisateur et renvoyant un JWT
def login(form_data: OAuth2PasswordRequestForm = Depends(), db: Session = Depends(get_db)):
    user = db.query(User).filter(User.email == form_data.username).first() # Cherche l'utilisateur par e-mail (envoyé dans username)
    if not user or not verify_password(form_data.password, user.hashed_password): # Vérifie l'existence et le mot de passe
        raise HTTPException( # Renvoie 401 Unauthorized si identifiants invalides
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password",
            headers={"WWW-Authenticate": "Bearer"},
        )

    token = create_access_token(subject=str(user.id)) # Génère un jeton JWT pour la session utilisateur
    return {"access_token": token, "token_type": "bearer"} # Renvoie le jeton d'accès


@app.get("/contacts", response_model=list[ContactResponse]) # Route protégée listant les contacts de l'utilisateur connecté
def get_contacts(
    current_user: User = Depends(get_current_user), # Récupère et vérifie l'utilisateur via le jeton Bearer
    db: Session = Depends(get_db), # Session base de données
):
    return db.query(Contact).filter(Contact.owner_id == current_user.id).all() # Retourne uniquement les contacts appartenant à current_user


@app.post("/contacts", response_model=ContactResponse, status_code=status.HTTP_201_CREATED) # Route protégée pour créer un contact (HTTP 201)
def create_contact(
    payload: ContactCreate, # Données envoyées dans le corps de la requête
    current_user: User = Depends(get_current_user), # Utilisateur authentifié propriétaire du contact
    db: Session = Depends(get_db), # Session base de données
):
    contact = Contact( # Instancie le modèle ORM Contact lié à current_user.id
        name=payload.name,
        phone=payload.phone,
        email=payload.email,
        owner_id=current_user.id,
    )
    db.add(contact) # Ajoute le contact à la session
    db.commit() # Enregistre le contact en base
    db.refresh(contact) # Rafraîchit l'objet pour récupérer son id attribué par la base
    return contact # Retourne le contact créé


@app.put("/contacts/{contact_id}", response_model=ContactResponse) # Route protégée pour modifier un contact existant
def update_contact(
    contact_id: int, # Identifiant du contact dans l'URL
    payload: ContactUpdate, # Champs à mettre à jour
    current_user: User = Depends(get_current_user), # Utilisateur authentifié
    db: Session = Depends(get_db), # Session base de données
):
    contact = ( # Recherche le contact par id et vérifie qu'il appartient bien à current_user
        db.query(Contact)
        .filter(Contact.id == contact_id, Contact.owner_id == current_user.id)
        .first()
    )
    if not contact: # Renvoie 404 si le contact n'existe pas ou n'appartient pas à cet utilisateur
        raise HTTPException(status_code=404, detail="Contact not found")

    if payload.name is not None: # Met à jour le nom uniquement s'il est fourni
        contact.name = payload.name
    if payload.phone is not None: # Met à jour le téléphone uniquement s'il est fourni
        contact.phone = payload.phone
    if payload.email is not None: # Met à jour l'e-mail uniquement s'il est fourni
        contact.email = payload.email

    db.commit() # Sauvegarde les modifications en base
    db.refresh(contact) # Recharge l'objet mis à jour
    return contact # Retourne le contact modifié


@app.delete("/contacts/{contact_id}", status_code=status.HTTP_204_NO_CONTENT) # Route protégée pour supprimer un contact (HTTP 204 sans contenu)
def delete_contact(
    contact_id: int, # Identifiant du contact à supprimer
    current_user: User = Depends(get_current_user), # Utilisateur authentifié
    db: Session = Depends(get_db), # Session base de données
):
    contact = ( # Recherche le contact appartenant à current_user
        db.query(Contact)
        .filter(Contact.id == contact_id, Contact.owner_id == current_user.id)
        .first()
    )
    if not contact: # Renvoie 404 si introuvable ou non autorisé
        raise HTTPException(status_code=404, detail="Contact not found")

    db.delete(contact) # Supprime l'enregistrement de la session
    db.commit() # Valide la suppression en base
    return None # Aucun corps retourné avec le statut 204


if __name__ == "__main__": # Point d'entrée si le fichier main.py est exécuté directement
    import uvicorn # Serveur ASGI pour exécuter FastAPI

    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True) # Démarre sur toutes les interfaces (0.0.0.0) port 8000 avec rechargement auto