# Telehealth Doctor App

A Flutter app for doctors — login, view appointments, do a video call with a patient, and add session notes. Built as part of an assignment for a telehealth role.

## Features

- Doctor login with email/password validation
- Dashboard showing patient appointments (name, ID, age, phone, date/time, status)
- Unconfirmed appointment → Cancel button
- Confirmed appointment → Start Video Call button
- Real WebRTC video call (local + remote video, mic toggle, camera toggle, end call)
- Call duration timer during video call
- Add and view session notes per patient

## Tech Used

- **Flutter** + **Riverpod** for state management
- **flutter_webrtc** for the actual video/audio call
- **Firebase Firestore** for signaling (exchanging offer/answer/ICE candidates between the two devices — WebRTC doesn't handle this part itself)
- Google's public STUN server for NAT traversal
- **intl** for date formatting

## Folder Structure

Feature-first, so each feature has its own data/application/presentation layers:

```
lib/
 ├── main.dart
 └── helper/
 └── features/
      ├── auth/
      ├── dashboard/
      ├── appointment/
      ├── video_call/
      └── notes/
```
## How to Run

**1. Clone the repo**
```bash
git clone <your-repo-url>
cd telehealth_app
flutter pub get
```

**2. Set up Firebase**

Install Firebase CLI + FlutterFire CLI (if not already installed):
```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
```

Connect your own Firebase project:
```bash
flutterfire configure
```

**Before running, make sure Firestore is enabled on your Firebase project:**
Go to [Firebase Console](https://console.firebase.google.com/) → select your project →
Build → Firestore Database → Create database → choose Test mode.
This is needed for video call signaling to work.

> Note: Test mode means open read/write rules — fine for this demo, but should be locked down with proper security rules before any real/production use.

**3. Run the app**
```bash
flutter run
```

**4. Login with:**
```bash
Email: doctor@telehealth.com
Password: 123456
```

## Permissions

The app needs **Camera** and **Microphone** permission (requested at runtime when the video call starts). Make sure these are granted, otherwise the video call won't start.

## How to Test the Video Call

You need two app instances running (two emulators, or one emulator + one phone) since it's a real peer-to-peer call.

1. Run the app on both devices, log in on both
2. On both, open the same patient (the "Confirmed" one) and tap Start Video Call
3. Allow camera/mic permission
4. Both sides should see each other's video within a few seconds
5. Test mic/camera toggle and End Call — ending on one side closes the call on the other too

Note: both devices have to manually open the call screen — there's no incoming call notification yet, so you can't call someone who isn't already on that screen.

## What's Mocked

- Login — hardcoded credentials, no real backend
- Appointments — hardcoded dummy list (one confirmed, one unconfirmed), not from an API
- Session notes — stored in memory (Riverpod state), so they reset if the app restarts
- Firestore is in test mode (open read/write) — fine for a demo, not production-safe

## Known Issues / Limitations

- No incoming-call notification — both devices must manually open the call screen
- If network drops mid-call, the call may not auto-reconnect
- Tested on Android; iOS WebRTC permissions/behavior not verified
- No TURN server, so calls may fail on very restrictive networks (symmetric NAT, some corporate/carrier networks)

## What I'd Improve With More Time

- Push notifications (FCM) so the other person actually gets notified of an incoming call, instead of both sides manually opening the screen
- A TURN server alongside STUN, so calls still work on stricter networks
- Save notes locally with shared_preferences/Hive so they survive app restart
- Proper backend + auth instead of the mocked login

## APK

Download the demo APK here: [Google Drive Link](https://drive.google.com/file/d/1VhJjfBVf2hF1rCW-_oPxO8IGwIBsEn9P/view?usp=sharing)