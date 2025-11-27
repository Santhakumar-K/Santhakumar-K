import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/app_colors.dart';
import '../widgets/loading/skeleton_list_loader.dart';
import '../widgets/toast/lablink_toast.dart';

class ExperimentListScreen extends StatefulWidget {
  const ExperimentListScreen({super.key});

  @override
  State<ExperimentListScreen> createState() => _ExperimentListScreenState();
}

class _ExperimentListScreenState extends State<ExperimentListScreen> {
  bool _loading = true;
  List<Map<String, String>> _experiments = const [];

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    _experiments = [
      {
        'title': 'CRISPR run #21',
        'status': 'In progress',
      },
      {
        'title': 'Synthetic culture harvest',
        'status': 'Queued',
      },
      {
        'title': 'Spectral scan review',
        'status': 'Review',
      },
    ];
    setState(() => _loading = false);
  }

  void _openDetail(Map<String, String> experiment) {
    LabLinkToast.show(
      context,
      message: '${experiment['title']} pinned',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Experiment queue'),
      ),
      body: RefreshIndicator(
        color: AppColors.teal,
        onRefresh: _fetch,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: _loading
              ? ListView(
                  key: const ValueKey('skeleton'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  children: const [SkeletonListLoader()],
                )
              : ListView.builder(
                  key: const ValueKey('list'),
                  padding: const EdgeInsets.all(16),
                  itemCount: _experiments.length,
                  itemBuilder: (context, index) {
                    final item = _experiments[index];
                    return _ExperimentTile(
                      key: ValueKey(item['title']),
                      title: item['title']!,
                      status: item['status']!,
                      onTap: () => _openDetail(item),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _ExperimentTile extends StatefulWidget {
  const _ExperimentTile({
    super.key,
    required this.title,
    required this.status,
    required this.onTap,
  });

  final String title;
  final String status;
  final VoidCallback onTap;

  @override
  State<_ExperimentTile> createState() => _ExperimentTileState();
}

class _ExperimentTileState extends State<_ExperimentTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      lowerBound: 0,
      upperBound: 0.04,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) {
    _controller.forward();
  }

  void _handleTapUp(TapUpDetails _) {
    _controller.reverse();
    widget.onTap();
  }

  void _handleCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleCancel,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final scale = 1 - _controller.value;
          return Transform.scale(
            scale: scale,
            child: child,
          );
        },
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          margin: const EdgeInsets.symmetric(vertical: 10),
          child: ListTile(
            contentPadding: const EdgeInsets.all(20),
            leading: CircleAvatar(
              radius: 32,
              backgroundColor: AppColors.teal.withOpacity(0.12),
              child: const Icon(Icons.biotech, color: AppColors.teal),
            ),
            title: Text(
              widget.title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(widget.status),
            trailing: const Icon(Icons.chevron_right),
          ),
        )
            .animate()
            .fadeIn(duration: 350.ms)
            .slideX(begin: 0.1, curve: Curves.easeOutCubic),
      ),
    );
  }
}
