import 'package:flutter/material.dart';

class _WorshipSongItem {
  final String id;
  final String title;
  final String author;
  final int baseRootIndex; // 0 = C, 2 = D, 7 = G
  final String tempo;
  final String category;
  final List<int> progressionIntervals; // Semitone intervals relative to root
  final String lyricPreviewTemplate;

  const _WorshipSongItem({
    required this.id,
    required this.title,
    required this.author,
    required this.baseRootIndex,
    required this.tempo,
    required this.category,
    required this.progressionIntervals,
    required this.lyricPreviewTemplate,
  });
}

class AoeWorshipScreen extends StatefulWidget {
  const AoeWorshipScreen({super.key});

  @override
  State<AoeWorshipScreen> createState() => _AoeWorshipScreenState();
}

class _AoeWorshipScreenState extends State<AoeWorshipScreen> {
  static const Color _navy = Color(0xFF18284A);
  static const Color _gold = Color(0xFFBA9A45);

  static const List<String> _chromaticNotes = [
    'C',
    'C#',
    'D',
    'Eb',
    'E',
    'F',
    'F#',
    'G',
    'Ab',
    'A',
    'Bb',
    'B',
  ];

  // Semitone offset per song ID (GitHub Issue #5 · AOE-BETA-005)
  final Map<String, int> _semitoneOffsets = {
    's1': 0,
    's2': 0,
    's3': 0,
    's4': 0,
    's5': 0,
  };

  static const List<_WorshipSongItem> _songs = [
    _WorshipSongItem(
      id: 's1',
      title: 'Great Is Thy Faithfulness',
      author: 'Thomas Chisholm & William Runyan',
      baseRootIndex: 2, // D Major
      tempo: '72 BPM · Slow Reverence',
      category: 'Classic Anglo-Indian Hymn',
      progressionIntervals: [0, 5, 7, 0], // I - IV - V - I
      lyricPreviewTemplate:
          '[{0}] Great is Thy [{1}] faithfulness, [{2}] O God my [{3}] Father',
    ),
    _WorshipSongItem(
      id: 's2',
      title: 'Alpha and Omega',
      author: 'Israel Houghton',
      baseRootIndex: 0, // C Major
      tempo: '68 BPM · Worship Praise',
      category: 'Contemporary Adoration',
      progressionIntervals: [0, 5, 9, 7], // I - IV - vi - V
      lyricPreviewTemplate:
          '[{0}] You are Alpha [{1}] and Omega, we [{2}]m worship [{3}] You our Lord',
    ),
    _WorshipSongItem(
      id: 's3',
      title: 'How Great Thou Art',
      author: 'Stuart K. Hine',
      baseRootIndex: 7, // G Major
      tempo: '76 BPM · Majestic',
      category: 'Celebration & Communion',
      progressionIntervals: [0, 5, 0, 7], // I - IV - I - V
      lyricPreviewTemplate:
          '[{0}] Then sings my [{1}] soul, my [{2}] Saviour God to [{3}] Thee',
    ),
    _WorshipSongItem(
      id: 's4',
      title: 'In Christ Alone',
      author: 'Keith Getty & Stuart Townend',
      baseRootIndex: 2, // D Major
      tempo: '74 BPM · Anthem',
      category: 'Sunday Anthem',
      progressionIntervals: [5, 0, 7, 2], // IV - I - V - ii
      lyricPreviewTemplate:
          'In [{0}] Christ a-[{1}]lone my [{2}] hope is [{3}]m found',
    ),
    _WorshipSongItem(
      id: 's5',
      title: 'Blessed Assurance',
      author: 'Fanny Crosby & Phoebe Knapp',
      baseRootIndex: 2, // D Major
      tempo: '108 BPM · Upbeat Praise',
      category: 'Hymn of Assurance',
      progressionIntervals: [0, 5, 0, 7], // I - IV - I - V
      lyricPreviewTemplate:
          '[{0}] Blessed as-[{1}]surance, [{2}] Jesus is [{3}] mine!',
    ),
  ];

  String _noteAt(int baseIndex, int offset) {
    final idx = (baseIndex + offset) % 12;
    return _chromaticNotes[idx < 0 ? idx + 12 : idx];
  }

  String _formattedChordsLine(_WorshipSongItem song, int offset) {
    var line = song.lyricPreviewTemplate;
    for (var i = 0; i < song.progressionIntervals.length; i++) {
      final chordRoot = _noteAt(
        song.baseRootIndex + song.progressionIntervals[i],
        offset,
      );
      line = line.replaceAll('{$i}', chordRoot);
    }
    return line;
  }

  void _transposeSong(String songId, int delta) {
    setState(() {
      final current = _semitoneOffsets[songId] ?? 0;
      final next = (current + delta).clamp(-6, 6);
      _semitoneOffsets[songId] = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Hymns & Worship Setlists',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF18284A), Color(0xFF233761)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Icon(Icons.library_music, color: _gold, size: 32),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'This Sunday Setlist · Chord Transpose Ready',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15.5,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Tap -1 / +1 on any hymn to transpose live chord keys for Choir & Youth guitarists (Issue #5)',
                        style: TextStyle(
                          color: Color(0xFFFEF08A),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Hymnal & Transposable Chord Library',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 10),
          ..._songs.map((song) {
            final offset = _semitoneOffsets[song.id] ?? 0;
            final currentKey = '${_noteAt(song.baseRootIndex, offset)} Major';
            final offsetLabel = offset == 0
                ? ''
                : offset > 0
                    ? ' (+$offset)'
                    : ' ($offset)';

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: offset != 0
                      ? _gold.withValues(alpha: 0.65)
                      : const Color(0xFFE2E8F0),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.music_note,
                            color: _navy,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                song.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                  color: _navy,
                                ),
                              ),
                              Text(
                                '${song.author} • ${song.category}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Live Transposed Chord & Lyric Line
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        _formattedChordsLine(song, offset),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Key Badge + -1 / +1 Transpose Toggle Controls (GitHub Issue #5)
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF08A).withValues(
                              alpha: 0.45,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$currentKey$offsetLabel',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF854D0E),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            song.tempo,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => _transposeSong(song.id, -1),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFFCBD5E1),
                              ),
                            ),
                            child: const Text(
                              '-1 Key',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: _navy,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: () => _transposeSong(song.id, 1),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _navy,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              '+1 Key',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFFEF08A),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
