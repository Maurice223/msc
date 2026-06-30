import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:provider/provider.dart';
import '../models/video_model.dart';
import '../providers/auth_provider.dart';
import '../providers/video_provider.dart';

class PlayerScreen extends StatefulWidget {
  final VideoModel video;

  const PlayerScreen({super.key, required this.video});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  bool _hasError = false;
  Timer? _timerHistorique;

  @override
  void initState() {
    super.initState();
    _initialiserLecteur();
  }

  void _initialiserLecteur() async {
    final token = Provider.of<AuthProvider>(context, listen: false).user?.token;

    String urlComplete = widget.video.urlLecture;
    if (urlComplete.startsWith("/api")) {
      urlComplete = "http://10.0.2.2:8080$urlComplete";
    }

    try {
      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(urlComplete),
        httpHeaders: token != null ? {'Authorization': 'Bearer $token'} : {},
      );

      await _videoPlayerController!.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: true,
        looping: false,
        aspectRatio: _videoPlayerController!.value.aspectRatio,
        allowFullScreen: true,
        showControls: true,
      );

      // Lancer la sauvegarde automatique de la position toutes les 5 secondes
      _lancerSuiviProgression();

      setState(() {});
    } catch (e) {
      setState(() {
        _hasError = true;
      });
    }
  }

  void _lancerSuiviProgression() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final videoProvider = Provider.of<VideoProvider>(context, listen: false);
    final token = authProvider.user?.token;

    if (token == null) return;

    _timerHistorique = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_videoPlayerController != null &&
          _videoPlayerController!.value.isPlaying) {
        final positionActuelle =
            _videoPlayerController!.value.position.inSeconds;

        // Envoi asynchrone au backend MSC sans bloquer le thread UI
        videoProvider.sauvegarderProgression(
          token,
          widget.video.id,
          positionActuelle,
        );
      }
    });
  }

  void _actionFavori() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final videoProvider = Provider.of<VideoProvider>(context, listen: false);
    final token = authProvider.user?.token;

    if (token != null) {
      final message = await videoProvider.basculerFavori(
        token,
        widget.video.id,
      );
      if (message != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _timerHistorique
        ?.cancel(); // Très important : stopper le timer pour éviter les fuites de mémoire
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.video.titre),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Player Video
          AspectRatio(
            aspectRatio: 16 / 9,
            child: _hasError
                ? const Center(
                    child: Text("Impossible de charger le flux video."),
                  )
                : (_chewieController != null &&
                      _chewieController!
                          .videoPlayerController
                          .value
                          .isInitialized)
                ? Chewie(controller: _chewieController!)
                : const Center(
                    child: CircularProgressIndicator(color: Colors.redAccent),
                  ),
          ),

          // Barre d'actions & Infos
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            widget.video.typeSource,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          widget.video.categorie,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                    // Bouton Ajouter aux Favoris
                    IconButton(
                      icon: const Icon(
                        Icons.favorite_border,
                        color: Colors.redAccent,
                        size: 28,
                      ),
                      onPressed: _actionFavori,
                      tooltip: 'Favoris',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  widget.video.titre,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.video.description,
                  style: const TextStyle(fontSize: 15, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
