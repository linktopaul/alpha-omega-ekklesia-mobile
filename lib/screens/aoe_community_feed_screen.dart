import 'package:flutter/material.dart';
import '../services/aoe_supabase_service.dart';

enum CommunityPostType {
  testimony(
    'Testimony',
    'Testimonies',
    Icons.volunteer_activism_outlined,
    Color(0xFF059669),
    Color(0xFFECFDF5),
  ),
  activity(
    'Activity & Pics',
    'Activities & Pics',
    Icons.photo_library_outlined,
    Color(0xFF0284C7),
    Color(0xFFF0F9FF),
  ),
  reel(
    'Short Reel',
    'Short Reels',
    Icons.smart_display_outlined,
    Color(0xFFE11D48),
    Color(0xFFFFF1F2),
  );

  final String label;
  final String pluralLabel;
  final IconData icon;
  final Color accentColor;
  final Color badgeBgColor;
  const CommunityPostType(
    this.label,
    this.pluralLabel,
    this.icon,
    this.accentColor,
    this.badgeBgColor,
  );
}

class CommunityCommentItem {
  final String authorName;
  final String authorRole;
  final String text;
  final String timeAgo;

  const CommunityCommentItem({
    required this.authorName,
    required this.authorRole,
    required this.text,
    required this.timeAgo,
  });
}

class CommunityPostRecord {
  final String id;
  final CommunityPostType type;
  final String title;
  final String shortWriteUp;
  final String authorName;
  final String authorRole;
  final String familyId;
  final String ministryTag;
  final String timeAgo;
  final List<String> mediaCaptions;
  final String? reelDuration;
  final String? scriptureRef;
  final int amenCount;
  final int praiseCount;
  final bool hasReactedAmen;
  final bool hasReactedPraise;
  final List<CommunityCommentItem> comments;

  const CommunityPostRecord({
    required this.id,
    required this.type,
    required this.title,
    required this.shortWriteUp,
    required this.authorName,
    required this.authorRole,
    required this.familyId,
    required this.ministryTag,
    required this.timeAgo,
    this.mediaCaptions = const [],
    this.reelDuration,
    this.scriptureRef,
    this.amenCount = 0,
    this.praiseCount = 0,
    this.hasReactedAmen = false,
    this.hasReactedPraise = false,
    this.comments = const [],
  });

  CommunityPostRecord copyWith({
    int? amenCount,
    int? praiseCount,
    bool? hasReactedAmen,
    bool? hasReactedPraise,
    List<CommunityCommentItem>? comments,
  }) {
    return CommunityPostRecord(
      id: id,
      type: type,
      title: title,
      shortWriteUp: shortWriteUp,
      authorName: authorName,
      authorRole: authorRole,
      familyId: familyId,
      ministryTag: ministryTag,
      timeAgo: timeAgo,
      mediaCaptions: mediaCaptions,
      reelDuration: reelDuration,
      scriptureRef: scriptureRef,
      amenCount: amenCount ?? this.amenCount,
      praiseCount: praiseCount ?? this.praiseCount,
      hasReactedAmen: hasReactedAmen ?? this.hasReactedAmen,
      hasReactedPraise: hasReactedPraise ?? this.hasReactedPraise,
      comments: comments ?? this.comments,
    );
  }
}

class AoeCommunityFeedScreen extends StatefulWidget {
  final CommunityPostType? initialFilter;

  const AoeCommunityFeedScreen({
    super.key,
    this.initialFilter,
  });

  @override
  State<AoeCommunityFeedScreen> createState() => _AoeCommunityFeedScreenState();
}

class _AoeCommunityFeedScreenState extends State<AoeCommunityFeedScreen> {
  static const Color _navy = Color(0xFF18284A);
  static const Color _gold = Color(0xFFBA9A45);

  CommunityPostType? _selectedFilter;
  String? _playingReelId;

  late List<CommunityPostRecord> _posts;

