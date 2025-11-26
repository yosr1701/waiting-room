import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'geolocation_service.dart';
import 'location_utils.dart';

class QueueProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  final GeolocationService _geoService = GeolocationService();

  List<Map<String, dynamic>> _rooms = [];
  List<Map<String, dynamic>> get rooms => _rooms;

  Stream<List<Map<String, dynamic>>>? _roomStream;

  QueueProvider() {
    fetchWaitingRooms();
  }

  Future<void> fetchWaitingRooms() async {
    final response = await _supabase.from('waiting_rooms').select();
    _rooms = List<Map<String, dynamic>>.from(response);
    notifyListeners();
  }

  Future<String?> _findNearestRoom(double lat, double lng) async {
    if (_rooms.isEmpty) await fetchWaitingRooms();
    double minDistance = double.infinity;
    String? nearestRoomId;
    for (var room in _rooms) {
      final roomLat = room['latitude'] as double;
      final roomLng = room['longitude'] as double;
      final distance = calculateDistance(lat, lng, roomLat, roomLng);
      if (distance < minDistance) {
        minDistance = distance;
        nearestRoomId = room['id'] as String;
      }
    }
    return nearestRoomId;
  }

  Future<void> addClient(String name, {String? note}) async {
    final pos = await _geoService.getCurrentPosition();
    final lat = pos?.latitude ?? 0.0;
    final lng = pos?.longitude ?? 0.0;

    final roomId = await _findNearestRoom(lat, lng);
    if (roomId == null) return;

    await _supabase.from('clients').insert({
      'name': name,
      'note': note,
      'lat': lat,
      'lng': lng,
      'waiting_room_id': roomId,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Stream<List<Map<String, dynamic>>> subscribeToRoom(String roomId) {
    _roomStream = _supabase
        .from('clients:waiting_room_id=eq.$roomId')
        .stream(primaryKey: ['id'])
        .map((event) => List<Map<String, dynamic>>.from(event));

    return _roomStream!;
  }

  Future<void> serveClient(String clientId) async {
    final clientData = await _supabase
        .from('clients')
        .select()
        .eq('id', clientId)
        .maybeSingle();

    if (clientData != null) {
      await _supabase.from('clients_history').insert(clientData);
      await _supabase.from('clients').delete().eq('id', clientId);
    }
  }
}
