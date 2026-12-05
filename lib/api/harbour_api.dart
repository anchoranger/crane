import 'dashboard_api.dart';
import '../auth/session_store.dart';
import 'storage_api.dart';
import 'port_api.dart';
import 'administration_api.dart';
import 'account_security_api.dart';
import '../gen/harbour/tenant/v1/service.connect.client.dart';
import '../gen/harbour/tenant/v1/service.pb.dart' as tenantv1;
import '../gen/harbour/report/v1/service.connect.client.dart';
import '../gen/harbour/report/v1/service.pb.dart' as reportv1;
import '../gen/harbour/shipping/common/v1/update_shipping_item.pb.dart'
    as shippingedit;
import '../gen/harbour/shipping/movement/v1/update_shipping_movement_info.pb.dart'
    as movementedit;
import '../gen/harbour/dashboard/v1/service.connect.client.dart';
import '../gen/harbour/dashboard/v1/service.pb.dart' as dashboardv1;
import 'dart:convert';
import '../gen/harbour/company/v1/service.connect.client.dart';
import '../gen/harbour/company/v1/service.pb.dart' as companyv1;
import '../gen/harbour/address/v1/service.connect.client.dart';
import '../gen/harbour/address/v1/service.pb.dart' as addressv1;
import '../gen/harbour/types/v1/address.pb.dart' as typesv1;
import 'dart:typed_data';

import 'package:connectrpc/connect.dart' as connect;
import 'package:connectrpc/http2.dart' as http2;
import 'package:connectrpc/protobuf.dart' as connect_protobuf;
import 'package:connectrpc/protocol/connect.dart' as connect_protocol;
import 'package:fixnum/fixnum.dart' as fixnum;
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart'
    as protobuf;
import 'package:protobuf/well_known_types/google/protobuf/field_mask.pb.dart'
    as protobuf;

import '../gen/harbour/account/v1/service.connect.client.dart';
import '../gen/harbour/account/v1/service.pb.dart' as accountv1;
import '../gen/harbour/types/v1/sort.pbenum.dart' as sortv1;
import '../gen/harbour/auth/v1/service.connect.client.dart';
import '../gen/harbour/auth/v1/service.pb.dart' as authv1;
import '../gen/harbour/types/v1/two_factor.pb.dart' as typesv1;
import '../gen/harbour/cargo/v1/create_cargo.pb.dart' as cargov1;
import '../gen/harbour/cargo/v1/get_cargo.pb.dart' as cargov1;
import '../gen/harbour/cargo/v1/service.connect.client.dart';
import '../gen/harbour/cargo/v1/service.pb.dart' as cargov1;
import '../gen/harbour/cargo/v1/update_cargo.pb.dart' as cargov1;
import '../gen/harbour/container/v1/create_container.pb.dart' as containerv1;
import '../gen/harbour/container/v1/get_container.pb.dart' as containerv1;
import '../gen/harbour/container/v1/service.connect.client.dart';
import '../gen/harbour/container/v1/service.pb.dart' as containerv1;
import '../gen/harbour/container/v1/update_container.pb.dart' as containerv1;
import '../gen/harbour/file/v1/service.connect.client.dart';
import '../gen/harbour/file/v1/service.pb.dart' as filev1;
import '../gen/harbour/file/v1/upload_file.pb.dart' as filev1;
import '../gen/harbour/incident/v1/append_incident_log.pb.dart' as incidentv1;
import '../gen/harbour/incident/v1/create_incident.pb.dart' as incidentv1;
import '../gen/harbour/incident/v1/service.connect.client.dart';
import '../gen/harbour/incident/v1/service.pb.dart' as incidentv1;
import '../gen/harbour/incident/v1/update_incident.pb.dart' as incidentv1;
import '../gen/harbour/incident/v1/update_incident_log.pb.dart' as incidentv1;
import '../gen/harbour/notification/v1/dispatch_notification.pb.dart'
    as notificationv1;
import '../gen/harbour/notification/v1/get_notification.pb.dart'
    as notificationv1;
import '../gen/harbour/notification/v1/service.connect.client.dart';
import '../gen/harbour/notification/v1/service.pb.dart' as notificationv1;
import '../gen/harbour/shipping/list/v1/get_shipping_list.pb.dart'
    as shippinglistv1;
import '../gen/harbour/shipping/list/v1/create_shipping_list.pb.dart'
    as shippinglistcreatev1;
import '../gen/harbour/shipping/list/v1/service.connect.client.dart';
import '../gen/harbour/shipping/list/v1/service.pb.dart'
    as shippinglistservicev1;
import '../gen/harbour/shipping/list/v1/update_shipping_list_info.pb.dart'
    as shippinglistservicev1;
import '../gen/harbour/shipping/movement/v1/get_shipping_movement.pb.dart'
    as shippingmovementv1;
import '../gen/harbour/shipping/movement/v1/process_shipping_movement.pb.dart'
    as shippingmovementprocessv1;
import '../gen/harbour/shipping/movement/v1/service.connect.client.dart';
import '../gen/harbour/shipping/movement/v1/service.pb.dart'
    as shippingmovementservicev1;
import '../gen/harbour/task/v1/append_task_log.pb.dart' as taskv1;
import '../gen/harbour/task/v1/create_task.pb.dart' as taskv1;
import '../gen/harbour/task/v1/service.connect.client.dart';
import '../gen/harbour/task/v1/service.pb.dart' as taskv1;
import '../gen/harbour/vessel/v1/service.connect.client.dart';
import '../gen/harbour/vessel/v1/service.pb.dart' as vesselv1;
import '../gen/harbour/types/v1/company.pb.dart' as typesv1;
import '../gen/harbour/types/v1/file.pb.dart' as typesv1;
import '../gen/harbour/types/v1/cargo.pb.dart' as typesv1;
import '../gen/harbour/types/v1/container.pb.dart' as typesv1;
import '../gen/harbour/types/v1/incident.pb.dart' as typesv1;
import '../gen/harbour/types/v1/notification.pb.dart' as typesv1;
import '../gen/harbour/types/v1/pagination.pb.dart' as typesv1;
import '../gen/harbour/types/v1/location.pb.dart' as typesv1;
import '../gen/harbour/types/v1/task.pb.dart' as typesv1;
import '../gen/harbour/types/v1/shipping.pb.dart' as typesv1;
import '../gen/harbour/types/v1/user.pb.dart' as typesv1;
import '../gen/harbour/types/v1/vessel.pb.dart' as typesv1;
import '../account/account_models.dart';
import '../control/control_models.dart';
import '../operations/models.dart';

typedef HarbourGatewayFactory = HarbourGateway Function(String serverAddress);

class LoginResult {
  const LoginResult({required this.requiresTwoFactor});

  final bool requiresTwoFactor;
}

class TwoFactorOptions {
  const TwoFactorOptions({this.email, required this.authenticatorApp});

  final String? email;
  final bool authenticatorApp;

  bool get hasEmail => email != null && email!.isNotEmpty;
  int get availableMethodCount =>
      (hasEmail ? 1 : 0) + (authenticatorApp ? 1 : 0);
}

abstract interface class HarbourGateway {
  String get baseUrl;
  int? get currentUserId;
  AccountGateway get account;
  IncidentGateway get incidents;
  TaskGateway get tasks;
  CargoGateway get cargo;
  ContainerGateway get containers;
  ShippingGateway get shipping;
  NotificationGateway get notifications;
  VesselGateway get vessels;
  CompanyGateway get companies;
  ReportGateway get reports;
  Future<dashboardv1.GetOperationalResourceCountsResponse>
  getOperationalResourceCounts();

  Future<LoginResult> login({
    required String tenantId,
    required String username,
    required String password,
  });

  Future<TwoFactorOptions> getTwoFactorOptions();
  Future<void> sendEmailCode(String email);
  Future<void> submitEmailCode({required String email, required String code});
  Future<void> submitAuthenticatorCode(String code);
  Future<void> logout();
}

abstract interface class ReportGateway {
  Future<reportv1.GenerateOperationalReportResponse> generateOperationalReport(
    reportv1.GenerateOperationalReportRequest request,
  );
  Future<reportv1.ListOperationalRecordsResponse> listOperationalRecords(
    reportv1.ListOperationalRecordsRequest request,
  );
}

final class ConnectReportGateway implements ReportGateway {
  ConnectReportGateway(this._client);
  final ReportServiceClient _client;

