import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../services/auth_provider.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';
import 'survey_screen.dart';

// ─── Tasks Screen ─────────────────────────────────────────────────────────────
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  List<Task> _tasks = [];
  bool _loading = true;
  TaskType? _filter;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final tasks = await ApiService.getTasks();
    if (mounted) setState(() { _tasks = tasks; _loading = false; });
  }

  List<Task> get _filtered => _filter == null
      ? _tasks
      : _tasks.where((t) => t.taskType == _filter).toList();

  int _countByType(TaskType type) => _tasks.where((t) => t.taskType == type).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.accent,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.brand,
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOUR TASKS',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withOpacity(0.55),
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_tasks.where((t) => t.status != TaskStatus.completed).length} available · '
                      '${_tasks.where((t) => t.status == TaskStatus.inProgress).length} in progress',
                      style: GoogleFonts.syne(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Filter chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FilterChip(
                            label: 'All',
                            count: _tasks.length,
                            selected: _filter == null,
                            onTap: () => setState(() => _filter = null),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Surveys',
                            count: _countByType(TaskType.survey),
                            selected: _filter == TaskType.survey,
                            onTap: () => setState(() => _filter = TaskType.survey),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Photo',
                            count: _countByType(TaskType.photo),
                            selected: _filter == TaskType.photo,
                            onTap: () => setState(() => _filter = TaskType.photo),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Audio',
                            count: _countByType(TaskType.audio),
                            selected: _filter == TaskType.audio,
                            onTap: () => setState(() => _filter = TaskType.audio),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: _loading
                  ? SliverList(
                      delegate: SliverChildListDelegate(
                        List.generate(4, (_) => const ShimmerCard()),
                      ),
                    )
                  : _filtered.isEmpty
                      ? const SliverFillRemaining(
                          child: Center(
                            child: Text(
                              'No tasks found',
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (ctx, i) => TaskCard(
                              task: _filtered[i],
                              onTap: _filtered[i].taskType == TaskType.survey
                                  ? () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => SurveyScreen(
                                            task: _filtered[i],
                                            onComplete: _load,
                                          ),
                                        ),
                                      )
                                  : null,
                            ),
                            childCount: _filtered.length,
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.accent : Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '$label ($count)',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : Colors.white70,
          ),
        ),
      ),
    );
  }
}

// ─── History Screen ───────────────────────────────────────────────────────────
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<HistoryItem> _history = [];
  bool _loading = true;

  double get _totalEarned =>
      _history.fold(0, (s, h) => s + h.rewardAmount);
  int get _completed =>
      _history.where((h) => h.status == TaskStatus.completed).length;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final history = await ApiService.getHistory();
    if (mounted) setState(() { _history = history; _loading = false; });
  }

  Map<String, List<HistoryItem>> get _grouped {
    final map = <String, List<HistoryItem>>{};
    for (final item in _history) {
      final key = _monthYear(item.submittedAt);
      map.putIfAbsent(key, () => []).add(item);
    }
    return map;
  }

  String _monthYear(DateTime dt) {
    const months = ['January','February','March','April','May','June',
        'July','August','September','October','November','December'];
    return '${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.accent,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.brand,
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PARTICIPATION HISTORY',
                      style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.55), letterSpacing: 1),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$_completed completed · ₹${_totalEarned.toStringAsFixed(0)} earned',
                      style: GoogleFonts.syne(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: _loading
                  ? SliverList(delegate: SliverChildListDelegate(List.generate(4, (_) => const ShimmerCard(height: 70))))
                  : _history.isEmpty
                      ? const SliverFillRemaining(
                          child: Center(child: Text('No history yet', style: TextStyle(color: AppColors.textMuted))),
                        )
                      : SliverList(
                          delegate: SliverChildListDelegate([
                            ..._grouped.entries.expand((entry) => [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8, top: 4),
                                child: Text(
                                  entry.key,
                                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted, letterSpacing: 1),
                                ),
                              ),
                              ...entry.value.map((h) => HistoryTile(item: h)),
                            ]),
                          ]),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Profile Screen ───────────────────────────────────────────────────────────
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Reward> _rewards = [];
  List<HistoryItem> _history = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rewards = await ApiService.getRewards();
    final history = await ApiService.getHistory();
    if (mounted) setState(() { _rewards = rewards; _history = history; });
  }

  double get _totalEarned => _rewards.fold(0, (s, r) => s + r.amount);
  double get _pending => _rewards.where((r) => r.status == RewardStatus.pending).fold(0, (s, r) => s + r.amount);
  int get _completedCount => _history.where((h) => h.status == TaskStatus.completed).length;

  @override
  Widget build(BuildContext context) {
    final respondent = context.watch<AuthProvider>().respondent;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header
            Container(
              color: AppColors.brand,
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
              child: Column(
                children: [
                  InitialsAvatar(initials: respondent?.initials ?? '?', size: 72, fontSize: 26),
                  const SizedBox(height: 10),
                  Text(
                    respondent?.name ?? '—',
                    style: GoogleFonts.syne(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                  Text(
                    'Respondent ID: R-${(respondent?.id ?? '------').substring(0, 6)}',
                    style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.4)),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.mint,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '★ Quality Score: ${respondent?.qualityScore.toStringAsFixed(1) ?? "—"}',
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),

            // Stats
            Transform.translate(
              offset: const Offset(0, -10),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(child: StatCard(value: '$_completedCount', label: 'Surveys')),
                    const SizedBox(width: 10),
                    Expanded(child: StatCard(value: '₹${_totalEarned.toStringAsFixed(0)}', label: 'Earned', valueColor: AppColors.mint)),
                    const SizedBox(width: 10),
                    Expanded(child: StatCard(value: '98%', label: 'Valid Rate')),
                  ],
                ),
              ),
            ),

            // Info Sections
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionLabel('Personal Info'),
                  _InfoTile(icon: Icons.phone, label: 'Phone', value: respondent?.phoneNumber ?? '—'),
                  _InfoTile(icon: Icons.location_on, label: 'Location', value: respondent?.location ?? '—'),
                  _InfoTile(icon: Icons.cake, label: 'Age', value: respondent?.age != null ? '${respondent!.age} years' : '—'),
                  _InfoTile(icon: Icons.phone_android, label: 'Device', value: respondent?.deviceType ?? 'App'),
                  const SizedBox(height: 16),
                  _SectionLabel('Account'),
                  _InfoTile(icon: Icons.account_balance_wallet, label: 'Reward Wallet',
                    value: '₹${_pending.toStringAsFixed(0)} pending · ₹${(_totalEarned - _pending).toStringAsFixed(0)} withdrawn'),
                  _InfoTile(icon: Icons.notifications, label: 'Notifications', value: 'Enabled'),
                  _InfoTile(icon: Icons.lock, label: 'Privacy & Data', value: 'Manage your data'),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      onPressed: () async {
                        await context.read<AuthProvider>().logout();
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: const Color(0xFFFDE8EC),
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        'Sign Out',
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 4),
        child: Text(
          text.toUpperCase(),
          style: const TextStyle(fontSize: 11, color: AppColors.textMuted, letterSpacing: 1),
        ),
      );
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.pill,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 16, color: AppColors.textMuted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 1),
                Text(value, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
