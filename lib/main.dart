import 'dart:async';

import 'package:flutter/material.dart';

import 'core/config/app_environment.dart';
import 'core/supabase/supabase_client_provider.dart';
import 'features/notifications/models/notification_message.dart';
import 'features/notifications/notification_stream_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppEnvironment.ensureInitialized();
  await SupabaseClientProvider.initialize();
  runApp(const LabLinkApp());
}

class LabLinkApp extends StatelessWidget {
  const LabLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LabLink',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff0056d3)),
        useMaterial3: true,
      ),
      home: const LabLinkHomePage(),
    );
  }
}

/// Simple UI that demonstrates Supabase connectivity and notification streaming.
class LabLinkHomePage extends StatefulWidget {
  const LabLinkHomePage({super.key});

  @override
  State<LabLinkHomePage> createState() => _LabLinkHomePageState();
}

class _LabLinkHomePageState extends State<LabLinkHomePage> {
  final TextEditingController _userIdController = TextEditingController();
  final List<NotificationMessage> _messages = [];
  final NotificationStreamService _streamService = NotificationStreamService.primary();

  StreamSubscription<NotificationMessage>? _subscription;
  bool _isListening = false;

  @override
  void dispose() {
    _subscription?.cancel();
    _userIdController.dispose();
    super.dispose();
  }

  void _toggleRealtime() {
    final userId = _userIdController.text.trim();
    if (_isListening) {
      _subscription?.cancel();
      _subscription = null;
      setState(() {
        _isListening = false;
      });
      return;
    }

    if (userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a Supabase auth user ID to subscribe.')),
      );
      return;
    }

    _subscription = _streamService.listen(userId).listen((notification) {
      setState(() {
        _messages.insert(0, notification);
      });
    });

    setState(() {
      _messages.clear();
      _isListening = true;
    });
  }

  Future<void> _markAllRead() async {
    final userId = _userIdController.text.trim();
    if (userId.isEmpty) {
      return;
    }
    await SupabaseClientProvider.client
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', userId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Marked notifications as read.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('LabLink Supabase Demo'),
        actions: [
          IconButton(
            tooltip: 'Mark all read',
            onPressed: _messages.isEmpty ? null : _markAllRead,
            icon: const Icon(Icons.done_all),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Supabase Realtime Notifications'),
            const SizedBox(height: 12),
            TextField(
              controller: _userIdController,
              decoration: const InputDecoration(
                labelText: 'User UUID',
                hintText: '00000000-0000-0000-0000-000000000000',
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _toggleRealtime,
              icon: Icon(_isListening ? Icons.stop : Icons.play_arrow),
              label: Text(_isListening ? 'Stop listening' : 'Listen for notifications'),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: _messages.isEmpty
                  ? Center(
                      child: Text(
                        _isListening
                            ? 'Waiting for realtime notifications…'
                            : 'Enter a user ID and start listening to view notifications.',
                        style: theme.textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.builder(
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final notification = _messages[index];
                        return Card(
                          child: ListTile(
                            title: Text(notification.title),
                            subtitle: Text(notification.body),
                            trailing: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(notification.type),
                                const SizedBox(height: 4),
                                Text(
                                  _formatDate(notification.createdAt),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                            leading: Icon(
                              notification.isRead ? Icons.notifications : Icons.notifications_active,
                              color: notification.isRead ? theme.colorScheme.outline : theme.colorScheme.primary,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dateTime) {
    return '${dateTime.toLocal()}'.split('.').first;
  }
}
