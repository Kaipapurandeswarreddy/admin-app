enum CallSessionState {
  idle,
  initiating,
  ringing,
  connecting,
  active,
  reconnecting,
  ended,
}

class ActiveCallInfo {
  const ActiveCallInfo({
    required this.callId,
    required this.roomName,
    required this.livekitUrl,
    required this.callType,
    required this.peerLabel,
    this.rideId,
    this.canPublishVideo = false,
    this.isOutgoing = false,
  });

  final String callId;
  final String roomName;
  final String livekitUrl;
  final String callType;
  final String peerLabel;
  final String? rideId;
  final bool canPublishVideo;
  final bool isOutgoing;
}
