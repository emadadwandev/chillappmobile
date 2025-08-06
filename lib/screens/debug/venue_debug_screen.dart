import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/venue_provider.dart';

class VenueDebugScreen extends StatefulWidget {
  const VenueDebugScreen({super.key});

  @override
  State<VenueDebugScreen> createState() => _VenueDebugScreenState();
}

class _VenueDebugScreenState extends State<VenueDebugScreen> {
  @override
  void initState() {
    super.initState();
    // Load venue data when the screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VenueProvider>().loadVenueData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Venue Debug'),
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
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Error: ${venueProvider.error}',
                    style: TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16),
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

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Venue Map Info
                if (venueProvider.venueMap != null) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Venue Map',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('Name: ${venueProvider.venueMap!.name}'),
                          Text('Description: ${venueProvider.venueMap!.description}'),
                          Text('Center: ${venueProvider.venueMap!.centerLatitude}, ${venueProvider.venueMap!.centerLongitude}'),
                          Text('Zoom: ${venueProvider.venueMap!.defaultZoom}'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Facility Types Filter
                Text(
                  'Facility Types',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: venueProvider.facilityTypes.map((type) {
                    final isSelected = type == venueProvider.selectedFacilityType;
                    return FilterChip(
                      label: Text(type == 'all' ? 'All' : type.toUpperCase()),
                      selected: isSelected,
                      onSelected: (selected) {
                        context.read<VenueProvider>().setFacilityTypeFilter(type);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Facilities List
                Text(
                  'Facilities (${venueProvider.filteredFacilities.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                if (venueProvider.filteredFacilities.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No facilities found'),
                    ),
                  )
                else
                  ...venueProvider.filteredFacilities.map((facility) {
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
                        title: Text(facility.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(facility.description),
                            Text(
                              'Type: ${facility.type} | Location: ${facility.latitude}, ${facility.longitude}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        isThreeLine: true,
                      ),
                    );
                  }).toList(),
              ],
            ),
          );
        },
      ),
    );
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
