package com.contactly.rest.repository;

import com.contactly.rest.model.Contact;
import com.google.api.core.ApiFuture;
import com.google.cloud.firestore.*;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.ExecutionException;

@Repository
public class ContactRepository {

    private final Firestore firestore;

    public ContactRepository(Firestore firestore) {
        this.firestore = firestore;
    }

    private CollectionReference getCollection() {
        return firestore.collection("contacts");
    }

    // CREATE
    public Contact create(Contact contact)
            throws ExecutionException, InterruptedException {

        DocumentReference document = getCollection().document();

        contact.setId(document.getId());

        ApiFuture<WriteResult> future = document.set(contact);
        future.get();

        return contact;
    }

    // READ ALL CONTACTS OF ONE USER
    public List<Contact> findAllByOwnerId(String ownerId)
            throws ExecutionException, InterruptedException {

        ApiFuture<QuerySnapshot> future = getCollection()
                .whereEqualTo("ownerId", ownerId)
                .get();

        List<Contact> contacts = new ArrayList<>();

        for (QueryDocumentSnapshot document : future.get().getDocuments()) {
            Contact contact = document.toObject(Contact.class);
            contact.setId(document.getId());
            contacts.add(contact);
        }

        return contacts;
    }

    // READ ONE CONTACT
    public Contact findById(String id)
            throws ExecutionException, InterruptedException {

        DocumentSnapshot document = getCollection()
                .document(id)
                .get()
                .get();

        if (!document.exists()) {
            return null;
        }

        Contact contact = document.toObject(Contact.class);

        if (contact != null) {
            contact.setId(document.getId());
        }

        return contact;
    }

    // UPDATE
    public Contact update(String id, Contact contact)
            throws ExecutionException, InterruptedException {

        contact.setId(id);

        getCollection()
                .document(id)
                .set(contact)
                .get();

        return contact;
    }

    // DELETE
    public void delete(String id)
            throws ExecutionException, InterruptedException {

        getCollection()
                .document(id)
                .delete()
                .get();
    }
}
