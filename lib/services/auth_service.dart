import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';
import '../model/auth_models.dart';
import '../network/dio_client.dart';
import '../network/firebase_auth_api.dart';
import '../network/firestore_user_api.dart';

/// Exception khusus untuk kegagalan proses autentikasi Firebase.
class AuthFailure implements Exception {
  final String message;

  const AuthFailure(this.message);

  @override
  String toString() => message;
}

/// Layanan autentikasi Firebase (Register & Login) menggunakan REST API
/// lewat Retrofit + Dio.
class AuthService {
  AuthService._()
      : _authApi = FirebaseAuthApi(DioClient.createDio()),
        _firestoreApi = FirestoreUserApi(DioClient.createDio());

  static final AuthService instance = AuthService._();

  final FirebaseAuthApi _authApi;
  final FirestoreUserApi _firestoreApi;

  AuthUserSession? _currentUser;

  /// Mengembalikan sesi user yang sedang login (jika ada).
  AuthUserSession? get currentUser => _currentUser;

  String get _apiKey => DefaultFirebaseOptions.currentPlatform.apiKey;
  String get _projectId => DefaultFirebaseOptions.currentPlatform.projectId;

  /// Mendaftarkan user baru ke Firebase Auth lalu menyimpan profilnya ke Firestore.
  Future<AuthUserSession> register({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _authApi.register(
        _apiKey,
        FirebaseAuthRequest(email: email.trim(), password: password),
      );

      final session = _toSession(response);
      _currentUser = session;

      await _saveUserToFirestore(session);
      await _syncFirebaseSdk(email.trim(), password);
      return session;
    } on DioException catch (e) {
      throw AuthFailure(_mapDioError(e));
    } catch (e) {
      throw AuthFailure('Gagal melakukan registrasi: $e');
    }
  }

  /// Login user dengan email dan password melalui Firebase Auth REST API.
  Future<AuthUserSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _authApi.login(
        _apiKey,
        FirebaseAuthRequest(email: email.trim(), password: password),
      );

      final session = _toSession(response);
      _currentUser = session;
      await _syncFirebaseSdk(email.trim(), password);
      return session;
    } on DioException catch (e) {
      throw AuthFailure(_mapDioError(e));
    } catch (e) {
      throw AuthFailure('Gagal melakukan login: $e');
    }
  }

  /// Menghapus sesi lokal dan sign out dari FirebaseAuth SDK juga.
  Future<void> logout() async {
    _currentUser = null;
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      debugPrint('FirebaseAuth signOut warning: $e');
    }
  }

  AuthUserSession _toSession(FirebaseAuthResponse response) {
    return AuthUserSession(
      uid: response.localId,
      email: response.email,
      idToken: response.idToken,
      refreshToken: response.refreshToken,
    );
  }

  /// Login lewat REST tidak membuat sesi di FirebaseAuth SDK. Halaman To-Do
  /// membaca Firestore lewat SDK (rules: request.auth != null), jadi sesi SDK
  /// ikut disinkronkan di sini. Kalau gagal, login REST tetap dianggap berhasil.
  Future<void> _syncFirebaseSdk(String email, String password) async {
    try {
      await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      debugPrint('Sinkronisasi FirebaseAuth SDK gagal: $e');
    }
  }

  Future<void> _saveUserToFirestore(AuthUserSession session) async {
    try {
      final payload = {
        'fields': {
          'uid': {'stringValue': session.uid},
          'email': {'stringValue': session.email},
          'created_at': {'stringValue': DateTime.now().toIso8601String()},
        },
      };

      await _firestoreApi.saveUserProfile(
        _projectId,
        session.uid,
        'Bearer ${session.idToken}',
        payload,
      );
    } catch (e) {
      // Registrasi Firebase Auth tetap berhasil meski penulisan profil Firestore gagal.
      debugPrint('Gagal menyimpan profil user ke Firestore: $e');
    }
  }

  String _mapDioError(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Koneksi internet bermasalah. Pastikan perangkat terhubung ke internet.';
    }

    final data = error.response?.data;
    String? rawCode;
    if (data is Map<String, dynamic>) {
      final errObj = data['error'];
      if (errObj is Map<String, dynamic>) {
        rawCode = errObj['message']?.toString();
      }
    }

    if (rawCode == null) {
      return 'Terjadi kesalahan jaringan (${error.response?.statusCode ?? 'unknown'}).';
    }

    final code = rawCode.split(':').first.trim();
    switch (code) {
      case 'EMAIL_EXISTS':
        return 'Email sudah terdaftar. Silakan gunakan email lain atau login.';
      case 'INVALID_EMAIL':
        return 'Format email tidak valid.';
      case 'WEAK_PASSWORD':
        return 'Password terlalu lemah. Minimal 6 karakter.';
      case 'EMAIL_NOT_FOUND':
      case 'INVALID_PASSWORD':
      case 'INVALID_LOGIN_CREDENTIALS':
        return 'Email atau password salah.';
      case 'USER_DISABLED':
        return 'Akun ini telah dinonaktifkan.';
      case 'TOO_MANY_ATTEMPTS_TRY_LATER':
        return 'Terlalu banyak percobaan. Silakan coba lagi nanti.';
      case 'OPERATION_NOT_ALLOWED':
        return 'Login Email/Password belum diaktifkan di Firebase Console.';
      case 'CONFIGURATION_NOT_FOUND':
        return 'Konfigurasi Firebase Auth belum aktif. Aktifkan Email/Password di Firebase Console.';
      default:
        return 'Error Firebase: $rawCode';
    }
  }
}
