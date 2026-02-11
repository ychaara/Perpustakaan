import 'package:flutter/material.dart';
import '../model/event.dart';
import '../services/sc_event.dart';

// halaman admin untuk mengelola data event
class KelolaEventPage extends StatefulWidget {
  const KelolaEventPage({super.key});

  @override
  State<KelolaEventPage> createState() => _KelolaEventPageState();
}

class _KelolaEventPageState extends State<KelolaEventPage> {
  final EventService eventService = EventService();
  List<Event> eventList = [];

  @override
  void initState() {
    super.initState();
    loadEvent();
  }

  void loadEvent() async {
    final data = await eventService.getAllEvent();
    setState(() => eventList = data);
  }

  void showForm({Event? event}) {
    final judulC = TextEditingController(text: event?.judul);
    final deskC = TextEditingController(text: event?.deskripsi);
    final tanggalC = TextEditingController(text: event?.tanggal);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(event == null ? 'Tambah Event' : 'Edit Event'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: judulC,
                decoration: const InputDecoration(labelText: 'Judul Event'),
              ),
              TextField(
                controller: deskC,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
              ),
              TextField(
                controller: tanggalC,
                decoration: const InputDecoration(labelText: 'Tanggal'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newEvent = Event(
                id: event?.id,
                judul: judulC.text,
                deskripsi: deskC.text,
                tanggal: tanggalC.text,
              );

              if (event == null) {
                await eventService.insertEvent(newEvent);
              } else {
                await eventService.updateEvent(newEvent);
              }

              Navigator.pop(context);
              loadEvent();
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void deleteEvent(int id) async {
    await eventService.deleteEvent(id);
    loadEvent();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Kelola Event',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Color(0xFFC10000),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showForm(),
        child: const Icon(Icons.add),
      ),
      body: eventList.isEmpty
          ? const Center(child: Text('Belum ada event'))
          : ListView.builder(
              itemCount: eventList.length,
              itemBuilder: (_, i) {
                final e = eventList[i];
                return Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  margin: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [                  
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.purple.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.event,
                            color: Color(0xFFC10000),
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e.judul,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                e.deskripsi,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.calendar_month, size: 16),
                                  const SizedBox(width: 4),
                                  Text(e.tanggal),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.blue,
                              ),
                              onPressed: () => showForm(event: e),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => deleteEvent(e.id!),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
