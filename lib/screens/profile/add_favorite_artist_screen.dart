import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/artist.dart';
import '../../providers/artist_provider.dart';
import '../../widgets/network_image_widget.dart';
import '../artists/artist_detail_screen.dart';

class AddFavoriteArtistScreen extends StatefulWidget {
  const AddFavoriteArtistScreen({super.key});

  @override
  State<AddFavoriteArtistScreen> createState() => _AddFavoriteArtistScreenState();
}

class _AddFavoriteArtistScreenState extends State<AddFavoriteArtistScreen> {
  String _searchQuery = '';
  List<Artist> _filteredArtists = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadArtists();
    });
  }

  Future<void> _loadArtists() async {
    setState(() {
      _isLoading = true;
    });

    final artistProvider = context.read<ArtistProvider>();
    await artistProvider.loadArtists();
    
    setState(() {
      _filteredArtists = artistProvider.artists;
      _isLoading = false;
    });
  }

  void _filterArtists(String query) {
    final artistProvider = context.read<ArtistProvider>();
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredArtists = artistProvider.artists;
      } else {
        _filteredArtists = artistProvider.artists
            .where((artist) =>
                artist.name.toLowerCase().contains(query.toLowerCase()) ||
                artist.genre.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  Future<void> _addToFavorites(Artist artist) async {
    // TODO: Implement API call to add artist to favorites
    // For now, just show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${artist.name} added to favorites!'),
        backgroundColor: Colors.green,
        action: SnackBarAction(
          label: 'View Profile',
          textColor: Colors.white,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ArtistDetailScreen(artist: artist),
              ),
            );
          },
        ),
      ),
    );
    
    // Optionally navigate back after adding
    Navigator.pop(context, artist);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Favorite Artist'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: _filterArtists,
              decoration: InputDecoration(
                hintText: 'Search artists...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
              ),
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildArtistsList(),
    );
  }

  Widget _buildArtistsList() {
    if (_filteredArtists.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isEmpty 
                  ? 'No artists available' 
                  : 'No artists found for "$_searchQuery"',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try a different search term',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredArtists.length,
      itemBuilder: (context, index) {
        final artist = _filteredArtists[index];
        return _buildArtistCard(artist);
      },
    );
  }

  Widget _buildArtistCard(Artist artist) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ArtistDetailScreen(artist: artist),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Artist Image
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: NetworkImageWidget(
                  imageUrl: artist.image ?? '',
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 16),
              
              // Artist Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      artist.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      artist.genre,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    if (artist.bio.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        artist.bio,
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              
              // Add Button
              IconButton(
                onPressed: () => _addToFavorites(artist),
                icon: const Icon(Icons.favorite_border),
                tooltip: 'Add to favorites',
                style: IconButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  foregroundColor: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
