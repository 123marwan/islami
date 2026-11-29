class HadithModel {
  int id;
  String title;
  String content;
  String reference;
  String explanation;

  HadithModel({
    required this.id,
    required this.title,
    required this.content,
    required this.reference,
    this.explanation = '',
  });

  factory HadithModel.fromJson(Map<String, dynamic> json) {
    return HadithModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      title: json['title']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      reference: json['reference']?.toString() ?? '',
      explanation: json['explanation']?.toString() ?? '',
    );
  }
}
