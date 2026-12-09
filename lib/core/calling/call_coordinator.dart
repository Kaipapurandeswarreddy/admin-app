import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:admin/core/auth/api_client.dart';
import 'package:admin/core/calling/active_call_screen.dart';
import 'package:admin/core/calling/call_models.dart';
import 'package:admin/core/realtime/admin_realtime_service.dart';
import 'package:admin/utils/utils.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// App-wide VoIP & triage-video call coordinator for Ambigo Admin & Hospital Partner.
class CallCoordinator {
  CallCoordinator._();

  static final CallCoordinator instance = CallCoordinator._();

  static const _deviceIdKey = 'ambigo_calling_device_id';
  static const _secureStorage = FlutterSecureStorage();

  final Rx<CallSessionState> state = CallSessionState.idle.obs;
  final Rxn<ActiveCallInfo> activeCall = Rxn<ActiveCallInfo>();
  final RxBool isMuted = false.obs;
  final RxBool isSpeakerOn = false.obs;
  final RxBool isCameraOn = false.obs;
  final RxBool pstnFallbackOffered = false.obs;
  final Rx<Duration> elapsed = Duration.zero.obs;
  final Rx<ConnectionQuality> quality = ConnectionQuality.good.obs;
  final Rxn<VideoTrack> remoteVideoTrack = Rxn<VideoTrack>();

  final Queue<String> _handledInviteOrder = Queue<String>();
  final Set<String> _handledInviteIds = <String>{};

  Room? _room;
  EventsListener<RoomEvent>? _roomListener;
  AudioPlayer? _ringbackPlayer;
  StreamSubscription<CallEvent?>? _callkitSub;
  StreamSubscription<Map<String, dynamic>>? _realtimeSub;
  Timer? _elapsedTimer;
  Timer? _pstnFallbackTimer;
  DateTime? _connectedAt;
  bool _initialized = false;
  bool _livekitInitialized = false;

  bool get hasLiveCall =>
      state.value != CallSessionState.idle && state.value != CallSessionState.ended;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    try {
      await LiveKitClient.initialize();
      _livekitInitialized = true;
    } catch (e) {
      safePrint('Admin LiveKitClient.initialize failed: $e');
    }

    _callkitSub = FlutterCallkitIncoming.onEvent.listen(
      (event) => unawaited(_onCallkitEvent(event)),
    );

    _realtimeSub = AdminRealtimeService.instance.events.listen(
      (event) => unawaited(handleSignalEvent(event)),
    );

