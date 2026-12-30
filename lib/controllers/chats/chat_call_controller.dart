import 'dart:async';
import 'dart:convert';

import 'package:aayuemployeetracking/controllers/auth/authController.dart';
import 'package:aayuemployeetracking/controllers/chats/chat_controllers.dart';
import 'package:aayuemployeetracking/models/chats/chat_models.dart';
import 'package:aayuemployeetracking/services/chats/call_ringtone_service.dart';
import 'package:aayuemployeetracking/services/chats/chat_services.dart';
import 'package:aayuemployeetracking/services/notifications/notification_service.dart';
import 'package:aayuemployeetracking/views/chats/call_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:get/get.dart' hide navigator;
import 'package:permission_handler/permission_handler.dart';

class ChatCallController extends GetxController {
  final Rxn<ChatCall> incomingCall = Rxn<ChatCall>();
  final Rxn<ChatCall> activeCall = Rxn<ChatCall>();
  final RxBool isMuted = false.obs;
  final RxBool isSpeakerOn = false.obs;
  final RxString statusText = ''.obs;

  RTCPeerConnection? _peer;
  MediaStream? _localStream;
  MediaStream? _remoteStream;
  RTCVideoRenderer? _remoteRenderer;
  final List<RTCIceCandidate> _pendingCandidates = [];
  bool _remoteDescriptionSet = false;
  bool _processingSignals = false;
  bool _screenOpen = false;
  bool _ending = false;
  Timer? _signalPollTimer;
  Timer? _ringTimeoutTimer;

  final CallRingtoneService _ringtone = CallRingtoneService();

  String get currentUserId =>
      (Get.find<Authcontroller>().currentUser.value?.data?.userId ?? '')
          .toString()
          .toLowerCase();

  bool get isCaller {
    final call = activeCall.value ?? incomingCall.value;
    return call != null && call.callerUserId.toLowerCase() == currentUserId;
  }

  String get otherPartyName {
    final call = activeCall.value ?? incomingCall.value;
    if (call == null) return 'Call';
    return isCaller ? call.calleeName : call.callerName;
  }

  // ------------------------------------------------------------- INCOMING

  void handleIncomingCall(ChatCall call, {bool ring = true}) {
    if (activeCall.value != null) return; // already on an active call
    if (incomingCall.value?.id == call.id) return;
    incomingCall.value = call;
    statusText.value = 'Incoming call';
    if (ring) {
      unawaited(_ringtone.start(outgoing: false));
    }
    final foreground = Get.isRegistered<ChatControllers>()
        ? Get.find<ChatControllers>().isAppForeground
        : true;
    if (!foreground) {
      // Bring the phone up with a full-screen call alert when in background.
      unawaited(
        ChatNotificationService.showIncomingCallLocal(
          callId: call.id,
          callerName: call.callerName,
          call: _callToMap(call),
        ),
      );
    }
    _openScreen();
    _startRingTimeout(call.id);
  }

  Map<String, dynamic> _callToMap(ChatCall call) => {
        'id': call.id,
        'callerUserId': call.callerUserId,
        'calleeUserId': call.calleeUserId,
        'callerName': call.callerName,
        'calleeName': call.calleeName,
        'status': call.status,
        'startedAt': call.startedAt?.toUtc().toIso8601String(),
        'answeredAt': call.answeredAt?.toUtc().toIso8601String(),
        'endedAt': call.endedAt?.toUtc().toIso8601String(),
      };

  Future<void> pollIncoming() async {
    if (activeCall.value != null || incomingCall.value != null) return;
    try {
      final call = await ChatServices.getIncomingCall();
      if (call != null && call.isRinging) {
        handleIncomingCall(call);
      }
    } catch (_) {}
  }

  void _startRingTimeout(String callId) {
    _ringTimeoutTimer?.cancel();
    // Incoming calls older than 45 seconds are expired by the API.
    _ringTimeoutTimer = Timer(const Duration(seconds: 45), () {
      final incoming = incomingCall.value;
      if (incoming != null && incoming.id == callId) {
        unawaited(getCallStatusAndFinish(callId, 'Missed'));
      }
    });
  }

