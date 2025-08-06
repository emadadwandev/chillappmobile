import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/venue_provider.dart';
import '../../services/venue_navigation_service.dart';

class SimpleVenueMapScreen extends StatefulWidget {
  const SimpleVenueMapScreen({super.key});

  @override
  State<SimpleVenueMapScreen> createState() => _SimpleVenueMapScreenState();
}

class _SimpleVenueMapScreenState extends State<SimpleVenueMapScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VenueProvider>().loadVenueData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Venue Facilities',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<VenueProvider>().refresh();
            },
          ),
        ],
      ),
      body: Consumer<VenueProvider>(
        builder: (context, venueProvider, child) {
          if (venueProvider.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading venue data...'),
                ],
              ),
            );
          }

          if (venueProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${venueProvider.error}',
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<VenueProvider>().refresh();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Venue Map Info
              if (venueProvider.venueMap != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(context).colorScheme.primary.withOpacity(0.7),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        venueProvider.venueMap!.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        venueProvider.venueMap!.description,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),

              // Facility Type Filter
              Container(
                height: 50,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: venueProvider.facilityTypes.length,
                  itemBuilder: (context, index) {
                    final type = venueProvider.facilityTypes[index];
                    final isSelected = type == venueProvider.selectedFacilityType;
                    
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(
                          type == 'all' ? 'All' : type.toUpperCase(),
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (selected) {
                          venueProvider.setFacilityTypeFilter(type);
                        },
                        backgroundColor: Colors.grey.shade200,
                        selectedColor: _getFacilityColor(type),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Facilities List
              Expanded(
                child: venueProvider.filteredFacilities.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.location_off,
                              size: 64,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No facilities found',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: venueProvider.filteredFacilities.length,
                        itemBuilder: (context, index) {
                          final facility = venueProvider.filteredFacilities[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: _getFacilityColor(facility.type),
                                child: Icon(
                                  _getFacilityIcon(facility.type),
                                  color: Colors.white,
                                ),
                              ),
                              title: Text(
                                facility.name,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(facility.description),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.location_on,
                                        size: 16,
                                        color: Colors.grey[600],
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${facility.latitude.toStringAsFixed(4)}, ${facility.longitude.toStringAsFixed(4)}',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              isThreeLine: true,
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'directions') {
                                    _showDirections(facility);
                                  } else if (value == 'details') {
                                    _showFacilityDetails(facility);
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'details',
                                    child: Row(
                                      children: [
                                        Icon(Icons.info_outline),
                                        SizedBox(width: 8),
                                        Text('Details'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'directions',
                                    child: Row(
                                      children: [
                                        Icon(Icons.navigation),
                                        SizedBox(width: 8),
                                        Text('Directions'),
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
            ],
          );
        },
      ),
    );
  }

  void _showFacilityDetails(facility) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(facility.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Type: ${facility.type}'),
            const SizedBox(height: 8),
            Text('Description: ${facility.description}'),
            const SizedBox(height: 8),
            Text('Location: ${facility.latitude}, ${facility.longitude}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showDirections(facility) {
    VenueNavigationService.showNavigationOptions(context, facility);
  }

  IconData _getFacilityIcon(String type) {
    switch (type.toLowerCase()) {
      case 'stage':
        return Icons.music_note;
      case 'food':
      case 'food_vendor':
        return Icons.restaurant;
      case 'restroom':
        return Icons.wc;
      case 'medical':
        return Icons.medical_services;
      case 'merchandise':
        return Icons.shopping_bag;
      case 'entrance':
        return Icons.login;
      case 'parking':
        return Icons.local_parking;
      case 'information':
        return Icons.info;
      case 'bar':
        return Icons.local_bar;
      default:
        return Icons.place;
    }
  }

  Color _getFacilityColor(String type) {
    switch (type.toLowerCase()) {
      case 'stage':
        return Colors.purple;
      case 'food':
      case 'food_vendor':
        return Colors.orange;
      case 'restroom':
        return Colors.blue;
      case 'medical':
        return Colors.red;
      case 'merchandise':
        return Colors.green;
      case 'entrance':
        return Colors.brown;
      case 'parking':
        return Colors.grey;
      case 'information':
        return Colors.cyan;
      case 'bar':
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }
}
