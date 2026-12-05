import 'package:flutter/material.dart';

import '../models.dart';
import 'mobile_common.dart';
import 'mobile_shell.dart';

class MobileHomePage extends StatelessWidget {
  const MobileHomePage({
    super.key,
    required this.staffId,
    this.staffName,
    this.profileLoading = false,
    this.profileLoadFailed = false,
    this.onRetryProfile,
    required this.incidents,
    required this.tasks,
    required this.movements,
    required this.onNavigate,
  });

  final int staffId;
  final String? staffName;
  final bool profileLoading;
  final bool profileLoadFailed;
  final VoidCallback? onRetryProfile;
  final List<Incident> incidents;
  final List<PortTask> tasks;
  final List<CargoMovement> movements;
  final ValueChanged<MobileSection> onNavigate;

  @override
  Widget build(BuildContext context) {
    final myTasks = tasks.where((item) => item.userId == staffId).toList();
    final myIncidents = incidents
        .where((item) => item.createdBy == staffId)
        .toList();
    final activeTasks = myTasks
        .where(
          (item) =>
              item.currentStatus == TaskStatus.pending ||
              item.currentStatus == TaskStatus.ongoing,
        )
        .length;
    final openIncidents = myIncidents
        .where((item) => item.currentStatus != IncidentStatus.resolved)
        .length;
    final activities = _buildMobileActivities(
      myIncidents,
      myTasks,
      movements,
    ).take(5).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0A626B), Color(0xFF159396)],
              ),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  staffName?.trim().isNotEmpty == true
                      ? 'Hello, ${staffName!.trim()}'
                      : 'Hello',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Your tasks, incident reports and recent cargo operations.',
                  style: TextStyle(color: Color(0xFFD4EEEE), fontSize: 11),
                ),
                if (profileLoading) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Loading your profile…',
                    style: TextStyle(color: Color(0xFFD4EEEE), fontSize: 11),
                  ),
                ],
                if (profileLoadFailed) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Could not load your profile. You can still use your operations.',
                    style: TextStyle(color: Colors.white, fontSize: 11),
                  ),
                  TextButton.icon(
                    onPressed: profileLoading ? null : onRetryProfile,
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Retry profile'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _SummaryTile(
                  label: 'Cargo',
                  value: '${movements.length}',
                  icon: Icons.inventory_2_outlined,
                  color: const Color(0xFF397BC5),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryTile(
                  label: 'My tasks',
                  value: '$activeTasks',
                  icon: Icons.task_alt_outlined,
                  color: const Color(0xFF0B8D83),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryTile(
                  label: 'Incidents',
                  value: '$openIncidents',
                  icon: Icons.warning_amber_rounded,
                  color: const Color(0xFFF09A36),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          MobileSectionCard(
            title: 'Quick actions',
            child: Row(
              children: [
                Expanded(
                  child: _QuickAction(
                    icon: Icons.add_alert_outlined,
                    label: 'Report incident',
                    onTap: () => onNavigate(MobileSection.incidents),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.edit_note_rounded,
                    label: 'Update task',
                    onTap: () => onNavigate(MobileSection.tasks),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.sync_alt_rounded,
                    label: 'Cargo update',
                    onTap: () => onNavigate(MobileSection.cargo),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          MobileSectionCard(
            title: 'Cargo activities',
            subtitle: 'Latest onloading and unloading records',
            action: TextButton(
              onPressed: () => onNavigate(MobileSection.cargo),
              child: const Text('View all'),
            ),
            child: Column(
              children: movements.take(2).map((movement) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 11),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: movement.type.color.withValues(alpha: 0.11),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.local_shipping_outlined,
                          color: movement.type.color,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              movement.items
                                  .map((item) => item.cargoName)
                                  .join(', '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              movement.vesselName,
                              style: const TextStyle(
                                color: Color(0xFF7A8995),
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),
                      MobileStatusPill(
                        label: movement.type.label,
                        color: movement.type.color,
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          MobileSectionCard(
            title: 'Assigned task progress',
            subtitle: 'Tasks assigned to your staff account',
            action: TextButton(
              onPressed: () => onNavigate(MobileSection.tasks),
              child: const Text('View tasks'),
            ),
            child: myTasks.isEmpty
                ? const Text('No assigned tasks.')
                : Column(
                    children: myTasks.take(2).map((task) {
                      final progress = switch (task.currentStatus) {
                        TaskStatus.pending => 0.08,
                        TaskStatus.ongoing => 0.55,
                        TaskStatus.completed => 1.0,
                        TaskStatus.notCompleted => 0.0,
                      };
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 13),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    task.name,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                MobileStatusPill(
                                  label: task.currentStatus.label,
                                  color: task.currentStatus.color,
                                ),
                              ],
                            ),
                            const SizedBox(height: 7),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 6,
                                color: task.currentStatus.color,
                                backgroundColor: const Color(0xFFE6ECEF),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Due ${formatDateTime(task.endAt)} · visual progress derived from status',
                              style: const TextStyle(
                                color: Color(0xFF87939E),
                                fontSize: 8,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
          const SizedBox(height: 14),
          MobileSectionCard(
            title: 'Daily activity feed',
            subtitle: 'Your latest cargo, task and incident updates',
            child: activities.isEmpty
                ? const Text('No operational activities available.')
                : Column(
                    children: activities.map((activity) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: activity.color.withValues(alpha: 0.11),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                activity.icon,
                                color: activity.color,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    activity.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${activity.reference} · ${formatDateTime(activity.time)}',
                                    style: const TextStyle(
                                      color: Color(0xFF87939E),
                                      fontSize: 8,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 19),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF758391), fontSize: 9),
          ),
        ],
      ),
    ),
  );
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F7F8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF0B737A), size: 21),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}

class _MobileActivity {
  const _MobileActivity({
    required this.time,
    required this.title,
    required this.reference,
    required this.icon,
    required this.color,
  });

  final DateTime time;
  final String title;
  final String reference;
  final IconData icon;
  final Color color;
}

List<_MobileActivity> _buildMobileActivities(
  List<Incident> incidents,
  List<PortTask> tasks,
  List<CargoMovement> movements,
) {
  final activities = <_MobileActivity>[
    ...incidents.map(
      (incident) => _MobileActivity(
        time: incident.createdAt,
        title: 'Incident reported at ${incident.location}',
        reference: 'INC-${incident.id}',
        icon: Icons.health_and_safety_outlined,
        color: incident.currentStatus.color,
      ),
    ),
    ...tasks.map(
      (task) => _MobileActivity(
        time: task.createdAt,
        title: 'Task created: ${task.name}',
        reference: 'TSK-${task.id}',
        icon: Icons.task_alt_outlined,
        color: task.currentStatus.color,
      ),
    ),
    ...movements.map(
      (movement) => _MobileActivity(
        time: movement.createdAt,
        title: '${movement.type.label} for ${movement.vesselName}',
        reference:
            '${movement.type == CargoMovementType.onloading ? 'ONL' : 'UNL'}-${movement.id}',
        icon: Icons.local_shipping_outlined,
        color: movement.type.color,
      ),
    ),
  ];
  activities.sort((a, b) => b.time.compareTo(a.time));
  return activities;
}
