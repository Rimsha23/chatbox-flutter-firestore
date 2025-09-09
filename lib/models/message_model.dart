// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class MessageModel {
  String? messageId;
  String? senderId;
  String? receiverId;
  String? text;
  String? messageType;
  DateTime? timestamp;
  bool? isRead;
  int? duration;
  double? latitude;
  double? longitude;
  String? address;
  MessageModel({
    this.messageId,
    this.senderId,
    this.receiverId,
    this.text,
    this.messageType,
    this.timestamp,
    this.isRead,
    this.duration,
    this.latitude,
    this.longitude,
    this.address,
  });

  MessageModel copyWith({
    String? messageId,
    String? senderId,
    String? receiverId,
    String? text,
    String? messageType,
    DateTime? timestamp,
    bool? isRead,
    int? duration,
    double? latitude,
    double? longitude,
    String? address,
  }) {
    return MessageModel(
      messageId: messageId ?? this.messageId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      text: text ?? this.text,
      messageType: messageType ?? this.messageType,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      duration: duration ?? this.duration,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'messageId': messageId,
      'senderId': senderId,
      'receiverId': receiverId,
      'text': text,
      'messageType': messageType,
      'timestamp': timestamp?.millisecondsSinceEpoch,
      'isRead': isRead,
      'duration': duration,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
    };
  }

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      messageId: map['messageId'] != null ? map['messageId'] as String : null,
      senderId: map['senderId'] != null ? map['senderId'] as String : null,
      receiverId:
          map['receiverId'] != null ? map['receiverId'] as String : null,
      text: map['text'] != null ? map['text'] as String : null,
      messageType:
          map['messageType'] != null ? map['messageType'] as String : null,
      timestamp:
          map['timestamp'] != null
              ? DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int)
              : null,
      isRead: map['isRead'] != null ? map['isRead'] as bool : null,
      duration: map['duration'] != null ? map['duration'] as int : null,
      latitude: map['latitude'] != null ? map['latitude'] as double : null,
      longitude: map['longitude'] != null ? map['longitude'] as double : null,
      address: map['address'] != null ? map['address'] as String : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory MessageModel.fromJson(String source) =>
      MessageModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'MessageModel(messageId: $messageId, senderId: $senderId, receiverId: $receiverId, text: $text, messageType: $messageType, timestamp: $timestamp, isRead: $isRead, duration: $duration, latitude: $latitude, longitude: $longitude, address: $address)';
  }

  @override
  bool operator ==(covariant MessageModel other) {
    if (identical(this, other)) return true;

    return other.messageId == messageId &&
        other.senderId == senderId &&
        other.receiverId == receiverId &&
        other.text == text &&
        other.messageType == messageType &&
        other.timestamp == timestamp &&
        other.isRead == isRead &&
        other.duration == duration &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.address == address;
  }

  @override
  int get hashCode {
    return messageId.hashCode ^
        senderId.hashCode ^
        receiverId.hashCode ^
        text.hashCode ^
        messageType.hashCode ^
        timestamp.hashCode ^
        isRead.hashCode ^
        duration.hashCode ^
        latitude.hashCode ^
        longitude.hashCode ^
        address.hashCode;
  }
}
