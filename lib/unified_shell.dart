import 'api/dashboard_api.dart';
import 'api/storage_api.dart';
import 'api/port_api.dart';
import 'dashboard_layout_store.dart';
import 'administration/users_page.dart';
import 'control/desktop/port_management_page.dart';

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'account/account_page.dart';
import 'api/harbour_api.dart';
import 'auth/auth_flow.dart';
import 'control/control_mock_data.dart';
import 'control/control_models.dart';
import 'control/desktop/control_infrastructure_page.dart';
import 'control/desktop/control_organization_page.dart';
import 'control/desktop/control_vessels_page.dart';
import 'operations/desktop/cargo_page.dart';
import 'operations/desktop/incident_page.dart';
import 'operations/desktop/notifications_page.dart';
import 'operations/desktop/reports_page.dart';
import 'operations/desktop/task_page.dart';
import 'operations/mobile/mobile_shell.dart';
import 'operations/mock_data.dart';
import 'operations/models.dart';
import 'system_dashboard_page.dart';
import 'gen/harbour/dashboard/v1/service.pb.dart' as dashboardv1;
import 'system_map_page.dart';

enum HarbourSection {
  dashboard,
  dashboardSettings,
  reports,
  notifications,
  map,
  port,
  terminals,
  wharfs,
  berths,
  anchorages,
  channels,
  storage,
  activities,
  incidents,
  tasks,
  arrivals,
  shippingLabels,
  requests,
  vessels,
  shipLog,
  cargo,
  cargoRecords,
  cargoContainers,
  cargoTracking,
  cargoRequestHistory,
  companies,
  account,
  users,
  roles,
  policies,
}

extension HarbourSectionUi on HarbourSection {
  String get label => switch (this) {
    HarbourSection.dashboard => 'Dashboard',
    HarbourSection.dashboardSettings => 'Dashboard customization',
    HarbourSection.reports => 'Operational Reports',
    HarbourSection.notifications => 'Notifications',
    HarbourSection.map => 'Map',
    HarbourSection.port => 'Port',
    HarbourSection.terminals => 'Terminals',
    HarbourSection.wharfs => 'Wharfs',
    HarbourSection.berths => 'Berths',
    HarbourSection.anchorages => 'Anchorages',
    HarbourSection.channels => 'Channels',
    HarbourSection.storage => 'Storage',
    HarbourSection.activities => 'Activities',
    HarbourSection.incidents => 'Incidents',
    HarbourSection.tasks => 'Tasks',
    HarbourSection.arrivals => 'Arrivals',
    HarbourSection.shippingLabels => 'Shipping Labels',
    HarbourSection.requests => 'Requests',
    HarbourSection.vessels => 'Vessels',
    HarbourSection.shipLog => 'Ship Log',
    HarbourSection.cargo => 'Cargo',
    HarbourSection.cargoRecords => 'Cargo Records',
    HarbourSection.cargoContainers => 'Containers',
    HarbourSection.cargoTracking => 'Cargo Tracking',
    HarbourSection.cargoRequestHistory => 'Request History',
    HarbourSection.companies => 'Companies',
    HarbourSection.account => 'My Account',
    HarbourSection.users => 'Users',
    HarbourSection.roles => 'Roles',
    HarbourSection.policies => 'Policies',
  };

  String get subtitle => switch (this) {
    HarbourSection.dashboard =>
      'Unified overview of port, operations, entries and administration',
    HarbourSection.dashboardSettings =>
      'Choose and preview the operational dashboard layout',
    HarbourSection.reports => 'Generate and review daily operational reports',
    HarbourSection.notifications => 'Review operational notifications',
    HarbourSection.map =>
      'Schematic infrastructure and manually updated vessel positions',
    HarbourSection.port =>
      'Overview of terminals, wharfs, berths and port infrastructure',
    HarbourSection.terminals =>
      'Review terminal records, capacity and current usage',
    HarbourSection.wharfs => 'Review wharf records, capacity and allocation',
    HarbourSection.berths => 'Review berth records and vessel allocation',
    HarbourSection.anchorages =>
      'Review anchorage records and current capacity',
    HarbourSection.channels => 'Review navigation channel records and usage',
    HarbourSection.storage => 'Warehouses, container yards and liquid tanks',
    HarbourSection.activities =>
      'Overview of operational incidents and daily tasks',
    HarbourSection.incidents => 'Report, review and track port incidents',
    HarbourSection.tasks => 'Plan and monitor daily operational work',
    HarbourSection.arrivals =>
      'Overview of shipping labels and port entry requests',
    HarbourSection.shippingLabels =>
      'Shipping, onloading and unloading records',
    HarbourSection.requests => 'Review vessel arrival and port entry requests',
    HarbourSection.vessels => 'Manage registered vessels and navigation status',
    HarbourSection.shipLog => 'Review manual vessel movement status history',
    HarbourSection.cargo => 'Overview of cargo records, links and operations',
    HarbourSection.cargoRecords => 'Register and maintain cargo information',
    HarbourSection.cargoContainers =>
      'Manage containers and their linked cargo records',
    HarbourSection.cargoTracking =>
      'Track current cargo status and movement history',
    HarbourSection.cargoRequestHistory =>
      'Review previous shipping requests and cargo operations',
    HarbourSection.companies =>
      'Manage tenant accounts and registered company profiles',
    HarbourSection.account => 'View and update your personal account',
    HarbourSection.users => 'Manage users and authentication methods',
    HarbourSection.roles => 'Manage roles and user assignments',
    HarbourSection.policies => 'Manage resource access policies',
  };

  IconData get icon => switch (this) {
    HarbourSection.dashboard => Icons.grid_view_rounded,
    HarbourSection.dashboardSettings => Icons.dashboard_customize_outlined,
    HarbourSection.reports => Icons.assessment_outlined,
    HarbourSection.notifications => Icons.notifications_none_rounded,
    HarbourSection.map => Icons.map_outlined,
    HarbourSection.port => Icons.anchor_outlined,
    HarbourSection.terminals => Icons.account_tree_outlined,
    HarbourSection.wharfs => Icons.dock_outlined,
    HarbourSection.berths => Icons.anchor_outlined,
    HarbourSection.anchorages => Icons.waves_outlined,
    HarbourSection.channels => Icons.water_rounded,
    HarbourSection.storage => Icons.warehouse_outlined,
    HarbourSection.activities => Icons.settings_suggest_outlined,
    HarbourSection.incidents => Icons.health_and_safety_outlined,
    HarbourSection.tasks => Icons.task_alt_rounded,
    HarbourSection.arrivals => Icons.login_rounded,
    HarbourSection.shippingLabels => Icons.local_shipping_outlined,
    HarbourSection.requests => Icons.fact_check_outlined,
    HarbourSection.vessels => Icons.directions_boat_outlined,
    HarbourSection.shipLog => Icons.history_rounded,
    HarbourSection.cargo => Icons.inventory_2_outlined,
    HarbourSection.cargoRecords => Icons.inventory_2_outlined,
    HarbourSection.cargoContainers => Icons.view_in_ar_outlined,
    HarbourSection.cargoTracking => Icons.route_outlined,
    HarbourSection.cargoRequestHistory => Icons.history_outlined,
    HarbourSection.companies => Icons.apartment_rounded,
    HarbourSection.account => Icons.person_outline_rounded,
    HarbourSection.users => Icons.manage_accounts_outlined,
    HarbourSection.roles => Icons.shield_outlined,
    HarbourSection.policies => Icons.policy_outlined,
  };
}

class UnifiedHarbourShell extends StatefulWidget {
  const UnifiedHarbourShell({super.key});

  @override
  State<UnifiedHarbourShell> createState() => _UnifiedHarbourShellState();
}

class _UnifiedHarbourShellState extends State<UnifiedHarbourShell> {
  static const _incidentPollPeriod = Duration(seconds: 5);
  static const _taskPollPeriod = Duration(seconds: 5);
  static const _notificationPollPeriod = Duration(seconds: 5);
  static const _cargoPollPeriod = Duration(seconds: 5);

