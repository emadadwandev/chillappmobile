import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/performance.dart';
import '../../../models/stage.dart';
import '../../../providers/favorite_artists_provider.dart';
import '../../artists/artist_detail_screen.dart';

class ScheduleTimelineView extends StatefulWidget {
  final List<Performance> performances;
  final DateTime selectedDate;
  final List<Stage> stages;

  const ScheduleTimelineView({
    super.key,
    required this.performances,
    required this.selectedDate,
    required this.stages,
  });

  @override
  State<ScheduleTimelineView> createState() => _ScheduleTimelineViewState();
}

class _ScheduleTimelineViewState extends State<ScheduleTimelineView> {
  ScrollController? _headerHorizontalController;
  ScrollController? _gridHorizontalController;
  ScrollController? _verticalController;
  bool _isUpdatingScroll = false;
  
  // Time configuration
  static const int startHour = 12; // 12:00 PM
  static const int endHour = 26; // 2:00 AM next day (26 = 2 AM)
  static const int timeSlotMinutes = 30;
  
  // Responsive dimensions based on screen size
  double get timeSlotHeight {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 768) return 60.0; // Tablet/Desktop
    return 50.0; // Mobile
  }
  
  double get stageColumnWidth {
    final screenWidth = MediaQuery.of(context).size.width;
    
    // Make columns wider for better horizontal scrolling experience
    if (screenWidth > 768) {
      // Tablet/Desktop - generous width for better readability
      return 220.0;
    } else {
      // Mobile - wider columns that require horizontal scrolling
      return 180.0;
    }
  }
  
  static const double timeColumnWidth = 60.0;

  @override
  void initState() {
    super.initState();
    _headerHorizontalController = ScrollController();
    _gridHorizontalController = ScrollController();
    _verticalController = ScrollController();
    
    // Synchronize header and grid scrolling
    _headerHorizontalController?.addListener(() {
      if (!_isUpdatingScroll && _gridHorizontalController?.hasClients == true) {
        _isUpdatingScroll = true;
        _gridHorizontalController?.jumpTo(_headerHorizontalController?.offset ?? 0.0);
        _isUpdatingScroll = false;
      }
    });
    
    _gridHorizontalController?.addListener(() {
      if (!_isUpdatingScroll && _headerHorizontalController?.hasClients == true) {
        _isUpdatingScroll = true;
        _headerHorizontalController?.jumpTo(_gridHorizontalController?.offset ?? 0.0);
        _isUpdatingScroll = false;
      }
    });
  }

  @override
  void dispose() {
    _headerHorizontalController?.dispose();
    _gridHorizontalController?.dispose();
    _verticalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('=== TIMELINE VIEW DEBUG ===');
    debugPrint('Total performances: ${widget.performances.length}');
    debugPrint('Total stages: ${widget.stages.length}');
    debugPrint('Selected date: ${widget.selectedDate}');
    
    for (final performance in widget.performances) {
      debugPrint('Performance: ${performance.artist.name} at ${performance.stage?.name} from ${performance.startTime} (local: ${performance.startTime.toLocal()}) to ${performance.endTime} (local: ${performance.endTime.toLocal()})');
    }
    
    for (final stage in widget.stages) {
      debugPrint('Stage: ${stage.name} (ID: ${stage.id})');
    }
    
    if (widget.stages.isEmpty) {
      return const Center(
        child: Text(
          'No stages available',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Container(
            color: Colors.black,
            height: constraints.maxHeight,
            child: Column(
              children: [
                _buildTimelineHeader(),
                // Horizontal scroll hint
                Container(
                  height: 2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.blue.shade700.withOpacity(0.3),
                        Colors.blue.shade700.withOpacity(0.6),
                        Colors.blue.shade700.withOpacity(0.3),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: _buildTimelineGrid(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimelineHeader() {
    // Return a placeholder if controllers aren't initialized yet
    if (_headerHorizontalController == null) {
      return Container(
        height: 52,
        color: Colors.grey.shade900,
        child: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
            strokeWidth: 2,
          ),
        ),
      );
    }
    
    return Container(
      height: 52,
      color: Colors.grey.shade900,
      child: Row(
        children: [
          // Time column header
          Container(
            width: timeColumnWidth,
            padding: const EdgeInsets.all(8),
            child: const Text(
              'Time',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // Stage headers with synchronized horizontal scrolling
          Expanded(
            child: SingleChildScrollView(
              controller: _headerHorizontalController!,
              scrollDirection: Axis.horizontal,
              child: Row(
                children: widget.stages.map((stage) => _buildStageHeader(stage)).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStageHeader(Stage stage) {
    return Container(
      width: stageColumnWidth,
      height: 52, // Explicit height to match header container
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.grey.shade800,
            Colors.grey.shade900,
          ],
        ),
        border: Border(
          left: BorderSide(color: Colors.grey.shade600, width: 1),
          bottom: BorderSide(color: Colors.grey.shade600, width: 1),
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Stage name only - simplified to prevent overflow
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.blue.shade700.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  stage.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    height: 1.1,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            // Location text - smaller and with strict constraints
            if (stage.location.isNotEmpty) ...[
              const SizedBox(height: 2),
              Flexible(
                child: Text(
                  stage.location,
                  style: TextStyle(
                    color: Colors.grey.shade300,
                    fontSize: 9,
                    height: 1.0,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineGrid() {
    final timeSlots = _generateTimeSlots();
    
    // Return a placeholder if controllers aren't initialized yet
    if (_gridHorizontalController == null || _verticalController == null) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
          strokeWidth: 2,
        ),
      );
    }
    
    return SingleChildScrollView(
      controller: _verticalController!,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Time column
          Column(
            children: timeSlots.map((time) => _buildTimeSlot(time)).toList(),
          ),
          // Stage columns with enhanced horizontal scrolling
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                // This prevents the scroll notification from bubbling up
                // and potentially causing conflicts with the header scrolling
                return true;
              },
              child: SingleChildScrollView(
                controller: _gridHorizontalController!,
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: widget.stages.map((stage) => _buildStageColumn(stage, timeSlots)).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlot(DateTime time) {
    return Container(
      width: timeColumnWidth,
      height: timeSlotHeight,
      decoration: BoxDecoration(
        color: Colors.grey.shade900,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade700, width: 0.5),
        ),
      ),
      padding: const EdgeInsets.all(4),
      child: Center(
        child: Text(
          _formatTime(time),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildStageColumn(Stage stage, List<DateTime> timeSlots) {
    return Container(
      width: stageColumnWidth,
      child: Column(
        children: timeSlots.map((time) => _buildPerformanceSlot(stage, time)).toList(),
      ),
    );
  }

  Widget _buildPerformanceSlot(Stage stage, DateTime slotTime) {
    final performance = _getPerformanceAtTime(stage, slotTime);
    
    return SizedBox(
      width: stageColumnWidth,
      height: timeSlotHeight,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          border: Border(
            left: BorderSide(color: Colors.grey.shade700, width: 0.5),
            bottom: BorderSide(color: Colors.grey.shade700, width: 0.5),
          ),
        ),
        child: performance != null && _isPerformanceStart(performance, slotTime)
            ? _buildPerformanceCard(performance)
            : (performance != null 
                ? _buildPerformanceContinuation(performance)
                : null),
      ),
    );
  }

  bool _isPerformanceStart(Performance performance, DateTime slotTime) {
    // Convert to local time for comparison
    final localStartTime = performance.startTime.toLocal();
    
    // Only show the performance card at its start time to avoid duplicates
    return localStartTime.hour == slotTime.hour &&
           localStartTime.minute == slotTime.minute;
  }

  Widget _buildPerformanceCard(Performance performance) {
    return Consumer<FavoriteArtistsProvider>(
      builder: (context, favoriteProvider, child) {
        final isFavorite = favoriteProvider.isFavorite(performance.artist.id);
        final duration = performance.endTime.difference(performance.startTime);
        final durationSlots = (duration.inMinutes / timeSlotMinutes).ceil().clamp(1, 6);
        // Use strict height constraint to prevent overflow
        final actualHeight = (timeSlotHeight - 12).clamp(15.0, timeSlotHeight - 12);
        
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _navigateToArtistDetail(performance),
            borderRadius: BorderRadius.circular(4),
            splashColor: Colors.white.withOpacity(0.1),
            highlightColor: Colors.white.withOpacity(0.05),
            child: Container(
              height: actualHeight,
              width: stageColumnWidth - 8,
              margin: const EdgeInsets.all(4),
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
              decoration: BoxDecoration(
                color: _getPerformanceColor(performance),
                borderRadius: BorderRadius.circular(3),
                border: Border.all(
                  color: isFavorite ? Colors.red : Colors.transparent,
                  width: isFavorite ? 1 : 0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 1,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // Artist Image (only for longer performances)
                  if (durationSlots > 2) ...[
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade800,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: performance.artist.image != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: Image.network(
                                performance.artist.image!,
                                width: 10,
                                height: 10,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Icon(
                                    Icons.person,
                                    color: Colors.grey.shade400,
                                    size: 5,
                                  );
                                },
                              ),
                            )
                          : Icon(
                              Icons.person,
                              color: Colors.grey.shade400,
                              size: 5,
                            ),
                    ),
                    const SizedBox(width: 2),
                  ],
                  // Artist Name - single line only
                  Expanded(
                    child: Text(
                      performance.artist.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 8,
                        height: 1.0,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Favorite Icon
                  if (isFavorite) ...[
                    const SizedBox(width: 1),
                    const Icon(
                      Icons.favorite,
                      color: Colors.red,
                      size: 5,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPerformanceContinuation(Performance performance) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      height: timeSlotHeight - 8, // Ensure it fits within the slot with more margin
      decoration: BoxDecoration(
        color: _getPerformanceColor(performance).withOpacity(0.15),
        border: Border(
          left: BorderSide(
            color: _getPerformanceColor(performance),
            width: 1,
          ),
          right: BorderSide(
            color: _getPerformanceColor(performance),
            width: 1,
          ),
        ),
      ),
    );
  }

  List<DateTime> _generateTimeSlots() {
    final slots = <DateTime>[];
    final startTime = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
      startHour,
      0,
    );

    for (int i = 0; i < (endHour - startHour) * (60 ~/ timeSlotMinutes); i++) {
      final slotTime = startTime.add(Duration(minutes: i * timeSlotMinutes));
      slots.add(slotTime);
    }

    return slots;
  }

  Performance? _getPerformanceAtTime(Stage stage, DateTime slotTime) {
    for (final performance in widget.performances) {
      if (performance.stage?.id == stage.id) {
        // Convert performance times to local time for comparison
        final startTime = performance.startTime.toLocal();
        final endTime = performance.endTime.toLocal();
        
        // Check if this time slot is within the performance duration
        if (slotTime.isAtSameMomentAs(startTime) || 
            (slotTime.isAfter(startTime) && slotTime.isBefore(endTime))) {
          return performance;
        }
      }
    }
    return null;
  }

  Color _getPerformanceColor(Performance performance) {
    // You can customize colors based on genre, importance, etc.
    final colors = [
      Colors.purple.shade600,
      Colors.blue.shade600,
      Colors.green.shade600,
      Colors.orange.shade600,
      Colors.teal.shade600,
      Colors.indigo.shade600,
    ];
    
    // Use artist name hash to get consistent color
    final colorIndex = performance.artist.name.hashCode.abs() % colors.length;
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
}
