import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class ApiDebugScreen extends StatefulWidget {
  const ApiDebugScreen({super.key});

  @override
  State<ApiDebugScreen> createState() => _ApiDebugScreenState();
}

class _ApiDebugScreenState extends State<ApiDebugScreen> {
  String _debugOutput = 'Tap buttons below to test API endpoints\n\n';
  bool _isLoading = false;

  void _addOutput(String text) {
    setState(() {
      _debugOutput += '$text\n';
    });
  }

  Future<void> _testFestivals() async {
    setState(() {
      _isLoading = true;
    });
    
    _addOutput('=== TESTING FESTIVALS ===');
    try {
      final response = await ApiService.getFestivals();
      if (response.isSuccess) {
        final festivals = response.data ?? [];
        _addOutput('✅ Found ${festivals.length} festivals:');
        for (final festival in festivals) {
          _addOutput('   - ${festival.name} (${festival.startDate} to ${festival.endDate})');
        }
      } else {
        _addOutput('❌ Failed to load festivals: ${response.error}');
      }
    } catch (e) {
      _addOutput('💥 Exception loading festivals: $e');
    }
    
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _testPerformances() async {
    setState(() {
      _isLoading = true;
    });
    
    _addOutput('=== TESTING PERFORMANCES ===');
    try {
      final response = await ApiService.getPerformances();
      if (response.isSuccess) {
        final performances = response.data ?? [];
        _addOutput('✅ Found ${performances.length} performances:');
        
        // Group by date
        final Map<String, int> dateGroups = {};
        for (final performance in performances) {
          final dateKey = '${performance.startTime.year}-${performance.startTime.month.toString().padLeft(2, '0')}-${performance.startTime.day.toString().padLeft(2, '0')}';
          dateGroups[dateKey] = (dateGroups[dateKey] ?? 0) + 1;
        }
        
        for (final entry in dateGroups.entries) {
          _addOutput('   - ${entry.key}: ${entry.value} performances');
        }
        
        if (performances.isNotEmpty) {
          _addOutput('First performance: ${performances.first.artist.name} at ${performances.first.stage?.name} on ${performances.first.startTime}');
        }
      } else {
        _addOutput('❌ Failed to load performances: ${response.error}');
      }
    } catch (e) {
      _addOutput('💥 Exception loading performances: $e');
    }
    
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _testArtists() async {
    setState(() {
      _isLoading = true;
    });
    
    _addOutput('=== TESTING ARTISTS ===');
    try {
      final response = await ApiService.getArtists();
      if (response.isSuccess) {
        final artists = response.data ?? [];
        _addOutput('✅ Found ${artists.length} artists:');
        if (artists.isNotEmpty) {
          for (int i = 0; i < (artists.length > 5 ? 5 : artists.length); i++) {
            _addOutput('   - ${artists[i].name} (${artists[i].genre})');
          }
          if (artists.length > 5) {
            _addOutput('   ... and ${artists.length - 5} more');
          }
        }
      } else {
        _addOutput('❌ Failed to load artists: ${response.error}');
      }
    } catch (e) {
      _addOutput('💥 Exception loading artists: $e');
    }
    
    setState(() {
      _isLoading = false;
    });
  }

  void _clearOutput() {
    setState(() {
      _debugOutput = 'Tap buttons below to test API endpoints\n\n';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Debug'),
        backgroundColor: const Color(0xFF1E1E2C),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _clearOutput,
            icon: const Icon(Icons.clear),
            tooltip: 'Clear output',
          ),
        ],
      ),
      backgroundColor: const Color(0xFF0A0A0F),
      body: Column(
        children: [
          // Control buttons
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton(
                  onPressed: _isLoading ? null : _testFestivals,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6366F1),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Test Festivals'),
                ),
                ElevatedButton(
                  onPressed: _isLoading ? null : _testPerformances,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Test Performances'),
                ),
                ElevatedButton(
                  onPressed: _isLoading ? null : _testArtists,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF59E0B),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Test Artists'),
                ),
              ],
            ),
          ),
          
          // Loading indicator
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(),
            ),
          
          // Debug output
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16.0),
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2C),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF374151)),
              ),
              child: SingleChildScrollView(
                child: Text(
                  _debugOutput,
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
