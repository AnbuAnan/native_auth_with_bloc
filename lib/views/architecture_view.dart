import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../main.dart';

class ArchitectureView extends StatelessWidget {
  const ArchitectureView({
    super.key,
    required this.onLock,
    required this.relockStrategy,
    required this.onRelockStrategyChanged,
  });
  final VoidCallback onLock;
  final RelockStrategy relockStrategy;
  final ValueChanged<RelockStrategy> onRelockStrategyChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'How Bloc drives this app',
            style: TextStyle(
              color: AppColors.text,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Every screen you tapped through follows the same loop.',
            style: TextStyle(color: AppColors.textDim),
          ),
          const SizedBox(height: 20),
          _flowDiagram(),
          const SizedBox(height: 28),
          const Text(
            'Feature by feature',
            style: TextStyle(
              color: AppColors.text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          _featureCard(
            icon: Icons.fingerprint,
            title: 'Auth',
            files: 'auth_bloc.dart · auth_event.dart · auth_state.dart',
            note:
                'No transformer — one auth attempt at a time is the whole point. '
                'A WidgetsBindingObserver in main.dart relocks on AppLifecycleState changes. '
                '"Instant" relocks on paused and inactive alike (call banner, notif shade, '
                'app switcher preview all count). "Grace window" only relocks after 8s of '
                'staying backgroundish, so a quick interruption does not force re-auth.',
            trailing: _relockToggle(),
          ),
          _featureCard(
            icon: Icons.article_outlined,
            title: 'Posts',
            files: 'posts_bloc.dart · posts_event.dart · posts_state.dart',
            note:
                'PostsFetched uses droppable() — ignores refetch taps while one is already in flight. '
                'PostsRefreshed uses restartable() — a new pull-to-refresh cancels the previous one.',
          ),
          _featureCard(
            icon: Icons.people_outline,
            title: 'Users',
            files: 'user_bloc.dart · user_event.dart · user_state.dart',
            note:
                'Same droppable/restartable split as Posts. The detail screen skips a second Bloc entirely — '
                'it reads UserRepository directly, since a one-shot detail fetch does not need Bloc\'s replay/rebuild machinery.',
          ),
          _featureCard(
            icon: Icons.check_box_outlined,
            title: 'Todos',
            files: 'todos_bloc.dart · todos_event.dart · todos_state.dart',
            note:
                'TodoToggle mutates the in-memory list and re-emits — no network round trip. '
                'Shows Bloc state doesn\'t have to mirror a server; it can just be the UI\'s source of truth.',
          ),
        ],
      ),
    );
  }

  Widget _flowDiagram() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _flowStep(Icons.touch_app_outlined, 'UI', 'widget.add(Event())'),
          _flowArrow(),
          _flowStep(Icons.bolt_outlined, 'Bloc', 'on<Event>(handler)'),
          _flowArrow(),
          _flowStep(Icons.dns_outlined, 'Repository', 'talks to the API'),
          _flowArrow(),
          _flowStep(Icons.stream_outlined, 'State', 'emit(newState)'),
          _flowArrow(),
          _flowStep(Icons.refresh, 'UI', 'BlocBuilder rebuilds'),
        ],
      ),
    );
  }

  Widget _flowStep(IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppColors.text,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(color: AppColors.textDim, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  Widget _flowArrow() => const Padding(
    padding: EdgeInsets.symmetric(vertical: 4),
    child: Icon(Icons.arrow_downward, color: AppColors.textMuted, size: 18),
  );

  Widget _featureCard({
    required IconData icon,
    required String title,
    required String files,
    required String note,
    Widget? trailing,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.text,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            files,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            note,
            style: const TextStyle(color: AppColors.textDim, height: 1.4),
          ),
          if (trailing != null) ...[const SizedBox(height: 12), trailing],
        ],
      ),
    );
  }

  Widget _relockToggle() {
    return SegmentedButton<RelockStrategy>(
      segments: const [
        ButtonSegment(
          value: RelockStrategy.immediate,
          label: Text('Instant'),
          icon: Icon(Icons.flash_on, size: 16),
        ),
        ButtonSegment(
          value: RelockStrategy.graceWindow,
          label: Text('Grace window (8s)'),
          icon: Icon(Icons.timer_outlined, size: 16),
        ),
      ],
      selected: {relockStrategy},
      onSelectionChanged: (selection) =>
          onRelockStrategyChanged(selection.first),
    );
  }
}
