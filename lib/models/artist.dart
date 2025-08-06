class Artist {
  final int id;
  final String name;
  final String bio;
  final String? image;
  final String genre;
  final Map<String, String>? socialLinks;
  final String? website;
  final bool isFavorite;

  Artist({
    required this.id,
    required this.name,
    required this.bio,
    this.image,
    required this.genre,
    this.socialLinks,
    this.website,
    this.isFavorite = false,
  });

  factory Artist.fromJson(Map<String, dynamic> json) => Artist(
        id: json['id'],
        name: json['name'],
        bio: json['bio'],
        image: json['image'],
        genre: json['genre'],
        socialLinks: json['social_links'] != null && json['social_links'] is Map
            ? Map<String, String>.from(json['social_links'])
            : null,
        website: json['website'],
        isFavorite: json['is_favorite'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'bio': bio,
        'image': image,
        'genre': genre,
        'social_links': socialLinks,
        'website': website,
        'is_favorite': isFavorite,
      };

  Artist copyWith({
    int? id,
    String? name,
    String? bio,
    String? image,
    String? genre,
    Map<String, String>? socialLinks,
    String? website,
    bool? isFavorite,
  }) =>
      Artist(
        id: id ?? this.id,
        name: name ?? this.name,
        bio: bio ?? this.bio,
        image: image ?? this.image,
        genre: genre ?? this.genre,
        socialLinks: socialLinks ?? this.socialLinks,
        website: website ?? this.website,
        isFavorite: isFavorite ?? this.isFavorite,
      );
}
