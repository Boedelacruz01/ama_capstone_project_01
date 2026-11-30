# AMAU Connect

## Firebase on the Spark plan

The Android app is configured for Firebase project `amau-connect` with package
name `com.example.ama_capstone_project_01`. Firebase initializes from
`android/app/google-services.json`.

This setup avoids Firebase Storage and Cloud Functions, which require the
Blaze billing plan. Enable Email/Password Authentication, Cloud Firestore, and
Firebase AI in the Firebase console. Cloud Messaging itself is no-cost, but
automatic notifications from posts and chat require a server such as Cloud
Functions and are not enabled in this Spark setup.

AMAU AI uses Firebase AI Logic for generated answers. It sends the user's
prompt, up to six previous turns from the AMAU AI conversation, and a limited
campus snapshot (schedule details, feed-post text, unread counts, and
anonymized Registrar counts). The snapshot excludes profile names and IDs,
student request identifiers, private app chat message contents, and online
meeting links. If Firebase AI is unavailable, the assistant labels its local
campus-data response as a fallback.

### App Check for Android

The app uses the App Check debug provider in debug builds and Play Integrity in
release builds. When testing a debug build, copy the debug token printed in
Android logs and register it in Firebase Console → App Check → Apps → Manage
debug tokens. Treat this token like a credential; do not commit or share it.
Register the Android app's Play Integrity configuration before enforcing App
Check for release builds.

The Flutter app entry point is `lib/main.dart`. `test/app_user_model_test.dart`
is a separate test-runner entry point and does not initialize Firebase.

Deploy the Firestore security rules from the project root:

```sh
firebase login
firebase use amau-connect
firebase deploy --only firestore:rules
```

### First-time Firebase setup

1. In Firebase Console, confirm project `amau-connect`; enable Email/Password
   under Authentication and create the Firestore database.
2. Deploy the current security rules from the repository root:

   ```sh
   firebase use amau-connect
   firebase deploy --only firestore:rules
   ```

3. Create and verify the first registrar account in Authentication. Create
   `users/{Auth UID}` in Firestore with the staff profile fields below and
   `role: "registrar"`, `isVerified: true`.
4. Sign in as registrar and use **Registrar → Approved Student Directory** to
   approve each student's USN and email.

Students then register through the app. It checks the directory record,
creates their Authentication account and `users/{Auth UID}` profile, and sends
an email-verification link. Students sign in after verifying.

### Student directory document shape

The registrar manager creates `studentDirectory/{USN}` with:

```text
email: "student email, in lowercase"  (string)
active: true                          (boolean)
```

Use the exact 11-digit USN as the document ID. Students can only read a record
whose email matches their Firebase Authentication email.

### Staff accounts

Create the staff account in Firebase Authentication and verify its email.
Then create `users/{uid}` in Firestore with `uid`, `usnOrEmployeeId`,
`fullName`, `email`, `role` (`faculty` or `registrar`), `department`,
`sectionOrTitle`, and `isVerified: true`. Staff sign in using email/password.

### Test a chat channel

Create a document in the Firestore `channels` collection with fields like:

```text
title: "Campus test chat"
subtitle: "Class Group"
type: "classGroup"
visibility: "campus"
topics: ["All Topics", "General"]
memberIds: []
```

Verified users can then open the channel and send messages. Firebase Console
document creation is performed with administrator privileges.

### Current limits

- Chat messages and channels persist in Firestore.
- Approved student directory entries, registrar document requests, and course
  schedules persist in Firestore. Faculty can create courses and manage roster
  entries for active approved USNs.
- Feed posts and interactions, page follows and page advisories, user
  notification preferences, and registrar-controlled campus settings persist
  in Firestore. Staff can edit the details for the five bundled campus page
  IDs; adding or removing page IDs is not supported.
- Only verified faculty and registrar accounts can delete feed posts. Students
  cannot delete their own posts; staff deletions require confirmation. Deploy
  the updated `firestore.rules` for this restriction to take effect.
- Registrar screens can add, edit, and delete program population and student
  clearance records. Student clearance records resolve the student's verified
  Auth UID from their 11-digit USN.
- Registrar request status changes create in-app notifications.
- Notifications are in-app only. Automatic FCM triggers for new posts or chat
  messages require a trusted server and are not deployed on this Spark setup.
- Cloud AI summaries require the user’s confirmation before sending chat
  content to Firebase AI. AMAU AI does not send private chat message contents.
- Attachment labels may appear in the UI, but file contents are not uploaded or
  stored because Firebase Storage is not enabled on Spark.
- The project is currently configured for Android only.

Run on Android with `flutter run`.
