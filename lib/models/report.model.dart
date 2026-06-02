class ReportModel {
  final int id;
  final String title;
  final String description;
  final String? image;
  final String location;
  final String status;
  final String createdAt;

  ReportModel({
    required this.id,
    required this.title,
    required this.description,
    this.image,
    required this.location,
    required this.status,
    required this.createdAt,
  });

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      id: json['id'] ?? 0,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      image: json['image']?.toString(),
      location: json['location']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }
}