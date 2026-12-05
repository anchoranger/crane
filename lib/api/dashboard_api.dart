import 'package:connectrpc/connect.dart' as connect;
import 'package:fixnum/fixnum.dart';
import '../gen/harbour/dashboard/v1/service.connect.client.dart';
import '../gen/harbour/dashboard/v1/service.pb.dart' as d;
import '../gen/harbour/dashboard/v1/get_dashboard.pb.dart' as d;
import '../gen/harbour/dashboard/v1/create_dashboard.pb.dart' as d;
import '../gen/harbour/dashboard/v1/update_dashboard.pb.dart' as d;
import '../gen/harbour/types/v1/pagination.pb.dart';
import 'harbour_api.dart' show HarbourApiException;

abstract interface class DashboardSource {
  DashboardGateway get dashboards;
}

abstract interface class DashboardGateway {
  Future<d.OperationalOverview> getOverview(int portId);
  Future<d.DashboardDetails?> loadLayout(int portId);
  Future<int> saveLayout(int portId, List<String> blocks, {int? dashboardId});
}

// Stable component IDs shared with the Dashboard service. Never reorder IDs.
const dashboardComponentIds = <String, int>{
  'incidents': 1,
  'tasks': 2,
  'entries': 3,
  'vessels': 4,
  'cargo': 5,
  'notifications': 6,
  'infrastructure': 7,
  'users': 8,
  'companies': 9,
  'recent_incidents': 10,
  'vessel_attention': 11,
  'incident_summary': 12,
  'activity': 13,
};

final class ConnectDashboardGateway implements DashboardGateway {
  ConnectDashboardGateway(connect.Transport transport)
    : _user = UserDashboardServiceClient(transport),
      _client = DashboardServiceClient(transport);
  final UserDashboardServiceClient _user;
  final DashboardServiceClient _client;

  @override
  Future<d.OperationalOverview> getOverview(int portId) async {
    try {
      final response = await _user.getOperationalOverview(
        d.GetOperationalOverviewRequest(
          portId: Int64(portId),
          numberOfRecents: 6,
        ),
      );
      if (!response.hasOverview()) {
        throw StateError('Missing dashboard overview.');
      }
      return response.overview;
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<d.DashboardDetails?> loadLayout(int portId) async {
    try {
      // Prefer a personal layout; otherwise use the port default. Each query
      // needs only its first match, regardless of how many dashboards exist.
      var result = await _client.listDashboards(
        d.ListDashboardsRequest(
          portId: [Int64(portId)],
          isMyPreference: true,
          pagination: PaginationRequest(page: 1, pageSize: 1),
        ),
      );
      if (result.details.isEmpty) {
        result = await _client.listDashboards(
          d.ListDashboardsRequest(
            portId: [Int64(portId)],
            isPortDefault: true,
            pagination: PaginationRequest(page: 1, pageSize: 1),
          ),
        );
      }
      if (result.details.isEmpty) return null;
      final response = await _client.getDashboard(
        d.GetDashboardRequest(id: result.details.first.info.id),
      );
      if (!response.hasDetails() ||
          response.details.dashboard.port.id != Int64(portId)) {
        throw StateError('Invalid saved dashboard.');
      }
      return response.details;
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<int> saveLayout(
    int portId,
    List<String> blocks, {
    int? dashboardId,
  }) async {
    try {
      final layouts = <d.DashboardLayoutInput>[];
      for (final (position, block) in blocks.indexed) {
        final componentId = dashboardComponentIds[block];
        if (componentId == null) {
          throw ArgumentError('Unknown dashboard block: $block');
        }
        layouts.add(
          d.DashboardLayoutInput(
            componentId: Int64(componentId),
            title: block.replaceAll('_', ' '),
            position: position,
          ),
        );
      }
      if (dashboardId != null) {
        await _client.updateDashboard(
          d.UpdateDashboardRequest(
            id: Int64(dashboardId),
            info: d.UpdateDashboard(layouts: layouts),
          ),
        );
        return dashboardId;
      }
      // Creation and selecting the new personal preference are atomic on server.
      final response = await _client.createDashboard(
        d.CreateDashboardRequest(
          info: d.CreateDashboard(
            name: 'My dashboard',
            portId: Int64(portId),
            layouts: layouts,
          ),
        ),
      );
      return response.createdId.toInt();
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }
}
