import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../application/video_call_notifier.dart';
import '../application/video_call_state.dart';

class VideoCallScreen extends ConsumerStatefulWidget {
  final String roomId;
  final String patientName;

  const VideoCallScreen({
    super.key,
    required this.roomId,
    required this.patientName,
  });

  @override
  ConsumerState<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends ConsumerState<VideoCallScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(videoCallProvider.notifier).startCall(widget.roomId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(videoCallProvider);

    ref.listen<VideoCallState>(videoCallProvider, (previous, next) {
      if (next.status == CallStatus.ended) {
        Navigator.of(context).pop();
      }
    });

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Remote video full screen background
            Positioned.fill(
              child: state.remoteRenderer.srcObject != null
                  ? RTCVideoView(
                state.remoteRenderer,
                objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
              )
                  : Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Colors.white),
                    const SizedBox(height: 16),
                    Text(
                      'Waiting for ${widget.patientName} to join...',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),

            // Local video preview small, top right
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                width: 110,
                height: 150,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white24),
                ),
                clipBehavior: Clip.hardEdge,
                child: RTCVideoView(
                  state.localRenderer,
                  mirror: true,
                  objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                ),
              ),
            ),

            // Call duration timer - top center
            if (state.status == CallStatus.connected)
              Positioned(
                top: 16,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _formatDuration(state.callDuration),
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                ),
              ),

            // Controls
            Positioned(
              bottom: 32,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _controlButton(
                    icon: state.isMicOn ? Icons.mic : Icons.mic_off,
                    onPressed: () => ref.read(videoCallProvider.notifier).toggleMic(),
                    backgroundColor: state.isMicOn ? Colors.white24 : Colors.red,
                  ),
                  const SizedBox(width: 20),
                  _controlButton(
                    icon: Icons.call_end,
                    onPressed: () => ref.read(videoCallProvider.notifier).endCall(),
                    backgroundColor: Colors.red,
                    size: 64,
                  ),
                  const SizedBox(width: 20),
                  _controlButton(
                    icon: state.isCameraOn ? Icons.videocam : Icons.videocam_off,
                    onPressed: () => ref.read(videoCallProvider.notifier).toggleCamera(),
                    backgroundColor: state.isCameraOn ? Colors.white24 : Colors.red,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _controlButton({
    required IconData icon,
    required VoidCallback onPressed,
    required Color backgroundColor,
    double size = 56,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: backgroundColor),
      child: IconButton(
        icon: Icon(icon, color: Colors.white),
        onPressed: onPressed,
      ),
    );
  }
}

String _formatDuration(Duration d) {
  final minutes = d.inMinutes.toString().padLeft(2, '0');
  final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}