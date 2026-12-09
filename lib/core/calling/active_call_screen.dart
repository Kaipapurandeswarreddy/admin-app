import 'package:admin/core/calling/call_coordinator.dart';
import 'package:admin/core/calling/call_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:livekit_client/livekit_client.dart';

/// Full-screen active call experience for Ambigo Admin & Hospital Partner,
/// styled with Ambigo's dark + orange calling layout and PSTN fallback.
class ActiveCallScreen extends StatefulWidget {
  const ActiveCallScreen({super.key});

  @override
  State<ActiveCallScreen> createState() => _ActiveCallScreenState();
}

class _ActiveCallScreenState extends State<ActiveCallScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String _headline(ActiveCallInfo info, CallSessionState s) {
    switch (s) {
      case CallSessionState.initiating:
      case CallSessionState.ringing:
        if (info.callType == 'TRIAGE_VIDEO') return 'Calling Ambulance...';
        return 'Calling ${info.peerLabel}...';
      case CallSessionState.connecting:
        return 'Connecting...';
      case CallSessionState.reconnecting:
        return 'Reconnecting...';
      case CallSessionState.active:
        return info.peerLabel;
      case CallSessionState.ended:
        return 'Call ended';
      case CallSessionState.idle:
        return '';
    }
  }

  String _subtitle(CallSessionState s, Duration d) {
    switch (s) {
      case CallSessionState.initiating:
        return 'Connecting call...';
      case CallSessionState.ringing:
        return 'Ringing...';
      case CallSessionState.connecting:
        return 'Connecting audio...';
      case CallSessionState.reconnecting:
        return 'Reconnecting audio...';
      case CallSessionState.active:
        return _formatDuration(d);
      case CallSessionState.ended:
        return 'Disconnected';
      case CallSessionState.idle:
        return '';
    }
  }

  String _roleTag(ActiveCallInfo info) {
    switch (info.callType) {
      case 'TRIAGE_VIDEO':
        return '(Ambulance)';
      case 'SOS':
        return '(Driver)';
      default:
        return '(Ambigo)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = CallCoordinator.instance;
    return Scaffold(
      backgroundColor: const Color(0xFF0D0E14),
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _AmbigoCallWavesPainter()),
          ),
          SafeArea(
            child: Obx(() {
              final info = c.activeCall.value;
              final st = c.state.value;
              if (info == null || st == CallSessionState.idle || st == CallSessionState.ended) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (Navigator.of(context).canPop()) Navigator.of(context).pop();
                });
                return const SizedBox.shrink();
              }
              final videoTrack = c.remoteVideoTrack.value;
              final isRinging =
                  st == CallSessionState.initiating || st == CallSessionState.ringing;

              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 20.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          iconSize: 64.sp,
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Colors.white70,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 36.w, vertical: 16.h),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1D1E28).withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(999.r),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.10),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12.r),
                                child: Image.asset(
                                  'assets/ambigo/app_icon.png',
                                  width: 48.r,
                                  height: 48.r,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              SizedBox(width: 16.w),
                              Text(
                                info.callType == 'TRIAGE_VIDEO'
                                    ? 'Hospital Triage'
                                    : 'Ambigo Call',
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 38.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(right: 12.w),
                          child: Icon(
                            Icons.signal_cellular_alt_rounded,
                            color: c.quality.value == ConnectionQuality.poor
                                ? const Color(0xFFFBBF24)
                                : const Color(0xFF4ADE80),
                            size: 50.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: videoTrack != null
                        ? Padding(
                            padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 12.h),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(32.r),
                              child: VideoTrackRenderer(videoTrack),
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedBuilder(
                                animation: _pulseCtrl,
                                builder: (context, child) {
                                  final t = isRinging ? _pulseCtrl.value : 0.25;
                                  return SizedBox(
                                    width: 620.r,
                                    height: 620.r,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Container(
                                          width: (540 + 64 * t).r,
                                          height: (540 + 64 * t).r,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: const Color(0xFFF97316)
                                                .withValues(alpha: 0.08 + 0.05 * t),
                                          ),
                                        ),
                                        Container(
                                          width: (500 + 28 * t).r,
                                          height: (500 + 28 * t).r,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: const Color(0xFFF97316)
                                                  .withValues(alpha: 0.30 + 0.22 * t),
                                              width: 2,
                                            ),
                                          ),
                                        ),
                                        child!,
                                      ],
                                    ),
                                  );
                                },
                                child: Container(
                                  width: 460.r,
                                  height: 460.r,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    border: Border.all(
                                      color: const Color(0xFFF97316),
                                      width: 6.r,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFF97316).withValues(alpha: 0.28),
                                        blurRadius: 36,
                                        spreadRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: info.callType == 'SOS'
                                        ? ClipOval(
                                            child: Image.asset(
                                              'assets/ambigo/driver_avatar.png',
                                              width: 448.r,
                                              height: 448.r,
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                        : Padding(
                                            padding: EdgeInsets.all(58.r),
                                            child: Image.asset(
                                              'assets/ambigo/orange_logo_nobg.PNG',
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 42.h),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 48.w),
                                child: Text(
                                  _headline(info, st),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 74.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: -0.6,
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              Text(
                                _subtitle(st, c.elapsed.value),
                                style: GoogleFonts.inter(
                                  fontSize: 42.sp,
                                  color: Colors.white60,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 60.h),
                              Container(
                                constraints: BoxConstraints(minWidth: 660.w),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 52.w,
                                  vertical: 26.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF181A24).withValues(alpha: 0.94),
                                  borderRadius: BorderRadius.circular(999.r),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.14),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.local_shipping_rounded,
                                      color: const Color(0xFFF97316),
                                      size: 66.r,
                                    ),
                                    Container(
                                      width: 1.5,
                                      height: 76.h,
                                      margin: EdgeInsets.symmetric(horizontal: 38.w),
                                      color: Colors.white.withValues(alpha: 0.22),
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          info.peerLabel,
                                          style: GoogleFonts.inter(
                                            color: Colors.white,
                                            fontSize: 40.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          _roleTag(info),
                                          style: GoogleFonts.inter(
                                            color: Colors.white60,
                                            fontSize: 34.sp,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                  ),
                  if (c.pstnFallbackOffered.value)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 48.w, vertical: 18.h),
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: const Color(0xFF181A24).withValues(alpha: 0.9),
                          side: const BorderSide(color: Color(0xFFFBBF24), width: 1.5),
                          padding: EdgeInsets.symmetric(horizontal: 36.w, vertical: 24.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999.r),
                          ),
                        ),
                        onPressed: c.triggerPSTNFallback,
                        icon: Icon(
                          Icons.phone_forwarded_rounded,
                          color: const Color(0xFFFBBF24),
                          size: 42.sp,
                        ),
                        label: Text(
                          'Poor internet? Switch to Masked Phone Call',
                          style: GoogleFonts.inter(
                            fontSize: 34.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(48.w, 24.h, 48.w, 84.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _CallControlButton(
                          icon: c.isMuted.value ? Icons.mic_off_rounded : Icons.mic_rounded,
                          label: c.isMuted.value ? 'Unmute' : 'Mute',
                          active: c.isMuted.value,
                          onTap: c.toggleMute,
                        ),
                        _CallControlButton(
                          icon: Icons.volume_up_rounded,
                          label: 'Speaker',
                          active: c.isSpeakerOn.value,
                          onTap: c.toggleSpeaker,
                        ),
                        if (info.canPublishVideo)
                          _CallControlButton(
                            icon: c.isCameraOn.value
                                ? Icons.videocam_rounded
                                : Icons.videocam_off_rounded,
                            label: 'Video',
                            active: c.isCameraOn.value,
                            onTap: c.toggleCamera,
                          ),
                        _CallControlButton(
                          icon: Icons.call_end_rounded,
                          label: 'End',
                          backgroundColor: const Color(0xFFEF4444),
                          onTap: c.hangup,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _CallControlButton extends StatelessWidget {
  const _CallControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.backgroundColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? (active ? Colors.white : const Color(0xFF232533));
    final fg = backgroundColor != null
        ? Colors.white
        : (active ? const Color(0xFF0D0E14) : Colors.white);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999.r),
          child: Container(
            width: 176.r,
            height: 176.r,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, color: fg, size: 74.sp),
          ),
        ),
        SizedBox(height: 18.h),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 36.sp,
            color: Colors.white70,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _AmbigoCallWavesPainter extends CustomPainter {
  const _AmbigoCallWavesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final topDark = Paint()
      ..color = const Color(0xFFEA580C).withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;
    final topLight = Paint()
      ..color = const Color(0xFFF97316).withValues(alpha: 0.30)
      ..style = PaintingStyle.fill;

    final p1 = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.56, 0)
      ..quadraticBezierTo(size.width * 0.36, size.height * 0.14, 0, size.height * 0.21)
      ..close();
    canvas.drawPath(p1, topDark);

    final p2 = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.34, 0)
      ..quadraticBezierTo(size.width * 0.22, size.height * 0.10, 0, size.height * 0.15)
      ..close();
    canvas.drawPath(p2, topLight);

    final bottomDark = Paint()
      ..color = const Color(0xFFC2410C).withValues(alpha: 0.30)
      ..style = PaintingStyle.fill;
    final bottomWarm = Paint()
      ..color = const Color(0xFFEA580C).withValues(alpha: 0.38)
      ..style = PaintingStyle.fill;

    final b1 = Path()
      ..moveTo(0, size.height * 0.94)
      ..quadraticBezierTo(size.width * 0.36, size.height * 0.89, size.width * 0.72, size.height * 0.95)
      ..quadraticBezierTo(size.width * 0.88, size.height * 0.97, size.width, size.height * 0.92)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(b1, bottomDark);

    final b2 = Path()
      ..moveTo(0, size.height * 0.97)
      ..quadraticBezierTo(size.width * 0.48, size.height * 0.91, size.width, size.height * 0.94)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(b2, bottomWarm);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Compact floating pill shown when Admin/Hospital MD minimizes an active call.
class ActiveCallFloatingPill extends StatelessWidget {
  const ActiveCallFloatingPill({super.key});

  @override
  Widget build(BuildContext context) {
    final c = CallCoordinator.instance;
    return Obx(() {
      if (!c.hasLiveCall || c.activeCall.value == null) {
        return const SizedBox.shrink();
      }
      final info = c.activeCall.value!;
      final mins = c.elapsed.value.inMinutes.remainder(60).toString().padLeft(2, '0');
      final secs = c.elapsed.value.inSeconds.remainder(60).toString().padLeft(2, '0');
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Get.to(() => const ActiveCallScreen()),
          borderRadius: BorderRadius.circular(999.r),
          child: Container(
            margin: EdgeInsets.only(bottom: 20.h),
            padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 18.h),
            decoration: BoxDecoration(
              color: const Color(0xFFEA580C),
              borderRadius: BorderRadius.circular(999.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.call_rounded, color: Colors.white, size: 42.sp),
                SizedBox(width: 14.w),
                Text(
                  c.state.value == CallSessionState.active
                      ? '${info.peerLabel} • $mins:$secs'
                      : '${info.peerLabel} • Calling...',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 34.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
