import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alpha_omega_ekklesia_mobile/main.dart';
import 'package:alpha_omega_ekklesia_mobile/config/church_config.dart';
import 'package:alpha_omega_ekklesia_mobile/services/aoe_auth_service.dart';

void main() {
  testWidgets(
    'Login screen enforces Mobile + 6-Digit PIN and restricts normal Beta Tester RBAC',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      AoeAuthService.instance.resetForTesting(signedInProfile: null);
      await tester.pumpWidget(const AlphaOmegaEkklesiaApp());
      await tester.pumpAndSettle();

      // Verify Auth screen renders Mobile + 6-Digit PIN + Biometric option
      expect(find.text('Sign In with Mobile Number & 6-Digit PIN'), findsOneWidget);
      expect(find.text('New Sign-Up / Beta'), findsOneWidget);

      // Sign in as Beta Tester (Normal User: Aaron Fernandez 9841244512 / 334455)
      await tester.enterText(find.byKey(const Key('login_phone_field')), '9841244512');
      await tester.enterText(find.byKey(const Key('login_pin_field')), '334455');
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      // Verify Home shows signed-in Beta Tester identity
      expect(find.textContaining('Signed in: Aaron Fernandez (BETA TESTER · MEMBER)'), findsOneWidget);
      expect(find.text('Send Voice'), findsOneWidget);

      // Verify normal Beta Tester CANNOT see Pastoral Admin Desk
      await tester.tap(find.text('Members & ID'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Pastoral Admin'), findsNothing);

      // Verify normal Beta Tester sees Beta Testers group but CANNOT see Group Approvals Desk tab
      await tester.tap(find.text('Groups'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Group Approvals ('), findsNothing);
      expect(find.textContaining('Normal User Access'), findsWidgets);
    },
  );

  testWidgets(
    'Pastor Super Boss login unlocks Pastoral Approvals, Beta Tester Promotion, Group Chat & Beta AI Queue',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      AoeAuthService.instance.resetForTesting(signedInProfile: null);
      await tester.pumpWidget(const AlphaOmegaEkklesiaApp());
      await tester.pumpAndSettle();

      // Sign in as Pastor Larry Joshua Augustus (SUPER_BOSS: 9840011223 / 112233)
      await tester.enterText(find.byKey(const Key('login_phone_field')), '9840011223');
      await tester.enterText(find.byKey(const Key('login_pin_field')), '112233');
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      // Verify church branding & Pastor Super Boss role strip
      expect(find.text('Alpha Omega Ekklesia'), findsWidgets);
      expect(find.text('Revelation 22:13'), findsOneWidget);
      expect(find.textContaining('Pastor Larry Joshua Augustus (SUPER BOSS · PASTOR)'), findsOneWidget);

      // Tap Give tab
      await tester.tap(find.text('Give (UPI)'));
      await tester.pumpAndSettle();
      expect(find.text('Tithes & Digital Giving'), findsOneWidget);
      expect(find.text('larryjoshuaa@oksbi'), findsOneWidget);

      // Tap Prayer Wall tab
      await tester.tap(find.text('Prayer Wall'));
      await tester.pumpAndSettle();
      expect(find.text('Intercessory Prayer Wall'), findsOneWidget);

      // Tap Worship tab & verify chord transpose
      await tester.tap(find.text('Worship'));
      await tester.pumpAndSettle();
      expect(find.text('Hymns & Worship Setlists'), findsOneWidget);
      expect(find.text('+1 Key'), findsWidgets);

      // Tap Members & ID tab (Pastor Super Boss unlocks Pastoral Admin tab)
      await tester.tap(find.text('Members & ID'));
      await tester.pumpAndSettle();
      expect(find.text('Membership & Family ID'), findsOneWidget);

      await tester.tap(find.textContaining('Pastoral Admin'));
      await tester.pumpAndSettle();
      expect(find.text('Pastoral Approval Desk — Alpha Omega Ekklesia'), findsOneWidget);

      final approveBtn = find.text('Approve & Issue Family ID (AOE-FAM-2026-003)').first;
      await tester.ensureVisible(approveBtn);
      await tester.tap(approveBtn);
      await tester.pumpAndSettle();
      expect(find.textContaining('Issued ID: AOE-FAM-2026-003'), findsOneWidget);

      // Tap Groups tab (7 + Beta) & verify Pastor can promote Beta Tester to Group Admin
      await tester.tap(find.text('Groups'));
      await tester.pumpAndSettle();
      expect(find.text('Fellowship Groups (7 + Beta)'), findsOneWidget);

      await tester.tap(find.textContaining('Group Approvals'));
      await tester.pumpAndSettle();
      expect(find.text('Beta Testers Group -> Approve as Group Admin'), findsOneWidget);

      final promoteBtn = find.text('Approve as Group Admin').first;
      await tester.ensureVisible(promoteBtn);
      await tester.tap(promoteBtn);
      await tester.pumpAndSettle();
      expect(find.text('Group Admin (Tap to Revoke)'), findsOneWidget);

      // Switch back to All Groups (8) and open Sunday School Group Chat
      await tester.ensureVisible(find.text('All Groups (8)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All Groups (8)'));
      await tester.pumpAndSettle();

      final openChatBtn = find.text('Open Group Chat (Emojis & Links)').first;
      await tester.ensureVisible(openChatBtn);
      await tester.tap(openChatBtn);
      await tester.pumpAndSettle();
      expect(find.text('SUPER BOSS · PASTOR'), findsWidgets);

      // Pop back to Home -> Celebrations & Testimonies/Reels -> Beta AI Queue
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Celebrations (3)'));
      await tester.pumpAndSettle();
      expect(find.text('Mapped to Calendar'), findsWidgets);

      await tester.pageBack();
      await tester.pumpAndSettle();
      final communityCard = find.text('Testimonies, Activity Pics & Short Reels');
      await tester.ensureVisible(communityCard);
      await tester.tap(communityCard);
      await tester.pumpAndSettle();
      expect(find.text('Testimonies, Activities & Reels'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beta AI'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('2. Review Queue'));
      await tester.pumpAndSettle();

      final approveGithubBtn = find.text('Approve & Create GitHub Issue').first;
      await tester.ensureVisible(approveGithubBtn);
      await tester.tap(approveGithubBtn);
      await tester.pumpAndSettle();
      expect(find.text('APPROVED · GITHUB ISSUE #6'), findsOneWidget);
    },
  );

  test('AlphaOmegaEkklesiaConfig verifies proper theme tokens and UPI vpa', () {
    final profile = AlphaOmegaEkklesiaConfig.profile;
    expect(profile.churchId, 'alpha-omega-ekklesia');
    expect(profile.upi.vpa, 'larryjoshuaa@oksbi');
    expect(profile.upi.merchantName, 'Alpha Omega Ekklesia');
    expect(profile.terminology.clergyTitle, 'Pastor');

    final theme = AlphaOmegaEkklesiaConfig.theme;
    expect(theme.primary, const Color(0xFF18284A));
    expect(theme.secondary, const Color(0xFFBA9A45));
    expect(theme.onPrimary, Colors.white);
  });
}
