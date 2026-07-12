import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../data/webrtc_service.dart';
import 'video_call_state.dart';

class VideoCallNotifier extends StateNotifier<VideoCallState> {
  final WebRTCService _service = WebRTCService();
  Timer? _timer;
  bool _isEnding = false;

  VideoCallNotifier()
      : super(VideoCallState(
    localRenderer: RTCVideoRenderer(),
    remoteRenderer: RTCVideoRenderer(),
  ));

  Future<void> startCall(String roomId) async {
    await state.localRenderer.initialize();
    await state.remoteRenderer.initialize();

    final localStream = await _service.getLocalStream();
    state.localRenderer.srcObject = localStream;

    _service.onRemoteStream = (stream) {
      if (!mounted) return;
      state.remoteRenderer.srcObject = stream;
      state = state.copyWith(status: CallStatus.connected);
      _startTimer();
    };

    _service.onConnectionState = (connState) {
      if (!mounted) return;
      if (connState == RTCPeerConnectionState.RTCPeerConnectionStateDisconnected ||
          connState == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
          connState == RTCPeerConnectionState.RTCPeerConnectionStateClosed) {
        _finishCall();
      }
    };

    _service.onCallEndedByRemote = () {
      _finishCall();
    };

    await _service.joinOrCreateRoom(roomId);
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        _timer?.cancel();
        return;
      }
      state = state.copyWith(
        callDuration: state.callDuration + const Duration(seconds: 1),
      );
    });
  }

  void toggleMic() {
    final newValue = !state.isMicOn;
    _service.toggleMic(newValue);
    state = state.copyWith(isMicOn: newValue);
  }

  void toggleCamera() {
    final newValue = !state.isCameraOn;
    _service.toggleCamera(newValue);
    state = state.copyWith(isCameraOn: newValue);
  }

  Future<void> endCall() async {
    await _finishCall();
  }

  Future<void> _finishCall() async {
    if (_isEnding) return;
    _isEnding = true;

    _timer?.cancel();

    try {
      await _service.hangUp();
    } catch (e) {
      debugPrint('hangUp error (already closed, safe to ignore): $e');
    }

    if (mounted) {
      state = state.copyWith(status: CallStatus.ended);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    state.localRenderer.dispose();
    state.remoteRenderer.dispose();
    super.dispose();
  }
}

final videoCallProvider =
StateNotifierProvider.autoDispose<VideoCallNotifier, VideoCallState>((ref) {
  final notifier = VideoCallNotifier();
  ref.onDispose(() {
    notifier.endCall();
  });
  return notifier;
});