  Future<void> getCallStatusAndFinish(String callId, String status) async {
    try {
      final call = await ChatServices.getCall(callId);
      if (call.isFinal) {
        _finishFromRemote(call.status);
        return;
      }
    } catch (_) {}
    try {
      await ChatServices.updateCallStatus(callId, status);
    } catch (_) {}
    _finishFromRemote(status);
  }

  // ---------------------------------------------------------------- OUTGOING

  Future<void> startCall({
    required String calleeUserId,
    required String calleeName,
  }) async {
    if (activeCall.value != null || incomingCall.value != null) {
      Get.snackbar('Call', 'Another call is already in progress.');
      return;
    }
    if (!await _ensureMic()) return;
    try {
      final call = await ChatServices.createCall(calleeUserId);
      activeCall.value = call;
      statusText.value = 'Ringing…';
      _openScreen();
      _startOutgoingRingTimeout(call.id);
      // Start the ringtone before WebRTC takes over the audio session.
      // Starting it afterwards used to reset the audio mode and break the
      // voice call route.
      unawaited(_ringtone.start(outgoing: true));
      await _initPeerAndMedia();
      final offer = await _peer!.createOffer();
      await _peer!.setLocalDescription(offer);
      await ChatServices.postSignal(
        call.id,
        signalType: 'offer',
        payload: jsonEncode({'type': 'offer', 'sdp': offer.sdp}),
      );
      _startSignalPoll();
    } catch (e) {
      _showError(chatErrorMessage(e));
      await _cleanup();
    }
  }

  void _startOutgoingRingTimeout(String callId) {
    _ringTimeoutTimer?.cancel();
    _ringTimeoutTimer = Timer(const Duration(seconds: 45), () {
      final call = activeCall.value;
      if (call != null && call.id == callId && !call.isActive) {
        unawaited(endCall());
      }
    });
  }

  Future<void> acceptIncoming() async {
    final call = incomingCall.value;
    if (call == null) return;
    // Clear the alert at once so it leaves the notification center even if
    // the rest of the setup is slow.
    unawaited(ChatNotificationService.cancelCallNotification(call.id));
    if (!await _ensureMic()) return;
    try {
      _ringTimeoutTimer?.cancel();
      _ringTimeoutTimer = null;
      await _resetAudioForNewCall();
      await ChatServices.updateCallStatus(call.id, 'Active');
      activeCall.value = call.copyWith(status: 'Active');
      incomingCall.value = null;
      statusText.value = 'Connecting…';
      await _initPeerAndMedia();
      _startSignalPoll();
      await _pullSignals(call.id);
    } catch (e) {
      _showError(chatErrorMessage(e));
      await _cleanup();
    }
  }

  Future<void> rejectIncoming() async {
    final call = incomingCall.value;
    if (call == null) return;
    // Clear the alert at once so it leaves the notification center even if
    // the server call below fails.
    unawaited(ChatNotificationService.cancelCallNotification(call.id));
    try {
      await ChatServices.updateCallStatus(call.id, 'Rejected');
      await ChatServices.postSignal(call.id, signalType: 'hangup', payload: '{}');
    } catch (_) {}
    await _cleanup();
  }

  Future<void> _stopRingtone() async {
    await _ringtone.stop();
  }

  /// Stops ringing and starts the next call on the earpiece. Only used
  /// before WebRTC starts media and on cleanup, never while the user is on
  /// an active call (so a speaker choice is not overridden).
  Future<void> _resetAudioForNewCall() async {
    await _ringtone.stop();
    try {
      await Helper.setSpeakerphoneOn(false);
    } catch (_) {}
    isSpeakerOn.value = false;
  }

  Future<void> _applySpeakerRoute() async {
    try {
      await Helper.setSpeakerphoneOn(isSpeakerOn.value);
    } catch (_) {}
  }

