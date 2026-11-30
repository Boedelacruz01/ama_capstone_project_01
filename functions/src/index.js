const crypto = require('node:crypto');
const admin = require('firebase-admin');
const { defineString } = require('firebase-functions/params');
const { HttpsError, onCall } = require('firebase-functions/v2/https');
const { onDocumentCreated } = require('firebase-functions/v2/firestore');

admin.initializeApp();

const db = admin.firestore();
const webApiKey = defineString('FIREBASE_WEB_API_KEY');

function normalizeIdentifier(value) {
  if (typeof value !== 'string') {
    throw new HttpsError('invalid-argument', 'Enter your USN or staff ID.');
  }
  const identifier = value.trim().toUpperCase();
  if (!/^[A-Z0-9-]{1,32}$/.test(identifier)) {
    throw new HttpsError('invalid-argument', 'Enter a valid USN or staff ID.');
  }
  return identifier;
}

async function applyLoginRateLimit(request, identifier) {
  const ip = request.rawRequest.ip || 'unknown';
  const attemptId = crypto
    .createHash('sha256')
    .update(`${ip}:${identifier}`)
    .digest('hex');
  const ref = db.collection('authRateLimits').doc(attemptId);
  const now = Date.now();
  const windowMs = 15 * 60 * 1000;

  await db.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(ref);
    const previousWindow = snapshot.data()?.windowStart?.toMillis() ?? 0;
    const count =
      now - previousWindow < windowMs ? (snapshot.data()?.count ?? 0) + 1 : 1;
    if (count > 10) {
      throw new HttpsError(
        'resource-exhausted',
        'Too many sign-in attempts. Try again later.',
      );
    }
    transaction.set(ref, {
      count,
      windowStart: admin.firestore.Timestamp.fromMillis(
        now - previousWindow < windowMs ? previousWindow : now,
      ),
      expiresAt: admin.firestore.Timestamp.fromMillis(now + windowMs),
    });
  });
}

exports.loginWithIdentifier = onCall(async (request) => {
  const identifier = normalizeIdentifier(request.data?.identifier);
  const password = request.data?.password;
  if (typeof password !== 'string' || password.length === 0) {
    throw new HttpsError('invalid-argument', 'Enter your password.');
  }
  await applyLoginRateLimit(request, identifier);

  const directory = await db.collection('loginIdentifiers').doc(identifier).get();
  const record = directory.data();
  if (!directory.exists || typeof record?.email !== 'string') {
    throw new HttpsError('unauthenticated', 'Invalid ID or password.');
  }

  const response = await fetch(
    `https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=${webApiKey.value()}`,
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        email: record.email,
        password,
        returnSecureToken: true,
      }),
    },
  );
  const authResult = await response.json();
  if (!response.ok || authResult.localId !== record.uid) {
    throw new HttpsError('unauthenticated', 'Invalid ID or password.');
  }
  const account = await admin.auth().getUser(record.uid);
  if (!account.emailVerified) {
    throw new HttpsError(
      'failed-precondition',
      'Verify your email address before signing in.',
    );
  }

  const profileRef = db.collection('users').doc(record.uid);
  await profileRef.update({
    isVerified: true,
    lastSignInAt: admin.firestore.FieldValue.serverTimestamp(),
  });
  return { customToken: await admin.auth().createCustomToken(record.uid) };
});

