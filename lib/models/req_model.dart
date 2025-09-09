// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class ReqModel {
  String? senderName;
  String? senderId;
  String? reciverId;
  String? reciverName;
  String? reqId;
  ReqModel({
    this.senderName,
    this.senderId,
    this.reciverId,
    this.reciverName,
    this.reqId,
  });

  ReqModel copyWith({
    String? senderName,
    String? senderId,
    String? reciverId,
    String? reciverName,
    String? reqId,
  }) {
    return ReqModel(
      senderName: senderName ?? this.senderName,
      senderId: senderId ?? this.senderId,
      reciverId: reciverId ?? this.reciverId,
      reciverName: reciverName ?? this.reciverName,
      reqId: reqId ?? this.reqId,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'senderName': senderName,
      'senderId': senderId,
      'reciverId': reciverId,
      'reciverName': reciverName,
      'reqId': reqId,
    };
  }

  factory ReqModel.fromMap(Map<String, dynamic> map) {
    return ReqModel(
      senderName:
          map['senderName'] != null ? map['senderName'] as String : null,
      senderId: map['senderId'] != null ? map['senderId'] as String : null,
      reciverId: map['reciverId'] != null ? map['reciverId'] as String : null,
      reciverName:
          map['reciverName'] != null ? map['reciverName'] as String : null,
      reqId: map['reqId'] != null ? map['reqId'] as String : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory ReqModel.fromJson(String source) =>
      ReqModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'ReqModel(senderName: $senderName, senderId: $senderId, reciverId: $reciverId, reciverName: $reciverName, reqId: $reqId)';
  }

  @override
  bool operator ==(covariant ReqModel other) {
    if (identical(this, other)) return true;

    return other.senderName == senderName &&
        other.senderId == senderId &&
        other.reciverId == reciverId &&
        other.reciverName == reciverName &&
        other.reqId == reqId;
  }

  @override
  int get hashCode {
    return senderName.hashCode ^
        senderId.hashCode ^
        reciverId.hashCode ^
        reciverName.hashCode ^
        reqId.hashCode;
  }
}
