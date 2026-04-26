# TaskFlow — Application de gestion de tâches

> Test de recrutement — Développeur Web & Mobile Junior  
> Stack : **Laravel 11** (API) · **React 18 + Vite** (Web) · **Flutter 3** (Mobile)

---

## Table des matières

1. [Présentation du projet](#présentation-du-projet)
2. [Instructions d'installation et de lancement](#instructions-dinstallation-et-de-lancement)
   - [Backend Laravel](#1-backend-laravel)
   - [Frontend React](#2-frontend-react)
   - [Application Flutter](#3-application-flutter-bonus)
3. [Base de données — Structure et requêtes](#base-de-données--structure-et-requêtes)
4. [Endpoints de l'API](#endpoints-de-lapi)
5. [Choix techniques et justifications](#choix-techniques-et-justifications)
6. [Ce qui aurait été ajouté avec plus de temps](#ce-qui-aurait-été-ajouté-avec-plus-de-temps)

---

## Présentation du projet

TaskFlow est une application complète de gestion de tâches (To-Do List) développée de bout en bout, comprenant :

- **Partie 1** — Une API REST en PHP/Laravel exposant les 4 opérations CRUD sur les tâches
- **Partie 2** — Une interface web en React consommant l'API
- **Partie 3 (bonus)** — Une application mobile Flutter consommant la même API

### Fonctionnalités implémentées

- ✅ Afficher la liste de toutes les tâches
- ✅ Ajouter une nouvelle tâche
- ✅ Marquer une tâche comme Fait / Non fait
- ✅ Supprimer une tâche
- ✅ Confirmation avant suppression (bonus UX)
- ✅ Notifications de succès après chaque action (bonus UX)
- ✅ Filtrage des tâches par statut (bonus UX)
- ✅ Documentation API avec Swagger UI (bonus)

---

## Instructions d'installation et de lancement

### 1. Backend Laravel

#### Prérequis
- PHP >= 8.2
- Composer

#### Installation

```bash
cd backend-laravel

# Installer les dépendances
composer install

# Copier le fichier d'environnement
cp .env.example .env

# Générer la clé d'application
php artisan key:generate
```

#### Configuration de la base de données

Dans le fichier `.env`, configurer :

```env
DB_CONNECTION=sqlite
```

Puis créer la base et lancer les migrations :

```bash
touch database/database.sqlite
php artisan migrate
```

> Si vous préférez MySQL, voir la section [Base de données](#base-de-données--structure-et-requêtes) ci-dessous.

#### Lancer le serveur

```bash
php artisan serve
```

L'API est maintenant disponible sur **http://localhost:8000/api**

#### Vérifier que les routes sont bien enregistrées

```bash
php artisan route:list
```

Vous devez voir apparaître :

```
GET    api/tasks
POST   api/tasks
PUT    api/tasks/{id}
DELETE api/tasks/{id}
```

> ⚠️ **Note Laravel 11** : Le fichier `bootstrap/app.php` doit contenir la ligne `api:` dans `withRouting` pour que les routes API soient chargées :
> ```php
> ->withRouting(
>     web: __DIR__.'/../routes/web.php',
>     api: __DIR__.'/../routes/api.php',
>     commands: __DIR__.'/../routes/console.php',
>     health: '/up',
> )
> ```

---

### 2. Frontend React

#### Prérequis
- Node.js >= 18
- npm

#### Installation

```bash
cd frontend-react

# Installer les dépendances
npm install

# Lancer le serveur de développement
npm run dev
```

L'interface est disponible sur **http://localhost:5173**

> Le proxy Vite redirige automatiquement `/api` vers `http://localhost:8000`. L'API Laravel doit donc tourner en parallèle.

---

### 3. Application Flutter (bonus)

#### Prérequis
- Flutter SDK >= 3.x
- Android Studio (pour l'émulateur)

#### Installation

```bash
cd flutter-mobile

# Récupérer les dépendances
flutter pub get
```

#### Lancer sur l'émulateur

```bash
# Lister les émulateurs disponibles
flutter emulators

# Démarrer l'émulateur
flutter emulators --launch <nom_emulateur>

# Lancer l'application
flutter run
```

> **Important** : L'émulateur Android accède à `localhost` de la machine hôte via l'adresse `10.0.2.2`. L'URL de l'API est donc configurée à `http://10.0.2.2:8000/api` dans `lib/services/task_service.dart`.
>
> Pour un appareil physique, remplacer par l'IP LAN de votre machine.

> **AndroidManifest.xml** : Le fichier `android/app/src/main/AndroidManifest.xml` contient les permissions nécessaires :
> - `<uses-permission android:name="android.permission.INTERNET"/>`
> - `android:usesCleartextTraffic="true"` (pour HTTP en développement)

---

## Base de données — Structure et requêtes

### Option SQLite (par défaut)

Aucune configuration supplémentaire n'est nécessaire. Le fichier `database/database.sqlite` est créé manuellement et les tables sont générées via les migrations Laravel.

### Option MySQL

Dans `.env` :

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=taskflow
DB_USERNAME=root
DB_PASSWORD=secret
```

Créer la base de données :

```sql
CREATE DATABASE taskflow CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

Lancer les migrations :

```bash
php artisan migrate
```

### Structure de la table `tasks`

La migration génère la table suivante :

```sql
CREATE TABLE tasks (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    title      VARCHAR(255) NOT NULL,
    statut     VARCHAR(255) NOT NULL DEFAULT 'Non fait',
    created_at DATETIME,
    updated_at DATETIME
);
```

Les trois champs obligatoires définis dans le test (`id`, `title`, `statut`) sont bien présents.

### Requêtes SQL de base

```sql
-- Lister toutes les tâches
SELECT * FROM tasks ORDER BY created_at DESC;

-- Créer une tâche
INSERT INTO tasks (title, statut, created_at, updated_at)
VALUES ('Ma tâche', 'Non fait', datetime('now'), datetime('now'));

-- Modifier le statut
UPDATE tasks SET statut = 'Fait', updated_at = datetime('now') WHERE id = 1;

-- Supprimer une tâche
DELETE FROM tasks WHERE id = 1;
```

---

## Endpoints de l'API

Toutes les réponses sont au format **JSON**.

| Méthode | Route | Description |
|---------|-------|-------------|
| `GET` | `/api/tasks` | Lister toutes les tâches |
| `POST` | `/api/tasks` | Créer une nouvelle tâche |
| `PUT` | `/api/tasks/:id` | Modifier le statut (Fait / Non fait) |
| `DELETE` | `/api/tasks/:id` | Supprimer une tâche |

### Exemples

**GET /api/tasks**
```json
{
  "success": true,
  "count": 2,
  "data": [
    { "id": 1, "title": "Faire les courses", "statut": "Non fait" },
    { "id": 2, "title": "Appeler le client", "statut": "Fait" }
  ]
}
```

**POST /api/tasks**
```json
// Corps de la requête
{ "title": "Nouvelle tâche" }

// Réponse 201
{ "success": true, "message": "Tâche créée avec succès.", "data": { "id": 3, "title": "Nouvelle tâche", "statut": "Non fait" } }
```

**PUT /api/tasks/1**
```json
// Réponse 200 — le statut est basculé automatiquement
{ "success": true, "message": "Statut mis à jour.", "data": { "id": 1, "title": "Faire les courses", "statut": "Fait" } }
```

**DELETE /api/tasks/1**
```json
{ "success": true, "message": "Tâche supprimée." }
```

**Erreur 404**
```json
{ "success": false, "message": "Tâche introuvable (id=99)." }
```

### Documentation interactive — Swagger UI

L'API est entièrement documentée et testable via Swagger UI :

```bash
# Générer la documentation
php artisan l5-swagger:generate

# Accéder à l'interface
http://localhost:8000/api/documentation
```

---

## Choix techniques et justifications

### Backend — PHP avec Laravel 11

**Pourquoi Laravel ?**  
Laravel offre une structure MVC claire et des outils intégrés qui accélèrent le développement tout en produisant un code lisible et maintenable. L'ORM Eloquent simplifie les interactions avec la base de données, la validation des données est native, et la gestion des routes API est très propre. C'est aussi un framework très demandé en entreprise, ce qui en fait un choix pertinent pour un projet de recrutement.

**Pourquoi SQLite ?**  
SQLite ne nécessite aucune installation ni configuration externe. C'est idéal pour un projet de démonstration : un seul fichier suffit. La migration Laravel garantit que la structure de la base est reproductible sur n'importe quelle machine en une seule commande.

**Pourquoi Swagger ?**  
Une API bien documentée est une API professionnelle. Swagger UI permet de visualiser et tester tous les endpoints directement depuis le navigateur, sans avoir besoin d'un outil externe comme Postman.

### Frontend Web — React 18 + Vite

**Pourquoi React ?**  
React est la bibliothèque frontend la plus utilisée en production. Les hooks (`useState`, `useEffect`) permettent une gestion d'état claire et un code lisible. Vite offre un démarrage ultra-rapide et un rechargement à chaud en développement.

**Architecture choisie :**
- `taskService.js` : couche d'abstraction pour tous les appels API — si l'URL change, on ne modifie qu'un seul fichier
- Composants séparés (`AddTaskForm`, `TaskItem`) : chaque composant a une responsabilité unique
- `App.jsx` centralise l'état et les handlers

**Pourquoi CSS pur ?**  
Pour démontrer la maîtrise des bases du CSS sans dépendre d'un framework externe.

### Mobile — Flutter + Dart

**Pourquoi Flutter ?**  
Flutter permet de cibler Android et iOS depuis une seule base de code, avec des performances proches du natif. Dart est un langage fortement typé, ce qui réduit les erreurs à l'exécution. C'est aujourd'hui l'une des technologies mobiles les plus en vogue.

**Architecture choisie :**
- `task.dart` : modèle de données
- `task_service.dart` : tous les appels HTTP centralisés
- `home_screen.dart` : logique de l'écran principal
- `task_tile.dart` : widget réutilisable pour afficher une tâche

---

## Ce qui aurait été ajouté avec plus de temps

- **Authentification** : Laravel Sanctum pour que chaque utilisateur gère ses propres tâches avec un système de login
- **Dates d'échéance** : Champ `due_date` sur les tâches avec tri chronologique et alertes visuelles
- **Recherche** : Barre de recherche pour filtrer les tâches par titre
- **Pagination** : Pour gérer proprement de longues listes de tâches