  List<InfrastructureRecord> _infrastructurePreview = [
    ...ControlMockData.infrastructures,
  ];
  HarbourSection _section = HarbourSection.dashboard;
  List<String>? _dashboardLayout;
  final _layoutStore = DashboardLayoutStore();
  String? _layoutKey;
  bool _layoutLoading = false;
  String? _layoutError;
  List<InfrastructureRecord> _dashboardPorts = [];
  int? _dashboardPortId;
  int? _serverDashboardId;
  dashboardv1.OperationalOverview? _overview;
  String? _overviewError;
  bool _overviewLoading = false;
  int _overviewGeneration = 0;
  int _layoutGeneration = 0;
  bool _dashboardSaving = false;
  late List<Incident> _incidents;
  late List<PortTask> _tasks;
  List<HarbourNotificationSummary> _notifications = [];
  List<NotificationRecipientRole> _notificationRecipientRoles = [];
  List<HarbourUserNotification> _myNotifications = [];
  final Set<int> _knownNotificationIds = {};
  int _newNotificationCount = 0;
  bool _notificationBaselineLoaded = false;
  late List<Cargo> _cargos;
  List<CargoUnitOfMeasure> _cargoUnits = [];
  late List<CargoContainer> _containers;
  List<ContainerStandardizedSize> _containerSizes = [];
  late List<ShippingLabel> _shippingLabels;
  late List<CargoMovement> _movements;
  late List<VesselRecord> _vessels;
  HarbourGateway? _api;
  bool _incidentLoading = false;
  Future<void>? _incidentRequest;
  String? _incidentError;
  Timer? _incidentPollTimer;
  Future<void>? _taskRequest;
  Timer? _taskPollTimer;
  Future<void>? _notificationRequest;
  Future<void>? _myNotificationRequest;
  Timer? _notificationPollTimer;
  bool _notificationLoading = false;
  bool _myNotificationLoading = false;
  String? _notificationError;
  String? _myNotificationError;
  Future<void>? _cargoRequest;
  Timer? _cargoPollTimer;
  bool _cargoLoading = false;
  String? _cargoError;
  bool _vesselLoading = false;
  String? _vesselError;
  dashboardv1.GetOperationalResourceCountsResponse? _resourceCounts;
  bool _resourceLoading = false;
  String? _resourceError;
  Future<void>? _resourceRequest;
  Timer? _resourcePollTimer;

