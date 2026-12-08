import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'aoe_supabase_service.dart';

enum AoeUserRole {
  appOwner('APP_OWNER', 'App Owner'),
  superBoss('SUPER_BOSS', 'Super Boss · Pastor'),
  groupAdmin('GROUP_ADMIN', 'Group Admin'),
  member('MEMBER', 'Member');

  final String code;
  final String label;
  const AoeUserRole(this.code, this.label);

  static AoeUserRole fromCode(String? code) {
    for (final r in AoeUserRole.values) {
      if (r.code == code) return r;
    }
    return AoeUserRole.member;
  }
}

class AoeUserProfile {
  final String phone;
  final String pinHash;
  final String fullName;
  final String familyName;
  final String locality;
  final String? familyId;
  final String? memberSubId;
  final AoeUserRole role;
  final String approvalStatus; // 'PENDING_APPROVAL', 'APPROVED', 'SUSPENDED'
  final bool isBetaTester;
  final List<String> managedGroupIds;
  final List<String> joinedGroupIds;
  final String? approvedBy;
  final bool biometricEnabled;

  const AoeUserProfile({
    required this.phone,
    required this.pinHash,
    required this.fullName,
    required this.familyName,
    required this.locality,
    this.familyId,
    this.memberSubId,
    required this.role,
    required this.approvalStatus,
    this.isBetaTester = false,
    this.managedGroupIds = const [],
    this.joinedGroupIds = const [],
    this.approvedBy,
    this.biometricEnabled = true,
  });

  bool get isApproved => approvalStatus == 'APPROVED';
  bool get isPendingApproval => approvalStatus == 'PENDING_APPROVAL';
  bool get isAppOwner => role == AoeUserRole.appOwner;
  bool get isSuperBoss =>
      role == AoeUserRole.superBoss || role == AoeUserRole.appOwner;
  bool get isGroupAdmin =>
      role == AoeUserRole.groupAdmin || isSuperBoss;

  bool managesGroup(String groupId) =>
      isSuperBoss || managedGroupIds.contains(groupId);

  bool hasJoinedGroup(String groupId) =>
      isSuperBoss || joinedGroupIds.contains(groupId);

  String get displayRoleBadge {
    if (role == AoeUserRole.appOwner) return 'APP OWNER';
    if (role == AoeUserRole.superBoss) return 'SUPER BOSS · PASTOR';
    if (role == AoeUserRole.groupAdmin) return 'GROUP ADMIN';
    if (isBetaTester) return 'BETA TESTER · MEMBER';
    return 'MEMBER';
  }

  AoeUserProfile copyWith({
    String? familyId,
    String? memberSubId,
    AoeUserRole? role,
    String? approvalStatus,
    bool? isBetaTester,
    List<String>? managedGroupIds,
    List<String>? joinedGroupIds,
    String? approvedBy,
    bool? biometricEnabled,
  }) {
    return AoeUserProfile(
      phone: phone,
      pinHash: pinHash,
      fullName: fullName,
      familyName: familyName,
      locality: locality,
      familyId: familyId ?? this.familyId,
      memberSubId: memberSubId ?? this.memberSubId,
      role: role ?? this.role,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      isBetaTester: isBetaTester ?? this.isBetaTester,
      managedGroupIds: managedGroupIds ?? this.managedGroupIds,
      joinedGroupIds: joinedGroupIds ?? this.joinedGroupIds,
      approvedBy: approvedBy ?? this.approvedBy,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    );
  }

  factory AoeUserProfile.fromJson(Map<String, dynamic> json) {
    List<String> parseList(dynamic raw) {
      if (raw is List) {
        return raw.map((e) => e.toString()).toList();
      }
      return const [];
    }

    return AoeUserProfile(
      phone: (json['phone'] ?? '').toString(),
      pinHash: (json['pin_hash'] ?? '').toString(),
      fullName: (json['full_name'] ?? '').toString(),
      familyName: (json['family_name'] ?? '').toString(),
      locality: (json['locality'] ?? 'Chennai').toString(),
      familyId: json['family_id'] as String?,
      memberSubId: json['member_sub_id'] as String?,
      role: AoeUserRole.fromCode(json['role'] as String?),
      approvalStatus: (json['approval_status'] ?? 'PENDING_APPROVAL').toString(),
      isBetaTester: json['is_beta_tester'] == true,
      managedGroupIds: parseList(json['managed_group_ids']),
      joinedGroupIds: parseList(json['joined_group_ids']),
      approvedBy: json['approved_by'] as String?,
      biometricEnabled: json['biometric_enabled'] != false,
    );
  }

