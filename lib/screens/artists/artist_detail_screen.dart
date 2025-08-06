import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/artist.dart';
import '../../models/performance.dart';
import '../../providers/performance_provider.dart';
import '../../providers/favorite_artists_provider.dart';
import '../../widgets/network_image_widget.dart';

class ArtistDetailScreen extends StatefulWidget {
  final Artist artist;

  const ArtistDetailScreen({
    super.key,
    required this.artist,
  });

  @override
  State<ArtistDetailScreen> createState() => _ArtistDetailScreenState();
}

class _ArtistDetailScreenState extends State<ArtistDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PerformanceProvider>().loadArtistPerformances(widget.artist.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar with Artist Image
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                widget.artist.name,
                style: const TextStyle(
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      offset: Offset(0, 1),
                      blurRadius: 3.0,
                      color: Colors.black45,
                    ),
                  ],
                ),
              ),
              background: widget.artist.image != null
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        NetworkImageWidget(
                          imageUrl: widget.artist.image!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorWidget: Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.person, size: 64),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.7),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : Container(
                      color: theme.primaryColor,
                      child: const Icon(
                        Icons.person,
                        size: 64,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Genre Badge and Follow Button
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: theme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: theme.primaryColor.withOpacity(0.3)),
                        ),
                        child: Text(
                          widget.artist.genre,
                          style: TextStyle(
                            color: theme.primaryColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Follow Button
                      Consumer<FavoriteArtistsProvider>(
                        builder: (context, favoritesProvider, child) {
                          final isFavorite = favoritesProvider.isFavorite(widget.artist.id);
                          return ElevatedButton.icon(
                            onPressed: () async {
                              await favoritesProvider.toggleFavorite(widget.artist);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isFavorite 
                                        ? 'Removed ${widget.artist.name} from favorites' 
                                        : 'Added ${widget.artist.name} to favorites',
                                    ),
                                    backgroundColor: isFavorite ? Colors.orange : Colors.green,
                                  ),
                                );
                              }
                            },
                            icon: Icon(
                              isFavorite ? Icons.favorite : Icons.favorite_border,
                              size: 20,
                            ),
                            label: Text(isFavorite ? 'Following' : 'Follow'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isFavorite 
                                ? Colors.grey[300] 
                                : theme.primaryColor,
                              foregroundColor: isFavorite 
                                ? Colors.grey[700] 
                                : Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Biography Section
                  if (widget.artist.bio.isNotEmpty) ...[
                    Text(
                      'Biography',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.artist.bio,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Performance Schedule Section
                  Text(
                    'Performance Schedule',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Consumer<PerformanceProvider>(
                    builder: (context, performanceProvider, child) {
                      if (performanceProvider.isLoading) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20.0),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      if (performanceProvider.error != null) {
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red[200]!),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline, color: Colors.red[600]),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  performanceProvider.error!,
                                  style: TextStyle(color: Colors.red[600]),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      final performances = performanceProvider.artistPerformances;
                      
                      if (performances.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.schedule, color: Colors.grey),
                              SizedBox(width: 8),
                              Text(
                                'No scheduled performances yet',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        );
                      }

                      return Column(
                        children: performances.map((performance) => 
                          _buildPerformanceCard(context, performance)
                        ).toList(),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // Performance Details Section
                  Text(
                    'Performance Details',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Genre
                  _buildDetailRow(
                    context,
                    Icons.music_note,
                    'Genre',
                    widget.artist.genre,
                  ),

                  // Website (if available)
                  if (widget.artist.website != null && widget.artist.website!.isNotEmpty)
                    _buildDetailRow(
                      context,
                      Icons.web,
                      'Website',
                      widget.artist.website!,
                    ),

                  const SizedBox(height: 32),

                  // Action Buttons
                  Consumer<FavoriteArtistsProvider>(
                    builder: (context, favoritesProvider, child) {
                      final isFavorite = favoritesProvider.isFavorite(widget.artist.id);
                      return Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                await favoritesProvider.toggleFavorite(widget.artist);
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        isFavorite 
                                          ? 'Removed ${widget.artist.name} from favorites' 
                                          : 'Added ${widget.artist.name} to favorites',
                                      ),
                                      backgroundColor: isFavorite ? Colors.orange : Colors.green,
                                    ),
                                  );
                                }
                              },
                              icon: Icon(
                                isFavorite ? Icons.favorite : Icons.favorite_border,
                              ),
                              label: Text(isFavorite ? 'Following' : 'Follow Artist'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isFavorite 
                                  ? Colors.grey[300] 
                                  : theme.primaryColor,
                                foregroundColor: isFavorite 
                                  ? Colors.grey[700] 
                                  : Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => _shareArtist(context),
                              icon: const Icon(Icons.share),
                              label: const Text('Share Artist'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  // Social Links Section (if available)
                  if (widget.artist.socialLinks != null && widget.artist.socialLinks!.isNotEmpty) ...[
                    const SizedBox(height: 32),
                    Text(
                      'Connect',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSocialLinks(context, widget.artist.socialLinks!),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, IconData icon, String label, String value) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: theme.primaryColor,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialLinks(BuildContext context, Map<String, String> socialLinks) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: socialLinks.entries.map((entry) {
        IconData icon;
        switch (entry.key.toLowerCase()) {
          case 'instagram':
            icon = Icons.camera_alt;
            break;
          case 'twitter':
            icon = Icons.chat_bubble;
            break;
          case 'facebook':
            icon = Icons.facebook;
            break;
          case 'spotify':
            icon = Icons.music_note;
            break;
          case 'youtube':
            icon = Icons.play_circle;
            break;
          default:
            icon = Icons.link;
        }

        return OutlinedButton.icon(
          onPressed: () {
            // TODO: Open social link
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Open ${entry.key}: ${entry.value}'),
              ),
            );
          },
          icon: Icon(icon, size: 16),
          label: Text(entry.key),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPerformanceCard(BuildContext context, Performance performance) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final isUpcoming = performance.startTime.isAfter(now);
    final isLive = performance.startTime.isBefore(now) && performance.endTime.isAfter(now);
    
    Color statusColor;
    String statusText;
    IconData statusIcon;
    
    if (isLive) {
      statusColor = Colors.green;
      statusText = 'LIVE NOW';
      statusIcon = Icons.radio_button_checked;
    } else if (isUpcoming) {
      statusColor = Colors.blue;
      statusText = 'UPCOMING';
      statusIcon = Icons.schedule;
    } else {
      statusColor = Colors.grey;
      statusText = 'ENDED';
      statusIcon = Icons.check_circle_outline;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isLive ? statusColor : Colors.grey[300]!,
          width: isLive ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status and Stage
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: statusColor.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 12, color: statusColor),
                    const SizedBox(width: 4),
                    Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.location_on, size: 12, color: theme.primaryColor),
                    const SizedBox(width: 4),
                    Text(
                      performance.stage?.name ?? 'Unknown Stage',
                      style: TextStyle(
                        color: theme.primaryColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Time Information
          Row(
            children: [
              Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatDateTime(performance.startTime),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${_formatTime(performance.startTime)} - ${_formatTime(performance.endTime)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          // Stage Location (if available)
          if (performance.stage != null && performance.stage!.location.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.place, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    performance.stage!.location,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
          ],
          
          // Performance Description (if available)
          if (performance.description != null && performance.description!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              performance.description!,
              style: theme.textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: Colors.grey[700],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    
    return '${days[dateTime.weekday - 1]}, ${months[dateTime.month - 1]} ${dateTime.day}';
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final amPm = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    
    return '$hour12:$minute $amPm';
  }

  void _shareArtist(BuildContext context) {
    // Create share text with artist information
    final shareText = '''
Check out ${widget.artist.name}!

Genre: ${widget.artist.genre}
${widget.artist.bio.isNotEmpty ? '\n${widget.artist.bio}' : ''}

${widget.artist.website != null ? 'Website: ${widget.artist.website}' : ''}

Shared from Festival App
''';

    // Show share options
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Share ${widget.artist.name}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              
              // Share options
              ListTile(
                leading: const Icon(Icons.copy),
                title: const Text('Copy to Clipboard'),
                onTap: () {
                  // Copy to clipboard functionality
                  _copyToClipboard(context, shareText);
                  Navigator.pop(context);
                },
              ),
              
              ListTile(
                leading: const Icon(Icons.message),
                title: const Text('Share via Message'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Opening message app...'),
                    ),
                  );
                  // TODO: Implement share via messaging apps
                },
              ),
              
              ListTile(
                leading: const Icon(Icons.share),
                title: const Text('More Options'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Opening share options...'),
                    ),
                  );
                  // TODO: Implement system share sheet
                },
              ),
              
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _copyToClipboard(BuildContext context, String text) {
    // For now, just show a success message
    // TODO: Implement actual clipboard functionality with flutter/services
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.artist.name} details copied to clipboard!'),
        backgroundColor: Colors.green,
      ),
    );
  }
}