  Future<void> endCall() async {
    if (_ending) return;
    _ending = true;
    final call = activeCall.value ?? incomingCall.value;
    try {
      if (call != null) {
        await ChatServices.updateCallStatus(call.id, 'Ended');
        await ChatServices.postSignal(
          call.id,
          signalType: 'hangup',
          payload: '{}',
        );
        await ChatNotificationService.cancelCallNotification(call.id);
      }
    } catch (_) {}
    await _cleanup();
    _ending = false;
  }

  // ---------------------------------------------------------------- HUB EVENTS

  void handleCallUpdated(ChatCall call) {
    final active = activeCall.value;
    if (active != null && active.id == call.id) {
      if (call.isFinal) {
        _finishFromRemote(call.status);
      } else {
        activeCall.value = call;
        if (call.isActive) {
          unawaited(_stopRingtone());
          if (statusText.value.trim().isEmpty) statusText.value = 'Connected';
        }
      }
      return;
    }
    final incoming = incomingCall.value;
    if (incoming != null && incoming.id == call.id) {
      if (call.isFinal) {
        _finishFromRemote(call.status);
      } else if (call.isActive) {
        // The caller ended the ring and the call is now active.
        activeCall.value = call;
        incomingCall.value = null;
        statusText.value = 'Connecting…';
        unawaited(_stopRingtone());
        if (_peer == null) {
          unawaited(_acceptRemoteActive(call));
        }
      }
    }
  }

  Future<void> _acceptRemoteActive(ChatCall call) async {
    try {
      await _initPeerAndMedia();
      _startSignalPoll();
      await _pullSignals(call.id);
    } catch (_) {}
  }

  void handleSignalEvent(String callId, String signalType) {
    if (callId.isEmpty) return;
    final active = activeCall.value;
    if (active != null && active.id == callId) {
      if (signalType == 'hangup') {
        _finishFromRemote('Ended');
      } else {
        _pullSignals(callId);
      }
      return;
    }
    final incoming = incomingCall.value;
    if (incoming != null &&
        incoming.id == callId &&
        signalType == 'hangup') {
      _finishFromRemote('Missed');
    }
  }

  void _finishFromRemote(String status) {
    final wasIncoming = incomingCall.value != null && activeCall.value == null;
    final text = status.toLowerCase() == 'missed'
        ? 'Missed call'
        : 'Call ended';
    // Cleanup starts by closing the call screen. Show the message after it so
    // the message is not closed together with the screen.
    unawaited(_cleanup());
    if (wasIncoming) _showError(text);
  }

  // ----------------------------------------------------------------- WEBRTC

  Future<bool> _ensureMic() async {
    try {
      final status = await Permission.microphone.request();
      if (status.isGranted) return true;
      _showError('Microphone permission is required for calls.');
      return false;
    } catch (_) {
      _showError('Microphone permission is required for calls.');
      return false;
    }
  }

