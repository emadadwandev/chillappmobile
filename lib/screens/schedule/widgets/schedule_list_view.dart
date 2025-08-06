import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/performance.dart';
import '../../../providers/favorite_artists_provider.dart';
import '../../artists/artist_detail_screen.dart';

class ScheduleListView extends StatefulWidget {
  final List<Performance> performances;
  final DateTime selectedDate;

  const ScheduleListView({
    super.key,
    required this.performances,
    required this.selectedDate,
  });

  @override
  State<ScheduleListView> createState() => _ScheduleListViewState();
}

class _ScheduleListViewState extends State<ScheduleListView> {
  @override
  Widget build(BuildContext context) {
    final sortedPerformances = _getSortedPerformances();

    if (sortedPerformances.isEmpty) {
      return const Center(
        child: Text(
          'No performances found',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return Container(
      color: Colors.black,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: sortedPerformances.length,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final performance = sortedPerformances[index];
          return RepaintBoundary(
            child: _buildPerformanceCard(performance),
          );
        },
      ),
    );
  }

  List<Performance> _getSortedPerformances() {
    final performances = List<Performance>.from(widget.performances);
    performances.sort((a, b) => a.startTime.compareTo(b.startTime));
    return performances;
  }

  Widget _buildPerformanceCard(Performance performance) {
    return Consumer<FavoriteArtistsProvider>(
      builder: (context, favoriteProvider, child) {
        final isFavorite = favoriteProvider.isFavorite(performance.artist.id);
        
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _navigateToArtistDetail(performance),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade900,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isFavorite ? Colors.red : Colors.transparent,
                    width: isFavorite ? 2 : 0,
                  ),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    children: [
                      // Artist Image
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: _getArtistColor(performance.artist.name),
                          borderRadius: BorderRadius.circular(8),
                          image: performance.artist.image != null
                              ? DecorationImage(
                                  image: NetworkImage(performance.artist.image!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: performance.artist.image == null
                            ? const Icon(
                                Icons.music_note,
                                color: Colors.white,
                                size: 20,
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      // Performance Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Artist Name
                            Text(
                              performance.artist.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            // Genre
                            Text(
                              performance.artist.genre,
                              style: TextStyle(
                                color: Colors.grey.shade400,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            // Time and Stage
                            Row(
                              children: [
                                Icon(
                                  Icons.schedule,
                                  color: Colors.grey.shade500,
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '${_formatTime(performance.startTime)} - ${_formatTime(performance.endTime)}',
                                    style: TextStyle(
                                      color: Colors.grey.shade300,
                                      fontSize: 12,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            if (performance.stage != null) ...[
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    color: Colors.grey.shade500,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      '${performance.stage!.name} - ${performance.stage!.location}',
                                      style: TextStyle(
                                        color: Colors.grey.shade300,
                                        fontSize: 12,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      // Favorite Button
                      IconButton(
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        padding: const EdgeInsets.all(4),
                        onPressed: () {
                          if (isFavorite) {
                            favoriteProvider.removeFromFavorites(performance.artist.id);
                          } else {
                            favoriteProvider.addToFavorites(performance.artist);
                          }
                        },
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.red : Colors.grey.shade400,
                          size: 20,
                        ),
                      ),
                      // More Options
                      PopupMenuButton<String>(
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        padding: const EdgeInsets.all(4),
                        icon: Icon(
                          Icons.more_vert,
                          color: Colors.grey.shade400,
                          size: 20,
                        ),
                        color: Colors.grey.shade800,
                        onSelected: (value) => _handleMenuAction(value, performance),
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'add_to_schedule',
                            child: Row(
                              children: [
                                Icon(
                                  performance.isInPersonalSchedule 
                                      ? Icons.event_busy 
                                      : Icons.event_available,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  performance.isInPersonalSchedule 
                                      ? 'Remove from Schedule' 
                                      : 'Add to Schedule',
                                  style: const TextStyle(color: Colors.white, fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'share',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.share,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Share',
                                  style: TextStyle(color: Colors.white, fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getArtistColor(String artistName) {
    final colors = [
      Colors.purple.shade600,
      Colors.blue.shade600,
      Colors.green.shade600,
      Colors.orange.shade600,
      Colors.teal.shade600,
      Colors.indigo.shade600,
      Colors.pink.shade600,
      Colors.amber.shade600,
    ];
    
    final colorIndex = artistName.hashCode.abs() % colors.length;
    return colors[colorIndex];
  }

  String _formatTime(DateTime time) {
    final hour = time.hour;
    final minute = time.minute;
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final period = hour >= 12 ? 'PM' : 'AM';
    
    return '${displayHour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
  }

  void _navigateToArtistDetail(Performance performance) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ArtistDetailScreen(artist: performance.artist),
      ),
    );
  }

  void _handleMenuAction(String action, Performance performance) {
    switch (action) {
      case 'add_to_schedule':
        _togglePersonalSchedule(performance);
        break;
      case 'share':
        _sharePerformance(performance);
        break;
      case 'set_reminder':
        _setReminder(performance);
        break;
    }
  }

  void _togglePersonalSchedule(Performance performance) {
    // TODO: Implement personal schedule toggle
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          performance.isInPersonalSchedule 
              ? 'Removed from personal schedule' 
              : 'Added to personal schedule',
        ),
        backgroundColor: Colors.grey.shade800,
      ),
    );
  }

  void _sharePerformance(Performance performance) {
    // TODO: Implement share functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing ${performance.artist.name} performance'),
        backgroundColor: Colors.grey.shade800,
      ),
    );
  }

  void _setReminder(Performance performance) {
    // TODO: Implement reminder functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Reminder set for ${performance.artist.name}'),
        backgroundColor: Colors.grey.shade800,
      ),
    );
  }
}
