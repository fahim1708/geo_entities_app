class Entity {
  final int id;
  String title;
  double lat;
  double lon;
  String image; // path returned by API like "images/image2.jpg"

  Entity(
      {required this.id,
      required this.title,
      required this.lat,
      required this.lon,
      required this.image});

  factory Entity.fromJson(Map<String, dynamic> json) {
    return Entity(
      id: int.parse(json['id'].toString()),
      title: json['title'] ?? '',
      lat: double.tryParse(json['lat'].toString()) ?? 0.0,
      lon: double.tryParse(json['lon'].toString()) ?? 0.0,
      image: json['image'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'lat': lat,
      'lon': lon,
      'image': image,
    };
  }
}
