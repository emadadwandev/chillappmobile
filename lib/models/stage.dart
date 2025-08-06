class Stage {
  final int id;
  final String name;
  final String? description;
  final int? capacity;
  final String location;
  final int festivalId;

  Stage({
    required this.id,
    required this.name,
    this.description,
    this.capacity,
    required this.location,
    required this.festivalId,
  });

  factory Stage.fromJson(Map<String, dynamic> json) => Stage(
        id: json['id'],
        name: json['name'],
        description: json['description'],
        capacity: json['capacity'],
        location: json['location'],
        festivalId: json['festival_id'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'capacity': capacity,
        'location': location,
        'festival_id': festivalId,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Stage && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Stage(id: $id, name: $name, location: $location)';
}
