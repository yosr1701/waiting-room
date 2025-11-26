import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ClientHistoryScreen extends StatelessWidget {
  final String roomId;
  const ClientHistoryScreen({super.key, required this.roomId});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: FutureBuilder<List<dynamic>>(
        future: supabase.from('clients_history').select().eq('waiting_room_id', roomId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final clients = snapshot.data!;
          if (clients.isEmpty) return const Center(child: Text('No history'));

          return ListView.builder(
            itemCount: clients.length,
            itemBuilder: (context, index) {
              final c = clients[index] as Map<String, dynamic>;
              return ListTile(
                title: Text(c['name']),
                subtitle: Text(c['note'] ?? ''),
                trailing: Text(c['created_at']),
              );
            },
          );
        },
      ),
    );
  }
}
