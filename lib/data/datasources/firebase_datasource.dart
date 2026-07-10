import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../domain/entities/task_entity.dart';

class FirebaseDataSource {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? get currentUser => _auth.currentUser;

  // 🌐 Google Sign-In Method Injection
  Future<UserCredential?> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null; // User cancelled the selection loop

    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
    final AuthCredential credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    UserCredential userCredential = await _auth.signInWithCredential(credential);

    // Check if real-time engine baseline node profile exists
    if (userCredential.user != null) {
      final snapshot = await _db.ref("users/${userCredential.user!.uid}/profile").get();
      if (!snapshot.exists) {
        await _db.ref("users/${userCredential.user!.uid}/profile").set({
          "fullName": userCredential.user!.displayName ?? "Google User",
          "currentXP": 0,
          "velocityLevel": "Rookie Planner"
        });
      }
    }
    return userCredential;
  }

  Future<UserCredential> signUp(String email, String password, String name) async {
    UserCredential creds = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    if (creds.user != null) {
      await _db.ref("users/${creds.user!.uid}/profile").set({
        "fullName": name,
        "currentXP": 0,
        "velocityLevel": "Rookie Planner"
      });
    }
    return creds;
  }

  Future<UserCredential> login(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> logout() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }

  DatabaseReference getUserTasksRef() {
    return _db.ref("users/${currentUser?.uid}/tasks");
  }

  Future<void> saveTask(TaskEntity task) async {
    await _db.ref("users/${currentUser?.uid}/tasks/${task.id}").set(task.toMap());
  }

  Future<void> updateTaskStatus(String taskId, bool isCompleted, int xpGained) async {
    await _db.ref("users/${currentUser?.uid}/tasks/$taskId").update({'isCompleted': isCompleted});
    if (isCompleted) {
      final profileRef = _db.ref("users/${currentUser?.uid}/profile/currentXP");
      final snapshot = await profileRef.get();
      int currentXP = (snapshot.value as int? ?? 0) + xpGained;
      await profileRef.set(currentXP);
    }
  }
}