class ClientModel {
  final int id;
  final String name;
  final int waitingRoomId;
  final String createdAt;

  ClientModel({
    required this.id,
    required this.name,
    required this.waitingRoomId,
    required this.createdAt,
  });

  factory ClientModel.fromJson(Map<String, dynamic> json) {
    return ClientModel(
      id: json['id'],
      name: json['name'],
      waitingRoomId: json['waiting_room_id'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'waiting_room_id': waitingRoomId,
    'created_at': createdAt,
  };
}
