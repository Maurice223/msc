import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart'; // Requis pour spécifier le MediaType du JSON Multipart
import '../models/video_model.dart';

class VideoProvider with ChangeNotifier {
  List<VideoModel> _videos = [];
  bool _isLoading = false;
  final String _baseUrl = "http://localhost:8080/api/videos";
  List<VideoModel> get videos => _videos;
  bool get isLoading => _isLoading;

  // [Lot 2/3] - Charger le catalogue de vidéos
  Future<void> chargerCatalogue(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> contenu = data['content'];
        _videos = contenu.map((json) => VideoModel.fromJson(json)).toList();
      }
    } catch (e) {
      print("Erreur lors du chargement du catalogue: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // [Lot 4] - Sauvegarder la position de lecture sur le serveur (Historique)
  Future<void> sauvegarderProgression(
    String token,
    int videoId,
    int positionSecondes,
  ) async {
    try {
      await http.post(
        Uri.parse("http://10.0.2.2:8080/api/interactions/historique"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'videoId': videoId,
          'positionSecondes': positionSecondes,
        }),
      );
    } catch (e) {
      print("Erreur de sauvegarde de la progression: $e");
    }
  }

  // [Lot 4] - Ajouter ou retirer une vidéo des favoris
  Future<String?> basculerFavori(String token, int videoId) async {
    try {
      final response = await http.post(
        Uri.parse("http://10.0.2.2:8080/api/interactions/favoris/$videoId"),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        return response
            .body; // Renvoie "Ajouté aux favoris" ou "Retiré des favoris"
      }
    } catch (e) {
      print("Erreur favori: $e");
    }
    return null;
  }

  // [Lot 5] - Ajouter une vidéo (Interface Administrateur - Support Multipart JSON + Fichier)
  Future<String?> ajouterVideoAdmin({
    required String token,
    required Map<String, dynamic> metadata,
    File? fichierVideo,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      var uri = Uri.parse("http://10.0.2.2:8080/api/admin/videos");
      var request = http.MultipartRequest('POST', uri);

      // 1. Ajouter le token JWT d'authentification
      request.headers['Authorization'] = 'Bearer $token';

      // 2. Injecter la partie Métadonnées au format JSON (identique au RequestPart "metadata")
      var metadataPart = http.MultipartFile.fromString(
        'metadata',
        jsonEncode(metadata),
        contentType: MediaType('application', 'json'),
      );
      request.files.add(metadataPart);

      // 3. Injecter le fichier vidéo physique si présent (identique au RequestPart "fichier")
      if (fichierVideo != null) {
        var stream = http.ByteStream(fichierVideo.openRead());
        var length = await fichierVideo.length();

        var filePart = http.MultipartFile(
          'fichier',
          stream,
          length,
          filename: fichierVideo.path.split('/').last,
        );
        request.files.add(filePart);
      }

      // 4. Envoyer la requête au serveur
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      _isLoading = false;
      notifyListeners();

      if (response.statusCode == 200) {
        return null; // Pas d'erreur
      } else {
        return response.body; // Renvoie le message d'erreur du serveur
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return "Erreur lors de la communication avec le serveur Debian.";
    }
  }
}
