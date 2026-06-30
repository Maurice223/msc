import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;

  // Définition propre de la base URL en String pour la concaténation
  final String _baseUrl = "http://localhost:8080/api/auth";

  UserModel? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;

  // Inscription
  Future<String?> inscription(
    String email,
    String password,
    String nomAffiche,
  ) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/inscription'), // Concaténation propre
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'motDePasse': password,
          'nomAffiche': nomAffiche,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _user = UserModel.fromJson(data);
        await _sauvegarderSession(_user!.token);
        _isLoading = false;
        notifyListeners();
        return null; // Pas d'erreur
      } else {
        _isLoading = false;
        notifyListeners();
        return response.body; // Renvoie le message d'erreur du backend
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return "Impossible de contacter le serveur.";
    }
  }

  // Connexion
  Future<String?> connexion(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/connexion'), // Concaténation propre
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'motDePasse': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _user = UserModel.fromJson(data);
        await _sauvegarderSession(_user!.token);
        _isLoading = false;
        notifyListeners();
        return null;
      } else {
        _isLoading = false;
        notifyListeners();
        return response.body;
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return "Erreur de connexion.";
    }
  }

  // Déconnexion
  Future<void> deconnexion() async {
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    notifyListeners();
  }

  // Persistance locale du jeton
  Future<void> _sauvegarderSession(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }

  // Tenter de charger une session existante au démarrage de l'app
  Future<void> essayerAutoConnexion() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('jwt_token')) return;

    final token = prefs.getString('jwt_token');
    if (token != null) {
      _user = UserModel(
        token: token,
        email: '',
        nomAffiche: 'Utilisateur',
        role: 'UTILISATEUR',
      );
      notifyListeners();
    }
  }
}
