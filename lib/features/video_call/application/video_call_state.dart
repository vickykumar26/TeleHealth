import 'package:flutter_webrtc/flutter_webrtc.dart';

enum CallStatus { connecting, connected, ended }

class VideoCallState {
  final RTCVideoRenderer localRenderer;
  final RTCVideoRenderer remoteRenderer;
  final bool isMicOn;
  final bool isCameraOn;
  final CallStatus status;
  final Duration callDuration;

  const VideoCallState({
    required this.localRenderer,
    required this.remoteRenderer,
    this.isMicOn = true,
    this.isCameraOn = true,
    this.status = CallStatus.connecting,
    this.callDuration = Duration.zero,
  });

  VideoCallState copyWith({
    bool? isMicOn,
    bool? isCameraOn,
    CallStatus? status,
    Duration? callDuration,
  }) {
    return VideoCallState(
      localRenderer: localRenderer,
      remoteRenderer: remoteRenderer,
      isMicOn: isMicOn ?? this.isMicOn,
      isCameraOn: isCameraOn ?? this.isCameraOn,
      status: status ?? this.status,
      callDuration: callDuration ?? this.callDuration,
    );
  }
}