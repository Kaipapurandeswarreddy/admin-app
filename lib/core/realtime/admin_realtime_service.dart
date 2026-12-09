import 'dart:async';
import 'dart:convert';

import 'package:admin/core/auth/api_client.dart';
import 'package:admin/utils/utils.dart';
import 'package:centrifuge/centrifuge.dart' as centrifuge;
import 'package:shared_preferences/shared_preferences.dart';

/// Singleton Centrifuge client for Ambigo Admin (`admin:safety`) and
/// Hospital Partner (`hospital:<hospital_id>`) accounts.
class AdminRealtimeService {
  AdminRealtimeService._();

  static final AdminRealtimeService instance = AdminRealtimeService._();

  final StreamController<Map<String, dynamic>> _eventController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get events => _eventController.stream;

  centrifuge.Client? _client;
  final Map<String, centrifuge.Subscription> _subs = {};
  final Map<String, StreamSubscription<centrifuge.PublicationEvent>> _pubSubs = {};
  StreamSubscription<centrifuge.ConnectedEvent>? _connSub;
  bool _connecting = false;

  bool get isConnected => _client?.state == centrifuge.State.connected;

  Future<void> connect() async {
    if (_connecting) return;
    if (_client != null && _client!.state == centrifuge.State.connected) {
      return;
    }
    _connecting = true;
    try {
      final token = await ApiClient.instance.ensureValidAccessToken();
      if (token == null || token.isEmpty) return;

      final payload = ApiClient.decodeJwtPayload(token);
      final role = payload?['role']?.toString() ?? '';
      final hospitalId = payload?['hospital_id']?.toString() ?? '';
      if (role.isEmpty) return;

      final prefs = await SharedPreferences.getInstance();
      final sessionId = prefs.getString('session_id') ?? '';

      await disconnect();

      final client = centrifuge.createClient(
        ambigoAdminCentrifugeUrl,
        centrifuge.ClientConfig(
          token: token,
          headers: const {'X-API-Key': ambigoAdminApiKey},
          data: utf8.encode(jsonEncode({'session_id': sessionId})),
          getData: () async {
            final p = await SharedPreferences.getInstance();
            return utf8.encode(jsonEncode({'session_id': p.getString('session_id') ?? ''}));
          },
          getToken: (_) async {
            final fresh = await ApiClient.instance.ensureValidAccessToken(forceRefresh: true);
            if (fresh == null || fresh.isEmpty) {
              throw Exception('Unable to refresh access token');
            }
            return fresh;
          },
        ),
      );
      _client = client;

      _connSub = client.connected.listen((_) {
        _eventController.add({'type': 'CENTRIFUGE_CONNECTED'});
      });

      if (role == 'admin') {
        await _subscribe('admin:safety');
      } else if ((role == 'hospital_md' || role == 'hospital_receptionist' || role == 'hospital_staff') &&
          hospitalId.isNotEmpty) {
        await _subscribe('hospital:$hospitalId');
      }

      await client.connect();
    } catch (e) {
      safePrint('AdminRealtimeService.connect error: $e');
    } finally {
      _connecting = false;
    }
  }

  Future<void> _subscribe(String channel) async {
    final client = _client;
    if (client == null || _subs.containsKey(channel)) return;

    final sub = client.newSubscription(channel);
    _subs[channel] = sub;
    _pubSubs[channel] = sub.publication.listen((event) {
      try {
        final decoded = jsonDecode(utf8.decode(event.data));
        if (decoded is Map) {
          _eventController.add(Map<String, dynamic>.from(decoded));
        }
      } catch (e) {
        safePrint('AdminRealtimeService parse error ($channel): $e');
      }
    });
    await sub.subscribe();
  }

  Future<bool> callRpc(String method, Map<String, dynamic> data) async {
    final client = _client;
    if (client == null || client.state != centrifuge.State.connected) {
      return false;
    }
    try {
      await client.rpc(method, utf8.encode(jsonEncode(data)));
      return true;
    } catch (e) {
      safePrint('AdminRealtimeService.callRpc($method) error: $e');
      return false;
    }
  }

  Future<void> disconnect() async {
    await _connSub?.cancel();
    _connSub = null;
    for (final s in _pubSubs.values) {
      await s.cancel();
    }
    _pubSubs.clear();
    _subs.clear();
    try {
      await _client?.disconnect();
    } catch (_) {}
    _client = null;
  }
}
