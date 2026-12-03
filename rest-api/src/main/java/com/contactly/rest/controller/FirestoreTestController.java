
package com.contactly.rest.controller;

import com.google.cloud.firestore.Firestore;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class FirestoreTestController {

    private final Firestore firestore;

    public FirestoreTestController(Firestore firestore) {
        this.firestore = firestore;
    }

    @GetMapping("/api/firebase-test")
    public String testFirebase() {
        try {
            firestore.collection("contacts").limit(1).get().get();
            return "Firebase Firestore connected successfully!";
        } catch (Exception e) {
            return "Firebase connection error";
        }
    }
}