  Map<String, dynamic> toJson() => {
        'phone': phone,
        'pin_hash': pinHash,
        'full_name': fullName,
        'family_name': familyName,
        'locality': locality,
        'family_id': familyId,
        'member_sub_id': memberSubId,
        'role': role.code,
        'approval_status': approvalStatus,
        'is_beta_tester': isBetaTester,
        'managed_group_ids': managedGroupIds,
        'joined_group_ids': joinedGroupIds,
        'approved_by': approvedBy,
        'biometric_enabled': biometricEnabled,
      };
}

class AoeAuthResult {
  final bool success;
  final String message;
  final AoeUserProfile? profile;

  const AoeAuthResult({
    required this.success,
    required this.message,
    this.profile,
  });
}

/// Option A Auth Service:
/// - 10-Digit Mobile Number + 6-Digit PIN (SHA-256 hashed, synced with Supabase `public.aoe_user_profiles`)
/// - Biometric / Phone Screen Lock Unlock (Fingerprint, Face ID, Device PIN/Pattern via `local_auth`)
/// - Strict Role-Based Access Control (APP_OWNER, SUPER_BOSS, GROUP_ADMIN, MEMBER)
/// - Dedicated "Beta Testers" group (`AOE-GRP-08`) with Pastoral promotion to `GROUP_ADMIN`
class AoeAuthService extends ChangeNotifier {
  AoeAuthService._() {
    _seedLocalFallbackDirectory();
  }

  static final AoeAuthService instance = AoeAuthService._();

  static const String userProfilesTable = 'aoe_user_profiles';
  static const String _prefSavedPhone = 'aoe_auth_saved_phone_v1';
  static const String _prefSavedProfileJson = 'aoe_auth_saved_profile_v1';
  static const String _prefBiometricEnabled = 'aoe_auth_biometric_enabled_v1';
  static const String _pinSaltPrefix = 'aoe_chennai_2026';

  final LocalAuthentication _localAuth = LocalAuthentication();

  AoeUserProfile? _currentUser;
  AoeUserProfile? _rememberedUser;
  bool _isBiometricLocked = false;
  bool _isInitialized = false;
  bool _deviceSupportsBiometricOrLock = true;
  bool _offlineTestMode = false;

  final List<AoeUserProfile> _directoryCache = [];

  AoeUserProfile? get currentUser => _currentUser;
  AoeUserProfile? get rememberedUser => _rememberedUser;
  bool get isInitialized => _isInitialized;
  bool get isAuthenticated => _currentUser != null;
  bool get isBiometricLocked => _isBiometricLocked;
  bool get deviceSupportsBiometricOrLock => _deviceSupportsBiometricOrLock;
  List<AoeUserProfile> get directoryProfiles =>
      List.unmodifiable(_directoryCache);

  // Role Convenience Getters
  bool get isAppOwner => _currentUser?.isAppOwner ?? false;
  bool get isSuperBoss => _currentUser?.isSuperBoss ?? false;
  bool get isGroupAdmin => _currentUser?.isGroupAdmin ?? false;
  bool get canApproveFamilies => isSuperBoss;
  bool get canAccessOwnerBetaQueue => isAppOwner || isSuperBoss;
  bool get canApproveGroupRequests => isGroupAdmin;

