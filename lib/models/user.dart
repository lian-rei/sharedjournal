class UserModel {
  final String id;
  final String partnerCode;
  String? partnerId;

  UserModel({
    required this.id,
    required this.partnerCode,
    this.partnerId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'partnerCode': partnerCode,
        'partnerId': partnerId,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] ?? '',
        partnerCode: json['partnerCode'] ?? '',
        partnerId: json['partnerId'],
      );

  UserModel copyWith({
    String? id,
    String? partnerCode,
    String? partnerId,
  }) {
    return UserModel(
      id: id ?? this.id,
      partnerCode: partnerCode ?? this.partnerCode,
      partnerId: partnerId ?? this.partnerId,
    );
  }
}