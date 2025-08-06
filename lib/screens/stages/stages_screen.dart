import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/stage.dart';
import '../../models/festival.dart';
import '../../providers/stage_provider.dart';
import 'stage_detail_screen.dart';

class StagesScreen extends StatefulWidget {
  final Festival? festival;

  const StagesScreen({
    super.key,
    this.festival,
  });

  @override
  State<StagesScreen> createState() => _StagesScreenState();
}

class _StagesScreenState extends State<StagesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.festival != null) {
        context.read<StageProvider>().loadFestivalStages(widget.festival!.id);
      } else {
        context.read<StageProvider>().loadStages();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.festival != null 
            ? '${widget.festival!.name} Stages' 
            : 'All Stages'),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer<StageProvider>(
        builder: (context, stageProvider, child) {
          if (stageProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (stageProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading stages',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    stageProvider.error!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      if (widget.festival != null) {
                        stageProvider.loadFestivalStages(widget.festival!.id);
                      } else {
                        stageProvider.loadStages();
                      }
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final stages = widget.festival != null 
              ? stageProvider.festivalStages 
              : stageProvider.stages;

          if (stages.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.place_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No stages found',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    widget.festival != null 
                        ? 'This festival has no stages configured yet'
                        : 'No stages available',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              if (widget.festival != null) {
                await stageProvider.loadFestivalStages(widget.festival!.id);
              } else {
                await stageProvider.loadStages();
              }
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: stages.length,
              itemBuilder: (context, index) {
                final stage = stages[index];
                return _buildStageCard(context, stage);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildStageCard(BuildContext context, Stage stage) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => StageDetailScreen(stage: stage),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stage Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.place,
                      color: theme.primaryColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stage.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (stage.description != null && stage.description!.isNotEmpty)
                          Text(
                            stage.description!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.grey[400],
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Stage Details
              Row(
                children: [
                  Expanded(
                    child: _buildDetailItem(
                      context,
                      Icons.location_on,
                      'Location',
                      stage.location,
                    ),
                  ),
                  if (stage.capacity != null) ...[
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildDetailItem(
                        context,
                        Icons.people,
                        'Capacity',
                        '${stage.capacity} people',
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 12),

              // Quick Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => StageDetailScreen(stage: stage),
                          ),
                        );
                      },
                      icon: const Icon(Icons.schedule, size: 16),
                      label: const Text('View Schedule'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(BuildContext context, IconData icon, String label, String value) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: Colors.grey[600],
        ),
        const SizedBox(width: 8),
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
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
