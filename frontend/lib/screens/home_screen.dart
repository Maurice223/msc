import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/video_provider.dart';
import 'player_screen.dart';
import 'admin_screen.dart'; // Importation de l'écran d'upload créé pour le lot 5

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Rechargement automatique du catalogue à l'affichage de l'écran
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _rafraichirCatalogue();
    });
  }

  void _rafraichirCatalogue() {
    final token = Provider.of<AuthProvider>(context, listen: false).user?.token;
    if (token != null) {
      Provider.of<VideoProvider>(
        context,
        listen: false,
      ).chargerCatalogue(token);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final videoProvider = Provider.of<VideoProvider>(context);
    final utilisateur = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MSC - Catalogue',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          // [Lot 5] - Bouton d'administration affiché conditionnellement selon le rôle JWT
          if (utilisateur != null && utilisateur.role == 'ADMINISTRATEUR')
            IconButton(
              icon: const Icon(
                Icons.add_circle,
                color: Colors.greenAccent,
                size: 28,
              ),
              tooltip: 'Panneau Administrateur',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AdminScreen()),
                ).then((_) {
                  // Rafraîchir automatiquement le catalogue après la fermeture du panneau admin
                  _rafraichirCatalogue();
                });
              },
            ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            tooltip: 'Déconnexion',
            onPressed: () => authProvider.deconnexion(),
          ),
        ],
      ),
      body: videoProvider.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.redAccent),
            )
          : videoProvider.videos.isEmpty
          ? const Center(
              child: Text(
                'Aucune vidéo disponible pour le moment.',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            )
          : RefreshIndicator(
              color: Colors.redAccent,
              onRefresh: () async {
                _rafraichirCatalogue();
              },
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: GridView.builder(
                  itemCount: videoProvider.videos.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.8,
                  ),
                  itemBuilder: (context, index) {
                    final video = videoProvider.videos[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PlayerScreen(video: video),
                          ),
                        );
                      },
                      child: Card(
                        color: const Color(0xFF1E1E1E),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Vignette et Tag Source
                            Expanded(
                              child: Stack(
                                children: [
                                  video.vignetteUrl.isNotEmpty
                                      ? Image.network(
                                          video.vignetteUrl,
                                          width: double.infinity,
                                          height: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (c, e, s) => Container(
                                            color: Colors.grey[800],
                                            child: const Icon(
                                              Icons.movie,
                                              size: 50,
                                              color: Colors.white24,
                                            ),
                                          ),
                                        )
                                      : Container(
                                          color: Colors.grey[800],
                                          child: const Icon(
                                            Icons.movie,
                                            size: 50,
                                            color: Colors.white24,
                                          ),
                                        ),
                                  Positioned(
                                    top: 8,
                                    left: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.7),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        video.typeSource,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.redAccent,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Titre & Catégorie
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    video.titre,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    video.categorie,
                                    style: const TextStyle(
                                      color: Colors.white54,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }
}