  Future<void> _initPeerAndMedia() async {
    final ice = await ChatServices.getIceServers();
    _remoteDescriptionSet = false;
    _pendingCandidates.clear();
    // Make sure WebRTC uses the voice communication audio mode and routes
    // audio even on devices that need explicit routing.
    try {
      await Helper.setAndroidAudioConfiguration(
        AndroidAudioConfiguration(
          manageAudioFocus: true,
          androidAudioMode: AndroidAudioMode.inCommunication,
          androidAudioFocusMode: AndroidAudioFocusMode.gain,
          androidAudioStreamType: AndroidAudioStreamType.voiceCall,
          androidAudioAttributesUsageType:
              AndroidAudioAttributesUsageType.voiceCommunication,
          androidAudioAttributesContentType:
              AndroidAudioAttributesContentType.speech,
          forceHandleAudioRouting: true,
        ),
      );
    } catch (_) {}
    _peer = await createPeerConnection({
      'iceServers': ice.map((e) => e.toMap()).toList(),
      'sdpSemantics': 'unified-plan',
    });
    // Attach remote media to a renderer as well. On some platforms audio-only
    // streams need an active renderer before remote audio is audible.
    try {
      await _remoteRenderer?.dispose();
    } catch (_) {}
    _remoteRenderer = null;
    try {
      final renderer = RTCVideoRenderer();
      await renderer.initialize();
      _remoteRenderer = renderer;
    } catch (e) {
      debugPrint('Call remote renderer init failed: $e');
    }
    _localStream = await navigator.mediaDevices.getUserMedia({
      'audio': true,
      'video': false,
    });
    for (final track in _localStream!.getAudioTracks()) {
      await _peer!.addTrack(track, _localStream!);
    }
    _peer!.onIceCandidate = (RTCIceCandidate candidate) {
      if (candidate.candidate == null || candidate.candidate!.isEmpty) return;
      _postIce(candidate);
    };
    _peer!.onTrack = (RTCTrackEvent event) {
      if (event.streams.isNotEmpty) {
        _remoteStream = event.streams.first;
        try {
          _remoteRenderer?.srcObject = _remoteStream;
        } catch (e) {
          debugPrint('Call remote renderer attach failed: $e');
        }
      }
    };
    _peer!.onConnectionState = (RTCPeerConnectionState state) {
      if (state == RTCPeerConnectionState.RTCPeerConnectionStateConnected) {
        statusText.value = 'Connected';
        unawaited(_stopRingtone());
        unawaited(_applySpeakerRoute());
        final call = activeCall.value;
        if (call != null && !call.isActive) {
          activeCall.value = call.copyWith(status: 'Active');
        }
      }
    };
  }

  Future<void> _postIce(RTCIceCandidate candidate) async {
    final call = activeCall.value;
    if (call == null) return;
    try {
      await ChatServices.postSignal(
        call.id,
        signalType: 'ice',
        payload: jsonEncode({
          'candidate': candidate.candidate,
          'sdpMid': candidate.sdpMid,
          'sdpMLineIndex': candidate.sdpMLineIndex,
        }),
      );
    } catch (_) {}
  }

  Future<void> _pullSignals(String callId) async {
    if (_processingSignals) return;
    _processingSignals = true;
    try {
      final signals = await ChatServices.getSignals(callId);
      for (final signal in signals) {
        await _applySignal(callId, signal);
      }
    } catch (_) {
    } finally {
      _processingSignals = false;
    }
  }

  Future<void> _applySignal(String callId, ChatSignal signal) async {
    final peer = _peer;
    if (peer == null) return;
    if (signal.fromUserId.toLowerCase() == currentUserId) return;
    try {
      switch (signal.signalType.toLowerCase()) {
        case 'offer':
          final map = jsonDecode(signal.payload) as Map<String, dynamic>;
          final sdp = map['sdp']?.toString() ?? '';
          if (sdp.isEmpty) return;
          await peer.setRemoteDescription(RTCSessionDescription(sdp, 'offer'));
          _remoteDescriptionSet = true;
          await _drainPendingCandidates();
          final answer = await peer.createAnswer();
          await peer.setLocalDescription(answer);
          await ChatServices.postSignal(
            callId,
            signalType: 'answer',
            payload: jsonEncode({'type': 'answer', 'sdp': answer.sdp}),
          );
          break;
        case 'answer':
          final map = jsonDecode(signal.payload) as Map<String, dynamic>;
          final sdp = map['sdp']?.toString() ?? '';
          if (sdp.isEmpty) return;
          await peer.setRemoteDescription(RTCSessionDescription(sdp, 'answer'));
          _remoteDescriptionSet = true;
          await _drainPendingCandidates();
          break;
        case 'ice':
          final map = jsonDecode(signal.payload) as Map<String, dynamic>;
          final candidate = RTCIceCandidate(
            map['candidate']?.toString(),
            map['sdpMid']?.toString(),
            map['sdpMLineIndex'] is num
                ? (map['sdpMLineIndex'] as num).toInt()
                : null,
          );
          if (candidate.candidate == null ||
              candidate.candidate!.isEmpty) {
            return;
          }
          if (_remoteDescriptionSet) {
            await peer.addCandidate(candidate);
          } else {
            _pendingCandidates.add(candidate);
          }
          break;
        case 'hangup':
          _finishFromRemote('Ended');
          break;
      }
    } catch (e) {
      debugPrint('Call signal error: $e');
    }
  }