  @override
  void initState() {
    super.initState();
    _incidents = MockData.incidents();
    _tasks = MockData.tasks();
    _cargos = [...MockData.cargos];
    _cargoUnits = {
      for (final cargo in _cargos)
        cargo.unitOfMeasureId: CargoUnitOfMeasure(
          id: cargo.unitOfMeasureId,
          abbreviation: cargo.unitAbbreviation,
          description: cargo.unitAbbreviation,
        ),
    }.values.toList();
    _containers = [...MockData.containers];
    _containerSizes = {
      for (final container in _containers) container.size.id: container.size,
    }.values.toList();
    _shippingLabels = [...MockData.shippingLabels];
    _movements = [...MockData.movements];
    _vessels = [...ControlMockData.vessels];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = HarbourAuthScope.maybeOf(context);
    final api = scope?.api;
    if (api == null || identical(api, _api)) return;
    _api = api;
    _dashboardLayout = null;
    _dashboardPorts = [];
    _layoutGeneration++;
    _layoutLoading = false;
    _layoutError = null;
    _dashboardSaving = false;
    _overviewLoading = false;
    _dashboardPortId = null;
    _serverDashboardId = null;
    _overview = null;
    _overviewError = null;
    _overviewGeneration++;
    final tenant = scope?.tenantIdentifier;
    final userId = api.currentUserId;
    _layoutKey = tenant != null && tenant.isNotEmpty && userId != null
        ? DashboardLayoutStore.accountKey(api.baseUrl, tenant, userId)
        : null;
    if (_layoutKey != null) unawaited(_loadDashboardLayout());
    _resourceCounts = null;
    _resourceError = null;
    _resourceRequest = null;
    _resourceLoading = true;
    _resourcePollTimer?.cancel();
    _resourcePollTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_section == HarbourSection.dashboard) {
        unawaited(_loadResourceCounts());
      }
    });
    _incidents = [];
    _tasks = [];
    _notifications = [];
    _notificationRecipientRoles = [];
    _myNotifications = [];
    _knownNotificationIds.clear();
    _newNotificationCount = 0;
    _notificationBaselineLoaded = false;
    _cargos = [];
    _cargoUnits = [];
    _containers = [];
    _containerSizes = [];
    _shippingLabels = [];
    _movements = [];
    _vessels = [];
    _incidentPollTimer?.cancel();
    _incidentPollTimer = Timer.periodic(
      _incidentPollPeriod,
      (_) => unawaited(_loadIncidents(silent: true)),
    );
    _taskPollTimer?.cancel();
    _taskPollTimer = Timer.periodic(
      _taskPollPeriod,
      (_) => unawaited(_loadTasks(silent: true)),
    );
    _notificationPollTimer?.cancel();
    _notificationPollTimer = Timer.periodic(_notificationPollPeriod, (_) {
      unawaited(_loadNotifications(silent: true));
      unawaited(_loadMyNotifications(silent: true));
    });
    _cargoPollTimer?.cancel();
    _cargoPollTimer = Timer.periodic(
      _cargoPollPeriod,
      (_) => unawaited(_loadCargos(silent: true)),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_loadIncidents());
      unawaited(_loadTasks());
      unawaited(_loadNotifications());
      unawaited(_loadMyNotifications());
      unawaited(_loadCargos());
      unawaited(_loadVessels());
      unawaited(_loadResourceCounts());
    });
  }

  @override
  void dispose() {
    _incidentPollTimer?.cancel();
    _taskPollTimer?.cancel();
    _notificationPollTimer?.cancel();
    _cargoPollTimer?.cancel();
    _resourcePollTimer?.cancel();
    super.dispose();
  }

  void _select(HarbourSection value) {
    if ({
      HarbourSection.arrivals,
      HarbourSection.requests,
      HarbourSection.cargoRequestHistory,
    }.contains(value)) {
      value = HarbourSection.shippingLabels;
    }
    setState(() {
      _section = value;
      if (value == HarbourSection.notifications) {
        _newNotificationCount = 0;
      }
    });
    if (value == HarbourSection.dashboard) {
      unawaited(_loadResourceCounts());
    } else if (value == HarbourSection.incidents) {
      unawaited(_loadIncidents(silent: true));
    } else if (value == HarbourSection.tasks) {
      unawaited(_loadTasks(silent: true));
    } else if (value == HarbourSection.notifications) {
      unawaited(_loadNotifications(silent: true));
      unawaited(_loadMyNotifications(silent: true));
    } else if ({
      HarbourSection.cargo,
      HarbourSection.cargoRecords,
      HarbourSection.cargoContainers,
      HarbourSection.cargoTracking,
      HarbourSection.cargoRequestHistory,
      HarbourSection.shippingLabels,
    }.contains(value)) {
      unawaited(_loadCargos(silent: true));
    } else if (value == HarbourSection.vessels) {
      unawaited(_loadVessels(silent: true));
    }
  }

  Future<void> _loadResourceCounts() async {
    final api = _api;
    if (api == null || !mounted) return;
    if (_resourceRequest != null) return _resourceRequest!;
    final request = Future.wait([
      _fetchResourceCounts(api),
      _loadOverview(),
    ]).then((_) {});
    _resourceRequest = request;
    try {
      await request;
    } finally {
      if (identical(_resourceRequest, request)) _resourceRequest = null;
    }
  }

  Future<void> _fetchResourceCounts(HarbourGateway api) async {
    setState(() {
      _resourceLoading = true;
    });
    try {
      final counts = await api.getOperationalResourceCounts();
      if (!mounted || !identical(api, _api)) return;
      setState(() {
        _resourceCounts = counts;
        _resourceError = null;
      });
    } catch (error) {
      if (!mounted || !identical(api, _api)) return;
      setState(() {
        _resourceCounts = null;
        _resourceError = HarbourApiException.from(error).message;
      });
    } finally {
      if (mounted && identical(api, _api)) {
        setState(() {
          _resourceLoading = false;
        });
      }
    }
  }

  Future<void> _addIncident(Incident value) async {
    final api = _api;
    if (api == null) {
      setState(() => _incidents = [value, ..._incidents]);
      return;
    }
    await _createIncident(api, value);
  }

  Future<void> _addIncidentLog(Incident incident, IncidentLog log) async {
    final api = _api;
    if (api != null) {
      await _appendIncidentLog(api, incident, log);
      return;
    }
    final index = _incidents.indexWhere((item) => item.id == incident.id);
    if (index < 0) return;
    setState(() {
      _incidents = [..._incidents]
        ..[index] = incident.copyWith(logs: [...incident.logs, log]);
    });
  }

  Future<void> _editIncident(IncidentEdit value) async {
    final api = _api;
    if (api != null) {
      await _updateIncident(api, value);
      return;
    }

    final index = _incidents.indexWhere(
      (incident) => incident.id == value.incidentId,
    );
    if (index < 0) return;
    final current = _incidents[index];
    final locationId = value.specificLocationId;
    setState(() {
      _incidents = [..._incidents]
        ..[index] = Incident(
          id: current.id,
          description: value.description,
          berthId: value.locationType == IncidentLocationType.berth
              ? locationId
              : null,
          berthName: value.locationType == IncidentLocationType.berth
              ? 'Berth #$locationId'
              : null,
          wharfId: value.locationType == IncidentLocationType.wharf
              ? locationId
              : null,
          wharfName: value.locationType == IncidentLocationType.wharf
              ? 'Wharf #$locationId'
              : null,
          terminalId: value.locationType == IncidentLocationType.terminal
              ? locationId
              : null,
          terminalName: value.locationType == IncidentLocationType.terminal
              ? 'Terminal #$locationId'
              : null,
          portId: value.portId,
          portName: value.portId == current.portId
              ? current.portName
              : 'Port #${value.portId}',
          createdBy: current.createdBy,
          createdByName: current.createdByName,
          createdAt: current.createdAt,
          logs: current.logs,
          latestStatus: current.latestStatus,
          serverEvidenceCount: current.serverEvidenceCount,
          pendingImages: current.pendingImages,
        );
    });
  }

  Future<void> _loadIncidents({bool silent = false}) async {
    final api = _api;
    if (api == null || !mounted) return;

    final activeRequest = _incidentRequest;
    if (activeRequest != null) {
      await activeRequest;
      if (!silent && mounted && identical(api, _api)) {
        await _loadIncidents();
      }
      return;
    }

    final request = _fetchIncidents(api, silent: silent);
    _incidentRequest = request;
    try {
      await request;
    } finally {
      if (identical(_incidentRequest, request)) {
        _incidentRequest = null;
      }
    }
  }

  Future<void> _fetchIncidents(
    HarbourGateway api, {
    required bool silent,
  }) async {
    if (!silent) {
      setState(() {
        _incidentLoading = true;
        _incidentError = null;
      });
    }
    try {
      final incidents = await api.incidents.listIncidents();
      if (!mounted || !identical(api, _api)) return;
      setState(() {
        _incidents = incidents;
        _incidentLoading = false;
        _incidentError = null;
      });
    } catch (error) {
      if (!mounted || !identical(api, _api)) return;
      if (silent) return;
      final message = HarbourApiException.from(error).message;
      setState(() {
        _incidentLoading = false;
        _incidentError = message;
      });
      _showMessage(message, error: true);
    }
  }

  Future<Uint8List> _viewIncidentFile(int fileId) {
    final api = _api;
    if (api == null) {
      return Future.error(
        const HarbourApiException('File preview requires a server connection.'),
      );
    }
    return api.incidents.viewFile(fileId);
  }

  Future<void> _createIncident(HarbourGateway api, Incident value) async {
    try {
      final id = await api.incidents.createIncident(value);
      if (mounted && identical(api, _api)) {
        final created = Incident(
          id: id,
          description: value.description,
          berthId: value.berthId,
          berthName: value.berthName,
          wharfId: value.wharfId,
          wharfName: value.wharfName,
          terminalId: value.terminalId,
          terminalName: value.terminalName,
          portId: value.portId,
          portName: value.portName,
          createdBy: value.createdBy,
          createdByName: value.createdByName,
          createdAt: value.createdAt,
          logs: value.logs,
          latestStatus: value.latestStatus ?? IncidentStatus.open,
          serverEvidenceCount: value.pendingImages.length,
          pendingImages: value.pendingImages,
        );
        setState(() {
          _incidents = [
            created,
            ..._incidents.where((incident) => incident.id != id),
          ];
        });
      }
      await _loadIncidents();
      if (mounted) _showMessage('Incident INC-$id was created.');
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  Future<void> _updateIncident(HarbourGateway api, IncidentEdit value) async {
    try {
      await api.incidents.updateIncident(value);
      await _loadIncidents();
      if (mounted) _showMessage('INC-${value.incidentId} was updated.');
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  Future<void> _appendIncidentLog(
    HarbourGateway api,
    Incident incident,
    IncidentLog log,
  ) async {
    try {
      await api.incidents.appendIncidentLog(incident, log);
      await _loadIncidents();
      if (mounted) _showMessage('INC-${incident.id} status was updated.');
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  void _showMessage(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? const Color(0xFFB42318) : null,
      ),
    );
  }

  Future<void> _addTask(PortTask value) async {
    final api = _api;
    if (api == null) {
      setState(() => _tasks = [value, ..._tasks]);
      return;
    }
    await _createTask(api, value);
  }

  Future<void> _addTaskLog(PortTask task, TaskLog log) async {
    final api = _api;
    if (api != null) {
      await _appendTaskLog(api, task, log);
      return;
    }
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index < 0) return;
    setState(() {
      _tasks = [..._tasks]..[index] = task.copyWith(logs: [...task.logs, log]);
    });
  }

  Future<void> _assignTasks(
    Set<int> taskIds,
    int assignedUserId,
    String assigneeName,
  ) async {
    final api = _api;
    if (api != null) {
      await _assignTasksOnServer(api, taskIds, assignedUserId, assigneeName);
      return;
    }
    setState(() {
      _tasks = _tasks
          .map(
            (task) => taskIds.contains(task.id)
                ? task.copyWith(
                    userId: assignedUserId,
                    assigneeName: assigneeName,
                  )
                : task,
          )
          .toList();
    });
  }

  Future<void> _loadTasks({bool silent = false}) async {
    final api = _api;
    if (api == null || !mounted) return;

    final activeRequest = _taskRequest;
    if (activeRequest != null) {
      await activeRequest;
      if (!silent && mounted && identical(api, _api)) {
        await _loadTasks();
      }
      return;
    }

    final request = _fetchTasks(api, silent: silent);
    _taskRequest = request;
    try {
      await request;
    } finally {
      if (identical(_taskRequest, request)) _taskRequest = null;
    }
  }

  Future<void> _fetchTasks(HarbourGateway api, {required bool silent}) async {
    try {
      final tasks = await api.tasks.listTasks();
      if (!mounted || !identical(api, _api)) return;
      setState(() => _tasks = tasks);
    } catch (error) {
      if (!mounted || !identical(api, _api) || silent) return;
      _showMessage(HarbourApiException.from(error).message, error: true);
    }
  }

  Future<void> _createTask(HarbourGateway api, PortTask value) async {
    try {
      final id = await api.tasks.createTask(value);
      if (mounted && identical(api, _api)) {
        final created = PortTask(
          id: id,
          userId: value.userId,
          assigneeName: value.assigneeName,
          portId: value.portId,
          portName: value.portName,
          name: value.name,
          description: value.description,
          startAt: value.startAt,
          endAt: value.endAt,
          createdBy: value.createdBy,
          createdByName: value.createdByName,
          createdAt: value.createdAt,
          logs: value.logs,
        );
        setState(() {
          _tasks = [created, ..._tasks.where((task) => task.id != id)];
        });
      }
      await _loadTasks();
      if (mounted) _showMessage('Task TSK-$id was created.');
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  Future<void> _appendTaskLog(
    HarbourGateway api,
    PortTask task,
    TaskLog log,
  ) async {
    try {
      await api.tasks.appendTaskLog(task, log);
      await _loadTasks();
      if (mounted) _showMessage('TSK-${task.id} progress was updated.');
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  Future<void> _assignTasksOnServer(
    HarbourGateway api,
    Set<int> taskIds,
    int assignedUserId,
    String assigneeName,
  ) async {
    try {
      await api.tasks.assignTasks(taskIds, assignedUserId);
      if (mounted && identical(api, _api)) {
        setState(() {
          _tasks = _tasks
              .map(
                (task) => taskIds.contains(task.id)
                    ? task.copyWith(
                        userId: assignedUserId,
                        assigneeName: assigneeName,
                      )
                    : task,
              )
              .toList();
        });
      }
      await _loadTasks();
      if (mounted) {
        _showMessage(
          '${taskIds.length} task${taskIds.length == 1 ? '' : 's'} assigned.',
        );
      }
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  Future<void> _loadNotifications({bool silent = false}) async {
    final api = _api;
    if (api == null || !mounted) return;
    final activeRequest = _notificationRequest;
    if (activeRequest != null) {
      await activeRequest;
      if (!silent && mounted && identical(api, _api)) {
        await _loadNotifications();
      }
      return;
    }

    final request = _fetchNotifications(api, silent: silent);
    _notificationRequest = request;
    try {
      await request;
    } finally {
      if (identical(_notificationRequest, request)) {
        _notificationRequest = null;
      }
    }
  }

  Future<void> _fetchNotifications(
    HarbourGateway api, {
    required bool silent,
  }) async {
    if (!silent) {
      setState(() {
        _notificationLoading = true;
        _notificationError = null;
      });
    }
    try {
      final notificationsFuture = api.notifications.listNotifications();
      final rolesFuture = api.notifications.listNotificationRecipientRoles();
      final notifications = await notificationsFuture;
      final roles = await rolesFuture;
      if (!mounted || !identical(api, _api)) return;
      setState(() {
        _notifications = notifications;
        _notificationRecipientRoles = roles;
        _notificationLoading = false;
        _notificationError = null;
      });
    } catch (error) {
      if (!mounted || !identical(api, _api) || silent) return;
      final message = HarbourApiException.from(error).message;
      setState(() {
        _notificationLoading = false;
        _notificationError = message;
      });
      _showMessage(message, error: true);
    }
  }

  Future<void> _loadMyNotifications({bool silent = false}) async {
    final api = _api;
    if (api == null || !mounted) return;
    final activeRequest = _myNotificationRequest;
    if (activeRequest != null) {
      await activeRequest;
      if (!silent && mounted && identical(api, _api)) {
        await _loadMyNotifications();
      }
      return;
    }

    final request = _fetchMyNotifications(api, silent: silent);
    _myNotificationRequest = request;
    try {
      await request;
    } finally {
      if (identical(_myNotificationRequest, request)) {
        _myNotificationRequest = null;
      }
    }
  }

  Future<void> _fetchMyNotifications(
    HarbourGateway api, {
    required bool silent,
  }) async {
    if (!silent) {
      setState(() {
        _myNotificationLoading = true;
        _myNotificationError = null;
      });
    }
    try {
      final notifications = await api.notifications.listMyNotifications();
      if (!mounted || !identical(api, _api)) return;
      final receivedIds = notifications
          .map((item) => item.notification.id)
          .toSet();
      final newlyReceivedCount = _notificationBaselineLoaded
          ? receivedIds.difference(_knownNotificationIds).length
          : 0;
      setState(() {
        _myNotifications = notifications;
        _knownNotificationIds.addAll(receivedIds);
        if (_notificationBaselineLoaded) {
          if (_section != HarbourSection.notifications) {
            _newNotificationCount += newlyReceivedCount;
          }
        } else {
          _notificationBaselineLoaded = true;
        }
        _myNotificationLoading = false;
        _myNotificationError = null;
      });
    } catch (error) {
      if (!mounted || !identical(api, _api) || silent) return;
      final message = HarbourApiException.from(error).message;
      setState(() {
        _myNotificationLoading = false;
        _myNotificationError = message;
      });
      _showMessage(message, error: true);
    }
  }

  Future<void> _createNotification(NotificationDraft draft) async {
    final api = _api;
    if (api == null) {
      throw const HarbourApiException('Sign in to send notifications.');
    }
    await api.notifications.createNotification(draft);
    await _loadNotifications();
    await _loadMyNotifications(silent: true);
    if (mounted) _showMessage('Notification created and dispatched.');
  }

  Future<HarbourNotificationDetails> _getNotificationDetails(
    int notificationId,
  ) {
    final api = _api;
    if (api == null) {
      return Future.error(
        const HarbourApiException(
          'Notification details require a server connection.',
        ),
      );
    }
    return api.notifications.getNotification(notificationId);
  }

  Future<void> _dispatchNotification(
    int notificationId,
    List<NotificationRecipientInput> recipients,
  ) async {
    final api = _api;
    if (api == null) {
      throw const HarbourApiException('Sign in to send notifications.');
    }
    await api.notifications.dispatchNotification(notificationId, recipients);
    await _loadNotifications();
    await _loadMyNotifications(silent: true);
    if (mounted) _showMessage('Notification dispatched.');
  }

  Future<void> _markNotificationRead(int notificationId) async {
    final api = _api;
    if (api == null) return;
    try {
      await api.notifications.markNotificationRead(notificationId);
      await _loadMyNotifications();
      await _loadNotifications(silent: true);
    } catch (error) {
      if (mounted) {
        _showMessage(HarbourApiException.from(error).message, error: true);
      }
    }
  }

  Future<void> _loadCargos({bool silent = false}) async {
    final api = _api;
    if (api == null || !mounted) return;
    final activeRequest = _cargoRequest;
    if (activeRequest != null) {
      await activeRequest;
      if (!silent && mounted && identical(api, _api)) {
        await _loadCargos();
      }
      return;
    }

    final request = _fetchCargos(api, silent: silent);
    _cargoRequest = request;
    try {
      await request;
    } finally {
      if (identical(_cargoRequest, request)) _cargoRequest = null;
    }
  }

  Future<void> _fetchCargos(HarbourGateway api, {required bool silent}) async {
    if (!silent) {
      setState(() {
        _cargoLoading = true;
        _cargoError = null;
      });
    }
    try {
      final catalogueFuture = api.cargo.listCargos();
      final unitsFuture = api.cargo.listUnitOfMeasures();
      final containersFuture = api.containers.listContainers();
      final containerSizesFuture = api.containers.listContainerSizes();
      final shippingLabelsFuture = api.shipping.listShippingLabels();
      final shippingMovementsFuture = api.shipping.listShippingMovements();
      final catalogue = await catalogueFuture;
      final units = await unitsFuture;
      final containers = await containersFuture;
      final containerSizes = await containerSizesFuture;
      final shippingLabels = await shippingLabelsFuture;
      final shippingMovements = await shippingMovementsFuture;
      if (!mounted || !identical(api, _api)) return;
      setState(() {
        _cargos = catalogue.cargos;
        _containers = containers;
        _containerSizes = containerSizes;
        _shippingLabels = shippingLabels;
        _movements = shippingMovements;
        _cargoUnits = units;
        _cargoLoading = false;
        _cargoError = null;
      });
    } catch (error) {
      if (!mounted || !identical(api, _api) || silent) return;
      final message = HarbourApiException.from(error).message;
      setState(() {
        _cargoLoading = false;
        _cargoError = message;
      });
      _showMessage(message, error: true);
    }
  }

  Future<void> _createCargo(Cargo value) async {
    final api = _api;
    if (api == null) {
      setState(() => _cargos = [value, ..._cargos]);
      return;
    }
    final createdID = await api.cargo.createCargo(value);
    await _loadCargos();
    if (mounted) _showMessage('Cargo CGO-$createdID registered.');
  }

  Future<void> _updateCargo(Cargo value) async {
    final api = _api;
    if (api == null) {
      final index = _cargos.indexWhere((item) => item.id == value.id);
      if (index >= 0) {
        setState(() => _cargos = [..._cargos]..[index] = value);
      }
      return;
    }
    await api.cargo.updateCargo(value);
    await _loadCargos();
    if (mounted) _showMessage('Cargo CGO-${value.id} updated.');
  }

  Future<CargoDetailsSnapshot> _getCargoDetails(int cargoID) {
    final api = _api;
    if (api == null) {
      return Future.error(
        const HarbourApiException('Cargo details require a server connection.'),
      );
    }
    return api.cargo.getCargo(cargoID);
  }

  Future<void> _saveContainer(CargoContainer value) async {
    final index = _containers.indexWhere((item) => item.id == value.id);
    final api = _api;
    if (api == null) {
      setState(() {
        if (index < 0) {
          _containers = [value, ..._containers];
        } else {
          _containers = [..._containers]..[index] = value;
        }
      });
      return;
    }
    if (index < 0) {
      final createdID = await api.containers.createContainer(value);
      await _loadCargos();
      if (mounted) _showMessage('Container CTR-$createdID registered.');
    } else {
      await api.containers.updateContainer(value);
      await _loadCargos();
      if (mounted) _showMessage('Container CTR-${value.id} updated.');
    }
  }

  Future<void> _createShippingLabel(ShippingLabel value) async {
    final api = _api;
    if (api == null) {
      setState(() => _shippingLabels = [value, ..._shippingLabels]);
      return;
    }
    final createdID = await api.shipping.createShippingLabel(value);
    await _loadCargos();
    if (mounted) _showMessage('Shipping label SHP-$createdID created.');
  }

  Future<void> _recordCargoMovement(CargoMovement value) async {
    final api = _api;
    if (api == null) {
      setState(() => _movements = [value, ..._movements]);
      return;
    }
    await api.shipping.progressShippingMovement(value);
    await _loadCargos();
    if (mounted) _showMessage('${value.type.label} operation recorded.');
  }

  Future<void> _editShippingLabel(int labelId, ShippingLabelEdit edit) async {
    final api = _api!;
    await api.shipping.updateShippingLabel(labelId, edit);
    await _loadCargos();
  }

  Future<void> _deleteShippingLabel(int labelId) async {
    final api = _api!;
    await api.shipping.deleteShippingLabel(labelId);
    if (!mounted || !identical(_api, api)) return;
    setState(() {
      _shippingLabels = _shippingLabels
          .where((label) => label.id != labelId)
          .toList();
      _movements = _movements
          .where((movement) => movement.shippingLabelId != labelId)
          .toList();
    });
    await _loadCargos();
  }

  Future<void> _removeShippingLabelPhoto(int itemId, int fileId) async {
    final api = _api!;
    await api.shipping.removeShippingLabelPhoto(itemId, fileId);
    await _loadCargos();
  }

  Future<void> _loadVessels({bool silent = false}) async {
    final api = _api;
    if (api == null || !mounted) return;
    if (!silent) {
      setState(() {
        _vesselLoading = true;
        _vesselError = null;
      });
    }
    try {
      final vessels = await api.vessels.listVessels();
      if (!mounted || !identical(api, _api)) return;
      setState(() {
        _vessels = vessels;
        _vesselLoading = false;
        _vesselError = null;
      });
    } catch (error) {
      if (!mounted || !identical(api, _api) || silent) return;
      final message = HarbourApiException.from(error).message;
      setState(() {
        _vesselLoading = false;
        _vesselError = message;
      });
      _showMessage(message, error: true);
    }
  }

  Future<void> _createVessel(VesselRecord vessel) async {
    final api = _api!;
    final createdId = await api.vessels.createVessel(vessel);
    await _loadVessels();
    if (mounted) _showMessage('Vessel VES-$createdId registered.');
  }

  Future<void> _updateVesselOnServer(VesselRecord vessel) async {
    final api = _api!;
    await api.vessels.updateVessel(vessel);
    await _loadVessels();
  }

  Future<void> _updateVesselStatusOnServer(VesselRecord vessel) async {
    final gateway = _api!.vessels;
    if (gateway is VesselStatusGateway) {
      await (gateway as VesselStatusGateway).updateNavigationStatus(vessel);
    } else {
      await gateway.updateVessel(vessel);
    }
    _updateVessel(vessel);
    await _loadVessels();
  }

  Future<void> _deleteVessel(int vesselId) async {
    final api = _api!;
    await api.vessels.deleteVessel(vesselId);
    await _loadVessels();
  }

  void _updateVessel(VesselRecord value) {
    final index = _vessels.indexWhere((item) => item.id == value.id);
    if (index < 0) return;
    setState(() => _vessels = [..._vessels]..[index] = value);
  }

  List<InfrastructureRecord> _infrastructureOf(String type) => ControlMockData
      .infrastructures
      .where((record) => record.type == type)
      .toList();

  Future<void> _confirmLogout(BuildContext context, VoidCallback logout) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.logout_rounded, color: Color(0xFF0B6E75)),
        title: const Text('Log out of Harbour?'),
        content: const Text(
          'You will return to the sign-in page. Your server, tenant and email will remain filled in.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            key: const ValueKey('confirm-logout-button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) logout();
  }

  Widget _cargoPage({
    required String pageKey,
    required CargoView initialView,
  }) => CargoPage(
    key: ValueKey(pageKey),
    cargos: _cargos,
    containers: _containers,
    labels: _shippingLabels,
    movements: _movements,
    unitOfMeasures: _cargoUnits,
    containerSizes: _containerSizes,
    loading: _cargoLoading,
    errorMessage: _cargoError,
    onRefresh: _loadCargos,
    onGetCargoDetails: _getCargoDetails,
    onGetMovementDetails: _api?.shipping.getShippingMovement,
    movementGateway: _api?.shipping,
    onMovementChanged: () => _loadCargos(silent: true),
    onViewShippingFile: _api?.shipping.viewFile,
    onCreateCargo: _createCargo,
    onUpdateCargo: _updateCargo,
    onSaveContainer: _saveContainer,
    onViewSelected: (view) => _select(switch (view) {
      CargoView.overview => HarbourSection.cargo,
      CargoView.catalogue => HarbourSection.cargoRecords,
      CargoView.containers => HarbourSection.cargoContainers,
      CargoView.movements => HarbourSection.cargoTracking,
      CargoView.shippingLabels => HarbourSection.shippingLabels,
    }),
    availableViews: const [
      CargoView.overview,
      CargoView.catalogue,
      CargoView.containers,
      CargoView.movements,
    ],
    initialView: initialView,
  );

  Future<void> _loadOverview() async {
    final api = _api;
    final portId = _dashboardPortId;
    if (api is! DashboardSource || portId == null) return;
    final generation = ++_overviewGeneration;
    setState(() => _overviewLoading = true);
    try {
      final overview = await (api as DashboardSource).dashboards.getOverview(
        portId,
      );
      if (!mounted ||
          generation != _overviewGeneration ||
          !identical(api, _api)) {
        return;
      }
      setState(() {
        _overview = overview;
        _overviewError = null;
      });
    } catch (error) {
      if (!mounted ||
          generation != _overviewGeneration ||
          !identical(api, _api)) {
        return;
      }
      setState(() {
        _overviewError = HarbourApiException.from(error).message;
      });
    } finally {
      if (mounted &&
          generation == _overviewGeneration &&
          identical(api, _api)) {
        setState(() => _overviewLoading = false);
      }
    }
  }

  Future<void> _loadDashboardLayout() async {
    final key = _layoutKey;
    final api = _api;
    if (key == null) return;
    final generation = ++_layoutGeneration;
    _layoutLoading = true;
    _layoutError = null;
    try {
      if (api is DashboardSource && api is PortSource) {
        if (_dashboardPorts.isEmpty) {
          final ports = await (api as PortSource).ports.loadPorts();
          if (!mounted ||
              generation != _layoutGeneration ||
              !identical(api, _api)) {
            return;
          }
          _dashboardPorts = ports.where((p) => p.type == 'Port').toList();
          _dashboardPortId ??= _dashboardPorts.isEmpty
              ? null
              : _dashboardPorts.first.id;
        }
        final portId = _dashboardPortId;
        if (portId != null) {
          final details = await (api as DashboardSource).dashboards.loadLayout(
            portId,
          );
          if (!mounted ||
              generation != _layoutGeneration ||
              !identical(api, _api)) {
            return;
          }
          final layouts = details?.layouts.toList()
            ?..sort((a, b) => a.position.compareTo(b.position));
          final layout =
              layouts?.map((item) => item.component).toList() ??
              (portId == _dashboardPorts.first.id
                  ? await _layoutStore.load(key)
                  : null);
          if (!mounted ||
              generation != _layoutGeneration ||
              !identical(api, _api)) {
            return;
          }
          // Saving a shared port default creates a personal copy.
          _serverDashboardId =
              details != null &&
                  !details.isPortDefault &&
                  details.dashboard.createdBy.id.toInt() == api!.currentUserId
              ? details.dashboard.id.toInt()
              : null;
          _dashboardLayout = layout;
          unawaited(_loadOverview());
        }
      } else {
        final layout = await _layoutStore.load(key);
        if (!mounted ||
            generation != _layoutGeneration ||
            !identical(api, _api)) {
          return;
        }
        _dashboardLayout = layout;
      }
      setState(() => _layoutLoading = false);
    } catch (error) {
      if (!mounted ||
          generation != _layoutGeneration ||
          !identical(api, _api)) {
        return;
      }
      setState(() {
        _layoutLoading = false;
        _layoutError =
            'Could not load your saved dashboard. ${HarbourApiException.from(error).message}';
      });
    }
  }

  Future<void> _saveDashboardLayout(List<String> layout) async {
    final key = _layoutKey;
    final api = _api;
    final portId = _dashboardPortId;
    if (api != null && key == null) {
      throw StateError('Account identity is unavailable. Sign in again.');
    }
    setState(() => _dashboardSaving = true);
    try {
      if (api is DashboardSource) {
        if (portId == null) {
          throw StateError('Create a port before saving a dashboard.');
        }
        final id = await (api as DashboardSource).dashboards.saveLayout(
          portId,
          layout,
          dashboardId: _serverDashboardId,
        );
        if (!mounted ||
            key != _layoutKey ||
            !identical(api, _api) ||
            portId != _dashboardPortId) {
          return;
        }
        _serverDashboardId = id;
      } else if (key != null) {
        await _layoutStore.save(key, layout);
      }
      if (!mounted || key != _layoutKey || !identical(api, _api)) return;
      setState(() => _dashboardLayout = List<String>.of(layout));
    } finally {
      if (mounted && identical(api, _api)) {
        setState(() => _dashboardSaving = false);
      }
    }
  }

  void _changeDashboardPort(int? id) {
    if (id == null || id == _dashboardPortId || _dashboardSaving) return;
    setState(() {
      _dashboardPortId = id;
      _dashboardLayout = null;
      _serverDashboardId = null;
      _overview = null;
      _overviewError = null;
      _overviewGeneration++;
      _layoutLoading = true;
    });
    unawaited(_loadDashboardLayout());
  }

  Widget _page() => switch (_section) {
    HarbourSection.dashboard || HarbourSection.dashboardSettings =>
      _layoutLoading
          ? const Center(child: CircularProgressIndicator())
          : _layoutError != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_layoutError!),
                  TextButton(
                    onPressed: () {
                      setState(() => _layoutLoading = true);
                      _loadDashboardLayout();
                    },
                    child: const Text('Retry layout'),
                  ),
                ],
              ),
            )
          : SystemDashboardPage(
              key: ValueKey('dashboard-$_layoutKey-$_dashboardPortId'),
              overview: _overview,
              overviewLoading: _overviewLoading,
              overviewError: _overviewError,
              serverOverview: _api is DashboardSource,
              canCustomize:
                  _api is! DashboardSource || _dashboardPortId != null,
              portSelector: _api is DashboardSource
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _dashboardPorts.isEmpty
                          ? const Text(
                              'Create a port to view operational statistics and save a layout.',
                            )
                          : DropdownButtonFormField<int>(
                              key: ValueKey(_dashboardPortId),
                              initialValue: _dashboardPortId,
                              decoration: const InputDecoration(
                                labelText: 'Port',
                              ),
                              items: _dashboardPorts
                                  .map(
                                    (port) => DropdownMenuItem(
                                      value: port.id,
                                      child: Text(port.name),
                                    ),
                                  )
                                  .toList(),
                              onChanged: _dashboardSaving
                                  ? null
                                  : _changeDashboardPort,
                            ),
                    )
                  : null,
              incidents: _incidents
                  .where(
                    (item) =>
                        _dashboardPortId == null ||
                        item.portId == _dashboardPortId,
                  )
                  .toList(),
              tasks: _tasks
                  .where(
                    (item) =>
                        _dashboardPortId == null ||
                        item.portId == _dashboardPortId,
                  )
                  .toList(),
              cargos: _cargos,
              movements: _movements,
              companyCount: _resourceCounts?.companyCount.toInt(),
              userCount: _resourceCounts?.userCount.toInt(),
              infrastructureCount: _resourceCounts?.infrastructureCount.toInt(),
              resourceLoading: _resourceLoading,
              resourceError: _resourceError,
              onRefreshResources: _loadResourceCounts,
              vessels: _vessels,
              onOpenIncidents: () => _select(HarbourSection.incidents),
              onOpenTasks: () => _select(HarbourSection.tasks),
              onOpenVessels: () => _select(HarbourSection.vessels),
              onOpenCargo: () => _select(HarbourSection.cargo),
              onOpenNotifications: () => _select(HarbourSection.notifications),
              unreadNotificationCount: _myNotifications
                  .where((item) => !item.isRead)
                  .length,
              onOpenReports: () => _select(HarbourSection.reports),
              layout: _dashboardLayout,
              onSaveLayout: _saveDashboardLayout,
            ),
    HarbourSection.reports => ReportsPage(gateway: _api?.reports),
    HarbourSection.notifications => NotificationsPage(
      administration: _api is AdministrationSource
          ? (_api as AdministrationSource).administration
          : null,
      notifications: _notifications,
      recipientRoles: _notificationRecipientRoles,
      loading: _notificationLoading,
      errorMessage: _notificationError,
      onRefresh: _loadNotifications,
      onCreate: _createNotification,
      onGetDetails: _getNotificationDetails,
      onDispatch: _dispatchNotification,
    ),
    HarbourSection.map => SystemMapPage(
      gateway: _api is PortSource ? (_api as PortSource).ports : null,
      infrastructures: ControlMockData.infrastructures,
      vessels: _vessels,
    ),
    HarbourSection.port => PortManagementPage(
      key: const ValueKey('port-management'),
      connected: _api != null,
      gateway: _api is PortSource ? (_api as PortSource).ports : null,
      records: _infrastructurePreview,
      onChanged: (value) => setState(() => _infrastructurePreview = value),
    ),
    HarbourSection.terminals => ControlInfrastructurePage(
      key: const ValueKey('terminal-records'),
      infrastructures: _infrastructureOf('Terminal'),
      vessels: _vessels,
    ),
    HarbourSection.wharfs => ControlInfrastructurePage(
      key: const ValueKey('wharf-records'),
      infrastructures: _infrastructureOf('Wharf'),
      vessels: _vessels,
    ),
    HarbourSection.berths => ControlInfrastructurePage(
      key: const ValueKey('berth-records'),
      infrastructures: _infrastructureOf('Berth'),
      vessels: _vessels,
    ),
    HarbourSection.anchorages => ControlInfrastructurePage(
      key: const ValueKey('anchorage-records'),
      infrastructures: _infrastructureOf('Anchorage'),
      vessels: _vessels,
    ),
    HarbourSection.channels => ControlInfrastructurePage(
      key: const ValueKey('channel-records'),
      infrastructures: _infrastructureOf('Channel'),
      vessels: _vessels,
    ),
    HarbourSection.storage => PortManagementPage(
      key: const ValueKey('storage-management'),
      gateway: _api is PortSource ? (_api as PortSource).ports : null,
      connected: _api != null,
      storageGateway: _api is StorageSource
          ? (_api as StorageSource).storage
          : null,
      storage: true,
      records: _infrastructurePreview,
      onChanged: (value) => setState(() => _infrastructurePreview = value),
    ),
    HarbourSection.activities => _NavigationOverviewPage(
      title: 'Operational activities',
      description:
          'Review incident handling and daily task activity from one starting page.',
      links: [
        _OverviewLink(
          section: HarbourSection.incidents,
          value: '${_incidents.length}',
          helper: 'Incident records',
        ),
        _OverviewLink(
          section: HarbourSection.tasks,
          value: '${_tasks.length}',
          helper: 'Operational tasks',
        ),
      ],
      onSelected: _select,
      content: _ActivitiesTaskCalendar(
        tasks: _tasks,
        onOpenTasks: () => _select(HarbourSection.tasks),
      ),
    ),
    HarbourSection.incidents => IncidentPage(
      gateway: _api?.incidents,
      incidents: _incidents,
      loading: _incidentLoading,
      errorMessage: _incidentError,
      onRefresh: _loadIncidents,
      onCreate: _addIncident,
      onEdit: _editIncident,
      onAddLog: _addIncidentLog,
      onViewFile: _viewIncidentFile,
    ),
    HarbourSection.tasks => TaskPage(
      ports: _api is PortSource ? (_api as PortSource).ports : null,
      onRefresh: _loadTasks,
      administration: _api is AdministrationSource
          ? (_api as AdministrationSource).administration
          : null,
      tasks: _tasks,
      onCreate: _addTask,
      onAddLog: _addTaskLog,
      onAssign: _assignTasks,
    ),
    HarbourSection.arrivals ||
    HarbourSection.requests ||
    HarbourSection.cargoRequestHistory ||
    HarbourSection.shippingLabels => CargoPage(
      key: const ValueKey('shipping-labels-page'),
      cargos: _cargos,
      containers: _containers,
      labels: _shippingLabels,
      movements: _movements,
      unitOfMeasures: _cargoUnits,
      loading: _cargoLoading,
      errorMessage: _cargoError,
      onRefresh: _loadCargos,
      onGetCargoDetails: _getCargoDetails,
      onCreateShippingLabel: _createShippingLabel,
      onGetShippingFormOptions: _api?.shipping.getShippingListFormOptions,
      onGetShippingLabel: _api?.shipping.getShippingLabel,
      onUpdateShippingItem: _api == null
          ? null
          : (id, {cargoId, remarks, photos = const []}) async {
              await _api!.shipping.updateShippingItem(
                id,
                cargoId: cargoId,
                remarks: remarks,
                photos: photos,
              );
              await _loadCargos(silent: true);
            },
      onRemoveShippingItem: _api == null
          ? null
          : (id) async {
              await _api!.shipping.removeShippingItem(id);
              await _loadCargos(silent: true);
            },
      onEditShippingLabel: _api == null ? null : _editShippingLabel,
      onDeleteShippingLabel: _api == null ? null : _deleteShippingLabel,
      onRemoveShippingLabelPhoto: _api == null
          ? null
          : _removeShippingLabelPhoto,
      onGetMovementDetails: _api?.shipping.getShippingMovement,
      movementGateway: _api?.shipping,
      onMovementChanged: () => _loadCargos(silent: true),
      onViewShippingFile: _api?.shipping.viewFile,
      availableViews: const [CargoView.shippingLabels, CargoView.movements],
      initialView: CargoView.shippingLabels,
    ),
    HarbourSection.vessels => ControlRegisteredVesselsPage(
      vessels: _vessels,
      onVesselChanged: _updateVessel,
      onCreate: _api == null ? null : _createVessel,
      onUpdate: _api == null ? null : _updateVesselOnServer,
      onDelete: _api == null ? null : _deleteVessel,
      onRefresh: _loadVessels,
      loading: _vesselLoading,
      errorMessage: _vesselError,
    ),
    HarbourSection.shipLog => ControlShipLogPage(
      vessels: _vessels,
      onUpdate: _api == null ? null : _updateVesselStatusOnServer,
    ),
    HarbourSection.cargo => _cargoPage(
      pageKey: 'cargo-overview-page',
      initialView: CargoView.overview,
    ),
    HarbourSection.cargoRecords => _cargoPage(
      pageKey: 'cargo-records-page',
      initialView: CargoView.catalogue,
    ),
    HarbourSection.cargoContainers => _cargoPage(
      pageKey: 'cargo-containers-page',
      initialView: CargoView.containers,
    ),
    HarbourSection.cargoTracking => _cargoPage(
      pageKey: 'cargo-tracking-page',
      initialView: CargoView.movements,
    ),
    HarbourSection.companies => ControlOrganizationPage(
      gateway: _api?.companies,
      onChanged: _loadResourceCounts,
    ),
    HarbourSection.account => AccountPage(gateway: _api?.account),
    HarbourSection.users ||
    HarbourSection.roles ||
    HarbourSection.policies => UsersPage(
      gateway: _api is AdministrationSource
          ? (_api as AdministrationSource).administration
          : null,
      currentUserId: _api?.currentUserId,
      onImpersonate: HarbourAuthScope.maybeOf(context)?.impersonate,
    ),
  };

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final authScope = HarbourAuthScope.maybeOf(context);
      final onLogout = authScope == null
          ? null
          : () => _confirmLogout(context, authScope.logout);
      if (constraints.maxWidth < 800) {
        return Column(
          children: [
            if (authScope?.actingUserId != null)
              MaterialBanner(
                content: Text('Acting as user #${authScope!.actingUserId}'),
                actions: [
                  TextButton(
                    onPressed: authScope.stopImpersonating,
                    child: const Text('Return to my account'),
                  ),
                ],
              ),
            Expanded(
              child: MobileOperationsShell(
                incidents: _incidents,
                tasks: _tasks,
                cargos: _cargos,
                shippingLabels: _shippingLabels,
                movements: _movements,
                staffId: _api?.currentUserId ?? 201,
                notifications: _myNotifications,
                notificationLoading: _myNotificationLoading,
                notificationErrorMessage: _myNotificationError,
                accountGateway: _api?.account,
                incidentGateway: _api?.incidents,
                onIncidentChanged: _loadIncidents,
                onRefreshNotifications: _loadMyNotifications,
                onMarkNotificationRead: _markNotificationRead,
                onCreateIncident: _addIncident,
                onAddIncidentLog: _addIncidentLog,
                onAddTaskLog: _addTaskLog,
                onCreateMovement: _recordCargoMovement,
                onListMovementVessels: _api?.shipping.listMovementVessels,
                onGetMovementDetails: _api?.shipping.getShippingMovement,
                movementGateway: _api?.shipping,
                onMovementChanged: () => _loadCargos(silent: true),
                onViewMovementFile: _api?.shipping.viewFile,
                onGetCargoDetails: _api == null ? null : _getCargoDetails,
                onLogout: onLogout,
              ),
            ),
          ],
        );
      }

      return Scaffold(
        body: Row(
          children: [
            _HarbourNavigation(
              selected: _section,
              onSelected: _select,
              onLogout: onLogout,
            ),
            Expanded(
              child: Column(
                children: [
                  if (authScope?.actingUserId != null)
                    MaterialBanner(
                      content: Text(
                        'Acting as user #${authScope!.actingUserId}',
                      ),
                      leading: const Icon(Icons.person_search),
                      actions: [
                        TextButton(
                          onPressed: authScope.stopImpersonating,
                          child: const Text('Return to my account'),
                        ),
                      ],
                    ),
                  _PageHeader(
                    section: _section,
                    newNotificationCount: _newNotificationCount,
                    onOpenNotifications: () =>
                        _select(HarbourSection.notifications),
                  ),
                  Expanded(
                    child: KeyedSubtree(
                      key: ValueKey(_section),
                      child: _page(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _OverviewLink {
  const _OverviewLink({
    required this.section,
    required this.value,
    required this.helper,
  });

  final HarbourSection section;
  final String value;
  final String helper;
}

class _ActivitiesTaskCalendar extends StatefulWidget {
  const _ActivitiesTaskCalendar({
    required this.tasks,
    required this.onOpenTasks,
  });

  final List<PortTask> tasks;
  final VoidCallback onOpenTasks;

  @override
  State<_ActivitiesTaskCalendar> createState() =>
      _ActivitiesTaskCalendarState();
}

class _ActivitiesTaskCalendarState extends State<_ActivitiesTaskCalendar> {
  late DateTime _visibleMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month);
  }

  void _showToday() {
    final now = DateTime.now();
    setState(() => _visibleMonth = DateTime(now.year, now.month));
  }

  @override
  Widget build(BuildContext context) => Card(
    key: const ValueKey('activities-task-calendar'),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 16, 14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2F3F1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.calendar_month_outlined,
                  color: Color(0xFF0B737A),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Task calendar',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${widget.tasks.length} operational tasks · select a task to open the full task workspace',
                      style: const TextStyle(
                        color: Color(0xFF74848F),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: widget.onOpenTasks,
                icon: const Icon(Icons.open_in_new_rounded, size: 17),
                label: const Text('Open tasks'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        SizedBox(
          height: 680,
          child: TaskCalendarView(
            month: _visibleMonth,
            tasks: widget.tasks,
            onTaskSelected: (_) => widget.onOpenTasks(),
            onPreviousMonth: () => setState(
              () => _visibleMonth = DateTime(
                _visibleMonth.year,
                _visibleMonth.month - 1,
              ),
            ),
            onNextMonth: () => setState(
              () => _visibleMonth = DateTime(
                _visibleMonth.year,
                _visibleMonth.month + 1,
              ),
            ),
            onToday: _showToday,
          ),
        ),
      ],
    ),
  );
}

class _NavigationOverviewPage extends StatelessWidget {
  const _NavigationOverviewPage({
    required this.title,
    required this.description,
    required this.links,
    required this.onSelected,
    this.content,
  });

  final String title;
  final String description;
  final List<_OverviewLink> links;
  final ValueChanged<HarbourSection> onSelected;
  final Widget? content;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDAEFEE),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.space_dashboard_outlined,
                    color: Color(0xFF0B737A),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: const TextStyle(
                          color: Color(0xFF6F7F8B),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 1000
                ? 3
                : constraints.maxWidth >= 620
                ? 2
                : 1;
            final width =
                (constraints.maxWidth - ((columns - 1) * 14)) / columns;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: links
                  .map(
                    (link) => SizedBox(
                      width: width,
                      child: Card(
                        child: InkWell(
                          key: ValueKey('overview-${link.section.name}'),
                          onTap: () => onSelected(link.section),
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF0F6F7),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    link.section.icon,
                                    color: const Color(0xFF0B737A),
                                  ),
                                ),
                                const SizedBox(width: 13),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        link.section.label,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${link.value} · ${link.helper}',
                                        style: const TextStyle(
                                          color: Color(0xFF74848F),
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
        if (content != null) ...[const SizedBox(height: 18), content!],
      ],
    ),
  );
}

class _HarbourNavigation extends StatefulWidget {
  const _HarbourNavigation({
    required this.selected,
    required this.onSelected,
    this.onLogout,
  });

  final HarbourSection selected;
  final ValueChanged<HarbourSection> onSelected;
  final VoidCallback? onLogout;

  @override
  State<_HarbourNavigation> createState() => _HarbourNavigationState();
}

class _HarbourNavigationState extends State<_HarbourNavigation> {
  bool _activitiesExpanded = false;
  bool _vesselsExpanded = false;
  bool _cargoExpanded = false;

  @override
  void didUpdateWidget(covariant _HarbourNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected == widget.selected) return;
    if ({
      HarbourSection.activities,
      HarbourSection.incidents,
      HarbourSection.tasks,
    }.contains(widget.selected)) {
      _activitiesExpanded = true;
    } else if ({
      HarbourSection.vessels,
      HarbourSection.shipLog,
    }.contains(widget.selected)) {
      _vesselsExpanded = true;
    } else if ({
      HarbourSection.cargo,
      HarbourSection.cargoRecords,
      HarbourSection.cargoContainers,
      HarbourSection.cargoTracking,
      HarbourSection.cargoRequestHistory,
    }.contains(widget.selected)) {
      _cargoExpanded = true;
    }
  }

  Widget _item(HarbourSection section, {bool nested = false}) =>
      _NavigationItem(
        section: section,
        selected: widget.selected,
        onSelected: widget.onSelected,
        nested: nested,
      );

  @override
  Widget build(BuildContext context) => Container(
    width: 260,
    color: const Color(0xFF0A2033),
    child: SafeArea(
      child: Column(
        children: [
          const _BrandHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _item(HarbourSection.dashboard),
                  _item(HarbourSection.map),
                  _item(HarbourSection.port),
                  _item(HarbourSection.storage),
                  _NavigationGroupLabel(
                    section: HarbourSection.activities,
                    selected: widget.selected,
                    onSelected: (section) {
                      setState(() => _activitiesExpanded = true);
                      widget.onSelected(section);
                    },
                    expanded: _activitiesExpanded,
                    onToggle: () => setState(
                      () => _activitiesExpanded = !_activitiesExpanded,
                    ),
                  ),
                  if (_activitiesExpanded) ...[
                    _item(HarbourSection.incidents, nested: true),
                    _item(HarbourSection.tasks, nested: true),
                  ],
                  _item(HarbourSection.shippingLabels),
                  _NavigationGroupLabel(
                    section: HarbourSection.vessels,
                    selected: widget.selected,
                    onSelected: (section) {
                      setState(() => _vesselsExpanded = true);
                      widget.onSelected(section);
                    },
                    expanded: _vesselsExpanded,
                    onToggle: () =>
                        setState(() => _vesselsExpanded = !_vesselsExpanded),
                  ),
                  if (_vesselsExpanded)
                    _item(HarbourSection.shipLog, nested: true),
                  _NavigationGroupLabel(
                    section: HarbourSection.cargo,
                    selected: widget.selected,
                    onSelected: (section) {
                      setState(() => _cargoExpanded = true);
                      widget.onSelected(section);
                    },
                    expanded: _cargoExpanded,
                    onToggle: () =>
                        setState(() => _cargoExpanded = !_cargoExpanded),
                  ),
                  if (_cargoExpanded) ...[
                    _item(HarbourSection.cargoRecords, nested: true),
                    _item(HarbourSection.cargoContainers, nested: true),
                    _item(HarbourSection.cargoTracking, nested: true),
                  ],
                  _item(HarbourSection.companies),
                  _item(HarbourSection.users),
                ],
              ),
            ),
          ),
          _SignedInUser(
            onAccount: () => widget.onSelected(HarbourSection.account),
            onLogout: widget.onLogout,
          ),
        ],
      ),
    ),
  );
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 82,
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0xFF16A3A8),
              borderRadius: BorderRadius.all(Radius.circular(13)),
            ),
            child: SizedBox(
              width: 43,
              height: 43,
              child: Icon(Icons.anchor_rounded, color: Colors.white),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HARBOUR',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  'MANAGEMENT SYSTEM',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xFF89A0B3),
                    fontSize: 9,
                    letterSpacing: 1.1,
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

class _NavigationGroupLabel extends StatelessWidget {
  const _NavigationGroupLabel({
    required this.section,
    required this.selected,
    required this.onSelected,
    required this.expanded,
    required this.onToggle,
  });

  final HarbourSection section;
  final HarbourSection selected;
  final ValueChanged<HarbourSection> onSelected;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final active = section == selected;
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Material(
        color: active ? const Color(0xFF123F52) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                key: ValueKey('nav-group-${section.name}'),
                onTap: () => onSelected(section),
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(10),
                ),
                child: SizedBox(
                  height: 43,
                  child: Row(
                    children: [
                      const SizedBox(width: 12),
                      Icon(
                        section.icon,
                        size: 19,
                        color: active
                            ? const Color(0xFF50D2CF)
                            : const Color(0xFFA2B3C2),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          section.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: active
                                ? Colors.white
                                : const Color(0xFFC3CFD9),
                            fontSize: 13,
                            fontWeight: active
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              key: ValueKey('nav-group-toggle-${section.name}'),
              tooltip: expanded
                  ? 'Collapse ${section.label}'
                  : 'Expand ${section.label}',
              onPressed: onToggle,
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints.tightFor(width: 43, height: 43),
              padding: EdgeInsets.zero,
              icon: AnimatedRotation(
                turns: expanded ? 0.5 : 0,
                duration: const Duration(milliseconds: 160),
                child: Icon(
                  Icons.expand_more_rounded,
                  size: 19,
                  color: active
                      ? const Color(0xFF50D2CF)
                      : const Color(0xFFA2B3C2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.section,
    required this.selected,
    required this.onSelected,
    this.nested = false,
  });

  final HarbourSection section;
  final HarbourSection selected;
  final ValueChanged<HarbourSection> onSelected;
  final bool nested;

  @override
  Widget build(BuildContext context) {
    final active = section == selected;
    final backgroundColor = active
        ? (nested ? const Color(0xFF185064) : const Color(0xFF123F52))
        : (nested ? const Color(0xFF102B3E) : Colors.transparent);
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          key: ValueKey('nav-${section.name}'),
          onTap: () => onSelected(section),
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 43,
            child: Row(
              children: [
                SizedBox(width: nested ? 25 : 12),
                Icon(
                  section.icon,
                  size: 19,
                  color: active
                      ? const Color(0xFF50D2CF)
                      : nested
                      ? const Color(0xFF8198AA)
                      : const Color(0xFFA2B3C2),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    section.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: active
                          ? Colors.white
                          : nested
                          ? const Color(0xFFA8B8C5)
                          : const Color(0xFFC3CFD9),
                      fontSize: 13,
                      fontWeight: active
                          ? FontWeight.w700
                          : nested
                          ? FontWeight.w400
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SignedInUser extends StatelessWidget {
  const _SignedInUser({required this.onAccount, this.onLogout});

  final VoidCallback onAccount;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(14, 6, 14, 14),
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
      color: const Color(0xFF102C42),
      borderRadius: BorderRadius.circular(13),
    ),
    child: Row(
      children: [
        const CircleAvatar(
          radius: 18,
          backgroundColor: Color(0xFFDBEEF0),
          child: Text(
            'PA',
            style: TextStyle(
              color: Color(0xFF0B6E75),
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: InkWell(
            onTap: onAccount,
            borderRadius: BorderRadius.circular(8),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'My Account',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  Text(
                    'View personal profile',
                    style: TextStyle(color: Color(0xFF89A0B3), fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (onLogout != null)
          IconButton(
            key: const ValueKey('desktop-logout-button'),
            tooltip: 'Log out',
            onPressed: onLogout,
            visualDensity: VisualDensity.compact,
            style: IconButton.styleFrom(
              foregroundColor: const Color(0xFFB8C8D3),
              hoverColor: const Color(0xFF183E54),
            ),
            icon: const Icon(Icons.logout_rounded, size: 19),
          ),
      ],
    ),
  );
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({
    required this.section,
    required this.newNotificationCount,
    required this.onOpenNotifications,
  });

  final HarbourSection section;
  final int newNotificationCount;
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) => Container(
    height: 82,
    padding: const EdgeInsets.symmetric(horizontal: 28),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: Color(0xFFE4EAF1))),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                section.label,
                style: const TextStyle(
                  color: Color(0xFF162636),
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                section.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF738292), fontSize: 12),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Open notifications',
          onPressed: onOpenNotifications,
          icon: Badge(
            isLabelVisible: newNotificationCount > 0,
            label: Text('$newNotificationCount'),
            child: const Icon(Icons.notifications_none_rounded),
          ),
        ),
      ],
    ),
  );
}