    unawaited(reconcileActiveCalls());
  }

  Future<void> dispose() async {
    await _callkitSub?.cancel();
    _callkitSub = null;
    await _realtimeSub?.cancel();
    _realtimeSub = null;
    await _cleanupCallState(newState: CallSessionState.idle);
    _initialized = false;
  }

  /// Registers FCM and iOS PushKit VoIP tokens with ambigo-backend for both
  /// `admin` and `hospital_md` / `hospital_staff` accounts.
  Future<void> syncPushTokens({String? fcmTokenOverride}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final accessToken = prefs.getString('access_token');
      if (accessToken == null || accessToken.isEmpty) return;

      final deviceId = await _getOrCreateDeviceId();
      final sessionId = prefs.getString('session_id') ?? '';
      final fcmToken = fcmTokenOverride ?? prefs.getString('fcm_token') ?? '';
      String voipToken = '';
      if (Platform.isIOS) {
        try {
          voipToken = (await FlutterCallkitIncoming.getDevicePushTokenVoIP()) ?? '';
        } catch (_) {}
      }
      if (fcmToken.isEmpty && voipToken.isEmpty) return;

      await ApiClient.instance.post(
        route: '/api/v2/devices/push-tokens',
        body: {
          'device_id': deviceId,
          'session_id': sessionId,
          'platform': Platform.isIOS ? 'ios' : 'android',
          if (fcmToken.isNotEmpty) 'fcm_token': fcmToken,
          if (voipToken.isNotEmpty) 'apns_voip_token': voipToken,
          if (Platform.isIOS) 'apns_env': kDebugMode ? 'sandbox' : 'production',
        },
      );
    } catch (e) {
      safePrint('Admin CallCoordinator.syncPushTokens error: $e');
    }
  }

  Future<String> _getOrCreateDeviceId() async {
    try {
      final existing = await _secureStorage.read(key: _deviceIdKey);
      if (existing != null && existing.isNotEmpty) return existing;
      final generated = const Uuid().v4();
      await _secureStorage.write(key: _deviceIdKey, value: generated);
      return generated;
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      final existing = prefs.getString(_deviceIdKey);
      if (existing != null && existing.isNotEmpty) return existing;
      final generated = const Uuid().v4();
      await prefs.setString(_deviceIdKey, generated);
      return generated;
    }
  }

  static Future<void> handleRemoteCallMessage(
    Map<String, dynamic> data, {
    bool isBackground = false,
  }) async {
    final type = data['type']?.toString() ?? '';
    final callId = data['call_id']?.toString() ?? '';
    if (callId.isEmpty) return;

    if (type == 'CALL_INVITE') {
      if (!isBackground && instance._hasSeenInvite(callId)) return;
      if (!isBackground) instance._markInviteSeen(callId);

      final callerLabel = (data['caller_label'] ?? data['title'] ?? 'Ambigo').toString();
      final canVideo = data['can_publish_video']?.toString() == 'true';
      final params = _buildIncomingParams(
        callId: callId,
        callerLabel: callerLabel,
        canVideo: canVideo,
        extra: Map<String, dynamic>.from(data),
      );
      await FlutterCallkitIncoming.showCallkitIncoming(params);
      if (!isBackground) {
        unawaited(instance._ackRinging(callId));
      }
      return;
    }

    if (type == 'CALL_CANCELLED' || type == 'CALL_ENDED') {
      await FlutterCallkitIncoming.endCall(callId);
      if (!isBackground && instance.activeCall.value?.callId == callId) {
        await instance._cleanupCallState(newState: CallSessionState.ended);
      }
    }
  }

  Future<void> handleSignalEvent(Map<String, dynamic> event) async {
    final type = event['type']?.toString() ?? '';
    final rawPayload = event['payload'];
    final payload = rawPayload is Map ? Map<String, dynamic>.from(rawPayload) : event;
    final callId = payload['call_id']?.toString() ?? '';

    if (type == 'CENTRIFUGE_CONNECTED') {
      await reconcileActiveCalls();
      return;
    }
    if (callId.isEmpty) return;

    switch (type) {
      case 'CALL_INVITE':
        final prefs = await SharedPreferences.getInstance();
        final claims = ApiClient.decodeJwtPayload(prefs.getString('access_token'));
        final myId = (claims?['sub'] ?? claims?['user_id'] ?? claims?['id'])?.toString() ?? '';
        final initiatorId = payload['initiator_id']?.toString() ?? '';
        if (myId.isNotEmpty && initiatorId == myId) {
          return;
        }
        if (_hasSeenInvite(callId) || hasLiveCall) {
          if (hasLiveCall && activeCall.value?.callId != callId) {
            unawaited(_declineCall(callId, reason: 'busy'));
          }
          return;
        }
        _markInviteSeen(callId);
        final callerLabel = (payload['initiator_label'] ?? 'Ambigo').toString();
        final canVideo = payload['can_publish_video'] == true;
        await FlutterCallkitIncoming.showCallkitIncoming(
          _buildIncomingParams(
            callId: callId,
            callerLabel: callerLabel,
            canVideo: canVideo,
            extra: payload,
          ),
        );
        unawaited(_ackRinging(callId));
        return;

      case 'CALL_RINGING':
        if (activeCall.value?.callId == callId && state.value == CallSessionState.initiating) {
          state.value = CallSessionState.ringing;
          _pstnFallbackTimer?.cancel();
        }
        return;

      case 'CALL_ACCEPTED':
        if (activeCall.value?.callId == callId) {
          _pstnFallbackTimer?.cancel();
          unawaited(_stopRingback());
          if (state.value != CallSessionState.active) {
            state.value = CallSessionState.active;
            _startElapsedTimer();
          }
        }
        return;

      case 'CALL_DECLINED':
      case 'CALL_CANCELLED':
      case 'CALL_ENDED':
      case 'CALL_FALLBACK_PSTN':
        await FlutterCallkitIncoming.endCall(callId);
        if (activeCall.value?.callId == callId) {
          if (type == 'CALL_DECLINED') {
            final reason = payload['end_reason']?.toString() ?? '';
            Fluttertoast.showToast(
              msg: reason == 'callee_busy' ? 'Recipient is busy on another call' : 'Call declined',
            );
          }
          await _cleanupCallState(newState: CallSessionState.ended);
        }
        return;
    }
  }

  Future<void> reconcileActiveCalls() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');
      if (token == null || token.isEmpty) return;

      final res = await ApiClient.instance.get(route: '/api/v2/calls/active');
      final list = (res is Map ? res['calls'] : null) as List?;
      final activeIds = <String>{};
      if (list != null) {
        for (final item in list) {
          if (item is Map && item['call_id'] != null) {
            activeIds.add(item['call_id'].toString());
          }
        }
      }

      final nativeActive = await FlutterCallkitIncoming.activeCalls();
      for (final call in nativeActive) {
        if (!activeIds.contains(call.id) && activeCall.value?.callId != call.id) {
          await FlutterCallkitIncoming.endCall(call.id);
        }
      }
    } catch (_) {}
  }

  /// Initiates a TRIAGE_VIDEO consultation call from Hospital Partner to the incoming ambulance.
  Future<void> startTriageCall(String rideId) async {
    if (hasLiveCall) {
      Get.to(() => const ActiveCallScreen());
      return;
    }
    if (!await _ensureMicPermission(needCamera: true)) return;

    try {
      state.value = CallSessionState.initiating;
      pstnFallbackOffered.value = false;
      final res = await ApiClient.instance.post(
        route: '/api/v2/calls/initiate',
        body: {
          'call_type': 'TRIAGE_VIDEO',
          'ride_id': rideId,
        },
      );
      await _joinInitiatedCall(Map<String, dynamic>.from(res as Map), rideId: rideId);
    } on ApiClientException catch (e) {
      await _cleanupCallState(newState: CallSessionState.idle);
      Fluttertoast.showToast(msg: e.detail);
    } catch (_) {
      await _cleanupCallState(newState: CallSessionState.idle);
      Fluttertoast.showToast(msg: 'Could not start triage call.');
    }
  }

  /// Initiates an Admin SOS/Support voice call to a driver, user, or attendant.
  Future<void> startSosCall({
    required String calleeId,
    String calleeRole = 'driver',
    String? rideId,
  }) async {
    if (hasLiveCall) {
      Get.to(() => const ActiveCallScreen());
      return;
    }
    if (!await _ensureMicPermission()) return;

    try {
      state.value = CallSessionState.initiating;
      pstnFallbackOffered.value = false;
      final res = await ApiClient.instance.post(
        route: '/api/v2/calls/initiate',
        body: {
          'call_type': 'SOS',
          'callee_role': calleeRole,
          'callee_id': calleeId,
          if (rideId != null && rideId.isNotEmpty) 'ride_id': rideId,
        },
      );
      await _joinInitiatedCall(Map<String, dynamic>.from(res as Map), rideId: rideId);
    } on ApiClientException catch (e) {
      await _cleanupCallState(newState: CallSessionState.idle);
      Fluttertoast.showToast(msg: e.detail);
    } catch (_) {
      await _cleanupCallState(newState: CallSessionState.idle);
      Fluttertoast.showToast(msg: 'Could not start emergency call.');
    }
  }

  Future<void> _joinInitiatedCall(Map<String, dynamic> res, {String? rideId}) async {
    final callId = res['call_id']?.toString() ?? '';
    final roomName = res['room_name']?.toString() ?? '';
    final url = res['livekit_url']?.toString() ?? '';
    final token = res['token']?.toString() ?? '';
    final peerLabel = (res['callee_display_name'] ?? 'Ambigo').toString();
    final callType = (res['call_type'] ?? 'TRIAGE_VIDEO').toString();
    final canVideo = res['can_publish_video'] == true;

    _markInviteSeen(callId);
    activeCall.value = ActiveCallInfo(
      callId: callId,
      roomName: roomName,
      livekitUrl: url,
      callType: callType,
      peerLabel: peerLabel,
      rideId: rideId ?? res['ride_id']?.toString(),
      canPublishVideo: canVideo,
      isOutgoing: true,
    );

    _startPstnFallbackTimer(callId);
    isSpeakerOn.value = canVideo;
    unawaited(_startRingback(speaker: canVideo));
    Get.to(() => const ActiveCallScreen());
    await _connectLiveKitRoom(url: url, token: token, canVideo: canVideo, isOutgoing: true);
  }

  Future<void> _onCallkitEvent(CallEvent? event) async {
    if (event == null) return;
    switch (event) {
      case CallEventActionDidUpdateDevicePushTokenVoip():
        await syncPushTokens();
        break;
      case CallEventActionCallAccept(callKitParams: final params):
        await acceptIncomingCall(
          callId: params.id,
          peerLabel: params.nameCaller ?? 'Ambigo Caller',
          extra: params.extra,
        );
        break;
      case CallEventActionCallDecline(callKitParams: final params):
        await _declineCall(params.id, reason: 'declined');
        break;
      case CallEventActionCallEnded(callKitParams: final params):
        if (activeCall.value?.callId == params.id) {
          await hangup();
        }
        break;
      case CallEventActionCallTimeout(id: final id):
        if (activeCall.value?.callId == id) {
          await _cleanupCallState(newState: CallSessionState.ended);
        }
        break;
      case CallEventActionCallToggleMute(isMuted: final muted):
        await setMuted(muted);
        break;
      default:
        break;
    }
  }

  Future<void> acceptIncomingCall({
    required String callId,
    required String peerLabel,
    Map<String, dynamic>? extra,
  }) async {
    if (activeCall.value?.callId == callId &&
        (state.value == CallSessionState.connecting || state.value == CallSessionState.active)) {
      return;
    }
    final callType = (extra?['call_type'] ?? 'TRIAGE_VIDEO').toString();
    if (!await _ensureMicPermission(needCamera: callType == 'TRIAGE_VIDEO')) {
      await _declineCall(callId, reason: 'declined');
      return;
    }

    try {
      state.value = CallSessionState.connecting;
      final res = await ApiClient.instance.post(
        route: '/api/v2/calls/$callId/accept',
        body: const {},
      );
      final map = Map<String, dynamic>.from(res as Map);
      final url = map['livekit_url']?.toString() ?? '';
      final token = map['token']?.toString() ?? '';
      final roomName = map['room_name']?.toString() ?? '';
      final resolvedLabel = (map['caller_display_name'] ?? peerLabel).toString();
      final canVideo = map['can_publish_video'] == true;

      activeCall.value = ActiveCallInfo(
        callId: callId,
        roomName: roomName,
        livekitUrl: url,
        callType: (map['call_type'] ?? callType).toString(),
        peerLabel: resolvedLabel,
        rideId: map['ride_id']?.toString() ?? extra?['ride_id']?.toString(),
        canPublishVideo: canVideo,
        isOutgoing: false,
      );

      Get.to(() => const ActiveCallScreen());
      await _connectLiveKitRoom(url: url, token: token, canVideo: canVideo, isOutgoing: false);
      await FlutterCallkitIncoming.setCallConnected(callId);
      state.value = CallSessionState.active;
      _startElapsedTimer();
    } on ApiClientException catch (e) {
      await FlutterCallkitIncoming.endCall(callId);
      await _cleanupCallState(newState: CallSessionState.ended);
      Fluttertoast.showToast(msg: e.detail);
    } catch (_) {
      await FlutterCallkitIncoming.endCall(callId);
      await _cleanupCallState(newState: CallSessionState.ended);
      Fluttertoast.showToast(msg: 'Unable to join call');
    }
  }

  Future<void> _connectLiveKitRoom({
    required String url,
    required String token,
    required bool canVideo,
    required bool isOutgoing,
  }) async {
    if (!_livekitInitialized) {
      await LiveKitClient.initialize();
      _livekitInitialized = true;
    }
    await _disposeRoomOnly();

    final room = Room(
      roomOptions: const RoomOptions(
        adaptiveStream: true,
        dynacast: true,
        defaultAudioPublishOptions: AudioPublishOptions(
          dtx: true,
          red: true,
          encoding: AudioEncoding.presetSpeech,
        ),
      ),
    );
    _room = room;
    final listener = room.createListener();
    _roomListener = listener;

    listener
      ..on<RoomReconnectingEvent>((_) {
        if (state.value != CallSessionState.ended) {
          state.value = CallSessionState.reconnecting;
        }
      })
      ..on<RoomReconnectedEvent>((_) {
        if (activeCall.value != null) {
          state.value = _connectedAt != null ? CallSessionState.active : CallSessionState.ringing;
        }
      })
      ..on<RoomDisconnectedEvent>((_) async {
        if (activeCall.value != null && state.value != CallSessionState.ended) {
          await _cleanupCallState(newState: CallSessionState.ended);
        }
      })
      ..on<ParticipantConnectedEvent>((_) {
        _pstnFallbackTimer?.cancel();
        unawaited(_stopRingback());
        if (isOutgoing && state.value != CallSessionState.active) {
          state.value = CallSessionState.active;
          _startElapsedTimer();
        }
      })
      ..on<ParticipantDisconnectedEvent>((_) async {
        if (room.remoteParticipants.isEmpty && _connectedAt != null) {
          await hangup();
        }
      })
      ..on<TrackSubscribedEvent>((event) {
        if (event.track is VideoTrack) {
          remoteVideoTrack.value = event.track as VideoTrack;
        }
      })
      ..on<TrackUnsubscribedEvent>((event) {
        if (event.track == remoteVideoTrack.value) {
          remoteVideoTrack.value = null;
        }
      })
      ..on<ParticipantConnectionQualityUpdatedEvent>((event) {
        if (event.participant == room.localParticipant) {
          quality.value = event.connectionQuality;
        }
      });

    await room.connect(url, token);
    await room.localParticipant?.setMicrophoneEnabled(true);
    isMuted.value = false;
    isSpeakerOn.value = canVideo;
    try {
      await AudioManager.instance.setSpeakerOutputPreferred(canVideo, force: true);
    } catch (_) {}
  }

  Future<void> triggerPSTNFallback() async {
    final call = activeCall.value;
    if (call == null) return;
    try {
      final res = await ApiClient.instance.post(
        route: '/api/v2/calls/${call.callId}/fallback-pstn',
        body: const {},
      );
      final cli = (res is Map ? res['cli_number'] : null)?.toString() ?? 'Ambigo Helpline';
      await _cleanupCallState(newState: CallSessionState.ended);
      Fluttertoast.showToast(
        msg: 'Connecting masked phone call via $cli.',
        toastLength: Toast.LENGTH_LONG,
      );
    } on ApiClientException catch (e) {
      Fluttertoast.showToast(msg: e.detail);
    } catch (_) {
      Fluttertoast.showToast(msg: 'Carrier fallback failed, please try again.');
    }
  }

  Future<void> hangup() async {
    final call = activeCall.value;
    if (call == null) {
      await _cleanupCallState(newState: CallSessionState.idle);
      return;
    }
    final isPreConnectCancel =
        call.isOutgoing && (state.value == CallSessionState.initiating || state.value == CallSessionState.ringing);
    try {
      if (isPreConnectCancel) {
        await ApiClient.instance.post(route: '/api/v2/calls/${call.callId}/cancel', body: const {});
      } else {
        final rpcOk = await AdminRealtimeService.instance.callRpc('call_end', {'call_id': call.callId});
        if (!rpcOk) {
          await ApiClient.instance.post(route: '/api/v2/calls/${call.callId}/end', body: const {});
        }
      }
    } catch (_) {
      try {
        await ApiClient.instance.post(route: '/api/v2/calls/${call.callId}/end', body: const {});
      } catch (_) {}
    } finally {
      await FlutterCallkitIncoming.endCall(call.callId);
      await _cleanupCallState(newState: CallSessionState.ended);
    }
  }

  Future<void> toggleMute() => setMuted(!isMuted.value);

  Future<void> setMuted(bool muted) async {
    isMuted.value = muted;
    try {
      await _room?.localParticipant?.setMicrophoneEnabled(!muted);
      final callId = activeCall.value?.callId;
      if (callId != null && Platform.isIOS) {
        await FlutterCallkitIncoming.muteCall(callId, isMuted: muted);
      }
    } catch (_) {}
  }

  Future<void> toggleSpeaker() async {
    final next = !isSpeakerOn.value;
    isSpeakerOn.value = next;
    try {
      await AudioManager.instance.setSpeakerOutputPreferred(next, force: true);
    } catch (_) {}
    if (_ringbackPlayer != null &&
        (state.value == CallSessionState.initiating || state.value == CallSessionState.ringing)) {
      try {
        await _ringbackPlayer?.setAudioContext(_ringbackAudioContext(speaker: next));
      } catch (_) {}
    }
  }

  Future<void> toggleCamera() async {
    if (activeCall.value?.canPublishVideo != true) return;
    final next = !isCameraOn.value;
    isCameraOn.value = next;
    try {
      await _room?.localParticipant?.setCameraEnabled(next);
    } catch (_) {}
  }

  Future<void> _ackRinging(String callId) async {
    try {
      final rpcOk = await AdminRealtimeService.instance.callRpc('call_ringing', {'call_id': callId});
      if (!rpcOk) {
        await ApiClient.instance.post(route: '/api/v2/calls/$callId/ringing', body: const {});
      }
    } catch (_) {}
  }

  Future<void> _declineCall(String callId, {required String reason}) async {
    try {
      final rpcOk = await AdminRealtimeService.instance
          .callRpc('call_decline', {'call_id': callId, 'reason': reason});
      if (!rpcOk) {
        await ApiClient.instance.post(
          route: '/api/v2/calls/$callId/decline',
          body: {'reason': reason},
        );
      }
    } catch (_) {
    } finally {
      await FlutterCallkitIncoming.endCall(callId);
    }
  }

  Future<bool> _ensureMicPermission({bool needCamera = false}) async {
    final mic = await Permission.microphone.request();
    if (!mic.isGranted) {
      Fluttertoast.showToast(msg: 'Microphone permission is required for voice calls.');
      return false;
    }
    if (needCamera) {
      await Permission.camera.request();
    }
    return true;
  }

  void _startElapsedTimer() {
    _connectedAt ??= DateTime.now();
    _elapsedTimer?.cancel();
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final start = _connectedAt;
      if (start != null) {
        elapsed.value = DateTime.now().difference(start);
      }
    });
  }

  void _startPstnFallbackTimer(String callId) {
    _pstnFallbackTimer?.cancel();
    _pstnFallbackTimer = Timer(const Duration(seconds: 8), () {
      if (activeCall.value?.callId == callId &&
          (state.value == CallSessionState.initiating || state.value == CallSessionState.ringing)) {
        pstnFallbackOffered.value = true;
      }
    });
  }

  Future<void> _disposeRoomOnly() async {
    await _roomListener?.dispose();
    _roomListener = null;
    try {
      await _room?.disconnect();
      await _room?.dispose();
    } catch (_) {}
    _room = null;
    remoteVideoTrack.value = null;
  }

  AudioContext _ringbackAudioContext({required bool speaker}) {
    return AudioContextConfig(
      route: speaker ? AudioContextConfigRoute.speaker : AudioContextConfigRoute.earpiece,
      focus: AudioContextConfigFocus.mixWithOthers,
      stayAwake: true,
    ).build();
  }

  Future<void> _startRingback({required bool speaker}) async {
    await _stopRingback();
    try {
      final player = AudioPlayer(playerId: 'ambigo_ringback');
      _ringbackPlayer = player;
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setAudioContext(_ringbackAudioContext(speaker: speaker));
      await player.play(AssetSource('sounds/ringback.wav'), volume: 0.8);
    } catch (e) {
      safePrint('Admin CallCoordinator._startRingback error: $e');
    }
  }

  Future<void> _stopRingback() async {
    final player = _ringbackPlayer;
    _ringbackPlayer = null;
    if (player == null) return;
    try {
      await player.stop();
      await player.dispose();
    } catch (_) {}
  }

  Future<void> _cleanupCallState({required CallSessionState newState}) async {
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
    _pstnFallbackTimer?.cancel();
    _pstnFallbackTimer = null;
    _connectedAt = null;
    await _stopRingback();
    await _disposeRoomOnly();
    isMuted.value = false;
    isSpeakerOn.value = false;
    isCameraOn.value = false;
    pstnFallbackOffered.value = false;
    elapsed.value = Duration.zero;
    activeCall.value = null;
    state.value = newState;
    if (newState == CallSessionState.ended) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (state.value == CallSessionState.ended) {
          state.value = CallSessionState.idle;
        }
      });
    }
  }

  bool _hasSeenInvite(String callId) => _handledInviteIds.contains(callId);

  void _markInviteSeen(String callId) {
    if (_handledInviteIds.add(callId)) {
      _handledInviteOrder.addLast(callId);
      while (_handledInviteOrder.length > 64) {
        final oldest = _handledInviteOrder.removeFirst();
        _handledInviteIds.remove(oldest);
      }
    }
  }

  static CallKitParams _buildIncomingParams({
    required String callId,
    required String callerLabel,
    required bool canVideo,
    required Map<String, dynamic> extra,
  }) {
    return CallKitParams(
      id: callId,
      nameCaller: callerLabel,
      appName: 'Ambigo Hospital Partner',
      handle: 'Ambigo Call',
      type: canVideo ? 1 : 0,
      duration: 30000,
      extra: extra,
      android: const AndroidParams(
        isCustomNotification: true,
        isShowLogo: false,
        ringtonePath: 'system_ringtone_default',
        backgroundColor: '#0F172A',
        actionColor: '#16A34A',
        textColor: '#FFFFFF',
        incomingCallNotificationChannelName: 'Ambigo Voice Calls',
        missedCallNotificationChannelName: 'Missed Calls',
        isShowFullLockedScreen: true,
        isFullScreen: false,
      ),
      ios: IOSParams(
        iconName: 'AppIcon',
        handleType: 'generic',
        supportsVideo: canVideo,
        maximumCallGroups: 1,
        maximumCallsPerCallGroup: 1,
        configureAudioSession: false,
        audioSessionMode: 'voiceChat',
        includesCallsInRecents: false,
      ),
    );
  }
}