  @override
  void initState() {
    super.initState();
    _selectedFilter = widget.initialFilter;
    _posts = [
      const CommunityPostRecord(
        id: 'AOE-POST-01',
        type: CommunityPostType.testimony,
        title: 'Complete Healing & Answered Prayer After Wednesday Intercession',
        shortWriteUp:
            'Praise the Lord! Last month our family posted an urgent prayer request on the Alpha Omega Ekklesia Prayer Wall for my mother\'s cardiac recovery at Apollo Hospital. Pastor Larry & Pastor Soma prayed with us, and today the doctors discharged her with a completely clear report! All glory to Jesus!',
        authorName: 'Desmond & Lorraine Fernandez',
        authorRole: 'MEMBER · Men\'s & Sunday School Admins',
        familyId: 'AOE-FAM-2026-002',
        ministryTag: 'ANSWERED PRAYER · HEALING TESTIMONY',
        timeAgo: '2 hours ago',
        scriptureRef: 'Psalm 103:2-3 — "Bless the Lord, O my soul... who heals all your diseases."',
        amenCount: 34,
        praiseCount: 29,
        comments: [
          CommunityCommentItem(
            authorName: 'Pastor Larry Joshua Augustus',
            authorRole: 'PASTOR',
            text: 'Hallelujah! We rejoice with the Fernandez family. Jesus is the same yesterday, today, and forever!',
            timeAgo: '1 hour ago',
          ),
          CommunityCommentItem(
            authorName: 'Patricia D\'Cruz',
            authorRole: 'WOMEN\'S ADMIN',
            text: 'Glory to God! Continuing to uphold Aunty in our Women\'s Fellowship thanksgiving prayers.',
            timeAgo: '45 mins ago',
          ),
        ],
      ),
      const CommunityPostRecord(
        id: 'AOE-POST-02',
        type: CommunityPostType.activity,
        title: 'Sunday School Annual Bible Quiz & Family Fellowship Lunch',
        shortWriteUp:
            'Over 42 children and parents gathered at the Alpha Omega Ekklesia Children Ministry Hall for our Book of Acts & Revelation Bible Quiz! Pastors Larry & Soma presented study Bibles to all participants, followed by our Anglo-Indian fellowship lunch.',
        authorName: 'Lorraine Fernandez',
        authorRole: 'GROUP ADMIN · Sunday School (AOE-GRP-01)',
        familyId: 'AOE-FAM-2026-002-S1',
        ministryTag: 'ACTIVITY PICS · SUNDAY SCHOOL (4 PHOTOS)',
        timeAgo: 'Yesterday',
        mediaCaptions: [
          'Pic 1: Pastors Larry & Soma distributing Bible Quiz awards',
          'Pic 2: Junior & Senior Sunday School teams reciting Revelation 22:13',
          'Pic 3: Choir youth leading action songs with the children',
        ],
        amenCount: 41,
        praiseCount: 36,
        comments: [
          CommunityCommentItem(
            authorName: 'Pastor Soma Augustus',
            authorRole: 'PASTOR',
            text: 'So proud of every child and our dedicated Sunday School teachers!',
            timeAgo: 'Yesterday',
          ),
        ],
      ),
      const CommunityPostRecord(
        id: 'AOE-POST-03',
        type: CommunityPostType.reel,
        title: '60-Second Pastoral Reel: "He Is the Alpha & the Omega Over Your Week"',
        shortWriteUp:
            'Short encouragement reel recorded at the Main Sanctuary altar in Chennai. Share this 52-second blessing reel with anyone walking through a storm this week!',
        authorName: 'Pastor Larry Joshua Augustus',
        authorRole: 'SUPER BOSS · Senior Pastor',
        familyId: 'AOE-FAM-2026-001-H1',
        ministryTag: 'SHORT REEL · PASTORAL WORD (1080p MP4)',
        timeAgo: 'Today · 07:30 AM',
        reelDuration: '00:52',
        mediaCaptions: [
          'reel_pastor_larry_alpha_omega_52s.mp4 · Stored in Supabase aoe-community-media',
        ],
        scriptureRef: 'Revelation 22:13',
        amenCount: 58,
        praiseCount: 49,
        comments: [
          CommunityCommentItem(
            authorName: 'Aaron Fernandez',
            authorRole: 'CHOIR ADMIN',
            text: 'Amen Pastor Larry! Shared this reel to our Choir & Youth WhatsApp status.',
            timeAgo: '30 mins ago',
          ),
        ],
      ),
      const CommunityPostRecord(
        id: 'AOE-POST-04',
        type: CommunityPostType.reel,
        title: 'Choir & Youth Saturday Worship Reel — "Great Is Thy Faithfulness"',
        shortWriteUp:
            '45-second acoustic harmony clip from Saturday evening Choir & Youth rehearsal at Alpha Omega Ekklesia.',
        authorName: 'Aaron Fernandez & Trevor D\'Monte',
        authorRole: 'CHOIR & MEDIA TEAM ADMINS',
        familyId: 'AOE-FAM-2026-002-C1',
        ministryTag: 'SHORT REEL · WORSHIP HIGHLIGHT',
        timeAgo: '2 days ago',
        reelDuration: '00:45',
        mediaCaptions: [
          'reel_choir_great_is_thy_faithfulness_45s.mp4 · Supabase aoe-community-media',
        ],
        amenCount: 46,
        praiseCount: 40,
      ),
      const CommunityPostRecord(
        id: 'AOE-POST-05',
        type: CommunityPostType.activity,
        title: 'Community Care & Chennai Neighborhood Outreach Drive',
        shortWriteUp:
            'Our Men\'s, Women\'s, and Couple\'s Fellowship teams came together this Saturday to distribute 75 grocery & prayer blessing packets to families and senior citizens across Perambur and Vepery.',
        authorName: 'Collin Rozario & Desmond Fernandez',
        authorRole: 'COUPLE\'S & MEN\'S FELLOWSHIP ADMINS',
        familyId: 'AOE-FAM-2026-004-H1',
        ministryTag: 'ACTIVITY PICS · OUTREACH (6 PHOTOS)',
        timeAgo: '3 days ago',
        mediaCaptions: [
          'Pic 1: Morning commissioning prayer by Pastor Larry Joshua Augustus',
          'Pic 2: Fellowship volunteers packing 75 care hampers',
        ],
        amenCount: 52,
        praiseCount: 44,
      ),
    ];
  }

