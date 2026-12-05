import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../account/account_page.dart';
import '../../api/harbour_api.dart';
import '../models.dart';
import 'mobile_cargo_page.dart';
import 'mobile_home_page.dart';
import 'mobile_incidents_page.dart';
import 'mobile_notifications_page.dart';
import 'mobile_tasks_page.dart';

enum MobileSection { home, tasks, cargo, incidents, notifications, account }

extension MobileSectionUi on MobileSection {
  String get label => switch (this) {
    MobileSection.home => 'Daily Operations',
    MobileSection.tasks => 'My Tasks',
    MobileSection.cargo => 'Registered Cargo',
    MobileSection.incidents => 'Incident Reports',
    MobileSection.notifications => 'Notifications',
    MobileSection.account => 'My Account',
  };
}

class MobileOperationsShell extends StatefulWidget {
  const MobileOperationsShell({
    super.key,
    required this.incidents,
    required this.tasks,
    required this.cargos,
    required this.shippingLabels,
    required this.movements,
    this.notifications = const [],
    required this.staffId,
    required this.onCreateIncident,
    required this.onAddIncidentLog,
    required this.onAddTaskLog,
    required this.onCreateMovement,
    this.onGetCargoDetails,
    this.onListMovementVessels,
    this.onGetMovementDetails,
    this.movementGateway,
    this.onMovementChanged,
    this.onViewMovementFile,
    this.onRefreshNotifications,
    this.onMarkNotificationRead,
    this.notificationLoading = false,
    this.notificationErrorMessage,
    this.accountGateway,
    this.incidentGateway,
    this.onIncidentChanged,
    this.onSwitchWorkspace,
    this.onLogout,
  });

  final List<Incident> incidents;
  final List<PortTask> tasks;
  final List<Cargo> cargos;
  final List<ShippingLabel> shippingLabels;
  final List<CargoMovement> movements;
  final List<HarbourUserNotification> notifications;
  final int staffId;
  final Future<void> Function(Incident) onCreateIncident;
  final Future<void> Function(Incident, IncidentLog) onAddIncidentLog;
  final Future<void> Function(PortTask, TaskLog) onAddTaskLog;
  final Future<void> Function(CargoMovement) onCreateMovement;
  final Future<CargoDetailsSnapshot> Function(int cargoId)? onGetCargoDetails;
  final Future<Map<int, String>> Function()? onListMovementVessels;
  final ShippingGateway? movementGateway;
  final Future<void> Function()? onMovementChanged;
  final Future<CargoMovement> Function(CargoMovement)? onGetMovementDetails;
  final Future<Uint8List> Function(int fileId)? onViewMovementFile;
  final Future<void> Function()? onRefreshNotifications;
  final Future<void> Function(int notificationId)? onMarkNotificationRead;
  final bool notificationLoading;
  final String? notificationErrorMessage;
  final AccountGateway? accountGateway;
  final IncidentGateway? incidentGateway;
  final Future<void> Function()? onIncidentChanged;
  final VoidCallback? onSwitchWorkspace;
  final VoidCallback? onLogout;

  @override
  State<MobileOperationsShell> createState() => _MobileOperationsShellState();
}

class _MobileOperationsShellState extends State<MobileOperationsShell> {
  MobileSection _section = MobileSection.home;

