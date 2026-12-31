import 'package:flutter_test/flutter_test.dart';
import 'package:opensubtitles_hasher/opensubtitles_hasher.dart';

void main() {
  group('VideoFileNameParser', () {
    test('extracts a movie title and year from a scene filename', () {
      final parsed = OpenSubtitlesHasher.parseFileName(
        'The.Matrix.1999.1080p.BluRay.x264-GRP.mkv',
      );

      expect(parsed.title, 'The Matrix');
      expect(parsed.year, 1999);
      expect(parsed.isEpisode, isFalse);
    });

    test('extracts a series title and SxxExx from a scene filename', () {
      final parsed = VideoFileNameParser.parse(
        'Breaking.Bad.S01E01.Pilot.1080p.WEBRip.x264.mkv',
      );

      expect(parsed.title, 'Breaking Bad');
      expect(parsed.season, 1);
      expect(parsed.episode, 1);
      expect(parsed.isEpisode, isTrue);
    });

    test('supports 1x05 episode numbering', () {
      final parsed = VideoFileNameParser.parse(
        'Show.Name.1x05.720p.WEBRip.mkv',
      );

      expect(parsed.title, 'Show Name');
      expect(parsed.season, 1);
      expect(parsed.episode, 5);
    });

    test('returns a searchTitle on PickedMovie', () {
      const picked = PickedMovie(
        path: '/movies/Inception.2010.1080p.mkv',
        name: 'Inception.2010.1080p.mkv',
      );

      expect(picked.searchTitle, 'Inception');
      expect(picked.parsedName.year, 2010);
    });

    // name → title, year, season, episode
    const releases = <String, (String, int?, int?, int?)>{
      'The Matrix (1999).mkv': ('The Matrix', 1999, null, null),
      'The Matrix [1999] [1080p].mkv': ('The Matrix', 1999, null, null),
      '2001.A.Space.Odyssey.1968.mkv': (
        '2001 A Space Odyssey',
        1968,
        null,
        null,
      ),
      '1917.2019.1080p.mkv': ('1917', 2019, null, null),
      '1917.mkv': ('1917', null, null, null),
      '2012.2009.720p.BluRay.mkv': ('2012', 2009, null, null),
      'Blade.Runner.2049.2017.1080p.mkv': (
        'Blade Runner 2049',
        2017,
        null,
        null,
      ),
      'Blade.Runner.2049.mkv': ('Blade Runner 2049', null, null, null),
      'Charlottes Web.mkv': ('Charlottes Web', null, null, null),
      'Charlottes.Web.2006.mkv': ('Charlottes Web', 2006, null, null),
      'Charlottes.Web.1080p.WEB-DL.mkv': ('Charlottes Web', null, null, null),
      'The.Cut.2014.mkv': ('The Cut', 2014, null, null),
      'Aliens.Directors.Cut.1080p.mkv': ('Aliens', null, null, null),
      'Movie.Extended.1080p.mkv': ('Movie', null, null, null),
      'Dune.Part.Two.2024.2160p.WEB-DL.DDP5.1.Atmos.DV.HDR.H.265-FLUX.mkv': (
        'Dune Part Two',
        2024,
        null,
        null,
      ),
      'Spider-Man.No.Way.Home.2021.1080p.BluRay.x264.mkv': (
        'Spider Man No Way Home',
        2021,
        null,
        null,
      ),
      'Show.S01.E02.mkv': ('Show', null, 1, 2),
      'The.Office.US.S02E01E02.mkv': ('The Office US', null, 2, 1),
      'Some Show Season 1 Episode 3.mp4': ('Some Show', null, 1, 3),
      'Doctor.Who.2005.S01E01.720p.mkv': ('Doctor Who', 2005, 1, 1),
      '1923.S01E01.mkv': ('1923', null, 1, 1),
      '[SubsPlease] Frieren - S01E01 (1080p) [ABCD1234].mkv': (
        'Frieren',
        null,
        1,
        1,
      ),
    };

    for (final entry in releases.entries) {
      test('parses ${entry.key}', () {
        final parsed = VideoFileNameParser.parse(entry.key);
        expect((
          parsed.title,
          parsed.year,
          parsed.season,
          parsed.episode,
        ), entry.value);
      });
    }

    test('ignores content URIs without a display name', () {
      final parsed = VideoFileNameParser.parse('content://media/external/1');
      expect(parsed.hasTitle, isFalse);
    });
  });
}
