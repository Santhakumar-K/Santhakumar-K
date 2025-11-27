import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../navigation/app_router.dart';
import '../theme/app_colors.dart';
import '../widgets/lablink_logo.dart';
import '../widgets/toast/lablink_toast.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  bool _syncing = true;
  bool _drawerOpen = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1600)).then((_) {
      if (mounted) {
        setState(() => _syncing = false);
      }
    });
  }


  void _openExperiments() {
    Navigator.of(context).pushNamed(AppRouter.experiments);
  }

  void _showCreateSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Icon(Icons.auto_fix_high, color: AppColors.teal),
                  SizedBox(width: 12),
                  Text(
                    'New experiment',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text('Set up instrument orchestration with a polished modal animation.'),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  LabLinkToast.show(context, message: 'Template saved', success: true);
                },
                child: const Text('Use template'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _LabDrawer(onNavigate: _openExperiments),
      onDrawerChanged: (open) => setState(() => _drawerOpen = open),
      appBar: AppBar(
        title: AnimatedOpacity(
          opacity: _drawerOpen ? 0.5 : 1,
          duration: const Duration(milliseconds: 300),
          child: const Text('Mission Control'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => LabLinkToast.show(
              context,
              message: 'All systems nominal',
              success: true,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        onPressed: _showCreateSheet,
        label: Row(
          children: const [
            Icon(Icons.add),
            SizedBox(width: 8),
            Text('Protocol'),
          ],
        ),
      ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        padding: const EdgeInsets.all(24),
        child: ListView(
          children: [
            _header(context),
            const SizedBox(height: 24),
            _statusCard(),
            const SizedBox(height: 24),
            _insightGrid(),
            const SizedBox(height: 24),
            _activityTimeline(),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        const CircleAvatar(
          radius: 32,
          backgroundColor: AppColors.teal,
          child: Icon(Icons.science, color: Colors.white),
        )
            .animate()
            .scale(duration: 400.ms)
            .fadeIn(duration: 400.ms, curve: Curves.easeOutCubic),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back, Dr. Park',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              Row(
                children: const [
                  Icon(Icons.cloud_done, size: 16, color: AppColors.green),
                  SizedBox(width: 6),
                  Text('Supabase sync secured'),
                ],
              ),
            ],
          ),
        ),
        Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ],
    );
  }

  Widget _statusCard() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, AppColors.teal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 30,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Live instrumentation overview',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: _syncing
                ? Row(
                    key: const ValueKey('syncing'),
                    children: const [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          strokeWidth: 3,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Syncing telemetry...',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  )
                : Row(
                    key: const ValueKey('synced'),
                    children: const [
                      Icon(Icons.check_circle, color: AppColors.green),
                      SizedBox(width: 8),
                      Text(
                        'All devices secure',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: _openExperiments,
            icon: const Icon(Icons.timeline),
            label: const Text('View experiment queue'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _insightGrid() {
    final cards = [
      _InsightCard(
        title: 'Culture incubators',
        value: '08',
        subtitle: 'Stable for 12h',
        color: AppColors.teal,
      ),
      _InsightCard(
        title: 'Sequencing runs',
        value: '03',
        subtitle: 'Finishing soon',
        color: AppColors.navy,
      ),
      _InsightCard(
        title: 'Alerts',
        value: '01',
        subtitle: 'Review logs',
        color: AppColors.green,
      ),
    ];

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: cards,
    );
  }

  Widget _activityTimeline() {
    final events = [
      ('09:14', 'Thermal cycler ramped to 96°C'),
      ('09:28', 'Spectrometer baseline captured'),
      ('09:45', 'Reagent drone en route'),
    ];

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.timeline, color: AppColors.teal),
                SizedBox(width: 8),
                Text(
                  'Activity timeline',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...events.map((event) {
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: AppColors.teal.withOpacity(0.15),
                  child: Text(event.$1),
                ),
                title: Text(event.$2),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  final String title;
  final String value;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      width: 170,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          Text(subtitle, style: TextStyle(color: color.withOpacity(0.8))),
        ],
      ),
    );
  }
}

class _LabDrawer extends StatelessWidget {
  const _LabDrawer({required this.onNavigate});

  final VoidCallback onNavigate;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            const LabLinkLogo(size: 120),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Dashboard'),
              onTap: () => Navigator.of(context).pop(),
            ),
            ListTile(
              leading: const Icon(Icons.list_alt),
              title: const Text('Experiments'),
              onTap: () {
                Navigator.of(context).pop();
                onNavigate();
              },
            ),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sign out'),
              onTap: () => Navigator.of(context)
                  .pushNamedAndRemoveUntil(AppRouter.auth, (_) => false),
            ),
          ],
        ),
      ),
    );
  }
}