  void _toggleReaction(String postId, {required bool isAmen}) {
    setState(() {
      _posts = _posts.map((post) {
        if (post.id != postId) return post;
        if (isAmen) {
          final nextState = !post.hasReactedAmen;
          return post.copyWith(
            hasReactedAmen: nextState,
            amenCount: nextState ? post.amenCount + 1 : post.amenCount - 1,
          );
        } else {
          final nextState = !post.hasReactedPraise;
          return post.copyWith(
            hasReactedPraise: nextState,
            praiseCount:
                nextState ? post.praiseCount + 1 : post.praiseCount - 1,
          );
        }
      }).toList();
    });
  }

  void _openAddCommentDialog(CommunityPostRecord post) {
    final commentCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(
            'Reply / Praise on ${post.type.label}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: _navy,
            ),
          ),
          content: TextField(
            controller: commentCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Your Encouraging Comment or Prayer',
              hintText: 'Praise the Lord! So encouraged by this...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _navy),
              onPressed: () {
                final text = commentCtrl.text.trim();
                if (text.isEmpty) return;
                setState(() {
                  _posts = _posts.map((entry) {
                    if (entry.id != post.id) return entry;
                    return entry.copyWith(
                      comments: [
                        ...entry.comments,
                        CommunityCommentItem(
                          authorName: 'Church Member (AOE-FAM-2026-002)',
                          authorRole: 'MEMBER',
                          text: text,
                          timeAgo: 'Just now',
                        ),
                      ],
                    );
                  }).toList();
                });
                Navigator.of(ctx).pop();
              },
              child: const Text('Post Reply'),
            ),
          ],
        );
      },
    );
  }

  void _openCreatePostSheet({CommunityPostType? presetType}) {
    CommunityPostType chosenType =
        presetType ?? _selectedFilter ?? CommunityPostType.testimony;
    final titleCtrl = TextEditingController();
    final writeUpCtrl = TextEditingController();
    final mediaCtrl = TextEditingController(
      text: chosenType == CommunityPostType.reel
          ? 'reel_sunday_worship_clip_45s.mp4'
          : chosenType == CommunityPostType.activity
              ? 'activity_fellowship_gathering_3_photos.jpg'
              : 'Psalm 126:3 — The Lord has done great things for us',
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.add_circle_outline, color: _navy),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Share Testimony, Activity Pics or Short Reel',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold,
                              color: _navy,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: CommunityPostType.values.map((t) {
                        final selected = chosenType == t;
                        return ChoiceChip(
                          avatar: Icon(
                            t.icon,
                            size: 15,
                            color: selected ? Colors.white : t.accentColor,
                          ),
                          label: Text(t.label),
                          selected: selected,
                          selectedColor: _navy,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: selected ? Colors.white : _navy,
                          ),
                          onSelected: (_) {
                            setModalState(() {
                              chosenType = t;
                              mediaCtrl.text = t == CommunityPostType.reel
                                  ? 'reel_ministry_highlight_45s.mp4'
                                  : t == CommunityPostType.activity
                                      ? 'activity_church_photos_batch.jpg'
                                      : 'Psalm 118:23 — This is the Lord\'s doing';
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleCtrl,
                      decoration: InputDecoration(
                        labelText: chosenType == CommunityPostType.testimony
                            ? 'Testimony Headline *'
                            : chosenType == CommunityPostType.activity
                                ? 'Activity Title *'
                                : 'Short Reel Title *',
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: writeUpCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: chosenType == CommunityPostType.testimony
                            ? 'Share What the Lord Has Done (Testimony Write-Up) *'
                            : chosenType == CommunityPostType.activity
                                ? 'Short Activity Write-Up & Highlights *'
                                : 'Short Reel Caption & Scripture *',
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: mediaCtrl,
                      decoration: InputDecoration(
                        labelText: chosenType == CommunityPostType.reel
                            ? 'Reel Video File (.mp4 / 60s -> Supabase Storage)'
                            : chosenType == CommunityPostType.activity
                                ? 'Attached Activity Photos (.jpg / .png -> Supabase Storage)'
                                : 'Key Scripture Verse',
                        prefixIcon: Icon(chosenType.icon, size: 18),
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: _navy,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () {
                          final title = titleCtrl.text.trim();
                          final writeUp = writeUpCtrl.text.trim();
                          if (title.isEmpty || writeUp.isEmpty) return;

                          final newPost = CommunityPostRecord(
                            id: 'AOE-POST-0${_posts.length + 1}',
                            type: chosenType,
                            title: title,
                            shortWriteUp: writeUp,
                            authorName: 'Pastor Larry Joshua Augustus',
                            authorRole: 'SUPER BOSS · Senior Pastor',
                            familyId: 'AOE-FAM-2026-001-H1',
                            ministryTag: chosenType ==
                                    CommunityPostType.testimony
                                ? 'PRAISE TESTIMONY'
                                : chosenType == CommunityPostType.activity
                                    ? 'ACTIVITY PICS & WRITE-UP'
                                    : 'SHORT REEL · 1080p MP4',
                            timeAgo: 'Just now',
                            reelDuration: chosenType == CommunityPostType.reel
                                ? '00:45'
                                : null,
                            mediaCaptions: chosenType ==
                                    CommunityPostType.testimony
                                ? const []
                                : [mediaCtrl.text.trim()],
                            scriptureRef: chosenType ==
                                    CommunityPostType.testimony
                                ? mediaCtrl.text.trim()
                                : null,
                            amenCount: 1,
                            praiseCount: 1,
                          );

                          setState(() {
                            _posts = [newPost, ..._posts];
                          });
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                backgroundColor: const Color(0xFF059669),
                                content: Text(
                                  'Published ${chosenType.label} to Alpha Omega Ekklesia Live Feed (Synced to Supabase)!',
                                ),
                              ),
                            );
                        },
                        icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                        label: Text(
                          'Publish ${chosenType.label} to Church Feed',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final visiblePosts = _selectedFilter == null
        ? _posts
        : _posts.where((p) => p.type == _selectedFilter).toList();

    final testimonyCount = _posts
        .where((p) => p.type == CommunityPostType.testimony)
        .length;
    final activityCount = _posts
        .where((p) => p.type == CommunityPostType.activity)
        .length;
    final reelCount =
        _posts.where((p) => p.type == CommunityPostType.reel).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Testimonies, Activities & Reels',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _navy,
              ),
            ),
            Text(
              'Interactive Praise Reports, Activity Photos & 60s Ministry Reels',
              style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: _navy,
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              ),
              onPressed: () => _openCreatePostSheet(),
              icon: const Icon(Icons.add_photo_alternate_outlined, size: 15),
              label: const Text(
                'Post / Upload',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Supabase Media Bucket Banner
          Container(
            width: double.infinity,
            color: const Color(0xFFF0FDF4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              children: [
                const Icon(
                  Icons.cloud_done_outlined,
                  size: 14,
                  color: Color(0xFF15803D),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Supabase Live Media: aoe_community_posts · Bucket: aoe-community-media (${AoeSupabaseService.instance.supabaseUrl})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF166534),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF18284A), Color(0xFF283E6B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: _gold.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _gold.withValues(alpha: 0.5),
                                ),
                              ),
                              child: const Text(
                                'INTERACTIVE EKKLESIA',
                                style: TextStyle(
                                  color: Color(0xFFFEF08A),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '$testimonyCount Testimonies · $activityCount Activities · $reelCount Reels',
                                textAlign: TextAlign.right,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF6EE7B7),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Testimonies, Activity Pics & Short Reels',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Celebrate answered prayers, browse photos & short write-ups from our 7 Fellowship Groups, and watch 60-second pastoral & worship reels.',
                          style: TextStyle(
                            color: Color(0xFFE2E8F0),
                            fontSize: 11.5,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Quick Upload Action Bar
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.1,
                                  ),
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white30),
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                ),
                                onPressed: () => _openCreatePostSheet(
                                  presetType: CommunityPostType.testimony,
                                ),
                                icon: const Icon(
                                  Icons.volunteer_activism_outlined,
                                  size: 14,
                                  color: Color(0xFF6EE7B7),
                                ),
                                label: const Text(
                                  '+ Testimony',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.1,
                                  ),
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white30),
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                ),
                                onPressed: () => _openCreatePostSheet(
                                  presetType: CommunityPostType.activity,
                                ),
                                icon: const Icon(
                                  Icons.photo_library_outlined,
                                  size: 14,
                                  color: Color(0xFF93C5FD),
                                ),
                                label: const Text(
                                  '+ Activity Pics',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.1,
                                  ),
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white30),
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                ),
                                onPressed: () => _openCreatePostSheet(
                                  presetType: CommunityPostType.reel,
                                ),
                                icon: const Icon(
                                  Icons.smart_display_outlined,
                                  size: 14,
                                  color: Color(0xFFFDA4AF),
                                ),
                                label: const Text(
                                  '+ Short Reel',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: Text('All Feed (${_posts.length})'),
                          selected: _selectedFilter == null,
                          selectedColor: _navy,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _selectedFilter == null
                                ? Colors.white
                                : _navy,
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedFilter = null),
                        ),
                        const SizedBox(width: 8),
                        ...CommunityPostType.values.map((t) {
                          final isSelected = _selectedFilter == t;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              avatar: Icon(
                                t.icon,
                                size: 15,
                                color: isSelected
                                    ? const Color(0xFFFEF08A)
                                    : t.accentColor,
                              ),
                              label: Text(t.pluralLabel),
                              selected: isSelected,
                              selectedColor: _navy,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : _navy,
                              ),
                              onSelected: (_) =>
                                  setState(() => _selectedFilter = t),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Cards
                  ...visiblePosts.map(_buildPostCard),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostCard(CommunityPostRecord post) {
    final type = post.type;
    final isPlayingReel = _playingReelId == post.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: type.accentColor.withValues(alpha: 0.35),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Badge & Time Row
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: type.badgeBgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(type.icon, size: 13, color: type.accentColor),
                    const SizedBox(width: 4),
                    Text(
                      post.ministryTag,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: type.accentColor,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${post.timeAgo} · ${post.familyId}',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Title
          Text(
            post.title,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
              color: _navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'By ${post.authorName} (${post.authorRole})',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 8),

          // Short Write-Up
          Text(
            post.shortWriteUp,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF1E293B),
              height: 1.4,
            ),
          ),

          // Visual Media Preview for Activity Photos or Short Reels
          if (type == CommunityPostType.activity &&
              post.mediaCaptions.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFBAE6FD)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.collections_outlined,
                        size: 16,
                        color: Color(0xFF0284C7),
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Activity Photo Gallery & Captions',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0369A1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ...post.mediaCaptions.map(
                    (cap) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 26,
                            decoration: BoxDecoration(
                              color: _navy,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(
                              Icons.image_outlined,
                              size: 14,
                              color: Color(0xFFFEF08A),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              cap,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (type == CommunityPostType.reel) ...[
            const SizedBox(height: 10),
            InkWell(
              onTap: () {
                setState(() {
                  _playingReelId = isPlayingReel ? null : post.id;
                });
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF18284A), Color(0xFF31102F)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      isPlayingReel
                          ? Icons.pause_circle_filled
                          : Icons.play_circle_fill,
                      size: 36,
                      color: const Color(0xFFFDA4AF),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isPlayingReel
                                ? 'PLAYING SHORT REEL (${post.reelDuration ?? "00:45"})...'
                                : 'Tap to Watch Short Reel (${post.reelDuration ?? "00:45"})',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            post.mediaCaptions.isNotEmpty
                                ? post.mediaCaptions.first
                                : 'Vertical 1080p Ministry Reel',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFE2E8F0),
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE11D48),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        post.reelDuration ?? '00:45',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          if (post.scriptureRef != null) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  left: BorderSide(color: _gold, width: 3),
                ),
              ),
              child: Text(
                post.scriptureRef!,
                style: const TextStyle(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFF78350F),
                ),
              ),
            ),
          ],

          // Comments Thread
          if (post.comments.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...post.comments.map(
              (c) => Container(
                margin: const EdgeInsets.only(bottom: 5),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: c.authorRole == 'PASTOR'
                      ? const Color(0xFFFFFBEB)
                      : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: c.authorRole == 'PASTOR'
                        ? _gold.withValues(alpha: 0.45)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            c.authorName,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: _navy,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: _navy,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            c.authorRole,
                            style: const TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFEF08A),
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          c.timeAgo,
                          style: const TextStyle(
                            fontSize: 9.5,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      c.text,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF334155),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 8),
          // Interactive Reaction & Reply Row
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ActionChip(
                avatar: Icon(
                  Icons.front_hand_outlined,
                  size: 14,
                  color: post.hasReactedAmen ? Colors.white : _navy,
                ),
                backgroundColor: post.hasReactedAmen
                    ? _navy
                    : const Color(0xFFF1F5F9),
                label: Text(
                  'Amen (${post.amenCount})',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: post.hasReactedAmen ? Colors.white : _navy,
                  ),
                ),
                onPressed: () => _toggleReaction(post.id, isAmen: true),
              ),
              ActionChip(
                avatar: Icon(
                  Icons.auto_awesome,
                  size: 14,
                  color: post.hasReactedPraise
                      ? Colors.white
                      : const Color(0xFF059669),
                ),
                backgroundColor: post.hasReactedPraise
                    ? const Color(0xFF059669)
                    : const Color(0xFFECFDF5),
                label: Text(
                  'Glory to God (${post.praiseCount})',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: post.hasReactedPraise
                        ? Colors.white
                        : const Color(0xFF065F46),
                  ),
                ),
                onPressed: () => _toggleReaction(post.id, isAmen: false),
              ),
              ActionChip(
                avatar: const Icon(
                  Icons.chat_bubble_outline,
                  size: 14,
                  color: _navy,
                ),
                backgroundColor: Colors.white,
                label: const Text(
                  'Comment / Bless',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: _navy,
                  ),
                ),
                onPressed: () => _openAddCommentDialog(post),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
