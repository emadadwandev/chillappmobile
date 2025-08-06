import 'package:flutter/material.dart';
import '../../../models/stage.dart';

class ScheduleFilterDialog extends StatefulWidget {
  final bool showFavoritesOnly;
  final List<Stage> selectedStages;
  final List<Stage> allStages;

  const ScheduleFilterDialog({
    super.key,
    required this.showFavoritesOnly,
    required this.selectedStages,
    required this.allStages,
  });

  @override
  State<ScheduleFilterDialog> createState() => _ScheduleFilterDialogState();
}

class _ScheduleFilterDialogState extends State<ScheduleFilterDialog> {
  late bool _showFavoritesOnly;
  late List<Stage> _selectedStages;

  @override
  void initState() {
    super.initState();
    _showFavoritesOnly = widget.showFavoritesOnly;
    _selectedStages = List.from(widget.selectedStages);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.grey.shade900,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
          maxWidth: 400,
          minHeight: 300,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildFavoritesSection(),
              const SizedBox(height: 20),
              _buildStagesSection(),
              const SizedBox(height: 24),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Icon(
          Icons.tune,
          color: Colors.white,
          size: 24,
        ),
        const SizedBox(width: 8),
        const Text(
          'Filter Schedule',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.close,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildFavoritesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Favorites',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade700),
          ),
          child: SwitchListTile(
            title: const Text(
              'Show Favorites Only',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
            subtitle: Text(
              'Display only artists you\'ve marked as favorites',
              style: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 12,
              ),
            ),
            value: _showFavoritesOnly,
            onChanged: (value) {
              setState(() {
                _showFavoritesOnly = value;
              });
            },
            activeColor: Colors.red,
            activeTrackColor: Colors.red.shade200,
            inactiveThumbColor: Colors.grey.shade600,
            inactiveTrackColor: Colors.grey.shade800,
          ),
        ),
      ],
    );
  }

  Widget _buildStagesSection() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Stages',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: _selectAllStages,
                child: const Text(
                  'Select All',
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 12,
                  ),
                ),
              ),
              TextButton(
                onPressed: _clearAllStages,
                child: const Text(
                  'Clear All',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade700),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: widget.allStages.length,
                separatorBuilder: (context, index) => Divider(
                  color: Colors.grey.shade800,
                  height: 1,
                ),
                itemBuilder: (context, index) {
                  final stage = widget.allStages[index];
                  final isSelected = _selectedStages.any((s) => s.id == stage.id);
                  
                  return CheckboxListTile(
                    title: Text(
                      stage.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      stage.location,
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 12,
                      ),
                    ),
                    value: isSelected,
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          if (!_selectedStages.any((s) => s.id == stage.id)) {
                            _selectedStages.add(stage);
                          }
                        } else {
                          _selectedStages.removeWhere((s) => s.id == stage.id);
                        }
                      });
                    },
                    activeColor: Colors.blue,
                    checkColor: Colors.white,
                    side: BorderSide(
                      color: Colors.grey.shade600,
                      width: 1.5,
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _resetFilters,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.grey.shade300,
              side: BorderSide(color: Colors.grey.shade600),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: const Text('Reset'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _applyFilters,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: const Text('Apply'),
          ),
        ),
      ],
    );
  }

  void _selectAllStages() {
    setState(() {
      _selectedStages = List.from(widget.allStages);
    });
  }

  void _clearAllStages() {
    setState(() {
      _selectedStages.clear();
    });
  }

  void _resetFilters() {
    setState(() {
      _showFavoritesOnly = false;
      _selectedStages = List.from(widget.allStages);
    });
  }

  void _applyFilters() {
    Navigator.pop(context, {
      'showFavoritesOnly': _showFavoritesOnly,
      'selectedStages': _selectedStages,
    });
  }
}
