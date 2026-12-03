package com.contactly.rest.controller;

import com.contactly.rest.model.Contact;
import com.contactly.rest.service.ContactService;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletRequest;

import java.util.List;
import java.util.concurrent.ExecutionException;

@RestController
@RequestMapping("/api/contacts")
public class ContactController {

    private final ContactService contactService;

    public ContactController(ContactService contactService) {
        this.contactService = contactService;
    }

    // GET ALL CONTACTS
    @GetMapping
    public ResponseEntity<?> getAllContacts(HttpServletRequest request)
            throws ExecutionException, InterruptedException {

        String ownerId = (String) request.getAttribute("ownerId");

        List<Contact> contacts =
                contactService.getAll(ownerId);

        return ResponseEntity.ok(contacts);
    }

    // GET CONTACT BY ID
    @GetMapping("/{id}")
    public ResponseEntity<?> getContact(
            @PathVariable String id,
            HttpServletRequest request)
            throws ExecutionException, InterruptedException {

        String ownerId = (String) request.getAttribute("ownerId");

        Contact contact =
                contactService.getById(id, ownerId);

        if (contact == null) {
            return ResponseEntity.notFound().build();
        }

        return ResponseEntity.ok(contact);
    }

    // CREATE CONTACT
    @PostMapping
    public ResponseEntity<?> createContact(
            @RequestBody Contact contact,
            HttpServletRequest request)
            throws ExecutionException, InterruptedException {

        String ownerId = (String) request.getAttribute("ownerId");

        Contact created =
                contactService.create(contact, ownerId);

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(created);
    }

    // UPDATE CONTACT
    @PutMapping("/{id}")
    public ResponseEntity<?> updateContact(
            @PathVariable String id,
            @RequestBody Contact contact,
            HttpServletRequest request)
            throws ExecutionException, InterruptedException {

        String ownerId = (String) request.getAttribute("ownerId");

        Contact updated =
                contactService.update(id, contact, ownerId);

        if (updated == null) {
            return ResponseEntity.notFound().build();
        }

        return ResponseEntity.ok(updated);
    }

    // DELETE CONTACT
    @DeleteMapping("/{id}")
    public ResponseEntity<?> deleteContact(
            @PathVariable String id,
            HttpServletRequest request)
            throws ExecutionException, InterruptedException {

        String ownerId = (String) request.getAttribute("ownerId");

        boolean deleted =
                contactService.delete(id, ownerId);

        if (!deleted) {
            return ResponseEntity.notFound().build();
        }

        return ResponseEntity.ok("Contact deleted successfully!");
    }
}
