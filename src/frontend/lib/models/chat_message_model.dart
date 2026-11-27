class ChatMessageModel {
  final String text;
  final bool isUser;
  final String? intent;
  final String? statusRespon;
  final String waktu;

  ChatMessageModel({
    required this.text,
    required this.isUser,
    this.intent,
    this.statusRespon,
    required this.waktu,
  });
}