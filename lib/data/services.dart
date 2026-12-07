import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'package:local_auth/local_auth.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sqflite/sqflite.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'feedback.dart';

class AuthService {
  bool configured = false;
  String? setupError;
  static const _ownerKey = 'remoteward.device_owner';
  Future<void> verifyCurrentOwner() async {
    if (!configured) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final prefs = await SharedPreferences.getInstance();
    final owner = prefs.getString(_ownerKey);
    if (owner == null) {
      await prefs.setString(_ownerKey, user.email ?? user.uid);
      return;
    }
    if (owner != (user.email ?? user.uid)) await signOut();
  }

  Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      configured = true;
    } catch (e) {
      setupError = e.toString();
    }
  }

  User? get currentUser =>
      configured ? FirebaseAuth.instance.currentUser : null;
  Stream<User?> get authChanges => configured
      ? FirebaseAuth.instance.authStateChanges()
      : const Stream.empty();
  Future<UserCredential> signIn() async {
    if (!configured) {
      throw StateError(
        'Firebase is not configured. Follow the setup guide in README.md.',
      );
    }
    final account = await GoogleSignIn().signIn();
    if (account == null) throw StateError('Sign-in cancelled.');
    final tokens = await account.authentication;
    final credential = await FirebaseAuth.instance.signInWithCredential(
      GoogleAuthProvider.credential(
        accessToken: tokens.accessToken,
        idToken: tokens.idToken,
      ),
    );
    final user = credential.user!;
    final prefs = await SharedPreferences.getInstance();
    final identity = user.email ?? user.uid;
    final owner = prefs.getString(_ownerKey);
    if (owner != null && owner != identity) {
      await signOut();
      throw StateError(
        'This device is registered to a different workspace owner.',
      );
    }
    await prefs.setString(_ownerKey, identity);
    return credential;
  }

  Future<void> signOut() async {
    await GoogleSignIn().signOut();
    await FirebaseAuth.instance.signOut();
  }
}

class FeedbackDatabase {
  Database? _db;
  Future<Database> get database async {
    if (_db != null) return _db!;
    final dir = await getApplicationDocumentsDirectory();
    _db = await openDatabase(
      p.join(dir.path, 'remoteward_feedback.db'),
      version: 1,
      onCreate: (db, _) => db.execute('''CREATE TABLE feedback (
        id TEXT PRIMARY KEY, owner TEXT NOT NULL, name TEXT NOT NULL,
        email TEXT NOT NULL, phone TEXT NOT NULL, issue TEXT NOT NULL,
        description TEXT NOT NULL, device TEXT NOT NULL, media TEXT NOT NULL,
        created_at TEXT NOT NULL)'''),
    );
    return _db!;
  }

  Future<void> insert(FeedbackEntry entry) async =>
      (await database).insert('feedback', entry.toMap());
  Future<List<FeedbackEntry>> all() async => (await database)
      .query('feedback', orderBy: 'created_at DESC')
      .then((rows) => rows.map(FeedbackEntry.fromMap).toList());
  Future<int> count() async =>
      Sqflite.firstIntValue(
        await (await database).rawQuery('SELECT COUNT(*) FROM feedback'),
      ) ??
      0;
}

class MediaService {
  final _picker = ImagePicker();
  Future<List<String>> pick() async {
    final files = await _picker.pickMultipleMedia(imageQuality: 88);
    if (files.isEmpty) return const [];
    final paths = <String>[];
    final androidSdk = Platform.isAndroid
        ? (await DeviceInfoPlugin().androidInfo).version.sdkInt
        : null;
    await _requestLegacyDownloadsPermission(androidSdk);
    for (final file in files) {
      final basename = p.basenameWithoutExtension(file.path);
      final extension = p.extension(file.path).replaceFirst('.', '');
      final name = '${DateTime.now().microsecondsSinceEpoch}_$basename';
      final target = Platform.isAndroid
          ? await FileSaver.instance.saveToDownloads(
              name: name,
              filePath: file.path,
              fileExtension: extension,
              mimeType: _mediaMimeType(extension),
              customMimeType: _customMediaMimeType(extension),
              subfolder: 'Fieldnote',
            )
          : await FileSaver.instance.saveFile(
              name: name,
              filePath: file.path,
              fileExtension: extension,
            );
      if (target == null) {
        throw StateError('Could not save ${p.basename(file.path)}.');
      }
      paths.add('${p.basename(file.path)}\n$target');
    }
    return paths;
  }

