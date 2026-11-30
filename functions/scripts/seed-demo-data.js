const admin = require('firebase-admin');

admin.initializeApp({
  credential: admin.credential.applicationDefault(),
  projectId: process.env.GCLOUD_PROJECT || 'amau-connect',
});

const db = admin.firestore();
const now = admin.firestore.FieldValue.serverTimestamp();

const posts = [
  {
    id: 'seed_virtual_labs',
    authorUid: 'seed_faculty',
    authorName: 'Engr. Mark Santos',
    roleText: 'CCS Faculty • Verified',
    departmentTag: 'BSIT Dept',
    content:
      "Tomorrow's on-campus BSIT 3A and 3B laboratory sessions will be held virtually due to scheduled electrical maintenance.",
    isOfficialAdvisory: true,
    createdAt: now,
  },
  {
    id: 'seed_hackathon',
    authorUid: 'seed_student',
    authorName: 'Campus Community',
    roleText: 'Student',
    departmentTag: 'Student Orgs',
    content: 'Forming a team for the upcoming campus hackathon.',
    isOfficialAdvisory: false,
    createdAt: now,
  },
  {
    id: 'seed_exam_permits',
    authorUid: 'seed_registrar',
    authorName: 'Office of the Registrar',
    roleText: 'Registrar Admin • Verified',
    departmentTag: 'Official Advisories',
    content: 'Midterm Exam Permits are available for claiming at the Registrar.',
    isOfficialAdvisory: true,
    createdAt: now,
  },
];

const channels = [
  {
    id: 'registrar_broadcast',
    title: 'AMAU Cavite Registrar Advisories',
    subtitle: 'Official Broadcast',
    type: 'broadcast',
    topics: ['General'],
    memberIds: [],
    messages: [
      {
        id: 'seed_exam_permit_message',
        authorUid: 'seed_registrar',
        senderName: 'Office of the Registrar',
        senderRole: 'Registrar Admin',
        isVerifiedStaff: true,
        topic: 'General',
        text: 'Midterm Exam Permit claiming is open at the Registrar.',
        createdAt: now,
      },
    ],
  },
  {
    id: 'it3201_class',
    title: 'IT3201 • Mobile App Dev (BSIT 3A)',
    subtitle: 'Class Group',
    type: 'classGroup',
    topics: ['All Topics', 'General', 'Meeting Links', 'Assignments'],
    memberIds: [],
    messages: [
      {
        id: 'seed_it3201_message',
        authorUid: 'seed_faculty',
        senderName: 'Engr. Mark Santos',
        senderRole: 'CCS Faculty',
        isVerifiedStaff: true,
        topic: 'General',
        text: 'Welcome to the IT3201 class channel.',
        createdAt: now,
      },
    ],
  },
];

async function seed() {
  const batch = db.batch();
  for (const post of posts) {
    const { id, ...data } = post;
    batch.set(db.collection('posts').doc(id), {
      ...data,
      likesCount: 0,
      commentsCount: 0,
      sharesCount: 0,
      acknowledgedCount: 0,
      totalStudents: 0,
    });
  }
  for (const channel of channels) {
    const { id, messages, ...data } = channel;
    const channelRef = db.collection('channels').doc(id);
    batch.set(channelRef, { ...data, visibility: 'campus', createdBy: 'seed' });
    for (const message of messages) {
      const { id: messageId, ...messageData } = message;
      batch.set(channelRef.collection('messages').doc(messageId), messageData);
    }
  }
  await batch.commit();
}

seed().then(
  () => {
    console.log('Demo posts and channels seeded in amau-connect.');
    process.exitCode = 0;
  },
  (error) => {
    console.error('Could not seed demo data:', error);
    process.exitCode = 1;
  },
);
