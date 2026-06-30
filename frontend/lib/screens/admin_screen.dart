import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/video_provider.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _formKey = GlobalKey<FormState>();

  // Champs généraux
  final _titreController = TextEditingController();
  final _descController = TextEditingController();
  final _dureeController = TextEditingController();
  final _catController = TextEditingController();
  final _vignetteController = TextEditingController();

  String _typeSourceSelectionne = 'SERVEUR'; // Valeur par défaut
  File? _fichierVideoSelectionne; // Fichier physique à uploader

  // Champs spécifiques
  final _bucketController = TextEditingController();
  final _cleController = TextEditingController();
  final _urlExtController = TextEditingController();
  final _plateformeController = TextEditingController();

  void _enregistrerVideo() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final videoProvider = Provider.of<VideoProvider>(context, listen: false);
    final token = authProvider.user?.token;

    if (token == null) return;

    // Construction dynamique de la structure JSON attendue par le VideoRequest de Spring
    Map<String, dynamic> metadata = {
      "titre": _titreController.text.trim(),
      "description": _descController.text.trim(),
      "dureeSecondes": int.parse(_dureeController.text.trim()),
      "categorie": _catController.text.trim(),
      "vignetteUrl": _vignetteController.text.trim(),
      "typeSource": _typeSourceSelectionne,
      "tags": ["Nouveau", _catController.text.trim()], // Tags de base
    };

    if (_typeSourceSelectionne == 'CLOUD') {
      metadata["bucket"] = _bucketController.text.trim();
      metadata["cle"] = _cleController.text.trim();
    } else if (_typeSourceSelectionne == 'EXTERNE') {
      metadata["urlExterne"] = _urlExtController.text.trim();
      metadata["plateforme"] = _plateformeController.text.trim();
    }

    final erreur = await videoProvider.ajouterVideoAdmin(
      token: token,
      metadata: metadata,
      fichierVideo: _typeSourceSelectionne == 'SERVEUR'
          ? _fichierVideoSelectionne
          : null,
    );

    if (erreur == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Vidéo enregistrée avec succès dans le catalogue !"),
        ),
      );
      Navigator.pop(context); // Retour à l'accueil
    } else if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Échec : $erreur")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final videoProvider = Provider.of<VideoProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Ajouter une Vidéo (Admin)")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titreController,
                decoration: const InputDecoration(
                  labelText: 'Titre de la vidéo',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Champ requis' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _dureeController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Durée (en sec)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _catController,
                      decoration: const InputDecoration(
                        labelText: 'Catégorie',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _vignetteController,
                decoration: const InputDecoration(
                  labelText: 'URL de la vignette miniature',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // Sélecteur de type de source
              const Text(
                "Origine technique de la vidéo :",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              DropdownButton<String>(
                value: _typeSourceSelectionne,
                isExpanded: true,
                items: ['SERVEUR', 'CLOUD', 'EXTERNE'].map((String val) {
                  return DropdownMenuItem<String>(value: val, child: Text(val));
                }).toList(),
                onChanged: (nouvelleValeur) {
                  setState(() {
                    _typeSourceSelectionne = nouvelleValeur!;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Écrans de formulaires conditionnels selon le type de source choisi
              if (_typeSourceSelectionne == 'SERVEUR') ...[
                ElevatedButton.icon(
                  onPressed: () {
                    // Simulation d'une sélection de fichier local
                    // En production, utilisez le package 'file_picker'
                    setState(() {
                      _fichierVideoSelectionne = File(
                        "/chemin/simule/ma_video.mp4",
                      );
                    });
                  },
                  icon: const Icon(Icons.file_upload),
                  label: Text(
                    _fichierVideoSelectionne == null
                        ? "Sélectionner le fichier MP4"
                        : "Fichier sélectionné",
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[800],
                  ),
                ),
              ],
              if (_typeSourceSelectionne == 'CLOUD') ...[
                TextFormField(
                  controller: _bucketController,
                  decoration: const InputDecoration(
                    labelText: 'Nom du Bucket AWS S3',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _cleController,
                  decoration: const InputDecoration(
                    labelText: 'Clé du fichier (Object Key)',
                  ),
                ),
              ],
              if (_typeSourceSelectionne == 'EXTERNE') ...[
                TextFormField(
                  controller: _urlExtController,
                  decoration: const InputDecoration(
                    labelText: 'URL Directe de la vidéo',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _plateformeController,
                  decoration: const InputDecoration(
                    labelText: 'Nom de la plateforme (ex: YouTube)',
                  ),
                ),
              ],
              const SizedBox(height: 32),

              videoProvider.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.redAccent),
                    )
                  : ElevatedButton(
                      onPressed: _enregistrerVideo,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        "PUBLIER DANS LE CATALOGUE",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
