class HadithModel {

  int id;
  String title;
  String content;
  String reference;

  HadithModel({
    required this.id,
    required this.title,
    required this.content,
    required this.reference,
  });

  factory HadithModel.fromJson(Map<String, dynamic> json) {
    return HadithModel(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      reference: json['reference'],
    );
  }
}