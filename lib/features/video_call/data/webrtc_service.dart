import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

class WebRTCService {
  Function()? onCallEndedByRemote;
  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;

  final _firestore = FirebaseFirestore.instance;
  String? _roomId;

  StreamSubscription? _roomSub;
  StreamSubscription? _callerCandidatesSub;
  StreamSubscription? _calleeCandidatesSub;

  final Map<String, dynamic> _iceServers = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'},
      {'urls': 'stun:stun1.l.google.com:19302'},
    ],
  };


  Function(MediaStream stream)? onRemoteStream;
  Function(RTCPeerConnectionState state)? onConnectionState;

  Future<MediaStream> getLocalStream() async {
    final stream = await navigator.mediaDevices.getUserMedia({
      'audio': true,
      'video': {'facingMode': 'user'},
    });
    _localStream = stream;
    return stream;
  }

  Future<void> joinOrCreateRoom(String roomId) async {

    _roomId = roomId;
    final roomRef = _firestore.collection('calls').doc(roomId);
    final roomSnapshot = await roomRef.get();

    _peerConnection = await createPeerConnection(_iceServers);

    _localStream?.getTracks().forEach((track) {
      _peerConnection!.addTrack(track, _localStream!);
    });

    _peerConnection!.onTrack = (RTCTrackEvent event) {
      if (event.streams.isNotEmpty) {
        onRemoteStream?.call(event.streams[0]);
      }
    };

    _peerConnection!.onConnectionState = (connState) {
      onConnectionState?.call(connState);
    };

    if (!roomSnapshot.exists) {
      await _createOffer(roomRef);
    } else {
      await _createAnswer(roomRef, roomSnapshot);
    }

    _roomSub ??= roomRef.snapshots().listen((snapshot) {
      final data = snapshot.data() as Map<String, dynamic>?;
      if (data != null && data['callEnded'] == true) {
        onCallEndedByRemote?.call();
      }
    });
  }

  Future<void> _createOffer(DocumentReference roomRef) async {
    final callerCandidates = roomRef.collection('callerCandidates');

    _peerConnection!.onIceCandidate = (candidate) {
      callerCandidates.add(candidate.toMap());
    };

    final offer = await _peerConnection!.createOffer();
    await _peerConnection!.setLocalDescription(offer);

    await roomRef.set({
      'offer': {'sdp': offer.sdp, 'type': offer.type},
    });

    // Listen for the answer from the other device
    _roomSub = roomRef.snapshots().listen((snapshot) async {
      final data = snapshot.data() as Map<String, dynamic>?;
      if (data != null && data['answer'] != null) {
        final existingRemote = await _peerConnection!.getRemoteDescription();
        if (existingRemote == null) {
          final answer = data['answer'];
          await _peerConnection!.setRemoteDescription(
            RTCSessionDescription(answer['sdp'], answer['type']),
          );
        }
      }
    });

    // Listen for the other device's ICE candidates
    _calleeCandidatesSub =
        roomRef.collection('calleeCandidates').snapshots().listen((snapshot) {
          for (final change in snapshot.docChanges) {
            if (change.type == DocumentChangeType.added) {
              final data = change.doc.data() as Map<String, dynamic>;
              _peerConnection!.addCandidate(RTCIceCandidate(
                data['candidate'],
                data['sdpMid'],
                data['sdpMLineIndex'],
              ));
            }
          }
        });
  }

  Future<void> _createAnswer(
      DocumentReference roomRef, DocumentSnapshot roomSnapshot) async {
    final calleeCandidates = roomRef.collection('calleeCandidates');

    _peerConnection!.onIceCandidate = (candidate) {
      calleeCandidates.add(candidate.toMap());
    };

    final data = roomSnapshot.data() as Map<String, dynamic>;
    final offer = data['offer'];
    await _peerConnection!.setRemoteDescription(
      RTCSessionDescription(offer['sdp'], offer['type']),
    );

    final answer = await _peerConnection!.createAnswer();
    await _peerConnection!.setLocalDescription(answer);

    await roomRef.update({
      'answer': {'sdp': answer.sdp, 'type': answer.type},
    });

    _callerCandidatesSub =
        roomRef.collection('callerCandidates').snapshots().listen((snapshot) {
          for (final change in snapshot.docChanges) {
            if (change.type == DocumentChangeType.added) {
              final data = change.doc.data() as Map<String, dynamic>;
              _peerConnection!.addCandidate(RTCIceCandidate(
                data['candidate'],
                data['sdpMid'],
                data['sdpMLineIndex'],
              ));
            }
          }
        });
  }

  void toggleMic(bool enabled) {
    _localStream?.getAudioTracks().forEach((track) => track.enabled = enabled);
  }

  void toggleCamera(bool enabled) {
    _localStream?.getVideoTracks().forEach((track) => track.enabled = enabled);
  }

  Future<void> hangUp() async {
    if (_roomId != null) {
      final roomRef = _firestore.collection('calls').doc(_roomId);

      await roomRef.update({'callEnded': true}).catchError((_) {});
    }

    _localStream?.getTracks().forEach((track) => track.stop());
    await _peerConnection?.close();
    await _roomSub?.cancel();
    await _callerCandidatesSub?.cancel();
    await _calleeCandidatesSub?.cancel();

    if (_roomId != null) {
      final roomRef = _firestore.collection('calls').doc(_roomId);
      await _deleteSubcollection(roomRef.collection('callerCandidates'));
      await _deleteSubcollection(roomRef.collection('calleeCandidates'));
      await roomRef.delete();
    }
  }

  Future<void> _deleteSubcollection(CollectionReference collection) async {
    final snapshot = await collection.get();
    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }
}