  MimeType _mediaMimeType(String extension) =>
      switch (extension.toLowerCase()) {
        'jpg' || 'jpeg' => MimeType.jpeg,
        'png' => MimeType.png,
        'gif' => MimeType.gif,
        'webp' => MimeType.webp,
        'heic' => MimeType.heic,
        'heif' => MimeType.heif,
        'mp4' => MimeType.mp4Video,
        'webm' => MimeType.webm,
        'mpeg' || 'mpg' => MimeType.mpeg,
        'avi' => MimeType.avi,
        'mov' || 'm4v' || '3gp' || '3g2' => MimeType.custom,
        _ => MimeType.other,
      };

  String? _customMediaMimeType(String extension) =>
      switch (extension.toLowerCase()) {
        'mov' => 'video/quicktime',
        'm4v' => 'video/x-m4v',
        '3gp' => 'video/3gpp',
        '3g2' => 'video/3gpp2',
        _ => null,
      };

  Future<void> _requestLegacyDownloadsPermission(int? androidSdk) async {
    if (androidSdk != null && androidSdk < 29) {
      final permission = await Permission.storage.request();
      if (!permission.isGranted) {
        throw StateError('Allow storage access to save media in Downloads.');
      }
    }
  }
}

class SecurityService {
  final _auth = LocalAuthentication();
  Future<bool> authenticate() async {
    if (!await _auth.isDeviceSupported()) {
      throw StateError(
        'Set up fingerprint, face, or device passcode to export feedback.',
      );
    }
    return _auth.authenticate(
      localizedReason: 'Verify it is you before exporting private feedback',
    );
  }
}

class ExportService {
  Future<String> export(List<FeedbackEntry> entries) async {
    final rows = <List<dynamic>>[
      [
        'Device Owner',
        'User Details',
        'Bug/Issue',
        'User Device',
        'Description and Media Links',
      ],
      ...entries.map(
        (e) => [
          e.owner,
          '${e.name} | ${e.email} | ${e.phone}',
          e.issue,
          e.device,
          '${e.description}\nMedia: ${e.media.isEmpty ? 'None' : e.media}',
        ],
      ),
    ];
    final content = const ListToCsvConverter().convert(rows);
    final now = DateTime.now().toIso8601String().replaceAll(':', '-');
    if (kIsWeb) {
      throw UnsupportedError('CSV export is available on Android and iOS.');
    }
    final name = 'fieldnote_feedback_$now';
    final bytes = Uint8List.fromList(utf8.encode(content));
    final androidSdk = Platform.isAndroid
        ? (await DeviceInfoPlugin().androidInfo).version.sdkInt
        : null;
    if (androidSdk != null && androidSdk < 29) {
      final permission = await Permission.storage.request();
      if (!permission.isGranted) {
        throw StateError('Allow storage access to save the CSV in Downloads.');
      }
    }
    final path = Platform.isAndroid
        ? await FileSaver.instance.saveToDownloads(
            name: name,
            bytes: bytes,
            fileExtension: 'csv',
            mimeType: MimeType.csv,
            subfolder: 'Fieldnote',
          )
        : await FileSaver.instance.saveAs(
            name: name,
            bytes: bytes,
            fileExtension: 'csv',
            mimeType: MimeType.csv,
          );
    if (path == null) throw StateError('CSV save was cancelled.');
    return path;
  }
}

Future<String> deviceLabel() async {
  final info = DeviceInfoPlugin();
  if (Platform.isAndroid) {
    final d = await info.androidInfo;
    return '${d.manufacturer} ${d.model} · Android ${d.version.release}';
  }
  if (Platform.isIOS) {
    final d = await info.iosInfo;
    return '${d.utsname.machine} · iOS ${d.systemVersion}';
  }
  return '${Platform.operatingSystem} ${Platform.operatingSystemVersion}';
}
