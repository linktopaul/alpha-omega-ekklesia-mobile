import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/aoe_auth_service.dart';

class AoeAuthScreen extends StatefulWidget {
  const AoeAuthScreen({super.key});

  @override
  State<AoeAuthScreen> createState() => _AoeAuthScreenState();
}

class _AoeAuthScreenState extends State<AoeAuthScreen> {
  static const Color _navy = Color(0xFF18284A);
  static const Color _gold = Color(0xFFBA9A45);

  int _tabIndex = 0; // 0 = Sign In (Mobile + 6-Digit PIN), 1 = New Member / Beta Tester Sign-Up
  bool _obscurePin = true;
  bool _enableBiometric = true;
  bool _joinBetaTestersGroup = true;
  bool _isBusy = false;
  String? _errorText;

  // Sign-In Controllers
  final _loginPhoneCtrl = TextEditingController();
  final _loginPinCtrl = TextEditingController();

  // Sign-Up Controllers
  final _regNameCtrl = TextEditingController();
  final _regFamilyCtrl = TextEditingController();
  final _regPhoneCtrl = TextEditingController();
  final _regPinCtrl = TextEditingController();
  final _regLocalityCtrl = TextEditingController(text: 'Chennai');

  @override
  void dispose() {
    _loginPhoneCtrl.dispose();
    _loginPinCtrl.dispose();
    _regNameCtrl.dispose();
    _regFamilyCtrl.dispose();
    _regPhoneCtrl.dispose();
    _regPinCtrl.dispose();
    _regLocalityCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    setState(() {
      _isBusy = true;
      _errorText = null;
    });
    final res = await AoeAuthService.instance.signInWithMobilePin(
      rawPhone: _loginPhoneCtrl.text,
      pin: _loginPinCtrl.text,
      enableBiometric: _enableBiometric,
    );
    if (!mounted) return;
    setState(() {
      _isBusy = false;
      if (!res.success) {
        _errorText = res.message;
      }
    });
  }

  Future<void> _handleSignUp() async {
    setState(() {
      _isBusy = true;
      _errorText = null;
    });
    final res = await AoeAuthService.instance.registerWithMobilePin(
      fullName: _regNameCtrl.text,
      familyName: _regFamilyCtrl.text,
      rawPhone: _regPhoneCtrl.text,
      pin: _regPinCtrl.text,
      locality: _regLocalityCtrl.text,
      joinBetaTestersGroup: _joinBetaTestersGroup,
      enableBiometric: _enableBiometric,
    );
    if (!mounted) return;
    setState(() {
      _isBusy = false;
      if (!res.success) {
        _errorText = res.message;
      }
    });
  }

  Future<void> _handleBiometricUnlock() async {
    setState(() {
      _isBusy = true;
      _errorText = null;
    });
    final res = await AoeAuthService.instance.unlockWithDeviceBiometricOrLock();
    if (!mounted) return;
    setState(() {
      _isBusy = false;
      if (!res.success) {
        _errorText = res.message;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = AoeAuthService.instance;
    final remembered = auth.rememberedUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Church Header Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF18284A), Color(0xFF283E6B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: _navy.withValues(alpha: 0.16),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _gold.withValues(alpha: 0.7),
                              width: 1.5,
                            ),
                          ),
                          child: Image.asset(
                            'assets/branding/aeo_logo.png',
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.church,
                              color: _navy,
                              size: 36,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Alpha Omega Ekklesia',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Chennai, India · Pastors Larry Joshua & Soma Augustus',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFFEF08A),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Secure Member Login · Mobile + 6-Digit PIN & Phone Unlock',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFCBD5E1),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Quick Biometric / Device Screen Lock Unlock Banner (for returning user on this phone)
                  if (remembered != null) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF86EFAC)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const CircleAvatar(
                                radius: 18,
                                backgroundColor: _navy,
                                child: Icon(
                                  Icons.fingerprint,
                                  color: Color(0xFFFEF08A),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Welcome back, ${remembered.fullName}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13.5,
                                        color: _navy,
                                      ),
                                    ),
                                    Text(
                                      '+91 ${remembered.phone} · ${remembered.displayRoleBadge}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF166534),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF15803D),
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _isBusy ? null : _handleBiometricUnlock,
                            icon: const Icon(Icons.fingerprint, size: 20),
                            label: const Text(
                              'Unlock with Fingerprint / Face ID / Phone Lock',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Auth Mode Tabs (Sign In vs New Sign-Up)
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() {
                              _tabIndex = 0;
                              _errorText = null;
                            }),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _tabIndex == 0
                                    ? _navy
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Sign In (Mobile + PIN)',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: _tabIndex == 0
                                      ? Colors.white
                                      : const Color(0xFF475569),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() {
                              _tabIndex = 1;
                              _errorText = null;
                            }),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _tabIndex == 1
                                    ? _navy
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'New Sign-Up / Beta',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: _tabIndex == 1
                                      ? Colors.white
                                      : const Color(0xFF475569),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Form Card
                  Material(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: _tabIndex == 0
                          ? _buildSignInForm()
                          : _buildSignUpForm(),
                    ),
                  ),

