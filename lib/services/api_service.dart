import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

class ApiService {
  // 10.0.2.2 = machine hôte vu depuis l'émulateur Android
  static String get baseUrl {
    final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : 'localhost';
    return 'http://$host:8080/contactly-rest/api/contacts';
  }

  // Récupérer le Firebase ID Token
  static Future<String> _getToken() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Utilisateur non connecté');
    }

    final token = await user.getIdToken();

    if (token == null) {
      throw Exception('Impossible de récupérer le token Firebase');
    }

    return token;
  }

  // Headers HTTP
  static Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // GET : récupérer les contacts
  static Future<List<dynamic>> getContacts() async {
    final response = await http.get(
      Uri.parse(baseUrl),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }

    throw Exception(
      'Erreur GET: ${response.statusCode} - ${response.body}',
    );
  }

  // POST : ajouter un contact
  static Future<Map<String, dynamic>> createContact(
    Map<String, dynamic> contact,
  ) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: await _getHeaders(),
      body: jsonEncode(contact),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception(
      'Erreur POST: ${response.statusCode} - ${response.body}',
    );
  }

  // PUT : modifier un contact
  static Future<Map<String, dynamic>> updateContact(
    String id,
    Map<String, dynamic> contact,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: await _getHeaders(),
      body: jsonEncode(contact),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception(
      'Erreur PUT: ${response.statusCode} - ${response.body}',
    );
  }

  // DELETE : supprimer un contact
  static Future<void> deleteContact(String id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Erreur DELETE: ${response.statusCode} - ${response.body}',
      );
    }
  }
}
