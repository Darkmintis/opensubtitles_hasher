import 'models/parsed_video_name.dart';

/// Extracts a search title, year, and SxxExx info from a video filename.
///
/// Typical scene/release names:
/// - `The.Matrix.1999.1080p.BluRay.x264-GRP.mkv` → The Matrix, 1999
/// - `Breaking.Bad.S01E01.Pilot.1080p.mkv` → Breaking Bad, S01E01
class VideoFileNameParser {
  VideoFileNameParser._();

  static final _extensionPattern = RegExp(
    r'\.(mkv|mp4|avi|mov|wmv|webm|m4v|ts|flv|m2ts|mts|mpg|mpeg|3gp|vob|ogv)$',
    caseSensitive: false,
  );
  static final _episodePatterns = [
    // S01E02, S01.E02, S01 E02 and multi-episode S01E01E02.
    r'(?:^|[\s._\-])s(\d{1,2})[\s._\-]?e(\d{1,3})(?:-?e\d{1,3})*(?=[\s._\-]|$)',
    // 1x02
    r'(?:^|[\s._\-])(\d{1,2})x(\d{1,3})(?=[\s._\-]|$)',
    // Season 1 Episode 2
    r'(?:^|[\s._\-])season[\s._\-]*(\d{1,2})[\s._\-]*episode[\s._\-]*(\d{1,3})(?=[\s._\-]|$)',
  ].map((p) => RegExp(p, caseSensitive: false)).toList();
  static final _yearPattern = RegExp(
    r'(?<![A-Za-z0-9])(?:19|20)\d{2}(?![A-Za-z0-9])',
  );
  static final _bracketedYearPattern = RegExp(
    r'[\[\(\{]\s*((?:19|20)\d{2})\s*[\]\)\}]',
  );
  static final _bracketPattern = RegExp(r'\[.*?\]|\(.*?\)|\{.*?\}');
  static final _separatorPattern = RegExp(r'[\s._\-]+');
  static final _wordPattern = RegExp(r'[A-Za-z0-9]');

  /// Release tags written as several words, joined before tokenizing.
  static final _compounds =
      {
        'webdl': r'web[ ._\-]?dl',
        'bluray': r'blu[ ._\-]?ray',
        'h264': r'h[ .]?264',
        'h265': r'h[ .]?265',
        'directorscut': r'directors?[ ._\-]?cut',
        'extendedcut': r'extended[ ._\-]cut',
        'dualaudio': r'dual[ ._\-]audio',
      }.map(
        (tag, pattern) => MapEntry(
          tag,
          RegExp('(?<![a-z0-9])(?:$pattern)(?![a-z0-9])', caseSensitive: false),
        ),
      );

  /// Tags that never belong to a title: everything from the first one is cut.
  static const _releaseTags = {
    '1080p', '1080i', '720p', '576p', '480p', '2160p', '4k', 'uhd', 'hdr', //
    'hdr10', 'hdr10plus', 'dovi', 'bluray', 'bdrip', 'brrip', 'bdremux',
    'dvdrip', 'webrip', 'webdl', 'hdtv', 'hdrip', 'pdtv', 'remux', 'hdcam',
    'camrip', 'telesync', 'hdts', 'screener', 'x264', 'x265', 'h264', 'h265',
    'hevc', 'avc', 'av1', 'xvid', 'divx', 'aac', 'ac3', 'dts', 'truehd',
    'atmos', 'ddp', 'ddp5', 'dd5', '10bit', '8bit', 'repack', 'unrated',
    'readnfo', 'directorscut', 'extendedcut', 'dualaudio', 'amzn', 'dsnp',
    'atvp', 'hmax',
  };

  /// Words that also occur in titles (`The Cut`, `Charlotte's Web`): dropped
  /// only when they trail a title that was followed by a release tag.
  static const _trailingTags = {
    'proper', 'extended', 'internal', 'limited', 'multi', 'dvd', 'hybrid', //
    'imax', 'remastered', 'subbed', 'subs', 'nf', 'hulu', 'dv', 'cam', 'ts',
  };

  /// Parses [fileNameOrPath] into a [ParsedVideoName].
  static ParsedVideoName parse(String fileNameOrPath) {
    final original = fileNameOrPath.trim();
    if (original.isEmpty || original.startsWith('content:')) {
      return ParsedVideoName(title: '', originalName: original);
    }

    var working = original.replaceAll('\\', '/');
    final slash = working.lastIndexOf('/');
    if (slash >= 0 && slash < working.length - 1) {
      working = working.substring(slash + 1);
    }

    working = working.replaceAll(_extensionPattern, '');
    // Keep "(1999)" as a year before dropping other bracketed text.
    working = working.replaceAllMapped(
      _bracketedYearPattern,
      (m) => ' ${m.group(1)} ',
    );
    working = working.replaceAll(_bracketPattern, ' ');
    for (final entry in _compounds.entries) {
      working = working.replaceAll(entry.value, entry.key);
    }

    int? season;
    int? episode;
    for (final pattern in _episodePatterns) {
      final match = pattern.firstMatch(working);
      if (match == null) continue;
      season = int.parse(match.group(1)!);
      episode = int.parse(match.group(2)!);
      working = working.substring(0, match.start);
      break;
    }

    // The release year is the last year that has a title before it, so that
    // "1917.2019" and "2001.A.Space.Odyssey.1968" keep their numeric titles.
    int? year;
    final latest = DateTime.now().year + 1;
    final years = _yearPattern
        .allMatches(working)
        .where(
          (m) =>
              int.parse(m.group(0)!) <= latest &&
              _wordPattern.hasMatch(working.substring(0, m.start)),
        );
    if (years.isNotEmpty) {
      final match = years.last;
      year = int.parse(match.group(0)!);
      working = working.substring(0, match.start);
    }

    final tokens = [
      for (final token in working.split(_separatorPattern))
        if (_wordPattern.hasMatch(token)) token,
    ];
    while (tokens.isNotEmpty && _isReleaseTag(tokens.first)) {
      tokens.removeAt(0);
    }
    final cut = tokens.indexWhere(_isReleaseTag);
    if (cut > 0) {
      tokens.removeRange(cut, tokens.length);
      while (tokens.length > 1 &&
          _trailingTags.contains(tokens.last.toLowerCase())) {
        tokens.removeLast();
      }
    }

    return ParsedVideoName(
      title: tokens.join(' '),
      year: year,
      season: season,
      episode: episode,
      originalName: original,
    );
  }

  static bool _isReleaseTag(String token) =>
      // Upper case "WEB" is a source tag; "Web" is a word.
      token == 'WEB' || _releaseTags.contains(token.toLowerCase());
}
