import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_profile.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  
  UserProfile? _currentUser;
  bool _isLoading = false;

  UserProfile? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _checkCurrentUser();
  }

  void _checkCurrentUser() async {
    User? firebaseUser = _auth.currentUser;
    if (firebaseUser != null) {
      await _fetchUserProfile(firebaseUser.uid);
    }
  }

  Future<String> signInWithGoogle() async {
    _isLoading = true;
    notifyListeners();
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        _isLoading = false;
        notifyListeners();
        return "CANCELLED";
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCred = await _auth.signInWithCredential(credential);
      User? user = userCred.user;

      if (user != null) {
        DocumentSnapshot doc = await _firestore.collection('profiles').doc(user.uid).get();
        if (!doc.exists) {
          _isLoading = false;
          notifyListeners();
          return "NEW_USER"; 
        } else {
          await _firestore.collection('profiles').doc(user.uid).update({
            'avatarUrl': user.photoURL,
            'name': user.displayName ?? 'Alumno TecNM',
          });
          await _fetchUserProfile(user.uid);
          return "EXISTING_USER";
        }
      }
      return "ERROR";
    } catch (e) {
      debugPrint("Error Google Auth: $e");
      return "ERROR";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> completeGoogleRegistration({
    required String role,
    String? career,
    String? department,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        _currentUser = UserProfile(
          id: user.uid,
          name: user.displayName ?? 'Usuario TecNM',
          email: user.email ?? '',
          role: role,
          career: career,
          department: department,
          avatarUrl: user.photoURL,
          isActive: true,
        );
        await _firestore.collection('profiles').doc(user.uid).set(_currentUser!.toMap());
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Error completando registro de Google: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signInWithEmail(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      UserCredential userCred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      if (userCred.user != null) {
        await _fetchUserProfile(userCred.user!.uid);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Error Email Login: $e");
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String role,
    String? career,
    String? department,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      UserCredential userCred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      
      User? user = userCred.user;
      if (user != null) {
        await user.updateDisplayName(name);

        _currentUser = UserProfile(
          id: user.uid,
          name: name,
          email: email.trim(),
          role: role,
          career: career,
          department: department,
          avatarUrl: null,
          isActive: true,
        );

        await _firestore.collection('profiles').doc(user.uid).set(_currentUser!.toMap());
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Error Email SignUp: $e");
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _fetchUserProfile(String uid) async {
    DocumentSnapshot doc = await _firestore.collection('profiles').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      _currentUser = UserProfile.fromFirestore(doc); // ¡Ya no marcará error!
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
    _currentUser = null;
    notifyListeners();
  }
}