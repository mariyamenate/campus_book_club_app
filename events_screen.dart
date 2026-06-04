import 'package:flutter/material.dart';
import '../services/events_service.dart';
import '../services/auth_service.dart';

class EventsScreen extends StatefulWidget {
  final String clubId;
  final String clubName;

  const EventsScreen({
    super.key,
    required this.clubId,
    required this.clubName,
  });

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  List<Map<String, dynamic>> _events = [];
  bool _loading = true;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final events = await EventsService.getClubEvents(widget.clubId);
    final isAdmin = await AuthService.isAdmin();
    if (mounted) {
      setState(() {
        _events = events;
        _isAdmin = isAdmin;
        _loading = false;
      });
    }
  }

  void _showCreateEvent() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    DateTime? selectedDate;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Create Event'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Event Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: ctx,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now()
                          .add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      final time = await showTimePicker(
                        context: ctx,
                        initialTime: TimeOfDay.now(),
                      );
                      if (time != null) {
                        setDialogState(() {
                          selectedDate = DateTime(
                            date.year, date.month, date.day,
                            time.hour, time.minute,
                          );
                        });
                      }
                    }
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    selectedDate == null
                        ? 'Pick Date and Time'
                        : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year} ${selectedDate!.hour}:${selectedDate!.minute.toString().padLeft(2, '0')}',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (titleCtrl.text.isEmpty || selectedDate == null) {
                  return;
                }
                await EventsService.createEvent(
                  clubId: widget.clubId,
                  title: titleCtrl.text,
                  description: descCtrl.text,
                  eventDate: selectedDate!,
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                _loadData();
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.clubName} Events'),
        centerTitle: true,
      ),
      floatingActionButton: _isAdmin
          ? FloatingActionButton(
        onPressed: _showCreateEvent,
        child: const Icon(Icons.add),
      )
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _events.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_outlined,
                size: 64, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            const Text('No events yet'),
            if (_isAdmin) ...[
              const SizedBox(height: 8),
              const Text(
                'Tap + to create an event',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _events.length,
        itemBuilder: (ctx, i) {
          final event = _events[i];
          final eventDate =
          DateTime.parse(event['event_date']);
          final isPast =
          eventDate.isBefore(DateTime.now());

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isPast
                    ? Colors.grey.shade200
                    : theme.colorScheme.primaryContainer,
                child: Icon(
                  Icons.event,
                  color: isPast
                      ? Colors.grey
                      : theme.colorScheme.primary,
                ),
              ),
              title: Text(
                event['title'],
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isPast ? Colors.grey : null,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  if (event['description'] != null)
                    Text(event['description']),
                  const SizedBox(height: 4),
                  Row(children: [
                    Icon(
                      Icons.calendar_today,
                      size: 12,
                      color: isPast
                          ? Colors.grey
                          : theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${eventDate.day}/${eventDate.month}/${eventDate.year} at ${eventDate.hour}:${eventDate.minute.toString().padLeft(2, '0')}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isPast
                            ? Colors.grey
                            : theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding:
                      const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isPast
                            ? Colors.grey.shade200
                            : Colors.green.shade100,
                        borderRadius:
                        BorderRadius.circular(4),
                      ),
                      child: Text(
                        isPast ? 'Past' : 'Upcoming',
                        style: TextStyle(
                          fontSize: 10,
                          color: isPast
                              ? Colors.grey
                              : Colors.green.shade700,
                        ),
                      ),
                    ),
                  ]),
                ],
              ),
              trailing: _isAdmin
                  ? IconButton(
                icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red),
                onPressed: () async {
                  await EventsService.deleteEvent(
                      event['id']);
                  _loadData();
                },
              )
                  : null,
            ),
          );
        },
      ),
    );
  }
}