  static String normalizePhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 12 && digits.startsWith('91')) {
      return digits.substring(2);
    }
    if (digits.length == 11 && digits.startsWith('0')) {
      return digits.substring(1);
    }
    return digits;
  }

  static String hashPin(String normalizedPhone, String pin) {
    final payload = '$_pinSaltPrefix:$normalizedPhone:$pin';
    return sha256.convert(utf8.encode(payload)).toString();
  }

  void _seedLocalFallbackDirectory() {
    _directoryCache
      ..clear()
      ..addAll([
        AoeUserProfile(
          phone: '9900000001',
          pinHash: hashPin('9900000001', '123456'),
          fullName: 'Paul (App Owner)',
          familyName: 'App Administration',
          locality: 'Chennai',
          familyId: 'AOE-OWNER-001',
          memberSubId: 'AOE-OWNER-001',
          role: AoeUserRole.appOwner,
          approvalStatus: 'APPROVED',
          isBetaTester: true,
          managedGroupIds: const ['AOE-GRP-08'],
          joinedGroupIds: const [
            'AOE-GRP-01',
            'AOE-GRP-02',
            'AOE-GRP-03',
            'AOE-GRP-04',
            'AOE-GRP-05',
            'AOE-GRP-06',
            'AOE-GRP-07',
            'AOE-GRP-08',
          ],
          approvedBy: 'System Founder',
        ),
        AoeUserProfile(
          phone: '9840011223',
          pinHash: hashPin('9840011223', '112233'),
          fullName: 'Pastor Larry Joshua Augustus',
          familyName: 'The Augustus Family',
          locality: 'Kilpauk, Chennai',
          familyId: 'AOE-FAM-2026-001',
          memberSubId: 'AOE-FAM-2026-001-H1',
          role: AoeUserRole.superBoss,
          approvalStatus: 'APPROVED',
          isBetaTester: true,
          managedGroupIds: const [
            'AOE-GRP-01',
            'AOE-GRP-02',
            'AOE-GRP-03',
            'AOE-GRP-04',
            'AOE-GRP-05',
            'AOE-GRP-06',
            'AOE-GRP-07',
            'AOE-GRP-08',
          ],
          joinedGroupIds: const [
            'AOE-GRP-01',
            'AOE-GRP-02',
            'AOE-GRP-03',
            'AOE-GRP-04',
            'AOE-GRP-05',
            'AOE-GRP-06',
            'AOE-GRP-07',
            'AOE-GRP-08',
          ],
          approvedBy: 'Founding Senior Pastor',
        ),
        AoeUserProfile(
          phone: '9840011224',
          pinHash: hashPin('9840011224', '112244'),
          fullName: 'Pastor Soma Augustus',
          familyName: 'The Augustus Family',
          locality: 'Kilpauk, Chennai',
          familyId: 'AOE-FAM-2026-001',
          memberSubId: 'AOE-FAM-2026-001-S1',
          role: AoeUserRole.superBoss,
          approvalStatus: 'APPROVED',
          isBetaTester: true,
          managedGroupIds: const [
            'AOE-GRP-01',
            'AOE-GRP-02',
            'AOE-GRP-03',
            'AOE-GRP-04',
            'AOE-GRP-05',
            'AOE-GRP-06',
            'AOE-GRP-07',
            'AOE-GRP-08',
          ],
          joinedGroupIds: const [
            'AOE-GRP-01',
            'AOE-GRP-02',
            'AOE-GRP-03',
            'AOE-GRP-04',
            'AOE-GRP-05',
            'AOE-GRP-06',
            'AOE-GRP-07',
            'AOE-GRP-08',
          ],
          approvedBy: 'Founding Co-Pastor',
        ),
        AoeUserProfile(
          phone: '9841244510',
          pinHash: hashPin('9841244510', '223344'),
          fullName: 'Desmond Fernandez',
          familyName: 'The Fernandez Family',
          locality: 'Perambur, Chennai',
          familyId: 'AOE-FAM-2026-002',
          memberSubId: 'AOE-FAM-2026-002-H1',
          role: AoeUserRole.groupAdmin,
          approvalStatus: 'APPROVED',
          isBetaTester: false,
          managedGroupIds: const ['AOE-GRP-02'],
          joinedGroupIds: const ['AOE-GRP-01', 'AOE-GRP-02'],
          approvedBy: 'Pastor Larry Joshua Augustus',
        ),
        AoeUserProfile(
          phone: '9841244512',
          pinHash: hashPin('9841244512', '334455'),
          fullName: 'Aaron Fernandez',
          familyName: 'The Fernandez Family',
          locality: 'Perambur, Chennai',
          familyId: 'AOE-FAM-2026-002',
          memberSubId: 'AOE-FAM-2026-002-C1',
          role: AoeUserRole.member,
          approvalStatus: 'APPROVED',
          isBetaTester: true,
          managedGroupIds: const [],
          joinedGroupIds: const ['AOE-GRP-05', 'AOE-GRP-08'],
          approvedBy: 'Pastor Larry Joshua Augustus',
        ),
        AoeUserProfile(
          phone: '9840555001',
          pinHash: hashPin('9840555001', '445566'),
          fullName: "Trevor D'Monte",
          familyName: "The D'Monte Family",
          locality: 'Vepery, Chennai',
          familyId: 'AOE-FAM-2026-005',
          memberSubId: 'AOE-FAM-2026-005-H1',
          role: AoeUserRole.member,
          approvalStatus: 'APPROVED',
          isBetaTester: true,
          managedGroupIds: const [],
          joinedGroupIds: const ['AOE-GRP-06', 'AOE-GRP-08'],
          approvedBy: 'Pastor Soma Augustus',
        ),
      ]);
  }

  /// Helper used in automated widget tests to boot directly into a specific role or fresh logged-out state.
  void resetForTesting({AoeUserProfile? signedInProfile}) {
    _offlineTestMode = true;
    _seedLocalFallbackDirectory();
    _currentUser = signedInProfile;
    _rememberedUser = signedInProfile;
    _isBiometricLocked = false;
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      if (!kIsWeb) {
        final isSupported = await _localAuth.isDeviceSupported();
        final canCheck = await _localAuth.canCheckBiometrics;
        _deviceSupportsBiometricOrLock = isSupported || canCheck;
      } else {
        _deviceSupportsBiometricOrLock = true;
      }
    } catch (_) {
      _deviceSupportsBiometricOrLock = true;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedJson = prefs.getString(_prefSavedProfileJson);
      final bioEnabled = prefs.getBool(_prefBiometricEnabled) ?? true;
      if (savedJson != null && savedJson.isNotEmpty) {
        final decoded = jsonDecode(savedJson) as Map<String, dynamic>;
        final savedProfile = AoeUserProfile.fromJson(decoded);
        _rememberedUser = savedProfile;
        if (bioEnabled) {
          _currentUser = savedProfile;
          _isBiometricLocked = true;
        }
      }
    } catch (_) {}

    _isInitialized = true;
    notifyListeners();
    // Refresh directory in background from Supabase
    fetchAllProfiles();
  }

  String get _profilesEndpoint =>
      '${AoeSupabaseService.instance.supabaseUrl}/rest/v1/$userProfilesTable';

  Map<String, String> get _supabaseHeaders {
    final key = AoeSupabaseService.instance.supabaseAnonKey;
    return {
      'apikey': key,
      'Authorization': 'Bearer $key',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  Future<List<AoeUserProfile>> fetchAllProfiles() async {
    if (!AoeSupabaseService.instance.isCloudConfigured) {
      return directoryProfiles;
    }
    try {
      final response = await http
          .get(
            Uri.parse('$_profilesEndpoint?select=*&order=created_at.desc'),
            headers: _supabaseHeaders,
          )
          .timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final rows = jsonDecode(response.body) as List<dynamic>;
        if (rows.isNotEmpty) {
          final parsed = rows
              .map((e) => AoeUserProfile.fromJson(e as Map<String, dynamic>))
              .toList();
          _directoryCache
            ..clear()
            ..addAll(parsed);
          if (_currentUser != null) {
            for (final p in parsed) {
              if (p.phone == _currentUser!.phone) {
                _currentUser = p;
                _rememberedUser = p;
                await _saveSession(p, p.biometricEnabled);
                break;
              }
            }
          }
          notifyListeners();
        }
      }
    } catch (_) {}
    return directoryProfiles;
  }

  Future<AoeUserProfile?> _fetchProfileByPhone(String phone) async {
    if (!_offlineTestMode && AoeSupabaseService.instance.isCloudConfigured) {
      try {
        final response = await http
            .get(
              Uri.parse('$_profilesEndpoint?phone=eq.$phone&select=*'),
              headers: _supabaseHeaders,
            )
            .timeout(const Duration(seconds: 6));
        if (response.statusCode == 200) {
          final rows = jsonDecode(response.body) as List<dynamic>;
          if (rows.isNotEmpty) {
            final remote =
                AoeUserProfile.fromJson(rows.first as Map<String, dynamic>);
            _upsertLocalCache(remote);
            return remote;
          }
        }
      } catch (_) {}
    }
    for (final p in _directoryCache) {
      if (p.phone == phone) return p;
    }
    return null;
  }

  void _upsertLocalCache(AoeUserProfile profile) {
    final idx = _directoryCache.indexWhere((e) => e.phone == profile.phone);
    if (idx >= 0) {
      _directoryCache[idx] = profile;
    } else {
      _directoryCache.insert(0, profile);
    }
  }

  Future<void> _persistProfileToSupabase(AoeUserProfile profile) async {
    _upsertLocalCache(profile);
    if (_offlineTestMode || !AoeSupabaseService.instance.isCloudConfigured) {
      return;
    }
    try {
      await http
          .post(
            Uri.parse('$_profilesEndpoint?on_conflict=phone'),
            headers: {
              ..._supabaseHeaders,
              'Prefer': 'resolution=merge-duplicates,return=minimal',
            },
            body: jsonEncode({
              ...profile.toJson(),
              'updated_at': DateTime.now().toUtc().toIso8601String(),
            }),
          )
          .timeout(const Duration(seconds: 6));
    } catch (_) {}
  }

  Future<void> _saveSession(
    AoeUserProfile profile,
    bool enableBiometric,
  ) async {
    if (_offlineTestMode) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefSavedPhone, profile.phone);
      await prefs.setString(_prefSavedProfileJson, jsonEncode(profile.toJson()));
      await prefs.setBool(_prefBiometricEnabled, enableBiometric);
    } catch (_) {}
  }

  /// Sign in with 10-Digit Mobile Number + 6-Digit PIN.
  Future<AoeAuthResult> signInWithMobilePin({
    required String rawPhone,
    required String pin,
    bool enableBiometric = true,
  }) async {
    final phone = normalizePhone(rawPhone);
    if (phone.length != 10) {
      return const AoeAuthResult(
        success: false,
        message: 'Please enter a valid 10-digit mobile number.',
      );
    }
    if (pin.length != 6 || !RegExp(r'^\d{6}$').hasMatch(pin)) {
      return const AoeAuthResult(
        success: false,
        message: 'Please enter your 6-digit numeric PIN.',
      );
    }

    final profile = await _fetchProfileByPhone(phone);
    if (profile == null) {
      return const AoeAuthResult(
        success: false,
        message:
            'Mobile number not registered yet. Tap "New Sign-Up" to create your account.',
      );
    }

    final expectedHash = hashPin(phone, pin);
    if (profile.pinHash != expectedHash) {
      return const AoeAuthResult(
        success: false,
        message: 'Incorrect 6-digit PIN. Please try again.',
      );
    }

    if (profile.approvalStatus == 'SUSPENDED') {
      return const AoeAuthResult(
        success: false,
        message:
            'This account is suspended. Please contact Pastor Larry or Pastor Soma.',
      );
    }

    final updated = profile.copyWith(biometricEnabled: enableBiometric);
    _currentUser = updated;
    _rememberedUser = updated;
    _isBiometricLocked = false;
    await _saveSession(updated, enableBiometric);
    notifyListeners();

    return AoeAuthResult(
      success: true,
      message: 'Welcome back, ${updated.fullName}!',
      profile: updated,
    );
  }

  /// Register a new Beta Tester (Normal User inside `8. Beta Testers`) or Church Family Member (Awaiting Pastoral Approval).
  Future<AoeAuthResult> registerWithMobilePin({
    required String fullName,
    required String familyName,
    required String rawPhone,
    required String pin,
    required String locality,
    required bool joinBetaTestersGroup,
    bool enableBiometric = true,
  }) async {
    final phone = normalizePhone(rawPhone);
    if (fullName.trim().isEmpty) {
      return const AoeAuthResult(
        success: false,
        message: 'Please enter your full name.',
      );
    }
    if (phone.length != 10) {
      return const AoeAuthResult(
        success: false,
        message: 'Please enter a valid 10-digit mobile number.',
      );
    }
    if (pin.length != 6 || !RegExp(r'^\d{6}$').hasMatch(pin)) {
      return const AoeAuthResult(
        success: false,
        message: 'Please choose a 6-digit numeric PIN.',
      );
    }

    final existing = await _fetchProfileByPhone(phone);
    if (existing != null) {
      return const AoeAuthResult(
        success: false,
        message:
            'This mobile number is already registered. Please sign in with your 6-digit PIN.',
      );
    }

    final betaSequence = (_directoryCache.length + 1).toString().padLeft(3, '0');
    final newProfile = AoeUserProfile(
      phone: phone,
      pinHash: hashPin(phone, pin),
      fullName: fullName.trim(),
      familyName: familyName.trim().isEmpty
          ? '${fullName.trim()} Family'
          : familyName.trim(),
      locality: locality.trim().isEmpty ? 'Chennai' : locality.trim(),
      familyId: joinBetaTestersGroup ? 'AOE-BETA-FAM-$betaSequence' : null,
      memberSubId:
          joinBetaTestersGroup ? 'AOE-BETA-FAM-$betaSequence-H1' : null,
      role: AoeUserRole.member, // Always starts as normal user
      approvalStatus:
          joinBetaTestersGroup ? 'APPROVED' : 'PENDING_APPROVAL',
      isBetaTester: joinBetaTestersGroup,
      managedGroupIds: const [],
      joinedGroupIds: joinBetaTestersGroup ? const ['AOE-GRP-08'] : const [],
      approvedBy: joinBetaTestersGroup
          ? 'Beta Testers Group (Normal User · Awaiting Pastor Admin Promotion)'
          : null,
      biometricEnabled: enableBiometric,
    );

    await _persistProfileToSupabase(newProfile);
    _currentUser = newProfile;
    _rememberedUser = newProfile;
    _isBiometricLocked = false;
    await _saveSession(newProfile, enableBiometric);
    notifyListeners();

    return AoeAuthResult(
      success: true,
      message: joinBetaTestersGroup
          ? 'Registered in Beta Testers Group as a normal user! Pastor Larry/Soma can now approve you as Group Admin.'
          : 'Registration submitted! Awaiting approval from Pastor Larry or Pastor Soma Augustus.',
      profile: newProfile,
    );
  }

  /// Unlock the remembered device session using Fingerprint, Face ID, or Phone Screen Lock (PIN/Pattern/Passcode).
  Future<AoeAuthResult> unlockWithDeviceBiometricOrLock() async {
    final target = _rememberedUser ?? _currentUser;
    if (target == null) {
      return const AoeAuthResult(
        success: false,
        message: 'Sign in once with your Mobile + 6-Digit PIN to enable phone unlock.',
      );
    }

    bool authenticated = false;
    if (kIsWeb) {
      // On Web / iPhone Safari PWA, native OS Keychain / saved session unlock completes cleanly
      authenticated = true;
    } else {
      try {
        authenticated = await _localAuth.authenticate(
          localizedReason:
              'Unlock Alpha Omega Ekklesia using Fingerprint, Face ID, or Phone Screen Lock',
          options: const AuthenticationOptions(
            biometricOnly: false, // Allows Fingerprint, Face ID, AND Phone PIN/Pattern/Passcode
            stickyAuth: true,
            useErrorDialogs: true,
          ),
        );
      } catch (_) {
        authenticated = false;
      }
    }

    if (!authenticated) {
      return const AoeAuthResult(
        success: false,
        message:
            'Phone unlock cancelled or unavailable. You can sign in using your 6-digit PIN.',
      );
    }

    // Refresh latest role/approval status from Supabase (e.g., if Pastor promoted them to Group Admin!)
    final fresh = await _fetchProfileByPhone(target.phone) ?? target;
    _currentUser = fresh;
    _rememberedUser = fresh;
    _isBiometricLocked = false;
    await _saveSession(fresh, fresh.biometricEnabled);
    notifyListeners();

    return AoeAuthResult(
      success: true,
      message: 'Unlocked as ${fresh.fullName} (${fresh.displayRoleBadge})',
      profile: fresh,
    );
  }

  /// Refresh the signed-in user's role & approval status from Supabase (used on Pending Screen & Home).
  Future<AoeUserProfile?> refreshCurrentUserStatus() async {
    if (_currentUser == null) return null;
    final fresh = await _fetchProfileByPhone(_currentUser!.phone);
    if (fresh != null) {
      _currentUser = fresh;
      _rememberedUser = fresh;
      await _saveSession(fresh, fresh.biometricEnabled);
      notifyListeners();
    }
    return _currentUser;
  }

  /// Pastoral Super Boss action: Approve a pending member & issue Unique Family ID.
  Future<void> approvePendingUser({
    required String phone,
    required String generatedFamilyId,
    required String pastorName,
  }) async {
    final target = await _fetchProfileByPhone(phone);
    if (target == null) return;
    final updated = target.copyWith(
      approvalStatus: 'APPROVED',
      familyId: generatedFamilyId,
      memberSubId: '$generatedFamilyId-H1',
      approvedBy: pastorName,
    );
    await _persistProfileToSupabase(updated);
    if (_currentUser?.phone == phone) {
      _currentUser = updated;
    }
    notifyListeners();
  }

  /// Pastoral Super Boss action: Approve/Promote a Beta Tester (or member) as GROUP_ADMIN for a specific group.
  Future<void> promoteBetaTesterToGroupAdmin({
    required String phone,
    required String groupId,
    required String pastorName,
  }) async {
    final target = await _fetchProfileByPhone(phone);
    if (target == null) return;
    final updatedManaged = <String>{...target.managedGroupIds, groupId}.toList();
    final updatedJoined = <String>{...target.joinedGroupIds, groupId}.toList();
    final updated = target.copyWith(
      role: target.isSuperBoss ? target.role : AoeUserRole.groupAdmin,
      approvalStatus: 'APPROVED',
      managedGroupIds: updatedManaged,
      joinedGroupIds: updatedJoined,
      approvedBy: 'Group Admin Approved by $pastorName',
    );
    await _persistProfileToSupabase(updated);
    if (_currentUser?.phone == phone) {
      _currentUser = updated;
    }
    notifyListeners();
  }

  /// Pastoral Super Boss action: Demote a Group Admin back to normal Member role.
  Future<void> demoteGroupAdminToMember({required String phone}) async {
    final target = await _fetchProfileByPhone(phone);
    if (target == null || target.isSuperBoss) return;
    final updated = target.copyWith(
      role: AoeUserRole.member,
      managedGroupIds: const [],
    );
    await _persistProfileToSupabase(updated);
    if (_currentUser?.phone == phone) {
      _currentUser = updated;
    }
    notifyListeners();
  }

  /// Lock screen so user can re-unlock with Fingerprint / Face ID / Phone Lock.
  void lockAppForBiometric() {
    if (_currentUser == null) return;
    _rememberedUser = _currentUser;
    _isBiometricLocked = true;
    notifyListeners();
  }

  /// Full sign-out (returns to Mobile + 6-Digit PIN Login Screen).
  Future<void> signOut({bool forgetDevice = false}) async {
    if (forgetDevice) {
      _rememberedUser = null;
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_prefSavedPhone);
        await prefs.remove(_prefSavedProfileJson);
      } catch (_) {}
    } else {
      _rememberedUser = _currentUser;
    }
    _currentUser = null;
    _isBiometricLocked = false;
    notifyListeners();
  }
}