  String? _staffName;
  String? _username;
  bool _profileLoading = false;
  bool _profileLoadFailed = false;
  int _profileRequest = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_loadProfile());
  }

  @override
  void didUpdateWidget(covariant MobileOperationsShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.accountGateway, widget.accountGateway) ||
        oldWidget.staffId != widget.staffId) {
      _staffName = null;
      _username = null;
      unawaited(_loadProfile());
    }
  }

  Future<void> _loadProfile() async {
    final gateway = widget.accountGateway;
    final request = ++_profileRequest;
    setState(() {
      _profileLoading = gateway != null;
      _profileLoadFailed = false;
    });
    if (gateway == null) return;
    try {
      final profile = (await gateway.loadAccount()).profile;
      if (!mounted || request != _profileRequest) return;
      final name = profile.displayName?.trim();
      setState(() {
        _staffName = name?.isNotEmpty == true ? name : profile.username.trim();
        _username = profile.username.trim();
      });
    } catch (_) {
      if (!mounted || request != _profileRequest) return;
      setState(() => _profileLoadFailed = true);
    } finally {
      if (mounted && request == _profileRequest) {
        setState(() => _profileLoading = false);
      }
    }
  }

  void _goTo(MobileSection value) {
    final leavingAccount = _section == MobileSection.account;
    setState(() => _section = value);
    if (leavingAccount && value != MobileSection.account) {
      unawaited(_loadProfile());
    }
  }

  Widget _page() => switch (_section) {
    MobileSection.home => MobileHomePage(
      staffId: widget.staffId,
      staffName: _staffName,
      profileLoading: _profileLoading,
      profileLoadFailed: _profileLoadFailed,
      onRetryProfile: _loadProfile,
      incidents: widget.incidents,
      tasks: widget.tasks,
      movements: widget.movements,
      onNavigate: _goTo,
    ),
    MobileSection.tasks => MobileTasksPage(
      staffId: widget.staffId,
      tasks: widget.tasks,
      onAddLog: widget.onAddTaskLog,
    ),
    MobileSection.cargo => MobileCargoPage(
      cargos: widget.cargos,
      labels: widget.shippingLabels,
      movements: widget.movements,
      onCreateMovement: widget.onCreateMovement,
      onGetCargoDetails: widget.onGetCargoDetails,
      onListMovementVessels: widget.onListMovementVessels,
      onGetMovementDetails: widget.onGetMovementDetails,
      movementGateway: widget.movementGateway,
      onMovementChanged: widget.onMovementChanged,
      onViewMovementFile: widget.onViewMovementFile,
    ),
    MobileSection.incidents => MobileIncidentsPage(
      gateway: widget.incidentGateway,
      onChanged: widget.onIncidentChanged,
      staffId: widget.staffId,
      incidents: widget.incidents,
      onCreate: widget.onCreateIncident,
      onAddLog: widget.onAddIncidentLog,
    ),
    MobileSection.notifications => MobileNotificationsPage(
      notifications: widget.notifications,
      loading: widget.notificationLoading,
      errorMessage: widget.notificationErrorMessage,
      onRefresh: widget.onRefreshNotifications,
      onMarkRead: widget.onMarkNotificationRead,
    ),
    MobileSection.account => AccountPage(gateway: widget.accountGateway),
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF3F6F9),
    appBar: AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      automaticallyImplyLeading: false,
      titleSpacing: 16,
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFF0B737A),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.anchor_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _section.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF1B2C3B),
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  _username?.isNotEmpty == true
                      ? _username!
                      : 'Field operations',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF7B8995), fontSize: 9),
                ),
              ],
            ),
          ),
          if (widget.onSwitchWorkspace != null)
            IconButton(
              key: const ValueKey('switch-to-control-mobile'),
              tooltip: 'Open Control & Safety',
              onPressed: widget.onSwitchWorkspace,
              icon: const Icon(Icons.swap_horiz_rounded),
            ),
          if (widget.onLogout != null)
            IconButton(
              key: const ValueKey('mobile-logout-button'),
              tooltip: 'Log out',
              onPressed: widget.onLogout,
              icon: const Icon(Icons.logout_rounded),
            ),
        ],
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, color: Color(0xFFE3E9EE)),
      ),
    ),
    body: SafeArea(
      top: false,
      child: KeyedSubtree(key: ValueKey(_section), child: _page()),
    ),
    bottomNavigationBar: NavigationBar(
      height: 68,
      selectedIndex: _section.index,
      onDestinationSelected: (index) => _goTo(MobileSection.values[index]),
      labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      destinations: const [
        NavigationDestination(
          key: ValueKey('mobile-nav-home'),
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        NavigationDestination(
          key: ValueKey('mobile-nav-tasks'),
          icon: Icon(Icons.task_alt_outlined),
          selectedIcon: Icon(Icons.task_alt_rounded),
          label: 'Tasks',
        ),
        NavigationDestination(
          key: ValueKey('mobile-nav-cargo'),
          icon: Icon(Icons.inventory_2_outlined),
          selectedIcon: Icon(Icons.inventory_2_rounded),
          label: 'Cargo',
        ),
        NavigationDestination(
          key: ValueKey('mobile-nav-incidents'),
          icon: Icon(Icons.health_and_safety_outlined),
          selectedIcon: Icon(Icons.health_and_safety_rounded),
          label: 'Incidents',
        ),
        NavigationDestination(
          key: ValueKey('mobile-nav-notifications'),
          icon: Icon(Icons.notifications_none_rounded),
          selectedIcon: Icon(Icons.notifications_rounded),
          label: 'Notices',
        ),
        NavigationDestination(
          key: ValueKey('mobile-nav-account'),
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Account',
        ),
      ],
    ),
  );
}
