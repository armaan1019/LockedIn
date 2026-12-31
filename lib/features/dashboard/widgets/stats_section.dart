import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'stat_card.dart';
import '../repositories/stats_repository.dart';

class StatsSection extends StatefulWidget {
  const StatsSection({super.key});

  @override
  State<StatsSection> createState() => _StatsSectionState();
}

class _StatsSectionState extends State<StatsSection> {
  StatsRepository? _statsRepo;
  Future<Map<String, int>>? _statsFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final repo = context.watch<StatsRepository?>();

    if (!identical(repo, _statsRepo)) {
      _statsRepo = repo;
      _statsFuture = _loadStats(repo);
    }
  }

  Future<Map<String, int>> _loadStats(
    StatsRepository? statsRepo,
  ) async {
    if (statsRepo == null) {
      throw StateError('StatsRepository was not provided');
    }

    try {
      final results = await Future.wait<int>([
        statsRepo.getWorkoutsThisWeek(),
        statsRepo.getCaloriesToday(),
      ]);

      return {
        'workouts': results[0],
        'calories': results[1],
      };
    } catch (error, stackTrace) {
      debugPrint('Dashboard stats error: $error');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  void _retry() {
    setState(() {
      _statsFuture = _loadStats(_statsRepo);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, int>>(
      future: _statsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Unable to load dashboard stats'),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _retry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final data = snapshot.data!;

        return Row(
          children: [
            Expanded(
              child: StatCard(
                title: 'Workouts',
                value: data['workouts'].toString(),
                subtitle: 'This week',
                icon: Icons.fitness_center,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: StatCard(
                title: 'Calories',
                value: data['calories'].toString(),
                subtitle: 'Today',
                icon: Icons.local_fire_department,
              ),
            ),
          ],
        );
      },
    );
  }
}