  Future<void> _drainPendingCandidates() async {
    final peer = _peer;
    if (peer == null) return;
    final queued = List<RTCIceCandidate>.from(_pendingCandidates);
    _pendingCandidates.clear();
    for (final candidate in queued) {
      try {
        await peer.addCandidate(candidate);
      } catch (_) {}
    }
  }

  void _startSignalPoll() {
    _signalPollTimer?.cancel();
    _signalPollTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      final call = activeCall.value;
      if (call == null || !call.isActive) return;
      if (Get.isRegistered<ChatControllers>() &&
          Get.find<ChatControllers>().isHubConnected.value) {
        return; // Hub is the live path.
      }
      _pullSignals(call.id);
    });
  }

  // ----------------------------------------------------------------- CONTROLS

  void toggleMute() {
    isMuted.value = !isMuted.value;
    final tracks = _localStream?.getAudioTracks() ?? [];
    for (final track in tracks) {
      track.enabled = !isMuted.value;
    }
  }

  void toggleSpeaker() {
    isSpeakerOn.value = !isSpeakerOn.value;
    unawaited(_applySpeakerRoute());
  }

  // ----------------------------------------------------------------- CLEANUP

  Future<void> _cleanup() async {
    _ringTimeoutTimer?.cancel();
    _ringTimeoutTimer = null;
    _signalPollTimer?.cancel();
    _signalPollTimer = null;
    final callId =
        activeCall.value?.id ?? incomingCall.value?.id ?? '';
    // Close the call screen while the call data is still set, so the screen
    // never renders an empty (black) scaffold while it is being removed.
    _closeScreen();
    if (callId.isNotEmpty) {
      unawaited(ChatNotificationService.cancelCallNotification(callId));
    } else {
      unawaited(ChatNotificationService.cancelAllNotifications());
    }
    await _resetAudioForNewCall();
    incomingCall.value = null;
    activeCall.value = null;
    isMuted.value = false;
    isSpeakerOn.value = false;
    statusText.value = '';
    _remoteDescriptionSet = false;
    _pendingCandidates.clear();
    _processingSignals = false;
    try {
      await _localStream?.dispose();
    } catch (_) {}
    _localStream = null;
    try {
      _remoteRenderer?.srcObject = null;
    } catch (_) {}
    try {
      await _remoteRenderer?.dispose();
    } catch (_) {}
    _remoteRenderer = null;
    try {
      await _remoteStream?.dispose();
    } catch (_) {}
    _remoteStream = null;
    try {
      await _peer?.close();
    } catch (_) {}
    try {
      await _peer?.dispose();
    } catch (_) {}
    _peer = null;
  }

  /// Pops the call screen when it is open. Open snackbars/overlays are closed
  /// first, because `Get.back` returns early while a snackbar is visible and
  /// the call screen would stay up as an empty black page.
  void _closeScreen() {
    if (!_screenOpen) return;
    _screenOpen = false;
    try {
      Get.back<void>(closeOverlays: true, canPop: false);
    } catch (_) {}
  }

  /// Used on logout.
  Future<void> reset() async {
    final call = activeCall.value;
    if (call != null && call.isActive) {
      try {
        await ChatServices.updateCallStatus(call.id, 'Ended');
      } catch (_) {}
    }
    await _cleanup();
  }

  @override
  void onClose() {
    _ringtone.dispose();
    super.onClose();
  }

  void _openScreen() {
    if (_screenOpen) return;
    _screenOpen = true;
    final future = Get.to(() => const CallScreen());
    if (future != null) {
      future.whenComplete(() {
        _screenOpen = false;
      });
    }
  }

  void _showError(String message) {
    if (message.trim().isEmpty) return;
    try {
      Get.snackbar('Call', message);
    } catch (_) {}
  }
}
