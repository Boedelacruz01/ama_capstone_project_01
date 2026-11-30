import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:rxdart/rxdart.dart';

import '../../auth/models/app_user_model.dart';

class FeedRepository {
  FeedRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  Stream<List<Map<String, dynamic>>> watchPosts() {
    final user = _auth.currentUser;
    if (user == null) return Stream.error(StateError('Sign in to load posts.'));

    return _firestore
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .limit(25)
        .snapshots()
        .switchMap((snapshot) {
          final postStreams = snapshot.docs
              .map((post) {
                final ref = post.reference;
                final likes = ref.collection('likes').snapshots();
                final comments = ref
                    .collection('comments')
                    .orderBy('createdAt')
                    .snapshots();
                final shares = ref.collection('shares').snapshots();
                final acknowledgements = ref
                    .collection('acknowledgements')
                    .snapshots();
                final votes = ref.collection('pollVotes').snapshots();
                return CombineLatestStream.combine5(
                  likes,
                  comments,
                  shares,
                  acknowledgements,
                  votes,
                  (
                    likeSnapshot,
                    commentSnapshot,
                    shareSnapshot,
                    ackSnapshot,
                    voteSnapshot,
                  ) {
                    final data = Map<String, dynamic>.from(post.data());
                    data
                      ..['id'] = post.id
                      ..['likesCount'] = likeSnapshot.docs.length
                      ..['isLikedByMe'] = likeSnapshot.docs.any(
                        (doc) => doc.id == user.uid,
                      )
                      ..['commentsList'] = commentSnapshot.docs
                          .map((doc) => {'id': doc.id, ...doc.data()})
                          .toList()
                      ..['sharesCount'] = shareSnapshot.docs.length
                      ..['acknowledgedCount'] = ackSnapshot.docs.length
                      ..['isAcknowledgedByMe'] = ackSnapshot.docs.any(
                        (doc) => doc.id == user.uid,
                      )
                      ..['pollVotesByUser'] = {
                        for (final doc in voteSnapshot.docs)
                          doc.id: doc.data()['optionId'],
                      };
                    return data;
                  },
                );
              })
              .toList(growable: false);
          if (postStreams.isEmpty) {
            return Stream.value(const <Map<String, dynamic>>[]);
          }
          return CombineLatestStream.list<Map<String, dynamic>>(
            postStreams,
          ).map((posts) => posts);
        });
  }

  Future<void> createPost({
    required AppUserModel user,
    required String content,
    required bool isOfficialAdvisory,
    required String departmentTag,
    String? attachedPhotoTitle,
    String? attachedPdfName,
    String? attachedPdfSize,
    Map<String, dynamic>? poll,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid != user.uid) {
      throw StateError('Sign in before creating a post.');
    }
    await _firestore.collection('posts').add({
      'authorUid': uid,
      'authorName': user.fullName,
      'authorRole': user.role.name,
      'roleText': user.sectionOrTitle,
      'department': user.department,
      'departmentTag': departmentTag,
      'content': content.trim(),
      'isOfficialAdvisory':
          isOfficialAdvisory &&
          (user.role.name == 'faculty' || user.role.name == 'registrar'),
      'attachedPhotoTitle': attachedPhotoTitle,
      'attachedPdfName': attachedPdfName,
      'attachedPdfSize': attachedPdfSize,
      'poll': poll,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deletePost(String postId) {
    return _firestore.collection('posts').doc(postId).delete();
  }

  Future<void> toggleLike(String postId) => _toggleUserAction(postId, 'likes');

  Future<void> toggleAcknowledgement(String postId) =>
      _toggleUserAction(postId, 'acknowledgements');

  Future<void> incrementShare(String postId) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in before sharing a post.');
    await _firestore.collection('posts').doc(postId).collection('shares').add({
      'authorUid': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> addComment({
    required String postId,
    required String authorName,
    required String roleLabel,
    required String content,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in before commenting.');
    await _firestore
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .add({
          'authorUid': user.uid,
          'authorName': authorName,
          'authorRole': roleLabel,
          'content': content.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  Future<void> voteOnPoll(String postId, String optionId) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in before voting.');
    await _firestore
        .collection('posts')
        .doc(postId)
        .collection('pollVotes')
        .doc(user.uid)
        .set({'optionId': optionId, 'updatedAt': FieldValue.serverTimestamp()});
  }

  Future<void> _toggleUserAction(String postId, String collection) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Sign in before interacting with posts.');
    }
    final reference = _firestore
        .collection('posts')
        .doc(postId)
        .collection(collection)
        .doc(user.uid);
    final snapshot = await reference.get();
    if (snapshot.exists) {
      await reference.delete();
    } else {
      await reference.set({
        'authorUid': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }
}