                  const SizedBox(height: 14),
                  // Role-Based Governance Footer Note
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _gold.withValues(alpha: 0.45)),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 16,
                          color: Color(0xFF92400E),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Role-Based Access: Pastors Larry & Soma Augustus (Super Bosses) approve new church families & promote Beta Testers to Group Admin directly from Supabase.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF78350F),
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSignInForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Sign In with Mobile Number & 6-Digit PIN',
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.bold,
            color: _navy,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('login_phone_field'),
          controller: _loginPhoneCtrl,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          decoration: InputDecoration(
            labelText: '10-Digit Mobile Number',
            prefixText: '+91 ',
            prefixIcon: const Icon(Icons.phone_android, color: _navy),
            hintText: '9840011223',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            isDense: true,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('login_pin_field'),
          controller: _loginPinCtrl,
          obscureText: _obscurePin,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          decoration: InputDecoration(
            labelText: '6-Digit PIN',
            prefixIcon: const Icon(Icons.lock_outline, color: _navy),
            suffixIcon: IconButton(
              onPressed: () => setState(() => _obscurePin = !_obscurePin),
              icon: Icon(
                _obscurePin ? Icons.visibility_outlined : Icons.visibility_off,
                size: 18,
              ),
            ),
            hintText: '••••••',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            isDense: true,
          ),
          onSubmitted: (_) => _handleSignIn(),
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
          activeColor: _navy,
          value: _enableBiometric,
          onChanged: (v) => setState(() => _enableBiometric = v ?? true),
          title: const Text(
            'Remember & enable Fingerprint / Face ID / Phone Lock',
            style: TextStyle(fontSize: 11.5, color: Color(0xFF334155)),
          ),
        ),
        if (_errorText != null) ...[
          const SizedBox(height: 6),
          Text(
            _errorText!,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFFB91C1C),
            ),
          ),
        ],
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const Key('login_submit_button'),
          style: FilledButton.styleFrom(
            backgroundColor: _navy,
            padding: const EdgeInsets.symmetric(vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: _isBusy ? null : _handleSignIn,
          icon: const Icon(Icons.login, size: 18, color: Color(0xFFFEF08A)),
          label: Text(
            _isBusy ? 'Verifying...' : 'Sign In to Alpha Omega Ekklesia',
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildSignUpForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Create Beta Tester or Church Member Account',
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.bold,
            color: _navy,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const Key('signup_name_field'),
          controller: _regNameCtrl,
          decoration: InputDecoration(
            labelText: 'Full Name *',
            prefixIcon: const Icon(Icons.person_outline, color: _navy),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            isDense: true,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const Key('signup_family_field'),
          controller: _regFamilyCtrl,
          decoration: InputDecoration(
            labelText: 'Family Name (e.g., The Fernandez Family)',
            prefixIcon: const Icon(Icons.home_outlined, color: _navy),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            isDense: true,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const Key('signup_phone_field'),
          controller: _regPhoneCtrl,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          decoration: InputDecoration(
            labelText: '10-Digit Mobile Number *',
            prefixText: '+91 ',
            prefixIcon: const Icon(Icons.phone_android, color: _navy),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            isDense: true,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('signup_pin_field'),
                controller: _regPinCtrl,
                obscureText: _obscurePin,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                decoration: InputDecoration(
                  labelText: '6-Digit PIN *',
                  prefixIcon: const Icon(Icons.lock_outline, color: _navy),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _regLocalityCtrl,
                decoration: InputDecoration(
                  labelText: 'Area / Locality',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  isDense: true,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Material(
          color: const Color(0xFFF0F9FF),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFBAE6FD)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              activeThumbColor: _navy,
              value: _joinBetaTestersGroup,
              onChanged: (v) => setState(() => _joinBetaTestersGroup = v),
              title: const Text(
                'Join "Beta Testers" Group (Normal User Access)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _navy,
                ),
              ),
              subtitle: Text(
                _joinBetaTestersGroup
                    ? 'Starts as normal Member in Group #8 (Beta Testers). Pastor Larry/Soma can approve you as Group Admin.'
                    : 'Standard Church Family sign-up (awaits Pastoral approval before unlocking full app).',
                style: const TextStyle(fontSize: 10.5, color: Color(0xFF0369A1)),
              ),
            ),
          ),
        ),
        if (_errorText != null) ...[
          const SizedBox(height: 8),
          Text(
            _errorText!,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFFB91C1C),
            ),
          ),
        ],
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const Key('signup_submit_button'),
          style: FilledButton.styleFrom(
            backgroundColor: _navy,
            padding: const EdgeInsets.symmetric(vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: _isBusy ? null : _handleSignUp,
          icon: const Icon(
            Icons.person_add_alt_1,
            size: 18,
            color: Color(0xFFFEF08A),
          ),
          label: Text(
            _isBusy
                ? 'Creating Account...'
                : _joinBetaTestersGroup
                    ? 'Register in Beta Testers Group'
                    : 'Submit for Pastoral Approval',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

/// Waiting gate shown to newly signed-up regular church members until Pastor Larry or Pastor Soma approves them.
class AoePendingApprovalScreen extends StatelessWidget {
  const AoePendingApprovalScreen({super.key});

  static const Color _navy = Color(0xFF18284A);
  static const Color _gold = Color(0xFFBA9A45);

  @override
  Widget build(BuildContext context) {
    final user = AoeAuthService.instance.currentUser;
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Awaiting Pastoral Approval',
          style: TextStyle(fontWeight: FontWeight.bold, color: _navy),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => AoeAuthService.instance.signOut(),
            icon: const Icon(Icons.logout, size: 16, color: _navy),
            label: const Text('Sign Out', style: TextStyle(color: _navy)),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _gold.withValues(alpha: 0.5)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Color(0xFFFEF3C7),
                    child: Icon(
                      Icons.hourglass_top_rounded,
                      size: 32,
                      color: Color(0xFFB45309),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Welcome, ${user?.fullName ?? "Member"}!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Mobile: +91 ${user?.phone ?? ""} · ${user?.familyName ?? ""}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Your registration has been sent to Pastor Larry Joshua Augustus & Pastor Soma Augustus. Once approved, your Unique Family Membership ID (AOE-FAM-2026-XXX) and full app access will unlock automatically.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF334155),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: _navy,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () async {
                        final fresh = await AoeAuthService.instance
                            .refreshCurrentUserStatus();
                        if (!context.mounted) return;
                        if (fresh?.isApproved != true) {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Still awaiting approval from Pastor Larry or Pastor Soma.',
                                ),
                              ),
                            );
                        }
                      },
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text(
                        'Check Pastoral Approval Status',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
