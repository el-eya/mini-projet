# Corrections backend (frontend `lib/` inchangé)

## rest-api
- **Crash au démarrage** (`NoClassDefFoundError ConnectionConfig`, cf. error.txt) : versions httpclient5/httpcore5 alignées dans le pom (déjà présentes) + `FirebaseConfig` plus robuste (propriété système → variable d'env → `config/serviceAccountKey.json`).
- **URL attendue par Flutter** `http://localhost:8080/contactly-rest/api/contacts` : WAR renommé `contactly-rest.war` (`<finalName>`) et `server.servlet.context-path=/contactly-rest` pour `mvn spring-boot:run` (`src/main/resources/application.properties`, qui manquait).
- **CORS** : filtre CORS global placé avant le filtre d'authentification (les 401 portent maintenant les en-têtes CORS, indispensable pour Flutter Web). `@CrossOrigin` retiré.
- **Erreurs** : `GlobalExceptionHandler` renvoie du JSON propre (400/500) au lieu de stacktraces ; `/api/firebase-test` ne divulgue plus le message d'erreur.

## soap-service
- Ajout de `jaxws-rt` (compile) : l'ancienne dépendance `jaxws-api` en `provided` ne suffisait pas pour Tomcat ni Java 11+.
- Validation email renforcée (TLD obligatoire), `trim()`, paramètres nommés (`numero`, `email`).

## Lancer
    cd rest-api && mvn spring-boot:run          # http://localhost:8080/contactly-rest/api/contacts
    cd soap-service && mvn package               # contactly-soap.war

⚠ `rest-api/config/serviceAccountKey.json` est une clé privée : ne la versionnez pas (ajoutée à rest-api/.gitignore) et régénérez-la si le projet a été partagé.

## Déploiement GlassFish 5 (non testé ici)
- **rest-api** : `src/main/webapp/WEB-INF/glassfish-web.xml` fixe le context-root `/contactly-rest` et `class-loader delegate="false"` (évite les conflits de librairies avec GlassFish).
  1. `mvn clean package` → `target/contactly-rest.war`
  2. Admin console (http://localhost:4848) → Applications → Deploy
  3. Admin console → Configurations → server-config → JVM Settings → JVM Options → ajouter  
     `-Dcontactly.firebase.credentials=C:\chemin\absolu\serviceAccountKey.json`  
     puis redémarrer le domaine.
  4. Tester : http://localhost:8080/contactly-rest/api/firebase-test
- **soap-service** : `mvn clean package` (JAX-WS fourni par GlassFish) → déployer `contactly-soap.war` ; endpoint : `/contactly-soap/ContactSoapService?wsdl`.  
  Pour Tomcat ou `SoapServer.main` : `mvn clean package -Ptomcat`.
- Utiliser **Java 8** pour GlassFish 5 (GlassFish 7+ est incompatible : jakarta.*).
