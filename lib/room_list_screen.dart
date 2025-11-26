import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'queue_provider.dart';
import 'waiting_room_screen.dart';

class RoomListScreen extends StatelessWidget {
  const RoomListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QueueProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Rooms')),
      body: provider.rooms.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: provider.rooms.length,
        itemBuilder: (context, index) {
          final room = provider.rooms[index];
          return ListTile(
            title: Text(room['name']),
            subtitle: Text('Lat: ${room['latitude']}, Lng: ${room['longitude']}'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => WaitingRoomScreen(roomId: room['id']),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
