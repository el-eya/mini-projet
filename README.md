 HEAD
# Mini-projet – Application de gestion des contacts - Elazzouzi Aya & Jamai Ghofrane DSI31

## 1. Présentation du projet

Ce projet consiste à développer une application de gestion des contacts permettant aux utilisateurs de gérer leurs informations personnelles de manière simple et organisée.

L'application mobile est développée avec Flutter. Elle communique avec plusieurs services backend afin de mettre en pratique différentes architectures et technologies de développement, notamment Firebase, les API REST et les services SOAP.

## 2. Objectifs du projet

- Développer une application mobile avec Flutter.
- Mettre en place l'authentification avec Firebase Authentication.
- Utiliser Cloud Firestore pour le stockage des données.
- Développer une API REST avec Spring Boot.
- Créer et tester un service SOAP.
- Assurer la communication entre les différentes parties du système.
- Appliquer les principes de sécurité et de validation des données.

## 3. Fonctionnalités principales

- Inscription et connexion des utilisateurs.
- Consultation de la liste des contacts.
- Ajout d'un nouveau contact.
- Modification des informations d'un contact.
- Suppression d'un contact.
- Gestion des contacts favoris.
- Validation des numéros de téléphone et des adresses e-mail à travers le service SOAP.

## 4. Architecture générale

Le projet est composé de trois parties principales :

### 4.1 Application mobile – Flutter

L'application mobile constitue l'interface utilisateur. Elle permet d'interagir avec les fonctionnalités et de communiquer avec les services backend.

**Technologies :** Flutter, Dart et Firebase Authentication.

**Captures d'écran de l'application Flutter :**

#### Écran de connexion
![Écran de connexion](login.png)

