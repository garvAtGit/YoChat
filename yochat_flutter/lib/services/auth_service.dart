import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> login(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> signUp(String email, String password, String handle, String displayName, String bio) async {
    // 1. Check if username is valid format
    handle = handle.trim().toLowerCase();
    if (handle.isEmpty || handle.contains(' ')) {
      throw Exception('Handle cannot be empty or contain spaces.');
    }

    // 2. Pre-check username availability to save making auth accounts unnecessarily
    final handleDoc = await _db.collection('usernames').doc(handle).get();
    if (handleDoc.exists) {
      throw Exception('Handle @$handle is already taken.');
    }

    // 3. Create Auth user
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final uid = cred.user!.uid;

    try {
      // 4. Atomic transaction to claim username and create user doc
      await _db.runTransaction((transaction) async {
        final handleRef = _db.collection('usernames').doc(handle);
        final freshSnap = await transaction.get(handleRef);

        if (freshSnap.exists) {
          throw Exception('Handle @$handle was taken just now! Try another.');
        }

        final userRef = _db.collection('users').doc(uid);

        transaction.set(handleRef, {
          'uid': uid,
        });

        transaction.set(userRef, {
          'uid': uid,
          'email': email,
          'displayName': displayName.trim(),
          'username': handle,
          'searchName': handle, // already lowercase
          'bio': bio.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      });
      return cred;
    } catch (e) {
      // If transaction fails, clean up the auth user to prevent orphaned accounts
      await cred.user?.delete();
      rethrow;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