exports.registerStudent = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Sign in to complete registration.');
  }
  const identifier = normalizeIdentifier(request.data?.usn);
  if (!/^\d{11}$/.test(identifier)) {
    throw new HttpsError('invalid-argument', 'Enter a valid 11-digit USN.');
  }

  const email = request.auth.token.email;
  if (typeof email !== 'string' || email.trim().toLowerCase() !==
      String(request.data?.email || '').trim().toLowerCase()) {
    throw new HttpsError('permission-denied', 'The account email does not match.');
  }

  const directoryRef = db.collection('studentDirectory').doc(identifier);
  const profileRef = db.collection('users').doc(request.auth.uid);
  const identifierRef = db.collection('loginIdentifiers').doc(identifier);
  await db.runTransaction(async (transaction) => {
    const [directory, profile, existingIdentifier] = await Promise.all([
      transaction.get(directoryRef),
      transaction.get(profileRef),
      transaction.get(identifierRef),
    ]);
    const approved = directory.data();
    if (
      !directory.exists ||
      approved?.active !== true ||
      approved.email?.toLowerCase() !== email.trim().toLowerCase()
    ) {
      throw new HttpsError(
        'permission-denied',
        'This USN and email are not on the approved student directory.',
      );
    }
    if (profile.exists || existingIdentifier.exists) {
      throw new HttpsError(
        'already-exists',
        'This USN is already registered. Contact the administrator if this is unexpected.',
      );
    }

    const fullName = String(request.data?.fullName || '').trim();
    const department = String(request.data?.department || '').trim();
    const section = String(request.data?.section || '').trim();
    if (!fullName || !department || !section) {
      throw new HttpsError('invalid-argument', 'Complete all profile fields.');
    }

    transaction.create(profileRef, {
      uid: request.auth.uid,
      usnOrEmployeeId: identifier,
      fullName,
      email: email.trim().toLowerCase(),
      role: 'student',
      department,
      sectionOrTitle: `${section} • Student`,
      isVerified: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    transaction.create(identifierRef, {
      uid: request.auth.uid,
      email: email.trim().toLowerCase(),
      role: 'student',
    });
  });

  return { registered: true };
});

async function tokensForUsers(userIds) {
  const tokens = [];
  for (const uid of [...new Set(userIds)]) {
    const devices = await db.collection('users').doc(uid).collection('devices').get();
    for (const device of devices.docs) {
      const token = device.data().token;
      if (typeof token === 'string' && token.length > 0) {
        tokens.push({ uid, token, ref: device.ref });
      }
    }
  }
  return tokens;
}

async function notifyUsers(userIds, title, body, data) {
  const tokenRecords = await tokensForUsers(userIds);
  for (let offset = 0; offset < tokenRecords.length; offset += 500) {
    const batch = tokenRecords.slice(offset, offset + 500);
    const response = await admin.messaging().sendEachForMulticast({
      tokens: batch.map((record) => record.token),
      notification: { title, body: body.slice(0, 180) },
      data,
      android: { priority: 'high' },
    });
    const removals = [];
    response.responses.forEach((result, index) => {
      if (
        !result.success &&
        ['messaging/invalid-registration-token', 'messaging/registration-token-not-registered']
          .includes(result.error?.code)
      ) {
        removals.push(batch[index].ref.delete());
      }
    });
    await Promise.all(removals);
  }
}

exports.notifyPostCreated = onDocumentCreated('posts/{postId}', async (event) => {
  const post = event.data?.data();
  if (!post) return;
  const users = await db.collection('users').get();
  const recipients = users.docs
    .map((user) => user.id)
    .filter((uid) => uid !== post.authorUid && userIsVerified(users, uid));
  await notifyUsers(
    recipients,
    post.isOfficialAdvisory ? 'Campus advisory' : 'New campus post',
    post.content || 'A new post was shared.',
    { type: 'post', postId: event.params.postId },
  );
});

function userIsVerified(snapshot, uid) {
  return snapshot.docs.find((doc) => doc.id === uid)?.data().isVerified === true;
}

exports.notifyMessageCreated = onDocumentCreated(
  'channels/{channelId}/messages/{messageId}',
  async (event) => {
    const message = event.data?.data();
    if (!message) return;
    const channelSnapshot = await db
      .collection('channels')
      .doc(event.params.channelId)
      .get();
    const channel = channelSnapshot.data();
    if (!channel) return;

    let recipients;
    if (channel.visibility === 'campus') {
      const users = await db
        .collection('users')
        .where('isVerified', '==', true)
        .get();
      recipients = users.docs.map((user) => user.id);
    } else {
      recipients = channel.memberIds || [];
    }
    recipients = recipients.filter((uid) => uid !== message.authorUid);
    await notifyUsers(
      recipients,
      channel.title || 'New message',
      message.text || 'A new message was sent.',
      {
        type: 'message',
        channelId: event.params.channelId,
        messageId: event.params.messageId,
      },
    );
  },
);
