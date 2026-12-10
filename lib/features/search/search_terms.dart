import 'search_text.dart';

/// Equivalent spellings of common Hajj and Umrah terms in Somali, English
/// and Arabic, so that Tawaf, Dawaaf and طواف find the same content.
///
/// These are search aids only (names of rites, places and topics). They
/// add no religious wording: results always come from the bundled
/// content.
abstract final class SearchTerms {
  static const List<List<String>> groups = [
    ['tawaf', 'dawaf', 'circumambulation', 'طواف'],
    ['sai', 'saci', 'saaci', 'sacyi', 'سعي'],
    ['ihram', 'ixram', 'إحرام'],
    ['umrah', 'umra', 'cumro', 'cumrad', 'cumrada', 'عمرة'],
    ['hajj', 'haj', 'xaj', 'xajka', 'pilgrimage', 'حج'],
    ['tamattu', 'tamatuc', 'tamattuc', 'تمتع'],
    ['qiran', 'qiraan', 'قران'],
    ['ifrad', 'ifraad', 'إفراد'],
    ['arafah', 'arafat', 'carafo', 'carafa', 'carafaad', 'عرفة', 'عرفات'],
    ['muzdalifah', 'muzdalifa', 'muzdalifo', 'مزدلفة'],
    ['mina', 'minaa', 'منى'],
    ['jamarat', 'jamra', 'jamrah', 'rajm', 'rami', 'ramy', 'جمرات', 'رمي'],
    ['halq', 'taqsir', 'shaving', 'trimming', 'xiir', 'حلق', 'تقصير'],
    ['hady', 'hadi', 'hadyi', 'sacrifice', 'qalasho', 'هدي', 'ذبح'],
    ['miqat', 'miqaat', 'miqaad', 'ميقات'],
    ['talbiyah', 'talbiya', 'talbiyo', 'تلبية'],
    ['zamzam', 'samsam', 'زمزم'],
    ['dua', 'duca', 'duco', 'ducada', 'ducooyin', 'supplication', 'دعاء'],
    ['dhikr', 'adhkar', 'zikr', 'dikri', 'adkaar', 'ذكر', 'أذكار'],
    ['fidya', 'fidyah', 'fidyo', 'فدية'],
    ['menstruation', 'period', 'xayd', 'caado', 'haid', 'حيض'],
    ['farewell', 'wada', 'wadac', 'macsalaameyn', 'وداع'],
    ['quran', 'quraan', 'qoraan', 'verse', 'ayah', 'aayad', 'قرآن', 'آية'],
    ['hadith', 'xadiis', 'axaadiis', 'حديث'],
    ['ruling', 'xukun', 'axkaam', 'حكم', 'أحكام'],
    ['women', 'woman', 'haween', 'dumar', 'نساء', 'المرأة'],
    ['men', 'rag', 'رجال'],
    ['mistake', 'mistakes', 'khalad', 'qalad', 'error', 'خطأ', 'أخطاء'],
    ['wudu', 'weeso', 'ablution', 'وضوء'],
    ['makkah', 'mecca', 'maka', 'makka', 'مكة'],
    ['kaaba', 'kabah', 'kacbada', 'kacba', 'كعبة'],
    ['safa', 'صفا'],
    ['marwah', 'marwa', 'مروة'],
    ['tashriq', 'tashreeq', 'تشريق'],
    ['eid', 'ciid', 'عيد'],
  ];

  static final List<Set<String>> _normalized = [
    for (final List<String> g in groups)
      {for (final String t in g) SearchText.normalize(t)},
  ];

  /// Other spellings of [token] (normalized). A token of four or more
  /// letters also matches the start of a term (dawa → dawaf).
  static Set<String> equivalents(String token) {
    final Set<String> out = {};
    for (final Set<String> g in _normalized) {
      final bool hit =
          g.contains(token) ||
          (token.length >= 4 && g.any((t) => t.startsWith(token)));
      if (hit) out.addAll(g);
    }
    out.remove(token);
    return out;
  }
}
