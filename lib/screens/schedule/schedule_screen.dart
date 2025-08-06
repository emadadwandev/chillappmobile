import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/performance.dart';
import '../../models/stage.dart';
import '../../providers/performance_provider.dart';
import '../../providers/favorite_artists_provider.dart';
import '../../providers/festival_provider.dart';
import 'widgets/schedule_timeline_view.dart';
import 'widgets/schedule_list_view.dart';
import 'widgets/schedule_filter_dialog.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  // View modes
  bool _isTimelineView = true;
  
  // Filter states
  bool _showFavoritesOnly = false;
  List<Stage> _selectedStages = [];
  List<Stage> _allStages = [];
  
  // Date selection
  DateTime _selectedDate = DateTime.now();
  List<DateTime> _festivalDays = [];

  @override
  void initState() {
    super.initState();
    _initializeSchedule();
  }
  
  Future<void> _initializeSchedule() async {
    await _initializeFestivalDays();
    await _loadScheduleData();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _initializeFestivalDays() async {
    final festivalProvider = context.read<FestivalProvider>();
    
    // First ensure we have festivals loaded
    if (festivalProvider.festivals.isEmpty) {
      debugPrint('Loading festivals from backend...');
      await festivalProvider.loadFestivals();
      debugPrint('Loaded ${festivalProvider.festivals.length} festivals');
    }
    
    // If no current festival is set but we have festivals, set the first one
    if (festivalProvider.currentFestival == null && festivalProvider.festivals.isNotEmpty) {
      debugPrint('Setting current festival to: ${festivalProvider.festivals.first.name}');
      festivalProvider.setCurrentFestival(festivalProvider.festivals.first);
    }
    
    final currentFestival = festivalProvider.currentFestival;
    
    if (currentFestival != null) {
      debugPrint('Using festival: ${currentFestival.name} (${currentFestival.startDate} to ${currentFestival.endDate})');
      final performanceProvider = context.read<PerformanceProvider>();
      _festivalDays = performanceProvider.getFestivalDays(currentFestival);
      debugPrint('Generated ${_festivalDays.length} festival days: ${_festivalDays.map((d) => d.toString().split(' ')[0]).join(', ')}');
    } else {
      debugPrint('No festivals available in backend, using fallback dates');
      // Fallback to default dates if no festivals available
      final now = DateTime.now();
      _festivalDays = [
        DateTime(now.year, 7, 24), // The Gathering - Wednesday
        DateTime(now.year, 7, 25), // Day 1 - Thursday  
        DateTime(now.year, 7, 26), // Day 2 - Friday
        DateTime(now.year, 7, 27), // Day 3 - Saturday
        DateTime(now.year, 7, 28), // Day 4 - Sunday
      ];
    }
    
    // Set selected date to current festival day or first day
    final today = DateTime.now();
    bool foundToday = false;
    for (int i = 0; i < _festivalDays.length; i++) {
      if (_isSameDay(_festivalDays[i], today)) {
        _selectedDate = _festivalDays[i];
        foundToday = true;
        break;
      }
    }
    
    if (!foundToday && _festivalDays.isNotEmpty) {
      _selectedDate = _festivalDays.first;
    }
    
    debugPrint('Selected date: ${_selectedDate.toString().split(' ')[0]}');
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<void> _loadScheduleData() async {
    final performanceProvider = context.read<PerformanceProvider>();
    
    // Load all stages only once during initialization
    if (_allStages.isEmpty) {
      await _loadAllStages();
    }
    
    // Load performances for the selected date
    await performanceProvider.loadPerformancesByDate(_selectedDate);
  }

  Future<void> _loadAllStages() async {
    final performanceProvider = context.read<PerformanceProvider>();
    final allStagesMap = <int, Stage>{};
    
    // First, try to get stages from all festival days
    for (final day in _festivalDays) {
      try {
        // Load performances for each day to collect all possible stages
        await performanceProvider.loadPerformancesByDate(day);
        final dayPerformances = performanceProvider.performances;
        
        // Extract stages from this day's performances
        for (final performance in dayPerformances) {
          if (performance.stage != null) {
            allStagesMap[performance.stage!.id] = performance.stage!;
          }
        }
      } catch (e) {
        debugPrint('Error loading performances for ${day.toString()}: $e');
      }
    }
    
    // If we still don't have any stages, create default stages
    if (allStagesMap.isEmpty) {
      debugPrint('No stages found from performances, using default stages');
      _createDefaultStages(allStagesMap);
    }
    
    debugPrint('Found ${allStagesMap.length} total stages: ${allStagesMap.values.map((s) => s.name).join(', ')}');
    
    setState(() {
      _allStages = allStagesMap.values.toList();
      _selectedStages = List.from(_allStages); // Initially all stages selected
    });
  }

  void _createDefaultStages(Map<int, Stage> stagesMap) {
    // Default stages that should always be available
    final defaultStages = [
      Stage(
        id: 1,
        name: 'Main Stage',
        location: 'Center Field',
        festivalId: 1,
      ),
      Stage(
        id: 2,
        name: 'Second Stage',
        location: 'East Field',
        festivalId: 1,
      ),
      Stage(
        id: 3,
        name: 'Tent Stage',
        location: 'The Tent',
        festivalId: 1,
      ),
      Stage(
        id: 4,
        name: 'Electronic Stage',
        location: 'North Field',
        festivalId: 1,
      ),
      Stage(
        id: 5,
        name: 'Acoustic Stage',
        location: 'South Garden',
        festivalId: 1,
      ),
    ];
    
    for (final stage in defaultStages) {
      stagesMap[stage.id] = stage;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildDaySelector(),
          Expanded(
            child: _buildScheduleContent(),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      title: Text(_getDayTitle()),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            // Add menu functionality if needed
          },
        ),
        IconButton(
          icon: Icon(_isTimelineView ? Icons.view_list : Icons.view_timeline),
          onPressed: () {
            setState(() {
              _isTimelineView = !_isTimelineView;
            });
          },
        ),
        IconButton(
          icon: const Icon(Icons.tune),
          onPressed: _showFilterDialog,
        ),
      ],
    );
  }

  Widget _buildDaySelector() {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.grey.shade900, Colors.black],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade700.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade700, width: 1),
                ),
                child: const Icon(
                  Icons.calendar_today,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade700.withOpacity(0.5)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.shade700.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<DateTime>(
                      value: _selectedDate,
                      dropdownColor: Colors.grey.shade800,
                      icon: const Icon(
                        Icons.arrow_drop_down,
                        color: Colors.white,
                      ),
                      isExpanded: true,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      selectedItemBuilder: (BuildContext context) {
                        return _festivalDays.map((DateTime date) {
                          return Container(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _getDropdownDayTitle(date),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList();
                      },
                      items: _festivalDays.map((DateTime date) {
                        return DropdownMenuItem<DateTime>(
                          value: date,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _getDropdownDayTitle(date),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (DateTime? newDate) {
                        if (newDate != null) {
                          _onDateSelected(newDate);
                        }
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blue.shade600,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _getDateDisplay(_selectedDate),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          height: 1,
          color: Colors.grey.shade800,
        ),
      ],
    );
  }

  Widget _buildScheduleContent() {
    return Consumer2<PerformanceProvider, FavoriteArtistsProvider>(
      builder: (context, performanceProvider, favoriteProvider, child) {
        if (performanceProvider.isLoading) {
          return Container(
            color: Colors.black,
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Loading performances...',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (performanceProvider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, color: Colors.red, size: 64),
                const SizedBox(height: 16),
                Text(
                  'Error loading schedule',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  performanceProvider.error!,
                  style: TextStyle(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadScheduleData,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final filteredPerformances = _getFilteredPerformances(
          performanceProvider.performances,
          favoriteProvider,
        );

        if (filteredPerformances.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.event_busy, color: Colors.grey, size: 64),
                const SizedBox(height: 16),
                Text(
                  'No performances found',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  _showFavoritesOnly 
                      ? 'No favorite artists performing today'
                      : 'No performances scheduled for this day',
                  style: TextStyle(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
                if (_showFavoritesOnly || _selectedStages.length < _allStages.length) ...[
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: _clearFilters,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                    ),
                    child: const Text('Clear Filters'),
                  ),
                ],
              ],
            ),
          );
        }

        return _isTimelineView
            ? ScheduleTimelineView(
                performances: filteredPerformances,
                selectedDate: _selectedDate,
                stages: _selectedStages,
              )
            : ScheduleListView(
                performances: filteredPerformances,
                selectedDate: _selectedDate,
              );
      },
    );
  }

  List<Performance> _getFilteredPerformances(List<Performance> allPerformances, FavoriteArtistsProvider favoriteProvider) {
    return allPerformances.where((performance) {
      // Filter by date
      if (!_isSameDay(performance.startTime, _selectedDate)) {
        return false;
      }

      // Filter by favorites
      if (_showFavoritesOnly) {
        if (!favoriteProvider.isFavorite(performance.artist.id)) {
          return false;
        }
      }

      // Filter by stages
      if (performance.stage != null && _selectedStages.isNotEmpty) {
        if (!_selectedStages.any((stage) => stage.id == performance.stage!.id)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  String _getDayTitle() {
    final index = _festivalDays.indexWhere((day) => _isSameDay(day, _selectedDate));
    if (index == 0) return 'The Gathering';
    if (index > 0) return 'Day ${index}';
    return _getDayName(_selectedDate);
  }

  String _getDropdownDayTitle(DateTime date) {
    final index = _festivalDays.indexWhere((day) => _isSameDay(day, date));
    
    if (_festivalDays.length <= 5) {
      // Traditional festival format
      if (index == 0) return 'The Gathering - ${_getDayName(date)}';
      if (index > 0) return 'Day $index - ${_getDayName(date)}';
    }
    
    // For longer festivals, just show the day name and date
    return '${_getDayName(date)} - ${_getDateDisplay(date)}';
  }

  String _getDateDisplay(DateTime date) {
    return '${date.month}/${date.day}';
  }

  String _getDayName(DateTime date) {
    const weekDays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return weekDays[date.weekday - 1];
  }

  void _showFilterDialog() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => ScheduleFilterDialog(
        showFavoritesOnly: _showFavoritesOnly,
        selectedStages: _selectedStages,
        allStages: _allStages,
      ),
    );

    if (result != null) {
      setState(() {
        _showFavoritesOnly = result['showFavoritesOnly'] ?? false;
        _selectedStages = result['selectedStages'] ?? [];
      });
    }
  }

  void _clearFilters() {
    setState(() {
      _showFavoritesOnly = false;
      _selectedStages = List.from(_allStages);
    });
  }

  Future<void> _onDateSelected(DateTime newDate) async {
    setState(() {
      _selectedDate = newDate;
    });
    
    // Load performances for the new date
    final performanceProvider = context.read<PerformanceProvider>();
    await performanceProvider.loadPerformancesByDate(_selectedDate);
    
    // Keep all stages persistent - don't update them based on performances
    // The stages should remain the same regardless of the selected date
  }
}