  @override
  Future<reportv1.GenerateOperationalReportResponse> generateOperationalReport(
    reportv1.GenerateOperationalReportRequest request,
  ) async {
    try {
      return await _client.generateOperationalReport(request);
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<reportv1.ListOperationalRecordsResponse> listOperationalRecords(
    reportv1.ListOperationalRecordsRequest request,
  ) async {
    try {
      return await _client.listOperationalRecords(request);
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }
}

abstract interface class CompanyGateway {
  Future<List<typesv1.Company>> listCompanies();
  Future<typesv1.Company> getCompany(int id);
  Future<int> createCompany(typesv1.CompanyCreate info);
  Future<void> updateCompany(typesv1.Company info);
  Future<void> deleteCompany(int id);
  Future<int> createAddress(typesv1.AddressCreate info);
  Future<void> updateAddress(typesv1.Address info);
  Future<void> setCompanyAddresses(typesv1.Company info);
}

final class ConnectCompanyGateway implements CompanyGateway {
  ConnectCompanyGateway(this._client, this._addresses);
  final CompanyServiceClient _client;
  final AddressServiceClient _addresses;

  @override
  Future<List<typesv1.Company>> listCompanies() async {
    final companies = <typesv1.Company>[];
    var page = 1;
    while (true) {
      final response = await _client.listCompanies(
        companyv1.ListCompaniesRequest(
          pagination: typesv1.PaginationRequest(page: page, pageSize: 100),
        ),
      );
      companies.addAll(response.results);
      if (page >= response.pagination.totalPage) return companies;
      page++;
    }
  }

  @override
  Future<typesv1.Company> getCompany(int id) async => (await _client.getCompany(
    companyv1.GetCompanyRequest(id: fixnum.Int64(id)),
  )).info;

  @override
  Future<int> createCompany(typesv1.CompanyCreate info) async =>
      (await _client.createCompany(
        companyv1.CreateCompanyRequest(info: info),
      )).createdId.toInt();

  @override
  Future<void> updateCompany(typesv1.Company info) async {
    await _client.updateCompany(
      companyv1.UpdateCompanyRequest(
        info: info,
        updateMask: protobuf.FieldMask(
          paths: ['name', 'registration_code', 'email', 'phone_number'],
        ),
      ),
    );
  }

  @override
  Future<void> setCompanyAddresses(typesv1.Company info) async {
    await _client.updateCompany(
      companyv1.UpdateCompanyRequest(
        info: info,
        updateMask: protobuf.FieldMask(paths: ['addresses']),
      ),
    );
  }

  @override
  Future<void> deleteCompany(int id) async {
    await _client.deleteCompany(
      companyv1.DeleteCompanyRequest(id: fixnum.Int64(id)),
    );
  }

  @override
  Future<int> createAddress(typesv1.AddressCreate info) async =>
      (await _addresses.createAddress(
        addressv1.CreateAddressRequest(info: info),
      )).createdId.toInt();

  @override
  Future<void> updateAddress(typesv1.Address info) async {
    await _addresses.updateAddress(
      addressv1.UpdateAddressRequest(
        info: info,
        updateMask: protobuf.FieldMask(
          paths: [
            'unit_no',
            'address_1',
            'address_2',
            'address_3',
            'city',
            'state',
            'postcode',
            'country_code',
          ],
        ),
      ),
    );
  }
}

abstract interface class AccountGateway {
  Future<AccountSnapshot> loadAccount();
  Future<void> updateAccount(AccountProfile profile);
  Future<void> updatePassword(String password);
}

abstract interface class IncidentGateway {
  Future<List<Incident>> listIncidents();
  Future<Incident> getIncident(int incidentId);
  Future<int> createIncident(Incident incident);
  Future<void> updateIncident(IncidentEdit update);
  Future<void> deleteIncident(int incidentId);
  Future<void> updateIncidentLog(IncidentLog log);
  Future<void> removeIncidentLog(int logId);
  Future<int> appendIncidentLog(Incident incident, IncidentLog log);
  Future<Uint8List> viewFile(int fileId);
}

abstract interface class TaskGateway {
  Future<List<PortTask>> listTasks();
  Future<PortTask> getTask(int taskId);
  Future<int> createTask(PortTask task);
  Future<int> appendTaskLog(PortTask task, TaskLog log);
  Future<void> assignTasks(Set<int> taskIds, int assignedUserId);
}

abstract interface class CargoGateway {
  Future<CargoCatalogueSnapshot> listCargos({String query = ''});
  Future<CargoDetailsSnapshot> getCargo(int cargoId);
  Future<int> createCargo(Cargo cargo);
  Future<void> updateCargo(Cargo cargo);
  Future<List<CargoUnitOfMeasure>> listUnitOfMeasures();
}

abstract interface class ContainerGateway {
  Future<List<CargoContainer>> listContainers({String query = ''});
  Future<CargoContainer> getContainer(int containerId);
  Future<int> createContainer(CargoContainer container);
  Future<void> updateContainer(CargoContainer container);
  Future<List<ContainerStandardizedSize>> listContainerSizes();
}

abstract interface class ShippingGateway {
  Future<void> updateShippingItem(
    int itemId, {
    int? cargoId,
    String? remarks,
    List<ShippingImageUpload> photos = const [],
  });
  Future<void> removeShippingItem(int itemId);

  Future<void> updateMovement(
    CargoMovement movement,
    int vesselId,
    String remarks,
  );
  Future<void> removeMovement(CargoMovement movement);
  Future<void> updateMovementItem(
    CargoMovement movement,
    ShippingListItem item,
  );
  Future<void> removeMovementItem(CargoMovement movement, int itemId);
  Future<void> removeMovementPhoto(
    CargoMovement movement,
    int itemId,
    int fileId,
  );

  Future<ShippingFormOptions> getShippingListFormOptions();
  Future<List<ShippingLabel>> listShippingLabels();
  Future<ShippingLabel> getShippingLabel(int labelId);
  Future<Uint8List> viewFile(int fileId);
  Future<int> createShippingLabel(ShippingLabel label);
  Future<void> updateShippingLabel(int labelId, ShippingLabelEdit edit);
  Future<void> deleteShippingLabel(int labelId);
  Future<void> removeShippingLabelPhoto(int itemId, int fileId);
  Future<Map<int, String>> listMovementVessels();
  Future<List<CargoMovement>> listShippingMovements();
  Future<CargoMovement> getShippingMovement(CargoMovement movement);
  Future<void> progressShippingMovement(CargoMovement movement);
}

abstract interface class NotificationGateway {
  Future<List<NotificationRecipientRole>> listNotificationRecipientRoles();
  Future<List<HarbourUserNotification>> listMyNotifications({
    bool? read,
    bool? isImportant,
  });
  Future<void> markNotificationRead(int notificationId);
  Future<List<HarbourNotificationSummary>> listNotifications({String query});
  Future<HarbourNotificationDetails> getNotification(int notificationId);
  Future<int> createNotification(NotificationDraft draft);
  Future<void> dispatchNotification(
    int notificationId,
    List<NotificationRecipientInput> recipients,
  );
}

abstract interface class VesselGateway {
  Future<List<VesselRecord>> listVessels();
  Future<VesselRecord> getVessel(int vesselId);
  Future<int> createVessel(VesselRecord vessel);
  Future<void> updateVessel(VesselRecord vessel);
  Future<void> deleteVessel(int vesselId);
}

abstract interface class AdministrationSource {
  AdministrationGateway get administration;
  Future<HarbourGateway> impersonateUser(int id);
}

final class HarbourApi
    implements
        HarbourGateway,
        AdministrationSource,
        PortSource,
        DashboardSource,
        StorageSource,
        PersistentSessionGateway {
  HarbourApi(
    String serverAddress, {
    this._original,
    int? impersonatedUserId,
    connect.HttpClient? httpClient,
  }) : _httpClient =
           httpClient ?? _original?._httpClient ?? http2.createHttpClient(),
       _actingUserId = impersonatedUserId,
       baseUrl = normalizeHarbourServerAddress(serverAddress) {
    _transport = connect_protocol.Transport(
      baseUrl: baseUrl,
      codec: const connect_protobuf.ProtoCodec(),
      httpClient: _httpClient,
      interceptors: [_authorizationInterceptor(), _jwtRefreshInterceptor()],
    );
    ports = ConnectPortGateway(_transport);
    dashboards = ConnectDashboardGateway(_transport);
    administration = ConnectAdministrationGateway(_transport);
    reports = ConnectReportGateway(ReportServiceClient(_transport));
    _authClient = AuthServiceClient(_transport);
    _dashboardClient = UserDashboardServiceClient(_transport);
    _fileClient = FileServiceClient(_transport);
    account = ConnectAccountGateway(
      AccountServiceClient(_transport),
      (accessToken, refreshToken) {
        _accessToken = accessToken;
        _refreshToken = refreshToken;
      },
      reauthenticate,
      impersonating: _actingUserId != null,
    );
    incidents = ConnectIncidentGateway(
      IncidentServiceClient(_transport),
      _fileClient,
    );
    tasks = ConnectTaskGateway(TaskServiceClient(_transport));
    cargo = ConnectCargoGateway(CargoServiceClient(_transport));
    containers = ConnectContainerGateway(ContainerServiceClient(_transport));
    storage = ConnectStorageGateway(_transport, ports, cargo, containers);
    shipping = ConnectShippingGateway(
      ShippingListServiceClient(_transport),
      ShippingMovementServiceClient(_transport),
      _fileClient,
    );
    notifications = ConnectNotificationGateway(
      UserNotificationServiceClient(_transport),
      AdminNotificationServiceClient(_transport),
    );
    vessels = ConnectVesselGateway(VesselServiceClient(_transport));
    companies = ConnectCompanyGateway(
      CompanyServiceClient(_transport),
      AddressServiceClient(_transport),
    );
  }

  @override
  final String baseUrl;

  final connect.HttpClient _httpClient;
  late final connect.Transport _transport;
  late final AuthServiceClient _authClient;
  late final UserDashboardServiceClient _dashboardClient;
  late final FileServiceClient _fileClient;

  final HarbourApi? _original;
  final int? _actingUserId;
  bool _signedOut = false;
  Future<void>? _refreshInFlight;
  @override
  void Function(String)? onSessionTokenChanged;
  @override
  String? get sessionRefreshToken => _refreshToken;

  @override
  Future<void> restoreSession(String refreshToken) async {
    _signedOut = false;
    _sessionRefreshToken = refreshToken;
    await _refreshSession();
    // Refreshing a partial 2FA session must not unlock the application.
    await AccountServiceClient(
      _transport,
    ).viewAccount(accountv1.ViewAccountRequest());
  }

  Future<void> _refreshSession() {
    if (_original != null) return _original._refreshSession();
    return _refreshInFlight ??= _performRefresh().whenComplete(
      () => _refreshInFlight = null,
    );
  }

  Future<void> _performRefresh() async {
    final response = await _authClient.refreshToken(
      authv1.RefreshTokenRequest(refreshToken: _refreshToken),
    );
    if (_signedOut) throw const HarbourApiException('You have signed out.');
    _accessToken = response.accessToken;
    _refreshToken = response.refreshToken;
  }

  String? _sessionAccessToken;
  String? _sessionRefreshToken;
  String? get _accessToken => _original?._accessToken ?? _sessionAccessToken;
  set _accessToken(String? value) {
    if (_original != null) {
      _original._accessToken = value;
    } else {
      _sessionAccessToken = value;
    }
  }

  String? get _refreshToken => _original?._refreshToken ?? _sessionRefreshToken;
  set _refreshToken(String? value) {
    if (_original != null) {
      _original._refreshToken = value;
    } else {
      _sessionRefreshToken = value;
      if (value != null && value.isNotEmpty && !_signedOut) {
        onSessionTokenChanged?.call(value);
      }
    }
  }

  @override
  late final AdministrationGateway administration;

  Future<void> registerTenant(tenantv1.RegisterTenantRequest request) async {
    try {
      await TenantServiceClient(_transport).registerTenant(request);
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  Future<void> reauthenticate(String password) async {
    if (_actingUserId != null) {
      throw const HarbourApiException(
        'Return to your account before changing security settings.',
      );
    }
    final response = await _authClient.authenticatedLogin(
      authv1.AuthenticatedLoginRequest(password: password),
    );
    _accessToken = response.accessToken;
    _refreshToken = response.refreshToken;
  }

  @override
  Future<HarbourGateway> impersonateUser(int id) async {
    if (id <= 0 || _actingUserId != null) {
      throw const HarbourApiException(
        'Return to your account before impersonating another user.',
      );
    }
    final acting = HarbourApi(baseUrl, original: this, impersonatedUserId: id);
    final response = await AccountServiceClient(
      acting._transport,
    ).viewAccount(accountv1.ViewAccountRequest());
    if (response.info.id.toInt() != id) {
      throw const HarbourApiException(
        'The server did not switch to the requested user.',
      );
    }
    return acting;
  }

  @override
  int? get currentUserId =>
      _actingUserId ?? _userIdFromAccessToken(_accessToken);

  @override
  late final AccountGateway account;

  @override
  late final IncidentGateway incidents;

  @override
  late final TaskGateway tasks;

  @override
  late final CargoGateway cargo;

  @override
  late final ContainerGateway containers;

  @override
  late final ShippingGateway shipping;

  @override
  late final NotificationGateway notifications;

  @override
  late final VesselGateway vessels;
  @override
  late final CompanyGateway companies;
  @override
  late final ReportGateway reports;
  @override
  late final PortGateway ports;
  @override
  late final DashboardGateway dashboards;
  @override
  late final StorageGateway storage;

  @override
  Future<dashboardv1.GetOperationalResourceCountsResponse>
  getOperationalResourceCounts() async {
    try {
      return await _dashboardClient.getOperationalResourceCounts(
        dashboardv1.GetOperationalResourceCountsRequest(),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  connect.Interceptor _authorizationInterceptor() {
    return <I extends Object, O extends Object>(connect.AnyFn<I, O> next) {
      return (connect.Request<I, O> request) {
        if (_accessToken != null) {
          request.headers['Authorization'] = 'Bearer $_accessToken';
        }
        if (_actingUserId != null &&
            !request.spec.procedure.startsWith(
              '/harbour.auth.v1.AuthService/',
            )) {
          request.headers['X-Impersonate-User'] = '$_actingUserId';
          // Older Harbour servers read this name; keep both identities equal.
          request.headers['X-Impersonate-Id'] = '$_actingUserId';
        }
        return next(request);
      };
    };
  }

  connect.Interceptor _jwtRefreshInterceptor() {
    return <I extends Object, O extends Object>(connect.AnyFn<I, O> next) {
      return (connect.Request<I, O> request) async {
        try {
          return await next(request);
        } catch (error) {
          if (error is! connect.ConnectException) {
            rethrow;
          }

          if (!request.spec.procedure.startsWith(
                '/harbour.auth.v1.AuthService/',
              ) &&
              _refreshToken != null &&
              error.code == connect.Code.unauthenticated &&
              error.message == "not authenticated") {
            await _refreshSession();

            request.headers['Authorization'] = 'Bearer $_accessToken';
            return await next(request);
          }

          rethrow;
        }
      };
    };
  }

  @override
  Future<LoginResult> login({
    required String tenantId,
    required String username,
    required String password,
  }) async {
    try {
      final response = await _authClient.login(
        authv1.LoginRequest(
          tenantId: tenantId,
          username: username,
          password: password,
        ),
      );
      _accessToken = response.accessToken;
      _refreshToken = response.refreshToken;
      return LoginResult(requiresTwoFactor: response.twoFactor);
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<TwoFactorOptions> getTwoFactorOptions() async {
    try {
      final response = await _authClient.getTwoFactor(
        authv1.GetTwoFactorRequest(),
      );
      return TwoFactorOptions(
        email: response.email.isEmpty ? null : response.email.first.email,
        authenticatorApp: response.authenticatorApp,
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> sendEmailCode(String email) async {
    try {
      await _authClient.sendEmailCode(
        authv1.SendEmailCodeRequest(email: email),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> submitEmailCode({
    required String email,
    required String code,
  }) async {
    try {
      final response = await _authClient.submitTwoFactor(
        authv1.SubmitTwoFactorRequest(
          email: typesv1.EmailCodeLogin(email: email, code: code),
        ),
      );
      _accessToken = response.accessToken;
      _refreshToken = response.refreshToken;
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> submitAuthenticatorCode(String code) async {
    try {
      final response = await _authClient.submitTwoFactor(
        authv1.SubmitTwoFactorRequest(
          totp: typesv1.AuthenticatorAppLogin(code: code),
        ),
      );
      _accessToken = response.accessToken;
      _refreshToken = response.refreshToken;
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> logout() async {
    final refreshToken = _refreshToken;
    _signedOut = true;
    onSessionTokenChanged = null;
    try {
      if (_accessToken != null && refreshToken != null) {
        await _authClient.logout(
          authv1.LogoutRequest(refreshToken: refreshToken),
        );
      }
    } catch (_) {
      // Local sign-out must still succeed when the server is unreachable.
    } finally {
      _accessToken = null;
      _refreshToken = null;
    }
  }
}

final class ConnectAccountGateway
    implements AccountGateway, AccountSecuritySource {
  ConnectAccountGateway(
    this._client,
    this._updateTokens,
    Future<void> Function(String) reauthenticate, {
    this.impersonating = false,
  }) : security = ConnectAccountSecurityGateway(_client, reauthenticate);
  @override
  final AccountSecurityGateway security;
  final bool impersonating;

  final AccountServiceClient _client;
  final void Function(String accessToken, String refreshToken) _updateTokens;

  @override
  Future<AccountSnapshot> loadAccount() async {
    try {
      final account = await _client.viewAccount(accountv1.ViewAccountRequest());
      final history = impersonating
          ? accountv1.ViewAccountLoginHistoryResponse()
          : await _client.viewAccountLoginHistory(
              accountv1.ViewAccountLoginHistoryRequest(
                sorting: accountv1.AccountLoginHistorySorting(
                  createdAt: sortv1.SortOrder.SORT_ORDER_DESCENDING,
                ),
              ),
            );
      accountv1.ViewAccountTwoFactorResponse? securityMethods;
      try {
        if (!impersonating) {
          securityMethods = await _client.viewAccountTwoFactor(
            accountv1.ViewAccountTwoFactorRequest(),
          );
        }
      } on connect.ConnectException catch (error) {
        if (error.code != connect.Code.unauthenticated &&
            error.code != connect.Code.permissionDenied) {
          rethrow;
        }
      }
      final twoFactor =
          securityMethods ?? accountv1.ViewAccountTwoFactorResponse();
      final info = account.info;
      return AccountSnapshot(
        profile: AccountProfile(
          id: info.id.toInt(),
          username: info.username,
          email: info.email,
          displayName: info.hasDisplayName() ? info.displayName : null,
          phoneNumber: info.hasPhoneNumber() ? info.phoneNumber : null,
          createdAt: info.createdAt.toDateTime().toLocal(),
          lastLoggedIn: account.hasLastLoggedIn()
              ? account.lastLoggedIn.toDateTime().toLocal()
              : null,
        ),
        loginHistory: history.history
            .map(
              (item) => AccountLoginRecord(
                loggedInAt: item.loggedInAt.toDateTime().toLocal(),
                ipAddress: item.ipAddress,
              ),
            )
            .toList(),
        twoFactorKnown: securityMethods != null,
        twoFactor: AccountTwoFactorStatus(
          emailEnabled: twoFactor.hasEmail(),
          authenticatorEnabled: twoFactor.hasTotp(),
          smsEnabled: twoFactor.hasSms(),
          authenticatorName: twoFactor.hasTotp() ? twoFactor.totp.name : null,
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> updateAccount(AccountProfile profile) async {
    try {
      final info = typesv1.User(
        id: fixnum.Int64(profile.id),
        username: profile.username,
        email: profile.email,
      );
      if (profile.displayName case final String value) {
        info.displayName = value;
      }
      if (profile.phoneNumber case final String value) {
        info.phoneNumber = value;
      }
      await _client.updateAccount(
        accountv1.UpdateAccountRequest(
          info: info,
          updateMask: protobuf.FieldMask(
            paths: const ['username', 'display_name', 'email', 'phone_number'],
          ),
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> updatePassword(String password) async {
    try {
      final response = await _client.updateAccountPassword(
        accountv1.UpdateAccountPasswordRequest(password: password),
      );
      _updateTokens(response.accessToken, response.refreshToken);
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }
}

final class ConnectIncidentGateway implements IncidentGateway {
  ConnectIncidentGateway(this._client, this._fileClient);

  final IncidentServiceClient _client;
  final FileServiceClient _fileClient;

  static const _uploadChunkSize = 64 * 1024;

  @override
  Future<List<Incident>> listIncidents() async {
    try {
      final incidents = <Incident>[];
      var page = 1;
      var totalPage = 1;
      do {
        final response = await _client.listIncidents(
          incidentv1.ListIncidentsRequest(
            pagination: typesv1.PaginationRequest(page: page, pageSize: 100),
          ),
        );
        // Load details one page at a time to retain histories and evidence
        // without starting detail requests for every page simultaneously.
        incidents.addAll(
          await Future.wait(
            response.results.map((summary) async {
              final details = await getIncident(summary.info.id.toInt());
              return details.copyWith(
                serverEvidenceCount: summary.evidenceCount,
              );
            }),
          ),
        );
        totalPage = response.pagination.totalPage;
        page++;
      } while (page <= totalPage);
      return incidents;
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<Incident> getIncident(int incidentId) async {
    try {
      final response = await _client.getIncident(
        incidentv1.GetIncidentRequest(id: fixnum.Int64(incidentId)),
      );
      return _incidentFromProto(response.details.info, response.details.logs);
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<int> createIncident(Incident incident) async {
    try {
      final info = incidentv1.CreateIncident(
        description: incident.description,
        portId: fixnum.Int64(incident.portId),
        images: await _uploadEvidence(incident.pendingImages),
      );
      if (incident.berthId case final int id) {
        info.berthId = fixnum.Int64(id);
      } else if (incident.wharfId case final int id) {
        info.wharfId = fixnum.Int64(id);
      } else if (incident.terminalId case final int id) {
        info.terminalId = fixnum.Int64(id);
      }

      final response = await _client.createIncident(
        incidentv1.CreateIncidentRequest(info: info),
      );
      return response.createdId.toInt();
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> updateIncident(IncidentEdit update) async {
    try {
      final info = incidentv1.UpdateIncident(
        description: update.description,
        portId: fixnum.Int64(update.portId),
      );
      switch (update.locationType) {
        case IncidentLocationType.portOnly:
          info.clearSpecificLocation = true;
          break;
        case IncidentLocationType.berth:
          info.berthId = fixnum.Int64(update.specificLocationId!);
          break;
        case IncidentLocationType.wharf:
          info.wharfId = fixnum.Int64(update.specificLocationId!);
          break;
        case IncidentLocationType.terminal:
          info.terminalId = fixnum.Int64(update.specificLocationId!);
          break;
      }

      await _client.updateIncident(
        incidentv1.UpdateIncidentRequest(
          id: fixnum.Int64(update.incidentId),
          info: info,
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> deleteIncident(int incidentId) async {
    try {
      await _client.deleteIncident(
        incidentv1.DeleteIncidentRequest(id: fixnum.Int64(incidentId)),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> updateIncidentLog(IncidentLog log) async {
    try {
      // Editing text/status preserves all existing photo links.
      await _client.updateIncidentLog(
        incidentv1.UpdateIncidentLogRequest(
          id: fixnum.Int64(log.id),
          info: incidentv1.UpdateIncidentLog(
            status: _statusToProto(log.status),
            description: log.description,
            remarks: log.remarks ?? '',
          ),
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> removeIncidentLog(int logId) async {
    try {
      await _client.removeIncidentLog(
        incidentv1.RemoveIncidentLogRequest(id: fixnum.Int64(logId)),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<int> appendIncidentLog(Incident incident, IncidentLog log) async {
    try {
      final response = await _client.appendIncidentLog(
        incidentv1.AppendIncidentLogRequest(
          id: fixnum.Int64(incident.id),
          info: incidentv1.AppendIncidentLog(
            status: _statusToProto(log.status),
            description: log.description,
            remarks: log.remarks,
            images: await _uploadEvidence(log.pendingImages),
          ),
        ),
      );
      return response.createdId.toInt();
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<Uint8List> viewFile(int fileId) async {
    try {
      final content = BytesBuilder(copy: false);
      await for (final response in _fileClient.viewFile(
        filev1.ViewFileRequest(
          fileId: fixnum.Int64(fileId),
          chunkSizeKb: fixnum.Int64(64),
        ),
      )) {
        content.add(response.content);
      }
      return content.takeBytes();
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  Future<List<typesv1.ImageEvidenceAttachment>> _uploadEvidence(
    List<IncidentEvidenceUpload> images,
  ) async {
    final attachments = <typesv1.ImageEvidenceAttachment>[];
    for (final image in images) {
      final fileId = await _uploadFile(image);
      attachments.add(
        typesv1.ImageEvidenceAttachment(fileId: fixnum.Int64(fileId)),
      );
    }
    return attachments;
  }

  Future<int> _uploadFile(IncidentEvidenceUpload image) async {
    int? createdId;
    await for (final response in _fileClient.uploadFile(
      _uploadRequests(image),
    )) {
      if (response.hasCreatedId()) {
        createdId = response.createdId.toInt();
      }
    }
    if (createdId == null || createdId <= 0) {
      throw const HarbourApiException(
        'The server did not return an ID for the uploaded photo.',
      );
    }
    return createdId;
  }

  Stream<filev1.UploadFileRequest> _uploadRequests(
    IncidentEvidenceUpload image,
  ) async* {
    yield filev1.UploadFileRequest(
      info: filev1.UploadFileInfo(
        filename: image.filename,
        mimetype: image.mimetype,
      ),
    );
    for (
      var offset = 0;
      offset < image.bytes.length;
      offset += _uploadChunkSize
    ) {
      final end = (offset + _uploadChunkSize).clamp(0, image.bytes.length);
      yield filev1.UploadFileRequest(content: image.bytes.sublist(offset, end));
    }
  }
}

final class ConnectTaskGateway implements TaskGateway {
  ConnectTaskGateway(this._client);

  final TaskServiceClient _client;

  @override
  Future<List<PortTask>> listTasks() async {
    try {
      final tasks = <PortTask>[];
      var page = 1;
      var totalPage = 1;
      do {
        final response = await _client.listTasks(
          taskv1.ListTasksRequest(
            pagination: typesv1.PaginationRequest(page: page, pageSize: 100),
          ),
        );
        tasks.addAll(
          await Future.wait(
            response.results.map((summary) => getTask(summary.info.id.toInt())),
          ),
        );
        totalPage = response.pagination.totalPage;
        page++;
      } while (page <= totalPage);
      return tasks;
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<PortTask> getTask(int taskId) async {
    try {
      final response = await _client.getTask(
        taskv1.GetTaskRequest(taskId: fixnum.Int64(taskId)),
      );
      return _taskFromProto(response.details.info, response.details.logs);
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<int> createTask(PortTask task) async {
    try {
      final info = taskv1.CreateTask(
        assignedUserId: fixnum.Int64(task.userId),
        portId: fixnum.Int64(task.portId),
        name: task.name,
        description: task.description,
        endAt: protobuf.Timestamp.fromDateTime(task.endAt.toUtc()),
      );
      if (task.startAt case final DateTime startAt) {
        info.startAt = protobuf.Timestamp.fromDateTime(startAt.toUtc());
      }
      final response = await _client.createTask(
        taskv1.CreateTaskRequest(info: info),
      );
      return response.createdId.toInt();
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<int> appendTaskLog(PortTask task, TaskLog log) async {
    try {
      final response = await _client.appendTaskLog(
        taskv1.AppendTaskLogRequest(
          taskId: fixnum.Int64(task.id),
          info: taskv1.AppendTaskLog(
            status: _taskStatusToProto(log.status),
            description: log.description,
            remarks: log.remarks,
          ),
        ),
      );
      return response.createdId.toInt();
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> assignTasks(Set<int> taskIds, int assignedUserId) async {
    try {
      await _client.assignTasks(
        taskv1.AssignTasksRequest(
          taskId: taskIds.map(fixnum.Int64.new),
          assignedUserId: fixnum.Int64(assignedUserId),
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }
}

final class ConnectCargoGateway implements CargoGateway {
  ConnectCargoGateway(this._client);

  final CargoServiceClient _client;

  @override
  Future<CargoCatalogueSnapshot> listCargos({String query = ''}) async {
    try {
      final summaries = <cargov1.CargoSummary>[];
      var page = 1;
      var totalPage = 1;
      do {
        final response = await _client.listCargos(
          cargov1.ListCargosRequest(
            query: query,
            pagination: typesv1.PaginationRequest(page: page, pageSize: 200),
          ),
        );
        summaries.addAll(response.cargos);
        totalPage = response.pagination.totalPage;
        page++;
      } while (page <= totalPage);

      final cargos = summaries.map(_cargoFromSummaryProto).toList();
      final containers = <int, CargoContainer>{};
      final movements = <String, CargoMovement>{};
      for (final summary in summaries) {
        final cargoId = summary.cargo.id.toInt();
        for (final value in summary.containers) {
          final existing = containers[value.id.toInt()];
          final cargoIds = {...?existing?.cargoIds, cargoId}.toList()..sort();
          containers[value.id.toInt()] = _cargoContainerFromProto(
            value,
            cargoIds: cargoIds,
          );
        }
        if (summary.hasLatestMovement()) {
          final movement = _cargoMovementFromProto(summary.latestMovement);
          movements['${movement.type.name}:${movement.id}'] = movement;
        }
      }
      return CargoCatalogueSnapshot(
        cargos: cargos,
        containers: containers.values.toList(),
        movements: movements.values.toList(),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<CargoDetailsSnapshot> getCargo(int cargoId) async {
    try {
      final response = await _client.getCargo(
        cargov1.GetCargoRequest(cargoId: fixnum.Int64(cargoId)),
      );
      final details = response.details;
      return CargoDetailsSnapshot(
        cargo: _cargoFromProto(details.cargo),
        containers: details.containers
            .map(
              (value) => _cargoContainerFromProto(value, cargoIds: [cargoId]),
            )
            .toList(),
        shippingLabel: details.hasShippingList()
            ? _shippingLabelFromProto(details.shippingList)
            : null,
        movements: details.shippingMovements
            .map(_cargoMovementFromProto)
            .toList(),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<int> createCargo(Cargo cargo) async {
    try {
      final response = await _client.createCargo(
        cargov1.CreateCargoRequest(
          info: cargov1.CreateCargo(
            name: cargo.name,
            description: cargo.description,
            quantity: cargo.quantity,
            unitOfMeasureId: fixnum.Int64(cargo.unitOfMeasureId),
            unitHeightM: cargo.unitHeightM,
            unitWidthM: cargo.unitWidthM,
            unitLengthM: cargo.unitLengthM,
          ),
        ),
      );
      return response.createdId.toInt();
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> updateCargo(Cargo cargo) async {
    try {
      await _client.updateCargo(
        cargov1.UpdateCargoRequest(
          cargoId: fixnum.Int64(cargo.id),
          info: cargov1.UpdateCargo(
            name: cargo.name,
            description: cargo.description,
            quantity: cargo.quantity,
            unitOfMeasureId: fixnum.Int64(cargo.unitOfMeasureId),
            unitHeightM: cargo.unitHeightM,
            unitWidthM: cargo.unitWidthM,
            unitLengthM: cargo.unitLengthM,
          ),
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<List<CargoUnitOfMeasure>> listUnitOfMeasures() async {
    try {
      final response = await _client.listUnitOfMeasures(
        cargov1.ListUnitOfMeasuresRequest(),
      );
      return response.unitOfMeasures
          .map(
            (value) => CargoUnitOfMeasure(
              id: value.id.toInt(),
              abbreviation: value.abbreviation,
              description: value.description,
            ),
          )
          .toList();
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }
}

final class ConnectContainerGateway implements ContainerGateway {
  ConnectContainerGateway(this._client);

  final ContainerServiceClient _client;

  @override
  Future<List<CargoContainer>> listContainers({String query = ''}) async {
    try {
      final summaries = <containerv1.CargoContainerSummary>[];
      var page = 1;
      var totalPage = 1;
      do {
        final response = await _client.listContainers(
          containerv1.ListContainersRequest(
            query: query,
            pagination: typesv1.PaginationRequest(page: page, pageSize: 200),
          ),
        );
        summaries.addAll(response.results);
        totalPage = response.pagination.totalPage;
        page++;
      } while (page <= totalPage);

      return summaries
          .map(
            (summary) => _cargoContainerFromProto(
              summary.info,
              cargoIds: summary.cargos
                  .map((cargo) => cargo.id.toInt())
                  .toList(),
            ),
          )
          .toList();
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<CargoContainer> getContainer(int containerId) async {
    try {
      final response = await _client.getContainer(
        containerv1.GetContainerRequest(containerId: fixnum.Int64(containerId)),
      );
      return _cargoContainerFromProto(
        response.details.info,
        cargoIds: response.details.cargos
            .map((cargo) => cargo.cargo.id.toInt())
            .toList(),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<int> createContainer(CargoContainer container) async {
    try {
      final response = await _client.createContainer(
        containerv1.CreateContainerRequest(
          info: containerv1.CreateContainer(
            cin: container.cin,
            sizeId: fixnum.Int64(container.size.id),
            cargoIds: container.cargoIds.map(fixnum.Int64.new),
          ),
        ),
      );
      return response.createdId.toInt();
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> updateContainer(CargoContainer container) async {
    try {
      await _client.updateContainer(
        containerv1.UpdateContainerRequest(
          id: fixnum.Int64(container.id),
          info: containerv1.UpdateContainer(
            cin: container.cin,
            sizeId: fixnum.Int64(container.size.id),
            cargoIds: container.cargoIds.map(fixnum.Int64.new),
          ),
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<List<ContainerStandardizedSize>> listContainerSizes() async {
    try {
      final response = await _client.listContainerSizes(
        containerv1.ListContainerSizesRequest(),
      );
      return response.results
          .map(
            (size) => ContainerStandardizedSize(
              id: size.id.toInt(),
              widthFt: size.widthFt,
              lengthFt: size.lengthFt,
              heightFt: size.heightFt,
            ),
          )
          .toList();
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }
}

final class ConnectShippingGateway implements ShippingGateway {
  @override
  Future<void> updateShippingItem(
    int itemId, {
    int? cargoId,
    String? remarks,
    List<ShippingImageUpload> photos = const [],
  }) async {
    try {
      final attachments = await _uploadItemPhotos(
        ShippingListItem(
          id: itemId,
          cargoId: cargoId ?? 0,
          cargoName: '',
          pendingImages: photos,
        ),
      );
      await _listClient.updateShippingListItem(
        shippinglistservicev1.UpdateShippingListItemRequest(
          id: fixnum.Int64(itemId),
          item: shippingedit.UpdateShippingItem(
            cargoId: cargoId == null ? null : fixnum.Int64(cargoId),
            remarks: remarks,
            images: attachments,
          ),
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> removeShippingItem(int itemId) async {
    try {
      await _listClient.removeShippingListItem(
        shippinglistservicev1.RemoveShippingListItemRequest(
          id: fixnum.Int64(itemId),
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> updateMovement(
    CargoMovement movement,
    int vesselId,
    String remarks,
  ) async {
    try {
      await _movementClient.updateShippingMovementInfo(
        shippingmovementservicev1.UpdateShippingMovementInfoRequest(
          movementType: _cargoMovementTypeToProto(movement.type),
          shippingListId: fixnum.Int64(movement.shippingLabelId),
          info: movementedit.UpdateShippingMovementInfo(
            vesselId: fixnum.Int64(vesselId),
            remarks: remarks,
          ),
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> removeMovement(CargoMovement movement) async {
    try {
      await _movementClient.removeShippingMovement(
        shippingmovementservicev1.RemoveShippingMovementRequest(
          movementType: _cargoMovementTypeToProto(movement.type),
          shippingListId: fixnum.Int64(movement.shippingLabelId),
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> updateMovementItem(
    CargoMovement movement,
    ShippingListItem item,
  ) async {
    try {
      await _movementClient.updateShippingMovementItem(
        shippingmovementservicev1.UpdateShippingMovementItemRequest(
          movementType: _cargoMovementTypeToProto(movement.type),
          id: fixnum.Int64(item.id),
          item: shippingedit.UpdateShippingItem(
            cargoId: fixnum.Int64(item.cargoId),
            remarks: item.remarks,
            images: await _uploadItemPhotos(item),
          ),
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> removeMovementItem(CargoMovement movement, int itemId) async {
    try {
      await _movementClient.removeShippingMovementItem(
        shippingmovementservicev1.RemoveShippingMovementItemRequest(
          movementType: _cargoMovementTypeToProto(movement.type),
          id: fixnum.Int64(itemId),
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> removeMovementPhoto(
    CargoMovement movement,
    int itemId,
    int fileId,
  ) async {
    try {
      await _movementClient.removeShippingMovementItemImage(
        shippingmovementservicev1.RemoveShippingMovementItemImageRequest(
          movementType: _cargoMovementTypeToProto(movement.type),
          itemId: fixnum.Int64(itemId),
          fileId: fixnum.Int64(fileId),
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  ConnectShippingGateway(
    this._listClient,
    this._movementClient,
    this._fileClient,
  );

  final ShippingListServiceClient _listClient;
  final ShippingMovementServiceClient _movementClient;
  final FileServiceClient _fileClient;
  final Expando<int> _uploadedPhotoIds = Expando<int>('shipping photo IDs');

  Future<shippinglistv1.ShippingListDetails> _getShippingListDetails(
    int labelId,
  ) async {
    final response = await _listClient.getShippingList(
      shippinglistservicev1.GetShippingListRequest(
        shippingListId: fixnum.Int64(labelId),
      ),
    );
    return response.shippingList;
  }

  @override
  Future<ShippingLabel> getShippingLabel(int labelId) async {
    try {
      final details = await _getShippingListDetails(labelId);
      return _shippingLabelFromInfo(
        details.info,
        items: details.items
            .map(
              (item) => ShippingListItem(
                id: item.id.toInt(),
                cargoId: item.cargo.id.toInt(),
                cargoName: item.cargo.name,
                remarks: item.hasRemarks() ? item.remarks : null,
                images: item.images.map(_shippingPhotoFromProto).toList(),
              ),
            )
            .toList(),
        evidenceCount: details.items.fold(
          0,
          (count, item) => count + item.images.length,
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<Uint8List> viewFile(int fileId) async {
    try {
      final content = BytesBuilder(copy: false);
      await for (final response in _fileClient.viewFile(
        filev1.ViewFileRequest(
          fileId: fixnum.Int64(fileId),
          chunkSizeKb: fixnum.Int64(64),
        ),
      )) {
        content.add(response.content);
      }
      return content.takeBytes();
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  Future<int> _uploadPhoto(ShippingImageUpload image) async {
    final existingId = _uploadedPhotoIds[image];
    if (existingId != null) return existingId;
    int? createdId;
    await for (final response in _fileClient.uploadFile(
      _photoUploadRequests(image),
    )) {
      if (response.hasCreatedId()) createdId = response.createdId.toInt();
    }
    if (createdId == null || createdId <= 0) {
      throw const HarbourApiException(
        'The server did not return an ID for the uploaded photo.',
      );
    }
    _uploadedPhotoIds[image] = createdId;
    return createdId;
  }

  Stream<filev1.UploadFileRequest> _photoUploadRequests(
    ShippingImageUpload image,
  ) async* {
    yield filev1.UploadFileRequest(
      info: filev1.UploadFileInfo(
        filename: image.filename,
        mimetype: image.mimetype,
      ),
    );
    const chunkSize = 64 * 1024;
    for (var offset = 0; offset < image.bytes.length; offset += chunkSize) {
      final end = (offset + chunkSize).clamp(0, image.bytes.length);
      yield filev1.UploadFileRequest(content: image.bytes.sublist(offset, end));
    }
  }

  @override
  Future<ShippingFormOptions> getShippingListFormOptions() async {
    try {
      final response = await _listClient.getShippingListFormOptions(
        shippinglistservicev1.GetShippingListFormOptionsRequest(),
      );
      return ShippingFormOptions(
        companies: {
          for (final company in response.companies)
            company.id.toInt(): company.name,
        },
        addresses: {
          for (final address in response.addresses)
            address.id.toInt(): address.formattedAddress,
        },
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<List<ShippingLabel>> listShippingLabels() async {
    try {
      final results = <shippinglistv1.ShippingListSummary>[];
      var page = 1;
      var totalPage = 1;
      do {
        final response = await _listClient.listShippingLists(
          shippinglistservicev1.ListShippingListsRequest(
            pagination: typesv1.PaginationRequest(page: page, pageSize: 200),
          ),
        );
        results.addAll(response.results);
        totalPage = response.pagination.totalPage;
        page++;
      } while (page <= totalPage);
      return results.map(_shippingLabelFromProto).toList();
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> updateShippingLabel(int labelId, ShippingLabelEdit edit) async {
    try {
      await _listClient.updateShippingListInfo(
        shippinglistservicev1.UpdateShippingListInfoRequest(
          id: fixnum.Int64(labelId),
          info: shippinglistservicev1.UpdateShippingListInfo(
            companyId: fixnum.Int64(edit.companyId),
            shippingCompanyId: fixnum.Int64(edit.shippingCompanyId),
            remarks: edit.remarks,
          ),
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> deleteShippingLabel(int labelId) async {
    try {
      await _listClient.deleteShippingList(
        shippinglistservicev1.DeleteShippingListRequest(
          id: fixnum.Int64(labelId),
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> removeShippingLabelPhoto(int itemId, int fileId) async {
    try {
      await _listClient.removeShippingListItemImage(
        shippinglistservicev1.RemoveShippingListItemImageRequest(
          itemId: fixnum.Int64(itemId),
          fileId: fixnum.Int64(fileId),
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<Map<int, String>> listMovementVessels() async {
    try {
      final response = await _movementClient.listShippingMovementVessels(
        shippingmovementservicev1.ListShippingMovementVesselsRequest(),
      );
      return {
        for (final vessel in response.vessels) vessel.id.toInt(): vessel.name,
      };
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<CargoMovement> getShippingMovement(CargoMovement movement) async {
    try {
      final details = await _getShippingListDetails(movement.shippingLabelId);
      final movementType = _cargoMovementTypeToProto(movement.type);
      for (final detail in details.movements) {
        final info = detail.shippingMovement;
        if (info.movementType != movementType ||
            info.id.toInt() != movement.id) {
          continue;
        }
        return _cargoMovementFromInfo(
          info,
          items: detail.items
              .map(
                (item) => ShippingListItem(
                  id: item.id.toInt(),
                  cargoId: item.cargo.id.toInt(),
                  cargoName: item.cargo.name,
                  remarks: item.hasRemarks() ? item.remarks : null,
                  images: item.images.map(_shippingPhotoFromProto).toList(),
                ),
              )
              .toList(),
          evidenceCount: detail.items.fold(
            0,
            (count, item) => count + item.images.length,
          ),
        );
      }
      throw const HarbourApiException('This cargo operation was not found.');
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  Future<List<typesv1.ImageEvidenceAttachment>> _uploadItemPhotos(
    ShippingListItem item,
  ) async {
    final images = _shippingEvidenceAttachments(item.images).toList();
    for (final photo in item.pendingImages) {
      images.add(
        typesv1.ImageEvidenceAttachment(
          fileId: fixnum.Int64(await _uploadPhoto(photo)),
        ),
      );
    }
    return images;
  }

  @override
  Future<int> createShippingLabel(ShippingLabel label) async {
    try {
      final items = <shippinglistcreatev1.AttachedShippingListItem>[];
      for (final item in label.items) {
        items.add(
          shippinglistcreatev1.AttachedShippingListItem(
            cargoId: fixnum.Int64(item.cargoId),
            remarks: item.remarks,
            images: await _uploadItemPhotos(item),
          ),
        );
      }
      final response = await _listClient.createShippingList(
        shippinglistservicev1.CreateShippingListRequest(
          info: shippinglistcreatev1.CreateShippingListInfo(
            portId: fixnum.Int64(label.portId),
            companyId: fixnum.Int64(label.companyId),
            shippingCompanyId: fixnum.Int64(label.shippingCompanyId),
            remarks: label.remarks,
            routes: label.routes.map(
              (route) => shippinglistcreatev1.AttachedShippingRoute(
                orderNo: route.orderNo,
                addressId: fixnum.Int64(route.addressId),
                callsign: route.callsign,
              ),
            ),
            items: items,
          ),
        ),
      );
      return response.createdId.toInt();
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<List<CargoMovement>> listShippingMovements() async {
    try {
      final results = <shippingmovementv1.ShippingMovementSummary>[];
      var page = 1;
      var totalPage = 1;
      do {
        final response = await _movementClient.listShippingMovements(
          shippingmovementservicev1.ListShippingMovementsRequest(
            pagination: typesv1.PaginationRequest(page: page, pageSize: 200),
          ),
        );
        results.addAll(response.results);
        totalPage = response.pagination.totalPage;
        page++;
      } while (page <= totalPage);
      return results.map(_cargoMovementFromProto).toList();
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> progressShippingMovement(CargoMovement movement) async {
    try {
      final items = <shippingmovementprocessv1.AttachedShippingMovementItem>[];
      for (final item in movement.items) {
        items.add(
          shippingmovementprocessv1.AttachedShippingMovementItem(
            cargoId: fixnum.Int64(item.cargoId),
            remarks: item.remarks,
            images: await _uploadItemPhotos(item),
          ),
        );
      }
      await _movementClient.progressShippingMovement(
        shippingmovementservicev1.ProgressShippingMovementRequest(
          shippingListId: fixnum.Int64(movement.shippingLabelId),
          movementType: _cargoMovementTypeToProto(movement.type),
          vesselId: fixnum.Int64(movement.vesselId),
          remarks: movement.remarks,
          items: items,
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }
}

abstract interface class VesselStatusGateway {
  Future<void> updateNavigationStatus(VesselRecord vessel);
}

final class ConnectVesselGateway implements VesselGateway, VesselStatusGateway {
  ConnectVesselGateway(this._client);

  final VesselServiceClient _client;

  @override
  Future<List<VesselRecord>> listVessels() async {
    try {
      final vessels = <VesselRecord>[];
      var page = 1;
      var totalPage = 1;
      do {
        final response = await _client.listVessels(
          vesselv1.ListVesselsRequest(
            pagination: typesv1.PaginationRequest(page: page, pageSize: 200),
          ),
        );
        vessels.addAll(response.results.map(_vesselFromProto));
        totalPage = response.pagination.totalPage;
        page++;
      } while (page <= totalPage);
      return vessels;
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<VesselRecord> getVessel(int vesselId) async {
    try {
      final response = await _client.getVessel(
        vesselv1.GetVesselRequest(id: fixnum.Int64(vesselId)),
      );
      return _vesselFromProto(response.info);
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<int> createVessel(VesselRecord vessel) async {
    try {
      final response = await _client.createVessel(
        vesselv1.CreateVesselRequest(info: _vesselCreateToProto(vessel)),
      );
      return response.createdId.toInt();
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> updateNavigationStatus(VesselRecord vessel) async {
    try {
      await _client.updateVessel(
        vesselv1.UpdateVesselRequest(
          info: _vesselToProto(vessel),
          updateMask: protobuf.FieldMask(paths: ['navigation.status']),
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> updateVessel(VesselRecord vessel) async {
    try {
      final locationPath = switch (vessel.locationKind) {
        VesselLocationKind.anchorage => 'navigation.anchorage.id',
        VesselLocationKind.channel => 'navigation.channel.id',
        VesselLocationKind.berth => 'navigation.berth.id',
        null => null,
      };
      await _client.updateVessel(
        vesselv1.UpdateVesselRequest(
          info: _vesselToProto(vessel),
          updateMask: protobuf.FieldMask(
            paths: [
              'name',
              'type',
              'imo',
              'mmsi',
              'callsign',
              'dwt',
              'navigation.status',
              if (vessel.coordinate != null) 'navigation.coordinate',
              'owner_company.id',
              ?locationPath,
            ],
          ),
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> deleteVessel(int vesselId) async {
    try {
      await _client.deleteVessel(
        vesselv1.DeleteVesselRequest(id: fixnum.Int64(vesselId)),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }
}

final class ConnectNotificationGateway implements NotificationGateway {
  ConnectNotificationGateway(this._userClient, this._adminClient);

  final UserNotificationServiceClient _userClient;
  final AdminNotificationServiceClient _adminClient;

  @override
  Future<List<NotificationRecipientRole>>
  listNotificationRecipientRoles() async {
    try {
      final response = await _adminClient.listNotificationRecipientRoles(
        notificationv1.ListNotificationRecipientRolesRequest(),
      );
      return response.roles
          .map(
            (value) => NotificationRecipientRole(
              id: value.id.toInt(),
              name: value.name,
              userCount: value.userCount,
            ),
          )
          .toList();
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<List<HarbourUserNotification>> listMyNotifications({
    bool? read,
    bool? isImportant,
  }) async {
    try {
      final notifications = <HarbourUserNotification>[];
      var page = 1;
      var totalPage = 1;
      do {
        final request = notificationv1.ListMyNotificationsRequest(
          pagination: typesv1.PaginationRequest(page: page, pageSize: 200),
        );
        if (read != null) request.read = read;
        if (isImportant != null) request.isImportant = isImportant;

        final response = await _userClient.listMyNotifications(request);
        notifications.addAll(response.results.map(_userNotificationFromProto));
        totalPage = response.pagination.totalPage;
        page++;
      } while (page <= totalPage);
      return notifications;
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> markNotificationRead(int notificationId) async {
    try {
      await _userClient.markNotificationRead(
        notificationv1.MarkNotificationReadRequest(
          notificationId: fixnum.Int64(notificationId),
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<List<HarbourNotificationSummary>> listNotifications({
    String query = '',
  }) async {
    try {
      final notifications = <HarbourNotificationSummary>[];
      var page = 1;
      var totalPage = 1;
      do {
        final response = await _adminClient.listNotifications(
          notificationv1.ListNotificationsRequest(
            query: query,
            pagination: typesv1.PaginationRequest(page: page, pageSize: 200),
          ),
        );
        notifications.addAll(
          response.notifications.map(_notificationSummaryFromProto),
        );
        totalPage = response.pagination.totalPage;
        page++;
      } while (page <= totalPage);
      return notifications;
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<HarbourNotificationDetails> getNotification(int notificationId) async {
    try {
      final response = await _adminClient.getNotification(
        notificationv1.GetNotificationRequest(
          notificationId: fixnum.Int64(notificationId),
        ),
      );
      return HarbourNotificationDetails(
        notification: _notificationFromProto(response.details.notification),
        dispatches: response.details.dispatches
            .map(_notificationDispatchFromProto)
            .toList(),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<int> createNotification(NotificationDraft draft) async {
    try {
      final recipients = _recipientsToProto(draft.recipients);
      final response = await _adminClient.createNotification(
        notificationv1.CreateNotificationRequest(
          title: draft.title,
          content: draft.content,
          recipients: recipients.usersAndRoles,
          allUsers: recipients.allUsers,
        ),
      );
      return response.createdId.toInt();
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }

  @override
  Future<void> dispatchNotification(
    int notificationId,
    List<NotificationRecipientInput> recipients,
  ) async {
    try {
      final resolvedRecipients = _recipientsToProto(recipients);
      await _adminClient.dispatchNotification(
        notificationv1.DispatchNotificationRequest(
          notificationId: fixnum.Int64(notificationId),
          recipients: resolvedRecipients.usersAndRoles,
          allUsers: resolvedRecipients.allUsers,
        ),
      );
    } catch (error) {
      throw HarbourApiException.from(error);
    }
  }
}

VesselRecord _vesselFromProto(typesv1.Vessel value) {
  final navigation = value.navigation;
  final (locationId, locationName, locationKind) = navigation.hasAnchorage()
      ? (
          navigation.anchorage.id.toInt(),
          navigation.anchorage.name,
          VesselLocationKind.anchorage,
        )
      : navigation.hasChannel()
      ? (
          navigation.channel.id.toInt(),
          navigation.channel.name,
          VesselLocationKind.channel,
        )
      : navigation.hasBerth()
      ? (
          navigation.berth.id.toInt(),
          navigation.berth.name,
          VesselLocationKind.berth,
        )
      : (0, 'Not allocated', null);
  return VesselRecord(
    id: value.id.toInt(),
    name: value.name,
    type: _vesselTypeFromProto(value.type),
    imo: value.hasImo() ? value.imo : '',
    mmsi: value.hasMmsi() ? value.mmsi : '',
    callsign: value.hasCallsign() ? value.callsign : '',
    dwt: value.dwt,
    ownerCompanyId: value.hasOwnerCompany() ? value.ownerCompany.id.toInt() : 0,
    ownerCompany: value.hasOwnerCompany()
        ? value.ownerCompany.name
        : 'Not linked',
    coordinate: navigation.coordinate.isEmpty
        ? null
        : Map<String, Object?>.from(
            jsonDecode(utf8.decode(navigation.coordinate)) as Map,
          ),
    status: _vesselStatusFromProto(navigation.status),
    locationId: locationId,
    locationKind: locationKind,
    locationLabel: locationName,
    updatedAt: value.hasCreatedAt()
        ? value.createdAt.toDateTime().toLocal()
        : DateTime.now(),
  );
}

typesv1.VesselCreate _vesselCreateToProto(VesselRecord value) {
  final result = typesv1.VesselCreate(
    name: value.name,
    type: _vesselTypeToProto(value.type),
    dwt: value.dwt,
    navigation: _vesselNavigationToProto(value),
    ownerCompany: typesv1.CompanyReference(
      id: fixnum.Int64(value.ownerCompanyId),
      name: value.ownerCompany,
    ),
  );
  if (value.imo.trim().isNotEmpty) result.imo = value.imo.trim();
  if (value.mmsi.trim().isNotEmpty) result.mmsi = value.mmsi.trim();
  if (value.callsign.trim().isNotEmpty) {
    result.callsign = value.callsign.trim();
  }
  return result;
}

typesv1.Vessel _vesselToProto(VesselRecord value) {
  final result = typesv1.Vessel(
    id: fixnum.Int64(value.id),
    name: value.name,
    type: _vesselTypeToProto(value.type),
    dwt: value.dwt,
    createdAt: protobuf.Timestamp.fromDateTime(value.updatedAt.toUtc()),
    navigation: _vesselNavigationToProto(value),
    ownerCompany: typesv1.CompanyReference(
      id: fixnum.Int64(value.ownerCompanyId),
      name: value.ownerCompany,
    ),
  );
  if (value.imo.trim().isNotEmpty) result.imo = value.imo.trim();
  if (value.mmsi.trim().isNotEmpty) result.mmsi = value.mmsi.trim();
  if (value.callsign.trim().isNotEmpty) {
    result.callsign = value.callsign.trim();
  }
  return result;
}

typesv1.VesselNavigation _vesselNavigationToProto(VesselRecord value) {
  final navigation = typesv1.VesselNavigation(
    status: _vesselStatusToProto(value.status),
    coordinate: value.coordinate == null
        ? null
        : utf8.encode(jsonEncode(value.coordinate)),
  );
  final location = typesv1.LocationReference(
    id: fixnum.Int64(value.locationId),
    name: value.locationLabel,
  );
  switch (value.locationKind) {
    case VesselLocationKind.anchorage:
      navigation.anchorage = location;
    case VesselLocationKind.channel:
      navigation.channel = location;
    case VesselLocationKind.berth:
      navigation.berth = location;
    case null:
      break;
  }
  return navigation;
}

String _vesselTypeFromProto(typesv1.VesselType value) => switch (value) {
  typesv1.VesselType.VESSEL_TYPE_CONTAINER => 'Container',
  typesv1.VesselType.VESSEL_TYPE_BREAKBULK => 'Breakbulk',
  typesv1.VesselType.VESSEL_TYPE_BULK => 'Bulk',
  typesv1.VesselType.VESSEL_TYPE_REEFER => 'Reefer',
  typesv1.VesselType.VESSEL_TYPE_RORO => 'RoRo',
  typesv1.VesselType.VESSEL_TYPE_CRUISE => 'Cruise',
  _ => 'Container',
};

typesv1.VesselType _vesselTypeToProto(String value) =>
    switch (value.trim().toLowerCase()) {
      'breakbulk' => typesv1.VesselType.VESSEL_TYPE_BREAKBULK,
      'bulk' => typesv1.VesselType.VESSEL_TYPE_BULK,
      'reefer' => typesv1.VesselType.VESSEL_TYPE_REEFER,
      'roro' => typesv1.VesselType.VESSEL_TYPE_RORO,
      'cruise' => typesv1.VesselType.VESSEL_TYPE_CRUISE,
      _ => typesv1.VesselType.VESSEL_TYPE_CONTAINER,
    };

VesselNavigationStatus _vesselStatusFromProto(
  typesv1.VesselNavigationStatus value,
) => switch (value) {
  typesv1.VesselNavigationStatus.VESSEL_NAVIGATION_STATUS_ANCHORED =>
    VesselNavigationStatus.anchored,
  typesv1.VesselNavigationStatus.VESSEL_NAVIGATION_STATUS_MOORED =>
    VesselNavigationStatus.moored,
  _ => VesselNavigationStatus.underway,
};

typesv1.VesselNavigationStatus _vesselStatusToProto(
  VesselNavigationStatus value,
) => switch (value) {
  VesselNavigationStatus.anchored =>
    typesv1.VesselNavigationStatus.VESSEL_NAVIGATION_STATUS_ANCHORED,
  VesselNavigationStatus.moored =>
    typesv1.VesselNavigationStatus.VESSEL_NAVIGATION_STATUS_MOORED,
  VesselNavigationStatus.underway || VesselNavigationStatus.docking =>
    typesv1.VesselNavigationStatus.VESSEL_NAVIGATION_STATUS_UNDERWAY,
};

HarbourNotification _notificationFromProto(typesv1.Notification value) =>
    HarbourNotification(
      id: value.id.toInt(),
      title: value.title,
      content: value.content,
      createdBy: value.createdBy.id.toInt(),
      createdByName: value.createdBy.username,
      createdAt: value.createdAt.toDateTime().toLocal(),
    );

HarbourUserNotification _userNotificationFromProto(
  typesv1.UserNotification value,
) => HarbourUserNotification(
  notification: _notificationFromProto(value.notification),
  isImportant: value.isImportant,
  sentAt: value.sentAt.toDateTime().toLocal(),
  readAt: value.hasReadAt() ? value.readAt.toDateTime().toLocal() : null,
);

HarbourNotificationSummary _notificationSummaryFromProto(
  notificationv1.NotificationSummary value,
) => HarbourNotificationSummary(
  notification: _notificationFromProto(value.notification),
  recipientCount: value.recipientCount,
  readCount: value.readCount,
);

HarbourNotificationDispatch _notificationDispatchFromProto(
  typesv1.NotificationDispatch value,
) => HarbourNotificationDispatch(
  userId: value.user.id.toInt(),
  username: value.user.username,
  isImportant: value.isImportant,
  sentAt: value.sentAt.toDateTime().toLocal(),
  readAt: value.hasReadAt() ? value.readAt.toDateTime().toLocal() : null,
);

({
  List<notificationv1.NotificationRecipient> usersAndRoles,
  notificationv1.AllUsersNotificationRecipient? allUsers,
})
_recipientsToProto(List<NotificationRecipientInput> values) {
  final usersAndRoles = <notificationv1.NotificationRecipient>[];
  bool? allUsersIsImportant;

  for (final value in values) {
    if (value.allUsers) {
      allUsersIsImportant = (allUsersIsImportant ?? false) || value.isImportant;
      continue;
    }
    final userId = value.userId;
    if (userId != null) {
      usersAndRoles.add(
        notificationv1.NotificationRecipient(
          userId: fixnum.Int64(userId),
          isImportant: value.isImportant,
        ),
      );
      continue;
    }
    final roleId = value.roleId;
    if (roleId != null) {
      usersAndRoles.add(
        notificationv1.NotificationRecipient(
          roleId: fixnum.Int64(roleId),
          isImportant: value.isImportant,
        ),
      );
    }
  }

  return (
    usersAndRoles: usersAndRoles,
    allUsers: allUsersIsImportant == null
        ? null
        : notificationv1.AllUsersNotificationRecipient(
            isImportant: allUsersIsImportant,
          ),
  );
}

Cargo _cargoFromSummaryProto(cargov1.CargoSummary value) {
  final cargo = _cargoFromProto(value.cargo);
  return Cargo(
    id: cargo.id,
    name: cargo.name,
    description: cargo.description,
    quantity: cargo.quantity,
    unitOfMeasureId: cargo.unitOfMeasureId,
    unitAbbreviation: cargo.unitAbbreviation,
    unitHeightM: cargo.unitHeightM,
    unitWidthM: cargo.unitWidthM,
    unitLengthM: cargo.unitLengthM,
    companyNames: value.companies.map((company) => company.name).toList(),
  );
}

Cargo _cargoFromProto(typesv1.Cargo value) => Cargo(
  id: value.id.toInt(),
  name: value.name,
  description: value.description,
  quantity: value.quantity,
  unitOfMeasureId: value.unitOfMeasure.id.toInt(),
  unitAbbreviation: value.unitOfMeasure.abbreviation,
  unitHeightM: value.unitHeightM,
  unitWidthM: value.unitWidthM,
  unitLengthM: value.unitLengthM,
);

CargoContainer _cargoContainerFromProto(
  typesv1.CargoContainer value, {
  required List<int> cargoIds,
}) => CargoContainer(
  id: value.id.toInt(),
  cin: value.cin.trim(),
  size: ContainerStandardizedSize(
    id: value.size.id.toInt(),
    widthFt: value.size.widthFt,
    lengthFt: value.size.lengthFt,
    heightFt: value.size.heightFt,
  ),
  cargoIds: cargoIds,
);

typesv1.ShippingMovementType _cargoMovementTypeToProto(
  CargoMovementType type,
) => switch (type) {
  CargoMovementType.onloading =>
    typesv1.ShippingMovementType.SHIPPING_MOVEMENT_TYPE_ONLOADING,
  CargoMovementType.unloading =>
    typesv1.ShippingMovementType.SHIPPING_MOVEMENT_TYPE_UNLOADING,
};

Iterable<typesv1.ImageEvidenceAttachment> _shippingEvidenceAttachments(
  Iterable<RecordImage> images,
) => images
    .where(
      (image) =>
          image.file.id > 0 &&
          !image.file.url.toLowerCase().startsWith('mock:'),
    )
    .map(
      (image) => typesv1.ImageEvidenceAttachment(
        fileId: fixnum.Int64(image.file.id),
        remarks: image.remarks,
      ),
    );

CargoMovement _cargoMovementFromProto(
  shippingmovementv1.ShippingMovementSummary value,
) => _cargoMovementFromInfo(
  value.shippingMovement,
  items: value.items
      .map(
        (item) => ShippingListItem(
          id: item.id.toInt(),
          cargoId: item.id.toInt(),
          cargoName: item.name,
        ),
      )
      .toList(),
  evidenceCount: value.evidenceCount,
);

RecordImage _shippingPhotoFromProto(typesv1.ImageEvidenceReference image) =>
    RecordImage(
      file: SchemaFile(
        id: image.file.id.toInt(),
        filename: image.file.filename,
        url: image.file.url,
        sizeKb: image.file.sizeKb,
        mimetype: image.file.mimetype,
        uploaderId: 0,
      ),
      remarks: image.hasRemarks() ? image.remarks : null,
    );

CargoMovement _cargoMovementFromInfo(
  typesv1.ShippingMovement info, {
  required List<ShippingListItem> items,
  required int evidenceCount,
}) {
  final type = switch (info.movementType) {
    typesv1.ShippingMovementType.SHIPPING_MOVEMENT_TYPE_ONLOADING =>
      CargoMovementType.onloading,
    typesv1.ShippingMovementType.SHIPPING_MOVEMENT_TYPE_UNLOADING =>
      CargoMovementType.unloading,
    _ => throw const HarbourApiException(
      'The server returned an unknown cargo movement type.',
    ),
  };
  return CargoMovement(
    id: info.id.toInt(),
    type: type,
    shippingLabelId: info.shippingLabelId.toInt(),
    vesselId: info.vessel.id.toInt(),
    vesselName: info.vessel.name,
    remarks: info.hasRemarks() ? info.remarks : null,
    createdAt: info.createdAt.toDateTime().toLocal(),
    items: items,
    evidenceCount: evidenceCount,
  );
}

ShippingLabel _shippingLabelFromProto(
  shippinglistv1.ShippingListSummary value,
) => _shippingLabelFromInfo(
  value.info,
  items: value.cargos
      .map(
        (cargo) => ShippingListItem(
          id: cargo.id.toInt(),
          cargoId: cargo.id.toInt(),
          cargoName: cargo.name,
        ),
      )
      .toList(),
  evidenceCount: value.evidenceCount,
);

ShippingLabel _shippingLabelFromInfo(
  typesv1.ShippingList info, {
  required List<ShippingListItem> items,
  required int evidenceCount,
}) {
  return ShippingLabel(
    id: info.id.toInt(),
    portId: info.port.id.toInt(),
    companyId: info.company.id.toInt(),
    companyName: info.company.name,
    shippingCompanyId: info.shippingCompany.id.toInt(),
    shippingCompanyName: info.shippingCompany.name,
    remarks: info.hasRemarks() ? info.remarks : null,
    createdAt: info.createdAt.toDateTime().toLocal(),
    routes: info.routes
        .map(
          (route) => ShippingRoute(
            orderNo: route.orderNo,
            addressId: route.address.id.toInt(),
            addressLabel: route.address.formattedAddress,
            callsign: route.hasCallsign() ? route.callsign : null,
          ),
        )
        .toList(),
    items: items,
    evidenceCount: evidenceCount,
  );
}

Incident _incidentFromProto(
  typesv1.Incident info,
  Iterable<typesv1.IncidentLog> protoLogs,
) {
  int? berthId;
  int? wharfId;
  int? terminalId;
  String? berthName;
  String? wharfName;
  String? terminalName;

  switch (info.whichSpecificLocation()) {
    case typesv1.Incident_SpecificLocation.berth:
      berthId = info.berth.id.toInt();
      berthName = info.berth.name;
    case typesv1.Incident_SpecificLocation.wharf:
      wharfId = info.wharf.id.toInt();
      wharfName = info.wharf.name;
    case typesv1.Incident_SpecificLocation.terminal:
      terminalId = info.terminal.id.toInt();
      terminalName = info.terminal.name;
    case typesv1.Incident_SpecificLocation.notSet:
      break;
  }

  final logs = protoLogs.map(_incidentLogFromProto).toList();
  return Incident(
    id: info.id.toInt(),
    description: info.description,
    berthId: berthId,
    berthName: berthName,
    wharfId: wharfId,
    wharfName: wharfName,
    terminalId: terminalId,
    terminalName: terminalName,
    portId: info.port.id.toInt(),
    portName: info.port.name,
    createdBy: info.createdBy.id.toInt(),
    createdByName: info.createdBy.username,
    createdAt: info.createdAt.toDateTime().toLocal(),
    latestStatus: logs.isEmpty ? IncidentStatus.open : null,
    logs: logs,
  );
}

IncidentLog _incidentLogFromProto(typesv1.IncidentLog log) => IncidentLog(
  id: log.id.toInt(),
  status: _statusFromProto(log.status),
  description: log.description,
  remarks: log.hasRemarks() ? log.remarks : null,
  createdAt: log.createdAt.toDateTime().toLocal(),
  images: log.images
      .map(
        (image) => RecordImage(
          file: SchemaFile(
            id: image.file.id.toInt(),
            filename: image.file.filename,
            url: image.file.url,
            sizeKb: image.file.sizeKb,
            mimetype: image.file.mimetype,
            uploaderId: 0,
          ),
          remarks: image.hasRemarks() ? image.remarks : null,
        ),
      )
      .toList(),
);

IncidentStatus _statusFromProto(
  typesv1.IncidentStatus status,
) => switch (status) {
  typesv1.IncidentStatus.INCIDENT_STATUS_OPEN => IncidentStatus.open,
  typesv1.IncidentStatus.INCIDENT_STATUS_INVESTIGATING =>
    IncidentStatus.investigating,
  typesv1.IncidentStatus.INCIDENT_STATUS_RESOLVING => IncidentStatus.resolving,
  typesv1.IncidentStatus.INCIDENT_STATUS_RESOLVED => IncidentStatus.resolved,
  typesv1.IncidentStatus.INCIDENT_STATUS_NOT_PLANNED =>
    IncidentStatus.notPlanned,
  _ => IncidentStatus.open,
};

typesv1.IncidentStatus _statusToProto(
  IncidentStatus status,
) => switch (status) {
  IncidentStatus.open => typesv1.IncidentStatus.INCIDENT_STATUS_OPEN,
  IncidentStatus.investigating =>
    typesv1.IncidentStatus.INCIDENT_STATUS_INVESTIGATING,
  IncidentStatus.resolving => typesv1.IncidentStatus.INCIDENT_STATUS_RESOLVING,
  IncidentStatus.resolved => typesv1.IncidentStatus.INCIDENT_STATUS_RESOLVED,
  IncidentStatus.notPlanned =>
    typesv1.IncidentStatus.INCIDENT_STATUS_NOT_PLANNED,
};

PortTask _taskFromProto(
  typesv1.Task info,
  Iterable<typesv1.TaskLog> protoLogs,
) => PortTask(
  id: info.id.toInt(),
  userId: info.assignedUser.id.toInt(),
  assigneeName: info.assignedUser.username,
  portId: info.port.id.toInt(),
  portName: info.port.name,
  name: info.name,
  description: info.description,
  startAt: info.hasStartAt() ? info.startAt.toDateTime().toLocal() : null,
  endAt: info.endAt.toDateTime().toLocal(),
  createdBy: info.createdBy.id.toInt(),
  createdByName: info.createdBy.username,
  createdAt: info.createdAt.toDateTime().toLocal(),
  logs: protoLogs.map(_taskLogFromProto).toList(),
);

TaskLog _taskLogFromProto(typesv1.TaskLog log) => TaskLog(
  id: log.id.toInt(),
  status: _taskStatusFromProto(log.status),
  description: log.description,
  remarks: log.hasRemarks() ? log.remarks : null,
  createdAt: log.createdAt.toDateTime().toLocal(),
);

TaskStatus _taskStatusFromProto(typesv1.TaskStatus status) => switch (status) {
  typesv1.TaskStatus.TASK_STATUS_PENDING => TaskStatus.pending,
  typesv1.TaskStatus.TASK_STATUS_ONGOING => TaskStatus.ongoing,
  typesv1.TaskStatus.TASK_STATUS_COMPLETED => TaskStatus.completed,
  typesv1.TaskStatus.TASK_STATUS_INCOMPLETE => TaskStatus.notCompleted,
  _ => TaskStatus.pending,
};

typesv1.TaskStatus _taskStatusToProto(TaskStatus status) => switch (status) {
  TaskStatus.pending => typesv1.TaskStatus.TASK_STATUS_PENDING,
  TaskStatus.ongoing => typesv1.TaskStatus.TASK_STATUS_ONGOING,
  TaskStatus.completed => typesv1.TaskStatus.TASK_STATUS_COMPLETED,
  TaskStatus.notCompleted => typesv1.TaskStatus.TASK_STATUS_INCOMPLETE,
};

int? _userIdFromAccessToken(String? token) {
  if (token == null || token.isEmpty) return null;
  try {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    final payload = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    if (payload is! Map<String, dynamic>) return null;
    final user = payload['User'] ?? payload['user'];
    if (user is! Map<String, dynamic>) return null;
    final value = user['UserId'] ?? user['userId'] ?? user['user_id'];
    return switch (value) {
      int id => id,
      num id => id.toInt(),
      String id => int.tryParse(id),
      _ => null,
    };
  } on Object {
    return null;
  }
}

String normalizeHarbourServerAddress(String value) {
  var normalized = value.trim();
  if (!normalized.contains('://')) {
    normalized = 'http://$normalized';
  }
  final uri = Uri.tryParse(normalized);
  if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
    throw const HarbourApiException('Enter a valid server IP or URL.');
  }
  return normalized.replaceFirst(RegExp(r'/+$'), '');
}

final class HarbourApiException implements Exception {
  const HarbourApiException(this.message);

  factory HarbourApiException.from(Object error) {
    if (error is HarbourApiException) return error;
    if (error is connect.ConnectException) {
      final message = switch (error.code) {
        connect.Code.unauthenticated =>
          error.message.isEmpty || error.message == 'not authenticated'
              ? 'Username/email, password, or verification code is incorrect.'
              : error.message,
        connect.Code.permissionDenied =>
          'Your account is not allowed to perform this action.',
        connect.Code.invalidArgument =>
          error.message.isEmpty
              ? 'The server rejected the supplied data.'
              : error.message,
        connect.Code.notFound =>
          error.message.isEmpty
              ? 'The requested record was not found.'
              : error.message,
        connect.Code.unavailable =>
          'Cannot reach the Harbour server. Check the server address and network.',
        connect.Code.unimplemented =>
          'This server function has not been implemented yet.',
        connect.Code.resourceExhausted =>
          'Rate limit reached. Please try again later',
        _ =>
          error.message.isEmpty
              ? 'The Harbour server returned ${error.code.name}.'
              : error.message,
      };
      return HarbourApiException(message);
    }
    return HarbourApiException('Connection failed: $error');
  }

  final String message;

  @override
  String toString() => message;
}
