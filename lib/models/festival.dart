import 'stage.dart';
import 'artist.dart';

class Festival {
  final int id;
  final String name;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final String location;
  final String? image;
  final List<Stage> stages;
  final List<Artist> artists;

  Festival({
    required this.id,
    required this.name,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.location,
    this.image,
    this.stages = const [],
    this.artists = const [],
  });

  factory Festival.fromJson(Map<String, dynamic> json) => Festival(
        id: json['id'],
        name: json['name'],
        description: json['description'],
        startDate: DateTime.parse(json['start_date']),
        endDate: DateTime.parse(json['end_date']),
        location: json['location'],
        image: json['image'],
        stages: json['stages'] != null
            ? (json['stages'] as List)
                .map((stage) => Stage.fromJson(stage))
                .toList()
            : [],
        artists: json['artists'] != null
            ? (json['artists'] as List)
                .map((artist) => Artist.fromJson(artist))
                .toList()
            : [],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'location': location,
        'image': image,
        'stages': stages.map((stage) => stage.toJson()).toList(),
        'artists': artists.map((artist) => artist.toJson()).toList(),
      };
}
