package com.contactly.rest.service;

import com.contactly.rest.model.Contact;
import com.contactly.rest.repository.ContactRepository;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.concurrent.ExecutionException;
import java.util.Date;
import java.util.regex.Pattern;

@Service
public class ContactService {

    private static final Pattern PHONE_PATTERN = Pattern.compile("^[0-9]{8}$");
    private static final Pattern EMAIL_PATTERN = Pattern.compile(
            "^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\\.[A-Za-z0-9-]+)*\\.[A-Za-z]{2,}$");

    private final ContactRepository contactRepository;

    public ContactService(ContactRepository contactRepository) {
        this.contactRepository = contactRepository;
    }

    // CREATE
    public Contact create(Contact contact, String ownerId)
            throws ExecutionException, InterruptedException {

        validate(contact);
        contact.setId(null);
        contact.setOwnerId(ownerId);
        contact.setDateCreation(new Date());

        return contactRepository.create(contact);
    }

    // GET ALL
    public List<Contact> getAll(String ownerId)
            throws ExecutionException, InterruptedException {

        return contactRepository.findAllByOwnerId(ownerId);
    }

    // GET BY ID
    public Contact getById(String id, String ownerId)
            throws ExecutionException, InterruptedException {

        Contact contact = contactRepository.findById(id);

        if (contact == null || !ownerId.equals(contact.getOwnerId())) {
            return null;
        }

        return contact;
    }

    // UPDATE
    public Contact update(String id, Contact updatedContact, String ownerId)
            throws ExecutionException, InterruptedException {

        validate(updatedContact);
        Contact existingContact = getById(id, ownerId);

        if (existingContact == null) {
            return null;
        }

        existingContact.setNom(updatedContact.getNom());
        existingContact.setPrenom(updatedContact.getPrenom());
        existingContact.setTelephone(updatedContact.getTelephone());
        existingContact.setEmail(updatedContact.getEmail());
        existingContact.setAdresse(updatedContact.getAdresse());
        existingContact.setPhotoUrl(updatedContact.getPhotoUrl());
        existingContact.setFavori(updatedContact.isFavori());

        return contactRepository.update(id, existingContact);
    }

    // DELETE
    public boolean delete(String id, String ownerId)
            throws ExecutionException, InterruptedException {

        Contact existingContact = getById(id, ownerId);

        if (existingContact == null) {
            return false;
        }

        contactRepository.delete(id);

        return true;
    }

    private void validate(Contact contact) {
        if (contact.getNom() == null || contact.getNom().trim().isEmpty()) {
            throw new IllegalArgumentException("Nom du contact obligatoire");
        }

        String phone = contact.getTelephone() == null
                ? ""
                : contact.getTelephone().trim();
        if (!PHONE_PATTERN.matcher(phone).matches()) {
            throw new IllegalArgumentException("Numéro de téléphone invalide");
        }

        String email = contact.getEmail() == null
                ? ""
                : contact.getEmail().trim();
        if (!email.isEmpty() && !EMAIL_PATTERN.matcher(email).matches()) {
            throw new IllegalArgumentException("Adresse e-mail invalide");
        }

        contact.setNom(contact.getNom().trim());
        contact.setTelephone(phone);
        contact.setEmail(email);
    }
}