#### Écran d'inscription
![Écran d'inscription](register.png)

#### Page d'accueil
![Page d'accueil](home.png)

#### Liste des contacts
![Liste des contacts](contact.png)

#### Ajout d'un contact
![Ajout d'un contact](add-contact.png)
 #### Gerer d'un contact
![Gerer d'un contact](gerer.png)

#### Contacts favoris
![Contacts favoris](favorites.png)

### 4.2 API REST – Spring Boot

L'API REST assure le traitement des requêtes HTTP provenant de l'application mobile. Elle permet notamment la gestion des contacts et la communication avec Firebase.

**Technologies :**
- Java 8
- Spring Boot 2.7.18
- Firebase Admin SDK
- HTTP / JSON

### 4.3 Service SOAP

Le service SOAP fournit des opérations de validation accessibles à travers des messages XML conformes au protocole SOAP.

Les opérations développées sont :
- `validerNumero` : validation d'un numéro de téléphone.
- `validerEmail` : validation d'une adresse e-mail.

**Technologies :** Java, SOAP, JAX-WS, XML et GlassFish 5.0.1.

## 5. Technologies utilisées

| Technologie | Utilisation |
|---|---|
| Flutter | Développement de l'application mobile |
| Dart | Langage de programmation mobile |
| Java 8 | Développement backend |
| Spring Boot 2.7.18 | Création de l'API REST |
| Firebase Authentication | Authentification |
| Cloud Firestore | Stockage des données |
| Firebase Admin SDK 9.4.3 | Communication backend avec Firebase |
| SOAP / JAX-WS | Création du service SOAP |
| XML | Format des messages SOAP |
| GlassFish 5.0.1 | Serveur d'application |

## 6. Base de données – Cloud Firestore

Le projet utilise Cloud Firestore comme solution de stockage NoSQL.

Les informations relatives aux contacts comprennent notamment :

- `ownerId` : identifiant du propriétaire du contact.
- `nom` : nom du contact.
- `prenom` : prénom du contact.
- `telephone` : numéro de téléphone.
- `email` : adresse e-mail.
- `adresse` : adresse postale.
- `photoUrl` : URL de la photo du contact.
- `favori` : indique si le contact est favori.
- `dateCreation` : date de création.

L'identifiant de l'utilisateur permet d'associer les contacts à leur propriétaire.

**Capture d'écran de Cloud Firestore :**

![Structure des données Firestore](firebase.png)


## 7. Authentification et sécurité

L'authentification est assurée par Firebase Authentication.

Après une connexion réussie, Firebase fournit un Firebase ID Token. L'application transmet ce jeton à l'API REST dans l'en-tête HTTP :

`Authorization: Bearer <Firebase_ID_Token>`

Le backend utilise Firebase Admin SDK pour vérifier le jeton et identifier l'utilisateur.

Cette méthode permet de protéger les opérations nécessitant une authentification.



## 8. API REST – Tests avec Postman

L'API REST est développée avec Spring Boot.

Adresse locale de base :

`http://localhost:8080/contactly-rest/api/contacts`

Les requêtes protégées doivent contenir un Firebase ID Token valide dans l'en-tête `Authorization`.

### 8.1 Consultation des contacts – GET

Cette opération permet de récupérer la liste des contacts de l'utilisateur authentifié.

### 8.2 Ajout d'un contact – POST

Cette opération permet d'ajouter un nouveau contact à la base de données.


### 8.3 Modification d'un contact – PUT

Cette opération permet de modifier les informations d'un contact existant.


### 8.4 Suppression d'un contact – DELETE

Cette opération permet de supprimer un contact.

Les méthodes HTTP et les URL exactes doivent correspondre aux contrôleurs réellement implémentés dans le projet.

## 9. Service SOAP – Tests

Le service SOAP permet de réaliser des opérations de validation à travers des messages XML.

### 9.1 Validation d'un numéro de téléphone

L'opération `validerNumero` permet de vérifier la validité d'un numéro de téléphone.

### 9.2 Validation d'une adresse e-mail

L'opération `validerEmail` permet de vérifier la validité d'une adresse e-mail.


### 9.3 WSDL du service

Le WSDL décrit les opérations disponibles et la structure des messages échangés avec le service SOAP.


Adresse locale indicative :

`http://localhost:8080/contactly-soap/ContactSoapService?wsdl`

## 10. Installation et exécution

### 10.1 Prérequis

- Flutter SDK.
- Dart SDK.
- Java 8 pour le backend.
- Maven.
- Android Studio ou IntelliJ IDEA.
- Un projet Firebase configuré.
- GlassFish 5.0.1 pour le déploiement des services concernés.

### 10.2 Lancement de l'application Flutter

Depuis le dossier contenant `pubspec.yaml` :

```bash
flutter pub get
flutter run
```

### 10.3 Construction de l'API REST

Depuis le dossier `rest-api` :

```bash
mvn clean package
```

Le déploiement et le lancement doivent ensuite être effectués selon la configuration retenue pour le projet.

### 10.4 Configuration Firebase

1. Créer ou sélectionner un projet Firebase.
2. Activer Firebase Authentication.
3. Créer une base Cloud Firestore.
4. Configurer Firebase dans l'application Flutter.
5. Configurer Firebase Admin SDK côté backend.
6. Indiquer le chemin sécurisé du fichier de compte de service dans la configuration backend.

Ne jamais publier le fichier de compte de service sur GitHub.

### 10.5 Lancement du service SOAP

Déployer le module SOAP sur GlassFish, puis vérifier l'accès au WSDL depuis le navigateur.

## 11. Résultats des tests

Cette section présente les résultats obtenus lors des tests fonctionnels.

| Partie testée | Résultat |
|---|---|
| Authentification Flutter | À compléter |
| Gestion des contacts | À compléter |
| API REST avec Postman | À compléter |
| Authentification de l'API | À compléter |
| Service SOAP | À compléter |
| Connexion à Firestore | À compléter |

Les résultats doivent être complétés selon les tests réellement exécutés.

## 12. Difficultés rencontrées

Durant le développement, plusieurs difficultés techniques ont été rencontrées ou peuvent être rencontrées :

- Configuration de la communication entre Flutter et le backend.
- Gestion des Firebase ID Tokens.
- Configuration des règles de sécurité Firestore.
- Gestion des requêtes HTTP et des erreurs d'authentification.
- Configuration du déploiement sur GlassFish.
- Communication avec le service SOAP et manipulation des messages XML.

Les solutions appliquées doivent être décrites selon les problèmes réellement rencontrés et résolus pendant le développement.

## 13. Conclusion

Ce mini-projet nous a permis de mettre en pratique plusieurs technologies utilisées dans le développement d'applications modernes.

La réalisation de l'application Flutter, l'intégration de Firebase, le développement d'une API REST avec Spring Boot et la création d'un service SOAP nous ont permis de mieux comprendre la communication entre les différentes couches d'une architecture distribuée.

Ce travail constitue également une expérience pratique dans l'intégration de services, la gestion des données et la sécurisation des échanges entre une application mobile et un backend.
