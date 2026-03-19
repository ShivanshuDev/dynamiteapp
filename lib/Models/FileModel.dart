class FileModel {
  final String name;
  final String path;
  final String type;

  FileModel({required this.name, required this.path, required this.type});

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'path': path,
      'type': type,
    };
  }

  static FileModel fromJson(Map<String, dynamic> json) {
    return FileModel(
      name: json['name'],
      path: json['path'],
      type: json['type'],
    );
  }
}
