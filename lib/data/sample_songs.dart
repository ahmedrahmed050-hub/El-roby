import '../models/playlist.dart';
import '../models/song.dart';

/// مقاطع تجريبية تُعرض تلقائياً عندما لا يكون Firebase مفعلاً أو عند عدم وجود
/// أغاني بعد في Firestore.
///
/// روابط الصوت من SoundHelix (مجانية للاختبار). عند ربط مشروع Firebase الحقيقي
/// (`music-9c115`) وإضافة مستندات داخل مجموعة `songs` ستُعرض أغاني السحابة تلقائياً.
final List<Song> demoSongs = [
  const Song(
    id: 'demo_1',
    title: 'نسيم المساء',
    artist: 'فرقة النيل',
    album: 'ليالي القاهرة',
    genre: 'موسيقى هادئة',
    audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
    durationSeconds: 372,
    source: SongSource.demo,
  ),
  const Song(
    id: 'demo_2',
    title: 'نغم الشرق',
    artist: 'أوركسترا الفجر',
    album: 'أصداء عربية',
    genre: 'موسيقى شرقية',
    audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
    durationSeconds: 425,
    source: SongSource.demo,
  ),
  const Song(
    id: 'demo_3',
    title: 'رحلة في السكون',
    artist: 'ياسر المنصور',
    album: 'تأملات',
    genre: 'موسيقى كلاسيكية',
    audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
    durationSeconds: 344,
    source: SongSource.demo,
  ),
  const Song(
    id: 'demo_4',
    title: 'إيقاع المدينة',
    artist: 'كريم حسن',
    album: 'أضواء الليل',
    genre: 'موسيقى حديثة',
    audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
    durationSeconds: 302,
    source: SongSource.demo,
  ),
  const Song(
    id: 'demo_5',
    title: 'شروق جديد',
    artist: 'فرقة النيل',
    album: 'بدايات',
    genre: 'موسيقى هادئة',
    audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3',
    durationSeconds: 326,
    source: SongSource.demo,
  ),
  const Song(
    id: 'demo_6',
    title: 'ذاكرة البحر',
    artist: 'ليلى سالم',
    album: 'أمواج الإسكندرية',
    genre: 'موسيقى شرقية',
    audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-9.mp3',
    durationSeconds: 388,
    source: SongSource.demo,
  ),
];

final List<Playlist> demoPlaylists = [
  Playlist(
    id: 'demo_pl_relax',
    name: 'استرخاء وهدوء',
    description: 'مقطوعات هادئة للاستماع المسائي والتركيز',
    songIds: const ['demo_1', 'demo_3', 'demo_5'],
    createdAt: DateTime(2026, 1, 1),
  ),
  Playlist(
    id: 'demo_pl_favorites',
    name: 'مختارات شرقية',
    description: 'أجمل الأنغام الشرقية والحديثة',
    songIds: const ['demo_2', 'demo_4', 'demo_6'],
    createdAt: DateTime(2026, 1, 2),
  ),
];
