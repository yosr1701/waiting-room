import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'queue_provider.dart';
import 'client_history_screen.dart';

class WaitingRoomScreen extends StatelessWidget {
  final String roomId;
  const WaitingRoomScreen({super.key, required this.roomId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QueueProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Waiting Room'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ClientHistoryScreen(roomId: roomId),
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: provider.subscribeToRoom(roomId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final clients = snapshot.data!;
          if (clients.isEmpty) return const Center(child: Text('No clients'));

          return ListView.builder(
            itemCount: clients.length,
            itemBuilder: (context, index) {
              final c = clients[index];
              return ListTile(
                title: Text(c['name']),
                subtitle: Text(c['note'] ?? ''),
                trailing: IconButton(
                  icon: const Icon(Icons.check, color: Colors.green),
                  onPressed: () => provider.serveClient(c['id']),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.person_add),
        onPressed: () {
          final nameController = TextEditingController();
          final noteController = TextEditingController();
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Add Client'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameController, decoration: const InputDecoration(hintText: 'Name')),
                  TextField(controller: noteController, decoration: const InputDecoration(hintText: 'Note/Comment')),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () {
                    provider.addClient(nameController.text, note: noteController.text);
                    Navigator.pop(context);
                  },
                  child: const Text('Add'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
