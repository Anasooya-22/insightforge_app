import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../services/auth_provider.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';
import 'survey_screen.dart';

class HomeScreen extends StatefulWidget {
  final Function(int) onTabChange;
  const HomeScreen({super.key, required this.onTabChange});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> _tasks = [];
  List<Reward> _rewards = [];
  List<HistoryItem> _history = [];
  bool _loading = true;

  double get _totalEarned =>
      _rewards.fold(0, (sum, r) => sum + r.amount);
  double get _pendingReward =>
      _rewards.where((r) => r.status == RewardStatus.pending).fold(0, (s, r) => s + r.amount);
  int get _completed =>
      _tasks.where((t) => t.status == TaskStatus.completed).length;
  int get _pending =>
      _tasks.where((t) => t.status != TaskStatus.completed).length;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final tasks = await ApiService.getTasks();
    final rewards = await ApiService.getRewards();
    final history = await ApiService.getHistory();
    if (mounted) {
      setState(() {
        _tasks = tasks;
        _rewards = rewards;
        _history = history.take(3).toList();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final respondent = context.watch<AuthProvider>().respondent;
    final availableTasks = _tasks.where((t) => t.status != TaskStatus.completed).take(3).toList();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.accent,
        child: CustomScrollView(
          slivers: [
            // ── App Header ──
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.brand,
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'GOOD MORNING',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withOpacity(0.55),
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              respondent?.name ?? 'Respondent',
                              style: GoogleFonts.syne(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Respondent · ID #R-${respondent?.id.substring(0, 6) ?? '------'}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.4),
                              ),
                            ),
                          ],
                        ),
                        InitialsAvatar(
                          initials: respondent?.initials ?? '?',
                          size: 44,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── Stats Row ──
            SliverToBoxAdapter(
              child: Transform.translate(
                offset: const Offset(0, -10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(child: StatCard(value: '$_completed', label: 'Completed')),
                      const SizedBox(width: 10),
                      Expanded(child: StatCard(value: '$_pending', label: 'Pending')),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatCard(
                          value: '${respondent?.qualityScore.toStringAsFixed(1) ?? "—"}',
                          label: 'Quality',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Content ──
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Reward Card
                  _RewardCard(
                    totalEarned: _totalEarned,
                    pendingReward: _pendingReward,
                    onWithdraw: () async {
                      final ok = await ApiService.withdrawReward();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(ok
                                ? 'Withdrawal request submitted!'
                                : 'Withdrawal failed. Try again.'),
                            backgroundColor: ok ? AppColors.mint : AppColors.accent,
                          ),
                        );
                        if (ok) _load();
                      }
                    },
                  ),
                  const SizedBox(height: 20),

                  // Available tasks
                  SectionHeader(
                    title: 'Available Tasks',
                    actionLabel: 'See all',
                    onAction: () => widget.onTabChange(1),
                  ),

                  if (_loading)
                    ...List.generate(2, (_) => const ShimmerCard())
                  else if (availableTasks.isEmpty)
                    const _EmptyState(message: 'No tasks available right now.\nCheck back soon!')
                  else
                    ...availableTasks.map((t) => TaskCard(
                          task: t,
                          onTap: t.taskType == TaskType.survey
                              ? () => _openSurvey(t)
                              : null,
                        )),

                  const SizedBox(height: 8),

                  // Recent activity
                  SectionHeader(
                    title: 'Recent Activity',
                    actionLabel: 'View all',
                    onAction: () => widget.onTabChange(2),
                  ),

                  if (_loading)
                    ...List.generate(2, (_) => const ShimmerCard(height: 70))
                  else if (_history.isEmpty)
                    const _EmptyState(message: 'No completed surveys yet.')
                  else
                    ..._history.map((h) => HistoryTile(item: h)),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openSurvey(Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SurveyScreen(task: task, onComplete: _load),
      ),
    );
  }
}

// ─── Reward Banner Card ───────────────────────────────────────────────────────
class _RewardCard extends StatelessWidget {
  final double totalEarned;
  final double pendingReward;
  final VoidCallback onWithdraw;

  const _RewardCard({
    required this.totalEarned,
    required this.pendingReward,
    required this.onWithdraw,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.brand, AppColors.accent2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTAL REWARDS EARNED',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.55),
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '₹ ${totalEarned.toStringAsFixed(0)}',
                  style: GoogleFonts.syne(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '₹${pendingReward.toStringAsFixed(0)} pending withdrawal',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.45),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onWithdraw,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Withdraw',
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brand,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textMuted,
            height: 1.6,
          ),
        ),
      ),
    );
  }
}
