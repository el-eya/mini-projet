package com.contactly.rest.config;

import com.google.auth.oauth2.GoogleCredentials;
import com.google.cloud.firestore.Firestore;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.cloud.FirestoreClient;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;

@Configuration
public class FirebaseConfig {

    private static final String DEFAULT_CREDENTIALS_PATH =
            "config/serviceAccountKey.json";

    private static boolean isBlank(String s) {
        return s == null || s.trim().isEmpty();
    }

    private String resolveCredentialsPath() throws IOException {
        // 1. Propriété système : -Dcontactly.firebase.credentials=...
        String path = System.getProperty("contactly.firebase.credentials");

        // 2. Variable d'environnement
        if (isBlank(path)) {
            path = System.getenv("GOOGLE_APPLICATION_CREDENTIALS");
        }

        // 3. Fichier par défaut du projet
        if (isBlank(path) && new File(DEFAULT_CREDENTIALS_PATH).isFile()) {
            path = DEFAULT_CREDENTIALS_PATH;
        }

        if (isBlank(path)) {
            throw new IOException(
                    "Firebase credentials not found. Set -Dcontactly.firebase.credentials, "
                            + "GOOGLE_APPLICATION_CREDENTIALS or provide "
                            + DEFAULT_CREDENTIALS_PATH);
        }
        if (!new File(path).isFile()) {
            throw new IOException("Firebase credentials file not found: " + path);
        }
        return path;
    }

    @Bean
    public Firestore firestore() throws IOException {

        // Initialisation unique de FirebaseApp (nécessaire aussi pour FirebaseAuth)
        if (FirebaseApp.getApps().isEmpty()) {
            try (FileInputStream serviceAccount =
                         new FileInputStream(resolveCredentialsPath())) {

                FirebaseOptions options = FirebaseOptions.builder()
                        .setCredentials(GoogleCredentials.fromStream(serviceAccount))
                        .build();

                FirebaseApp.initializeApp(options);
            }
        }

        return FirestoreClient.getFirestore();
    }
}
