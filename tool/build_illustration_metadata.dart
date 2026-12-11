// Builds assets/data/illustrations.json (Phase 09): one record per SVG
// drawn by tool/generate_illustrations.dart.
//
//   dart run tool/build_illustration_metadata.dart
//
// Run from the app root. Review data is never invented or reset here:
// the `review` block of a record already in the file is kept as it is,
// so approvals entered by the review board survive a rebuild. A record
// whose content changed is listed; its reviewer must then raise the
// revision, add a history entry and set the status back to draft
// (docs/ILLUSTRATION_DESIGN_GUIDELINES.md §7).
//
// Descriptions and legends are plain explanations of the drawings. They
// contain no Quran, hadith or dua wording; evidence is linked by ID only.
import 'dart:convert';
import 'dart:io';

const String _path = 'assets/data/illustrations.json';

Map<String, String> text(String so, String en, String ar) => {
  'so': so,
  'en': en,
  'ar': ar,
};

Map<String, Object?> _newReview() => {
  'status': 'draft',
  'revision': 1,
  'approvals': <Object?>[],
  'history': [
    {
      'revision': 1,
      'date': '2026-12-09',
      'by': 'editor:ai-draft',
      'change': 'Original vector illustration drafted for review (Phase 09). Not reviewed.',
    },
  ],
};

const Map<String, String> _source = {
  'kind': 'original_vector',
  'createdBy': 'editor:ai-draft',
  'generator': 'tool/generate_illustrations.dart',
  'license': 'Original artwork made for this project from simple shapes; no third-party, stock or AI-model images.',
  'rightsHolder': 'Hagaha Xajka iyo Cumrada project owner',
};

final List<Map<String, Object?>> _records = [];
int _order = 0;

void add(
  String id,
  String category,
  String asset,
  Map<String, String> desc,
  List<Map<String, Object?>> legend,
  List<String> stepIds,
  List<String> primaryFor, [
  List<String> evidenceIds = const [],
  List<String> mistakeIds = const [],
]) {
  final Map<String, String>? title = titles[id];
  if (title == null) throw StateError('no title for $id');
  _records.add({
    'id': id,
    'category': category,
    'title': title,
    'asset': 'assets/images/$asset',
    'order': ++_order,
    'stepIds': stepIds,
    'primaryFor': primaryFor,
    'description': desc,
    'legend': legend,
    'evidenceIds': evidenceIds,
    'mistakeIds': mistakeIds,
    'source': _source,
    'review': _newReview(),
  });
}

Map<String, Object?> m(int marker, Map<String, String> text) => {
  'marker': '$marker',
  'text': text,
};
Map<String, Object?> ok(Map<String, String> text) => {
  'kind': 'correct',
  'text': text,
};
Map<String, Object?> bad(Map<String, String> text) => {
  'kind': 'incorrect',
  'text': text,
};

const List<String> _types = ['tamattu', 'qiran', 'ifrad'];
List<String> all(String key) => [for (final String t in _types) '${t}_$key'];

void main() {
  _build();
  final File file = File(_path);
  final Map<String, Map<String, Object?>> old = {};
  if (file.existsSync()) {
    final Map<String, Object?> j =
        jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    for (final Object? r in j['records']! as List<Object?>) {
      final Map<String, Object?> rec = r! as Map<String, Object?>;
      old[rec['id']! as String] = rec;
    }
  }
  String body(Map<String, Object?> r) => jsonEncode({...r}..remove('review'));
  final List<String> changed = [];
  for (final Map<String, Object?> r in _records) {
    final Map<String, Object?>? before = old.remove(r['id']);
    if (before == null) continue;
    r['review'] = before['review'];
    if (body(before) != body(r)) changed.add(r['id']! as String);
  }
  // Topic pictures (category "topics") are added to the file directly,
  // not built here: keep them as they are so a rebuild never drops them.
  final List<Map<String, Object?>> kept = [
    for (final Map<String, Object?> r in old.values)
      if (r['category'] == 'topics') r,
  ];
  for (final Map<String, Object?> r in kept) {
    old.remove(r['id']);
  }
  file.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert({
      'schemaVersion': 1,
      'file': 'illustrations',
      'contentVersion': '0.2.0-dev',
      'records': [..._records, ...kept],
    })}\n',
  );
  stdout.writeln(
    '${_records.length + kept.length} illustration records written to '
    '$_path (${kept.length} topic pictures kept)',
  );
  for (final String id in changed) {
    stdout.writeln('CHANGED $id: update its review (revision, history, draft)');
  }
  for (final String id in old.keys) {
    stdout.writeln('REMOVED $id: it is no longer built');
  }
}

/// Shared legend texts.
final Map<String, Map<String, String>> legendText = {
  'blackStone': text(
    'Dhagaxa Madow iyo xariiqda laga bilaabo laguna dhammeeyo',
    'Black Stone and the start and finish line',
    'الْحَجَرُ الْأَسْوَدُ وَخَطُّ الْبِدَايَةِ وَالنِّهَايَةِ',
  ),
  'hijr': text(
    'Xijir Ismaaciil: dawaafku waa ka baxsan yahay',
    'Hijr Ismail: the tawaf goes outside it',
    'حِجْرُ إِسْمَاعِيلَ: يَكُونُ الطَّوَافُ مِنْ خَارِجِهِ',
  ),
  'yemeni': text(
    'Rukunka Yamaaniga',
    'Yemeni Corner',
    'الرُّكْنُ الْيَمَانِيُّ',
  ),
  'maqam': text('Maqaamka Ibraahim', 'Maqam Ibrahim', 'مَقَامُ إِبْرَاهِيمَ'),
  'seven': text(
    'Toddoba wareeg oo dhammaystiran',
    'Seven complete rounds',
    'سَبْعَةُ أَشْوَاطٍ كَامِلَةٍ',
  ),
  'safa': text('Safa', 'Safa', 'الصَّفَا'),
  'marwah': text('Marwa', 'Marwah', 'الْمَرْوَةُ'),
};

/// Short captions shown under thumbnails and as viewer titles.
final Map<String, Map<String, String>> titles = {
  'ill_tawaf_top_view': text(
    'Jaantuska dawaafka',
    'Tawaf diagram',
    'مُخَطَّطُ الطَّوَافِ',
  ),
  'ill_sai_passages': text(
    'Toddobada socod ee saciga',
    "The seven passages of sa'i",
    'أَشْوَاطُ السَّعْيِ السَّبْعَةُ',
  ),
  'ill_jamarat_day10': text(
    'Tuurista 10ka',
    'Stoning on the 10th',
    'رَمْيُ يَوْمِ الْعَاشِرِ',
  ),
  'ill_jamarat_tashreeq': text(
    'Tuurista maalmaha Tashriiqa',
    'Stoning on the days of Tashreeq',
    'رَمْيُ أَيَّامِ التَّشْرِيقِ',
  ),
  'ill_hajj_journey': text(
    'Socodka Xajka',
    'The Hajj journey',
    'مَسَارُ الْحَجِّ',
  ),
  'ill_miqat_map': text(
    'Shanta miiqaat',
    'The five miqats',
    'الْمَوَاقِيتُ الْخَمْسَةُ',
  ),
  'ill_umrah_preparation': text(
    'Diyaargarowga Cumrada',
    'Preparing for Umrah',
    'الِاسْتِعْدَادُ لِلْعُمْرَةِ',
  ),
  'ill_miqat_crossing': text(
    'Gaaridda miiqaatka',
    'Reaching the miqat',
    'بُلُوغُ الْمِيقَاتِ',
  ),
  'ill_ihram_men': text(
    'Ixraamka ragga',
    'Ihram for men',
    'إِحْرَامُ الرَّجُلِ',
  ),
  'ill_ihram_women': text(
    'Ixraamka haweenka',
    'Ihram for women',
    'إِحْرَامُ الْمَرْأَةِ',
  ),
  'ill_talbiyah': text('Talbiyada', 'Talbiyah', 'التَّلْبِيَةُ'),
  'ill_entering_masjid': text(
    'Gelitaanka masjidka',
    'Entering the mosque',
    'دُخُولُ الْمَسْجِدِ',
  ),
  'ill_tawaf_start': text(
    'Bilowga dawaafka',
    'Starting tawaf',
    'بِدَايَةُ الطَّوَافِ',
  ),
  'ill_tawaf_direction': text(
    'Jihada dawaafka',
    'Direction of tawaf',
    'اتِّجَاهُ الطَّوَافِ',
  ),
  'ill_black_stone_yemeni': text(
    'Dhagaxa Madow iyo Rukunka Yamaaniga',
    'Black Stone and Yemeni Corner',
    'الْحَجَرُ الْأَسْوَدُ وَالرُّكْنُ الْيَمَانِيُّ',
  ),
  'ill_idtiba_ramal': text(
    'Idtibaac iyo ramal',
    "Idtiba' and ramal",
    'الِاضْطِبَاعُ وَالرَّمَلُ',
  ),
  'ill_prayer_after_tawaf': text(
    'Salaadda dawaafka kadib',
    'Prayer after tawaf',
    'الصَّلَاةُ بَعْدَ الطَّوَافِ',
  ),
  'ill_zamzam': text('Cabidda Samsam', 'Drinking Zamzam', 'شُرْبُ زَمْزَمَ'),
  'ill_safa_marwah': text(
    'Safa iyo Marwa',
    'Safa and Marwah',
    'الصَّفَا وَالْمَرْوَةُ',
  ),
  'ill_green_markers': text(
    'Calaamadaha cagaaran',
    'The green markers',
    'الْعَلَمَانِ الْأَخْضَرَانِ',
  ),
  'ill_hair_men': text('Timaha ragga', 'Hair: men', 'شَعْرُ الرَّجُلِ'),
  'ill_hair_women': text(
    'Timaha haweenka',
    'Hair: women',
    'شَعْرُ الْمَرْأَةِ',
  ),
  'ill_umrah_complete': text(
    'Dhammaystirka Cumrada',
    'Umrah complete',
    'تَمَامُ الْعُمْرَةِ',
  ),
  'ill_hajj_preparation': text(
    'Diyaargarowga Xajka',
    'Preparing for Hajj',
    'الِاسْتِعْدَادُ لِلْحَجِّ',
  ),
  'ill_ihram_tamattu': text(
    'Ixraamka Tamattuca',
    "Ihram in Tamattu'",
    'الْإِحْرَامُ فِي التَّمَتُّعِ',
  ),
  'ill_ihram_qiran': text(
    'Ixraamka Qiraanka',
    'Ihram in Qiran',
    'الْإِحْرَامُ فِي الْقِرَانِ',
  ),
  'ill_ihram_ifrad': text(
    'Ixraamka Ifraadka',
    'Ihram in Ifrad',
    'الْإِحْرَامُ فِي الْإِفْرَادِ',
  ),
  'ill_makkah_stay': text(
    'Joogitaanka Makka',
    'Staying in Makkah',
    'الْإِقَامَةُ فِي مَكَّةَ',
  ),
  'ill_mina': text('Minaa', 'Mina', 'مِنًى'),
  'ill_arafah': text('Carafo', 'Arafah', 'عَرَفَةُ'),
  'ill_muzdalifah': text('Muzdalifa', 'Muzdalifah', 'مُزْدَلِفَةُ'),
  'ill_pebbles': text('Quruuruxda', 'Pebbles', 'الْحَصَى'),
  'ill_hady': text('Hadyiga', 'Hady', 'الْهَدْيُ'),
  'ill_farewell_tawaf': text(
    'Dawaafka macsalaamaynta',
    'Farewell tawaf',
    'طَوَافُ الْوَدَاعِ',
  ),
  'ill_cm_ihram_men': text(
    'Dharka ixraamka ragga: sax iyo khalad',
    'Ihram clothing for men: correct and incorrect',
    'لِبَاسُ إِحْرَامِ الرَّجُلِ: صَحِيحٌ وَخَطَأٌ',
  ),
  'ill_cm_tawaf_direction': text(
    'Jihada dawaafka: sax iyo khalad',
    'Tawaf direction: correct and incorrect',
    'اتِّجَاهُ الطَّوَافِ: صَحِيحٌ وَخَطَأٌ',
  ),
  'ill_cm_tawaf_route': text(
    'Xijirka: sax iyo khalad',
    'The Hijr: correct and incorrect',
    'الْحِجْرُ: صَحِيحٌ وَخَطَأٌ',
  ),
  'ill_cm_tawaf_count': text(
    'Tirinta dawaafka: sax iyo khalad',
    'Counting tawaf: correct and incorrect',
    'عَدُّ الطَّوَافِ: صَحِيحٌ وَخَطَأٌ',
  ),
  'ill_cm_sai_count': text(
    'Tirinta saciga: sax iyo khalad',
    "Counting sa'i: correct and incorrect",
    'عَدُّ السَّعْيِ: صَحِيحٌ وَخَطَأٌ',
  ),
  'ill_cm_jamarat': text(
    'Tuurista: sax iyo khalad',
    'Stoning: correct and incorrect',
    'الرَّمْيُ: صَحِيحٌ وَخَطَأٌ',
  ),
  'ill_cm_hair_women': text(
    'Timaha haweenka: sax iyo khalad',
    'Hair for women: correct and incorrect',
    'شَعْرُ الْمَرْأَةِ: صَحِيحٌ وَخَطَأٌ',
  ),
};

void _build() {
  // Steps per kind.
  final List<String> tawafSteps = [
    'umrah_tawaf',
    'tamattu_umrah_tawaf',
    'qiran_qudum',
    'ifrad_qudum',
    ...all('ifadah'),
  ];
  final List<String> arrivalTawaf = [
    'umrah_tawaf',
    'tamattu_umrah_tawaf',
    'qiran_qudum',
    'ifrad_qudum',
  ];
  final List<String> saiSteps = [
    'umrah_sai',
    'tamattu_umrah_sai',
    'qiran_sai_early',
    'ifrad_sai_early',
    'tamattu_sai_hajj',
    'qiran_sai_late',
    'ifrad_sai_late',
  ];
  final List<String> hairSteps = [
    'umrah_hair',
    'tamattu_umrah_hair',
    ...all('hair10'),
  ];
  final List<String> ihramSteps = [
    'umrah_ihram',
    'tamattu_ihram_umrah',
    'qiran_ihram',
    'ifrad_ihram',
    'tamattu_ihram_hajj',
  ];
  final List<String> miqatSteps = [
    'umrah_miqat',
    'tamattu_ihram_umrah',
    'qiran_ihram',
    'ifrad_ihram',
  ];
  final List<String> tashreeq = [
    ...all('mina11'),
    ...all('day12'),
    ...all('day13'),
  ];

  // ------------------------------------------------------------ diagrams
  add(
    'ill_tawaf_top_view',
    'diagram',
    'diagrams/tawaf_top_view.svg',
    text(
      'Jaantus dawaafka oo xagga sare laga eegay: Kacbada, Dhagaxa Madow, Xijir Ismaaciil, Rukunka Yamaaniga iyo Maqaamka Ibraahim. Fallaadhuhu waxay muujinayaan dawaafka oo ka soo horjeeda saacadda, Kacbaduna bidixda ka xigto, ka baxsan Xijirka.',
      'Top view of tawaf: the Kaaba, the Black Stone, Hijr Ismail, the Yemeni Corner and Maqam Ibrahim. The arrows show tawaf counter-clockwise with the Kaaba on the left, outside the Hijr.',
      'مخطط الطواف من أعلى: الكعبة والحجر الأسود وحِجر إسماعيل والركن اليماني ومقام إبراهيم. تُظهر الأسهم الطواف عكس عقارب الساعة والكعبة عن يسار الطائف ومن خارج الحِجر.',
    ),
    [
      m(1, legendText['blackStone']!),
      m(2, legendText['hijr']!),
      m(3, legendText['yemeni']!),
      m(4, legendText['maqam']!),
      m(5, legendText['seven']!),
    ],
    [...tawafSteps, ...all('farewell')],
    tawafSteps,
    ['q:22:29'],
  );
  add(
    'ill_sai_passages',
    'diagram',
    'diagrams/sai_passages.svg',
    text(
      'Jaantus saciga: Safa ilaa Marwa waa socod 1, ka soo noqoshada Marwa ilaa Safa waa socod 2. Toddobada socod waxay ku dhammaanayaan Marwa. Xariiqda cagaaran waa inta u dhexeysa calaamadaha cagaaran.',
      "Sa'i diagram: Safa to Marwah is passage 1, Marwah back to Safa is passage 2. The seven passages end at Marwah. The green band is the section between the green markers.",
      'مُخَطَّطُ السَّعْيِ: مِنَ الصَّفَا إِلَى الْمَرْوَةِ شَوْطٌ وَاحِدٌ، وَالرُّجُوعُ مِنَ الْمَرْوَةِ إِلَى الصَّفَا شَوْطٌ ثَانٍ، وَتَنْتَهِي الْأَشْوَاطُ السَّبْعَةُ عِنْدَ الْمَرْوَةِ. الشَّرِيطُ الْأَخْضَرُ هُوَ مَا بَيْنَ الْعَلَمَيْنِ الْأَخْضَرَيْنِ.',
    ),
    [
      m(
        1,
        text(
          'Socodka 1: Safa → Marwa (bilow)',
          'Passage 1: Safa → Marwah (start)',
          'الشَّوْطُ 1: الصَّفَا ← الْمَرْوَةُ (الْبِدَايَةُ)',
        ),
      ),
      m(
        2,
        text(
          'Socodka 2: Marwa → Safa',
          'Passage 2: Marwah → Safa',
          'الشَّوْطُ 2: الْمَرْوَةُ ← الصَّفَا',
        ),
      ),
      m(
        7,
        text(
          'Socodka 7: wuxuu ku dhammaanayaa Marwa',
          'Passage 7 ends at Marwah',
          'الشَّوْطُ 7 يَنْتَهِي عِنْدَ الْمَرْوَةِ',
        ),
      ),
    ],
    saiSteps,
    saiSteps,
    ['q:2:158', 'h:muslim:1218'],
    ['mis_umrah_sai_count'],
  );
  add(
    'ill_jamarat_day10',
    'diagram',
    'diagrams/jamarat_day10.svg',
    text(
      'Maalinta Nafaha (10ka): Jamaraadka Cuqba oo kaliya ayaa la tuuraa, toddoba quruurux.',
      'Day of Sacrifice (10th): only Jamrat al-Aqabah is stoned, with seven pebbles.',
      'يَوْمُ النَّحْرِ (الْعَاشِرُ): تُرْمَى جَمْرَةُ الْعَقَبَةِ وَحْدَهَا بِسَبْعِ حَصَيَاتٍ.',
    ),
    [
      m(1, text('Jamrada yar', 'Small jamrah', 'الْجَمْرَةُ الصُّغْرَى')),
      m(2, text('Jamrada dhexe', 'Middle jamrah', 'الْجَمْرَةُ الْوُسْطَى')),
      m(
        3,
        text(
          'Jamrada Cuqba: 7 quruurux',
          'Jamrat al-Aqabah: 7 pebbles',
          'جَمْرَةُ الْعَقَبَةِ: سَبْعُ حَصَيَاتٍ',
        ),
      ),
    ],
    all('aqabah'),
    all('aqabah'),
    ['h:muslim:1218'],
  );
  add(
    'ill_jamarat_tashreeq',
    'diagram',
    'diagrams/jamarat_tashreeq.svg',
    text(
      'Maalmaha Tashriiqa: saddexda jamaraad ayaa la tuuraa sidan u kala horreeya: yar, dhexe, Cuqba; mid kasta toddoba quruurux.',
      'Days of Tashreeq: the three jamarat are stoned in this order: small, middle, Aqabah; seven pebbles each.',
      'أَيَّامُ التَّشْرِيقِ: تُرْمَى الْجَمَرَاتُ الثَّلَاثُ بِهَذَا التَّرْتِيبِ: الصُّغْرَى ثُمَّ الْوُسْطَى ثُمَّ الْعَقَبَةُ، بِسَبْعِ حَصَيَاتٍ لِكُلِّ جَمْرَةٍ.',
    ),
    [
      m(
        1,
        text(
          'Jamrada yar (marka hore)',
          'Small jamrah (first)',
          'الْجَمْرَةُ الصُّغْرَى (أَوَّلًا)',
        ),
      ),
      m(2, text('Jamrada dhexe', 'Middle jamrah', 'الْجَمْرَةُ الْوُسْطَى')),
      m(
        3,
        text(
          'Jamrada Cuqba (ugu dambeysa)',
          'Jamrat al-Aqabah (last)',
          'جَمْرَةُ الْعَقَبَةِ (آخِرًا)',
        ),
      ),
    ],
    tashreeq,
    tashreeq,
    ['q:2:203'],
  );
  add(
    'ill_hajj_journey',
    'diagram',
    'diagrams/hajj_journey.svg',
    text(
      'Kala horreynta meelaha Xajka (jaantus, ma aha khariidad): Makka, Minaa, Carafo, Muzdalifa, dib ugu noqoshada Minaa, kadibna Makka.',
      'Order of places in Hajj (schematic, not a map): Makkah, Mina, Arafah, Muzdalifah, back to Mina, then Makkah.',
      'ترتيب أماكن الحج (مخطط وليس خريطة): مكة، ثم منى، ثم عرفة، ثم مزدلفة، ثم العودة إلى منى، ثم مكة.',
    ),
    [
      m(1, text('Makka', 'Makkah', 'مَكَّةُ')),
      m(2, text('Minaa', 'Mina', 'مِنًى')),
      m(3, text('Carafo', 'Arafah', 'عَرَفَةُ')),
      m(4, text('Muzdalifa', 'Muzdalifah', 'مُزْدَلِفَةُ')),
    ],
    [...all('prep'), ...all('arafah')],
    [],
    ['q:2:198'],
  );
  add(
    'ill_miqat_map',
    'diagram',
    'diagrams/miqat_map.svg',
    text(
      'Jihooyinka shanta miiqaat ee ku wareegsan Makka (jaantus, masaafada lama cabbirin).',
      'Directions of the five miqats around Makkah (schematic; distances not to scale).',
      'اتِّجَاهَاتُ الْمَوَاقِيتِ الْخَمْسَةِ حَوْلَ مَكَّةَ (مُخَطَّطٌ، وَالْمَسَافَاتُ لَيْسَتْ بِمِقْيَاسٍ).',
    ),
    [
      m(
        1,
        text(
          'Dul-Xulayfa (Madiina)',
          'Dhul-Hulayfah (Madinah)',
          'ذُو الْحُلَيْفَةِ (الْمَدِينَةُ)',
        ),
      ),
      m(
        2,
        text(
          'Al-Juxfa (Shaam, Masar, Maghrib)',
          'Al-Juhfah (Syria, Egypt, Maghreb)',
          'الْجُحْفَةُ (الشَّامُ وَمِصْرُ وَالْمَغْرِبُ)',
        ),
      ),
      m(
        3,
        text(
          'Dhaat Cirq (Ciraaq)',
          'Dhat Irq (Iraq)',
          'ذَاتُ عِرْقٍ (الْعِرَاقُ)',
        ),
      ),
      m(
        4,
        text(
          'Qarn al-Manaazil (Najd)',
          'Qarn al-Manazil (Najd)',
          'قَرْنُ الْمَنَازِلِ (نَجْدٌ)',
        ),
      ),
      m(
        5,
        text('Yalamlam (Yaman)', 'Yalamlam (Yemen)', 'يَلَمْلَمُ (الْيَمَنُ)'),
      ),
    ],
    miqatSteps,
    [],
    ['h:bukhari:1526'],
  );

  // ------------------------------------------------------------ umrah
  add(
    'ill_umrah_preparation',
    'umrah',
    'umrah/preparation.svg',
    text(
      'Diyaargarowga Cumrada: boorso safar, labada maro ee ixraamka (ragga), kabo cagta furan ka tagaya, iyo liis waxbarasho.',
      'Preparing for Umrah: travel bag, the two ihram cloths (men), sandals that leave the foot uncovered, and a learning checklist.',
      'الِاسْتِعْدَادُ لِلْعُمْرَةِ: حَقِيبَةُ السَّفَرِ، وَقِطْعَتَا الْإِحْرَامِ (لِلرِّجَالِ)، وَنَعْلَانِ يَكْشِفَانِ الْقَدَمَ، وَقَائِمَةٌ لِلتَّعَلُّمِ.',
    ),
    [
      m(1, text('Boorsada safarka', 'Travel bag', 'حَقِيبَةُ السَّفَرِ')),
      m(
        2,
        text(
          'Izaarka iyo ridaa’a (ragga)',
          'Izar and rida (men)',
          'الْإِزَارُ وَالرِّدَاءُ (لِلرِّجَالِ)',
        ),
      ),
      m(3, text('Kabo', 'Sandals', 'النَّعْلَانِ')),
      m(
        4,
        text(
          'Baro tallaabooyinka',
          'Learn the steps',
          'تَعَلُّمُ الْخُطُوَاتِ',
        ),
      ),
    ],
    ['umrah_prep'],
    ['umrah_prep'],
    ['h:tirmidhi:830', 'h:bukhari:1539'],
  );
  add(
    'ill_miqat_crossing',
    'umrah',
    'umrah/miqat_crossing.svg',
    text(
      'Diyaarad, baabuur ama markab: waa inaad ixraam ku jirtaa marka aad gaarto xariiqda miiqaatka.',
      'By air, road or sea: be in ihram when you reach the miqat line.',
      'بِالطَّائِرَةِ أَوِ السَّيَّارَةِ أَوِ السَّفِينَةِ: كُنْ مُحْرِمًا عِنْدَ بُلُوغِ خَطِّ الْمِيقَاتِ.',
    ),
    [
      m(
        1,
        text(
          'Xariiqda miiqaatka (dahabi)',
          'The miqat line (gold)',
          'خَطُّ الْمِيقَاتِ (ذَهَبِيٌّ)',
        ),
      ),
    ],
    miqatSteps,
    ['umrah_miqat'],
    ['h:bukhari:1526'],
    ['mis_umrah_plane_miqat'],
  );
  add(
    'ill_ihram_men',
    'men',
    'men/ihram_men.svg',
    text(
      'Nin ixraam ku jira: izaar iyo ridaa’, madaxa oo furan, iyo kabo.',
      'A man in ihram: izar and rida, head uncovered, sandals.',
      'رَجُلٌ مُحْرِمٌ: إِزَارٌ وَرِدَاءٌ، وَرَأْسٌ مَكْشُوفٌ، وَنَعْلَانِ.',
    ),
    [
      m(
        1,
        text(
          'Ridaa’: garbaha ayuu dabolaa',
          'Rida: covers the shoulders',
          'الرِّدَاءُ: يُغَطِّي الْكَتِفَيْنِ',
        ),
      ),
      m(2, text('Izaar', 'Izar', 'الْإِزَارُ')),
      m(3, text('Kabo', 'Sandals', 'النَّعْلَانِ')),
      m(4, text('Madax aan la dabolin', 'Head uncovered', 'رَأْسٌ مَكْشُوفٌ')),
    ],
    ihramSteps,
    ['umrah_ihram'],
    ['h:bukhari:1542'],
  );
  add(
    'ill_ihram_women',
    'women',
    'women/ihram_women.svg',
    text(
      'Haweeney ixraam ku jirta: dharkeeda caadiga ah ee asturan oo dabacsan iyo madax-xidhkeeda; wejiga iyo gacmaha way furan yihiin.',
      'A woman in ihram: her normal modest, loose clothing and head covering; face and hands uncovered.',
      'امْرَأَةٌ مُحْرِمَةٌ: ثِيَابُهَا الْمُعْتَادَةُ السَّاتِرَةُ الْوَاسِعَةُ وَغِطَاءُ رَأْسِهَا، مَعَ كَشْفِ الْوَجْهِ وَالْكَفَّيْنِ.',
    ),
    [
      m(1, text('Madax-xidh', 'Head covering', 'غِطَاءُ الرَّأْسِ')),
      m(
        2,
        text(
          'Dhar caadi ah oo asturan',
          'Normal modest clothing',
          'ثِيَابٌ مُعْتَادَةٌ سَاتِرَةٌ',
        ),
      ),
      m(
        3,
        text(
          'Weji furan (niqaab la’aan)',
          'Face uncovered (no niqab)',
          'وَجْهٌ مَكْشُوفٌ (بِلَا نِقَابٍ)',
        ),
      ),
    ],
    ihramSteps,
    [],
    [],
    ['mis_umrah_women_clothing'],
  );
  add(
    'ill_talbiyah',
    'umrah',
    'umrah/talbiyah.svg',
    text(
      'Talbiyada: ragga codkooda ayay kor u qaadaan, haweenkuna si hoose ayay u yidhaahdaan.',
      'Talbiyah: men raise their voices; women say it quietly.',
      'التَّلْبِيَةُ: يَرْفَعُ الرِّجَالُ أَصْوَاتَهُمْ، وَتُلَبِّي الْمَرْأَةُ بِصَوْتٍ مُنْخَفِضٍ.',
    ),
    [
      m(1, text('Rag: cod dheer', 'Men: aloud', 'الرِّجَالُ: جَهْرًا')),
      m(2, text('Haween: cod hoose', 'Women: quietly', 'النِّسَاءُ: سِرًّا')),
    ],
    ['umrah_talbiyah'],
    ['umrah_talbiyah'],
    ['h:bukhari:1549', 'h:abu_dawud:1814'],
  );
  add(
    'ill_entering_masjid',
    'umrah',
    'umrah/entering_masjid.svg',
    text(
      'Gelitaanka Masjidka Xaramka adigoo lugta midig hormarinaya.',
      'Entering al-Masjid al-Haram with the right foot first.',
      'دُخُولُ الْمَسْجِدِ الْحَرَامِ بِتَقْدِيمِ الرِّجْلِ الْيُمْنَى.',
    ),
    [
      m(
        1,
        text(
          'Lugta midig marka hore',
          'Right foot first',
          'الرِّجْلُ الْيُمْنَى أَوَّلًا',
        ),
      ),
    ],
    ['umrah_arrival', 'qiran_qudum', 'ifrad_qudum'],
    ['umrah_arrival'],
    ['h:abu_dawud:465'],
  );
  add(
    'ill_tawaf_start',
    'umrah',
    'umrah/tawaf_start.svg',
    text(
      'Bilowga dawaafka: xariiqda Dhagaxa Madow, Kacbaduna bidixda ha kaa xigto. Gacanta midig u taag dhagaxa, kadib u soco dhanka ka soo horjeeda saacadda.',
      'Start of tawaf: at the Black Stone line with the Kaaba on your left. Raise the right hand towards the stone, then move counter-clockwise.',
      'بِدَايَةُ الطَّوَافِ: عِنْدَ خَطِّ الْحَجَرِ الْأَسْوَدِ وَالْكَعْبَةُ عَنْ يَسَارِكَ. ارْفَعْ يَدَكَ الْيُمْنَى نَحْوَ الْحَجَرِ ثُمَّ سِرْ عَكْسَ عَقَارِبِ السَّاعَةِ.',
    ),
    [
      m(1, legendText['blackStone']!),
      m(
        2,
        text(
          'Gacanta u taag dhagaxa',
          'Raise the hand towards the stone',
          'الْإِشَارَةُ إِلَى الْحَجَرِ بِالْيَدِ',
        ),
      ),
      m(
        3,
        text('Jihada socodka', 'Direction of walking', 'اتِّجَاهُ الْمَشْيِ'),
      ),
    ],
    arrivalTawaf,
    [],
    ['h:bukhari:1597', 'h:bukhari:1613'],
  );
  add(
    'ill_tawaf_direction',
    'umrah',
    'umrah/tawaf_direction.svg',
    text(
      'Jihada dawaafka oo xagga sare laga eegay: ka soo horjeedka saacadda, Kacbaduna bidixda ka xigto.',
      'Direction of tawaf seen from above: counter-clockwise, with the Kaaba on the left.',
      'اتِّجَاهُ الطَّوَافِ مِنْ أَعْلَى: عَكْسُ عَقَارِبِ السَّاعَةِ وَالْكَعْبَةُ عَنِ الْيَسَارِ.',
    ),
    [
      m(
        1,
        text(
          'Ka soo horjeedka saacadda',
          'Counter-clockwise',
          'عَكْسُ عَقَارِبِ السَّاعَةِ',
        ),
      ),
    ],
    tawafSteps,
    [],
    ['q:22:29'],
  );
  add(
    'ill_black_stone_yemeni',
    'umrah',
    'umrah/black_stone_yemeni_corner.svg',
    text(
      'Dhagaxa Madow: taabo ama dhunko haddii ay fududahay, haddii kale u tilmaan. Rukunka Yamaaniga: taabo haddii ay fududahay.',
      'Black Stone: touch or kiss it if easy, otherwise point to it. Yemeni Corner: touch it if easy.',
      'الْحَجَرُ الْأَسْوَدُ: اسْتَلِمْهُ أَوْ قَبِّلْهُ إِنْ تَيَسَّرَ وَإِلَّا فَأَشِرْ إِلَيْهِ. الرُّكْنُ الْيَمَانِيُّ: اسْتَلِمْهُ إِنْ تَيَسَّرَ.',
    ),
    [
      m(
        1,
        text(
          'Dhagaxa Madow: taabo, dhunko ama u tilmaan',
          'Black Stone: touch, kiss or point',
          'الْحَجَرُ الْأَسْوَدُ: اسْتِلَامٌ أَوْ تَقْبِيلٌ أَوْ إِشَارَةٌ',
        ),
      ),
      m(
        2,
        text(
          'Rukunka Yamaaniga: taabo haddii ay fududahay',
          'Yemeni Corner: touch if easy',
          'الرُّكْنُ الْيَمَانِيُّ: اسْتِلَامٌ إِنْ تَيَسَّرَ',
        ),
      ),
    ],
    tawafSteps,
    [],
    ['h:bukhari:1597', 'h:bukhari:1609', 'h:bukhari:1613'],
    ['mis_umrah_crowd_stone'],
  );
  add(
    'ill_idtiba_ramal',
    'men',
    'men/idtiba_ramal.svg',
    text(
      'Ragga oo kaliya: idtibaac (garabka midig oo furan) dawaafkan oo dhan, iyo ramal (socod degdeg ah) saddexda wareeg ee hore.',
      "Men only: idtiba' (right shoulder uncovered) during this tawaf, and ramal (brisk walking) in the first three rounds.",
      'لِلرِّجَالِ فَقَطْ: الِاضْطِبَاعُ (كَشْفُ الْكَتِفِ الْأَيْمَنِ) فِي هَذَا الطَّوَافِ، وَالرَّمَلُ (الْإِسْرَاعُ فِي الْمَشْيِ) فِي الْأَشْوَاطِ الثَّلَاثَةِ الْأُولَى.',
    ),
    [
      m(
        1,
        text(
          'Idtibaac: garabka midig oo furan',
          "Idtiba': right shoulder uncovered",
          'الِاضْطِبَاعُ: كَشْفُ الْكَتِفِ الْأَيْمَنِ',
        ),
      ),
      m(
        2,
        text(
          'Ramal: saddexda wareeg ee hore (cagaar)',
          'Ramal: first three rounds (green)',
          'الرَّمَلُ: الْأَشْوَاطُ الثَّلَاثَةُ الْأُولَى (أَخْضَرُ)',
        ),
      ),
    ],
    arrivalTawaf,
    [],
    ['h:abu_dawud:1883', 'h:bukhari:1603'],
    ['mis_umrah_idtiba_always'],
  );
  add(
    'ill_prayer_after_tawaf',
    'umrah',
    'umrah/prayer_after_tawaf.svg',
    text(
      'Dawaafka kadib: laba rakcadood oo lagu tukado gadaasha Maqaamka Ibraahim haddii ay suurtagal tahay, adigoo Kacbada u jeeda.',
      "After tawaf: two rak'ahs behind Maqam Ibrahim if possible, facing the Kaaba.",
      'بَعْدَ الطَّوَافِ: رَكْعَتَانِ خَلْفَ مَقَامِ إِبْرَاهِيمَ إِنْ تَيَسَّرَ، مُسْتَقْبِلًا الْكَعْبَةَ.',
    ),
    [
      m(1, legendText['maqam']!),
      m(
        2,
        text(
          'Tukadaha oo Maqaamka gadaashiisa jooga',
          'Worshipper behind the Maqam',
          'الْمُصَلِّي خَلْفَ الْمَقَامِ',
        ),
      ),
    ],
    tawafSteps,
    [],
    ['q:2:125'],
  );
  add(
    'ill_zamzam',
    'umrah',
    'umrah/drinking_zamzam.svg',
    text(
      'Cabidda biyaha Samsam dawaafka kadib.',
      'Drinking Zamzam water after tawaf.',
      'شُرْبُ مَاءِ زَمْزَمَ بَعْدَ الطَّوَافِ.',
    ),
    [
      m(1, text('Biyaha Samsam', 'Zamzam water', 'مَاءُ زَمْزَمَ')),
      m(2, text('Cab', 'Drink', 'اشْرَبْ')),
    ],
    arrivalTawaf,
    [],
    ['h:muslim:1218'],
  );
  add(
    'ill_safa_marwah',
    'umrah',
    'umrah/safa_marwah.svg',
    text(
      'Safa iyo Marwa: Safa dusheeda Kacbada u jeeso, Alle xus oo baryo, kadib u soco Marwa.',
      'Safa and Marwah: on Safa face the Kaaba, remember Allah and supplicate, then walk to Marwah.',
      'الصَّفَا وَالْمَرْوَةُ: عَلَى الصَّفَا اسْتَقْبِلِ الْكَعْبَةَ وَاذْكُرِ اللَّهَ وَادْعُ، ثُمَّ امْشِ إِلَى الْمَرْوَةِ.',
    ),
    [
      m(1, legendText['safa']!),
      m(2, legendText['marwah']!),
      m(
        3,
        text('U jeedda Kacbada', 'Face the Kaaba', 'اسْتِقْبَالُ الْكَعْبَةِ'),
      ),
    ],
    saiSteps,
    [],
    ['q:2:158', 'h:muslim:1218'],
  );
  add(
    'ill_green_markers',
    'umrah',
    'umrah/green_markers.svg',
    text(
      'Inta u dhexeysa calaamadaha cagaaran: ragga si degdeg ah ayay u socdaan, haweenkuna si caadi ah.',
      'Between the green markers: men walk briskly; women walk normally.',
      'بَيْنَ الْعَلَمَيْنِ الْأَخْضَرَيْنِ: يُسْرِعُ الرِّجَالُ فِي الْمَشْيِ، وَتَمْشِي الْمَرْأَةُ مَشْيًا عَادِيًّا.',
    ),
    [
      m(
        1,
        text(
          'Calaamadaha cagaaran',
          'Green markers',
          'الْعَلَمَانِ الْأَخْضَرَانِ',
        ),
      ),
      m(
        2,
        text(
          'Rag: socod degdeg ah',
          'Men: brisk walk',
          'الرِّجَالُ: إِسْرَاعٌ',
        ),
      ),
      m(
        3,
        text(
          'Haween: socod caadi ah',
          'Women: normal walk',
          'النِّسَاءُ: مَشْيٌ عَادِيٌّ',
        ),
      ),
    ],
    saiSteps,
    [],
    ['h:muslim:1218'],
    ['mis_umrah_women_run'],
  );
  add(
    'ill_hair_men',
    'men',
    'men/hair_men.svg',
    text(
      'Ragga: madaxa xiir (waa ka fiican yahay) ama timaha madaxa oo dhan ka gaabi.',
      'Men: shave the head (better) or shorten the hair of the whole head.',
      'الرِّجَالُ: حَلْقُ الرَّأْسِ (وَهُوَ أَفْضَلُ) أَوْ تَقْصِيرُ شَعْرِ الرَّأْسِ كُلِّهِ.',
    ),
    [
      m(
        1,
        text('Xiirid (ka fiican)', 'Shaving (better)', 'الْحَلْقُ (أَفْضَلُ)'),
      ),
      m(
        2,
        text(
          'Gaabin madaxa oo dhan',
          'Shortening the whole head',
          'تَقْصِيرُ الرَّأْسِ كُلِّهِ',
        ),
      ),
    ],
    hairSteps,
    hairSteps,
    ['q:48:27', 'h:bukhari:1727'],
  );
  add(
    'ill_hair_women',
    'women',
    'women/hair_women.svg',
    text(
      'Haweenka: timahooda waxay ka gooyaan qiyaas faraha caarad; ma xiiraan.',
      "Women: cut about a fingertip's length from their hair; they do not shave.",
      'النِّسَاءُ: يُقَصِّرْنَ مِنْ شَعْرِهِنَّ قَدْرَ أَنْمُلَةٍ، وَلَا يَحْلِقْنَ.',
    ),
    [
      m(
        1,
        text(
          'Qiyaas faraha caarad',
          "About a fingertip's length",
          'قَدْرُ أَنْمُلَةٍ',
        ),
      ),
    ],
    hairSteps,
    [],
    ['h:abu_dawud:1985'],
  );
  add(
    'ill_umrah_complete',
    'umrah',
    'umrah/umrah_complete.svg',
    text(
      'Cumradu way dhammaatay marka timaha la gooyo.',
      'Umrah is complete once the hair is cut.',
      'تَتِمُّ الْعُمْرَةُ بَعْدَ الْحَلْقِ أَوِ التَّقْصِيرِ.',
    ),
    [],
    ['umrah_hair'],
    [],
  );

  // ------------------------------------------------------------ hajj
  add(
    'ill_hajj_preparation',
    'hajj',
    'hajj/preparation.svg',
    text(
      'Diyaargarowga Xajka: boorsada safarka iyo lixda maalmood ee Xajka (8–13 Dul-Xijja); 9ka (Carafo) waa dahab.',
      'Preparing for Hajj: travel bag and the six days of Hajj (8th–13th Dhul-Hijjah); the 9th (Arafah) is gold.',
      'الِاسْتِعْدَادُ لِلْحَجِّ: حَقِيبَةُ السَّفَرِ وَأَيَّامُ الْحَجِّ السِّتَّةُ (مِنَ الثَّامِنِ إِلَى الثَّالِثَ عَشَرَ مِنْ ذِي الْحِجَّةِ)، وَيَوْمُ عَرَفَةَ (التَّاسِعُ) بِالذَّهَبِيِّ.',
    ),
    [
      m(1, text('Boorsada safarka', 'Travel bag', 'حَقِيبَةُ السَّفَرِ')),
      m(
        2,
        text(
          'Maalmaha Xajka; Carafo waa dahab',
          'Days of Hajj; Arafah in gold',
          'أَيَّامُ الْحَجِّ، وَعَرَفَةُ بِالذَّهَبِيِّ',
        ),
      ),
    ],
    all('prep'),
    all('prep'),
    [],
  );
  add(
    'ill_ihram_tamattu',
    'hajj',
    'hajj/ihram_tamattu.svg',
    text(
      'Tamattuc: ixraam Cumro, ka bixid ixraamka ilaa 8da, ixraam cusub oo Xaj; hadyi waa waajib.',
      "Tamattu': ihram for Umrah, out of ihram until the 8th, then a new ihram for Hajj; hady is required.",
      'التَّمَتُّعُ: إِحْرَامٌ بِالْعُمْرَةِ، ثُمَّ التَّحَلُّلُ إِلَى الْيَوْمِ الثَّامِنِ، ثُمَّ إِحْرَامٌ جَدِيدٌ بِالْحَجِّ، وَيَجِبُ الْهَدْيُ.',
    ),
    [
      m(
        1,
        text(
          'Ixraamka Cumrada',
          'Ihram for Umrah',
          'الْإِحْرَامُ بِالْعُمْرَةِ',
        ),
      ),
      m(
        2,
        text(
          'Ixraam la’aan ilaa 8da',
          'Out of ihram until the 8th',
          'حَلَالٌ إِلَى الْيَوْمِ الثَّامِنِ',
        ),
      ),
      m(
        3,
        text(
          'Ixraamka Xajka ilaa 10ka',
          'Ihram for Hajj until the 10th',
          'الْإِحْرَامُ بِالْحَجِّ إِلَى الْعَاشِرِ',
        ),
      ),
      m(4, text('Hadyi', 'Hady', 'الْهَدْيُ')),
    ],
    ['tamattu_ihram_umrah', 'tamattu_ihram_hajj'],
    ['tamattu_ihram_umrah', 'tamattu_ihram_hajj'],
    ['q:2:196'],
  );
  add(
    'ill_ihram_qiran',
    'hajj',
    'hajj/ihram_qiran.svg',
    text(
      'Qiraan: hal ixraam oo Cumro iyo Xaj isku jira ilaa 10ka; hadyi waa waajib.',
      'Qiran: one ihram for Umrah and Hajj together until the 10th; hady is required.',
      'الْقِرَانُ: إِحْرَامٌ وَاحِدٌ بِالْعُمْرَةِ وَالْحَجِّ مَعًا إِلَى الْعَاشِرِ، وَيَجِبُ الْهَدْيُ.',
    ),
    [
      m(
        1,
        text(
          'Hal ixraam (Cumro iyo Xaj)',
          'One ihram (Umrah and Hajj)',
          'إِحْرَامٌ وَاحِدٌ (عُمْرَةٌ وَحَجٌّ)',
        ),
      ),
      m(3, text('Ilaa 10ka', 'Until the 10th', 'إِلَى الْعَاشِرِ')),
      m(4, text('Hadyi', 'Hady', 'الْهَدْيُ')),
    ],
    ['qiran_ihram', 'qiran_remain_ihram'],
    ['qiran_ihram', 'qiran_remain_ihram'],
    ['q:2:196'],
  );
  add(
    'ill_ihram_ifrad',
    'hajj',
    'hajj/ihram_ifrad.svg',
    text(
      'Ifraad: hal ixraam oo Xaj oo kaliya ilaa 10ka; hadyi waajib ma aha.',
      'Ifrad: one ihram for Hajj only until the 10th; hady is not required.',
      'الْإِفْرَادُ: إِحْرَامٌ وَاحِدٌ بِالْحَجِّ وَحْدَهُ إِلَى الْعَاشِرِ، وَلَا يَجِبُ الْهَدْيُ.',
    ),
    [
      m(
        1,
        text(
          'Hal ixraam (Xaj oo kaliya)',
          'One ihram (Hajj only)',
          'إِحْرَامٌ وَاحِدٌ (حَجٌّ فَقَطْ)',
        ),
      ),
      m(3, text('Ilaa 10ka', 'Until the 10th', 'إِلَى الْعَاشِرِ')),
    ],
    ['ifrad_ihram', 'ifrad_remain_ihram'],
    ['ifrad_ihram', 'ifrad_remain_ihram'],
    [],
  );
  add(
    'ill_makkah_stay',
    'hajj',
    'hajj/makkah_stay.svg',
    text(
      'Tamattuc: Cumrada kadib waxaad Makka joogtaa adigoo dhar caadi ah xiran ilaa 8da.',
      "Tamattu': after Umrah you stay in Makkah in ordinary clothes until the 8th.",
      'التَّمَتُّعُ: بَعْدَ الْعُمْرَةِ تُقِيمُ فِي مَكَّةَ بِلِبَاسِكَ الْمُعْتَادِ إِلَى الْيَوْمِ الثَّامِنِ.',
    ),
    [
      m(1, text('Hoyga Makka', 'Lodging in Makkah', 'السَّكَنُ فِي مَكَّةَ')),
      m(
        2,
        text('Dhar caadi ah', 'Ordinary clothes', 'اللِّبَاسُ الْمُعْتَادُ'),
      ),
    ],
    ['tamattu_makkah_stay'],
    ['tamattu_makkah_stay'],
    [],
  );
  add(
    'ill_mina',
    'hajj',
    'hajj/mina.svg',
    text(
      'Minaa (8da): teendhooyinka; shanta salaadood laga bilaabo Duhur ilaa Subax.',
      'Mina (8th): the tents; the five prayers from Dhuhr to Fajr.',
      'مِنًى (الثَّامِنُ): الْخِيَامُ، وَالصَّلَوَاتُ الْخَمْسُ مِنَ الظُّهْرِ إِلَى الْفَجْرِ.',
    ),
    [
      m(
        1,
        text('Shanta salaadood', 'The five prayers', 'الصَّلَوَاتُ الْخَمْسُ'),
      ),
    ],
    all('mina8'),
    all('mina8'),
    [],
  );
  add(
    'ill_arafah',
    'hajj',
    'hajj/arafah.svg',
    text(
      'Carafo (9ka): istaagga iyo ducada laga bilaabo duhurka kadib ilaa qorrax dhaca. Fuulidda Buurta Raxmada waajib ma aha.',
      'Arafah (9th): standing and supplicating from after midday until sunset. Climbing the Mount of Mercy is not required.',
      'عَرَفَةُ (التَّاسِعُ): الْوُقُوفُ وَالدُّعَاءُ مِنْ بَعْدِ الزَّوَالِ إِلَى غُرُوبِ الشَّمْسِ، وَلَا يَلْزَمُ صُعُودُ جَبَلِ الرَّحْمَةِ.',
    ),
    [
      m(1, text('Buurta Raxmada', 'Mount of Mercy', 'جَبَلُ الرَّحْمَةِ')),
      m(2, text('Duhurka kadib', 'After midday', 'بَعْدَ الزَّوَالِ')),
      m(3, text('Qorrax dhac', 'Sunset', 'غُرُوبُ الشَّمْسِ')),
    ],
    all('arafah'),
    all('arafah'),
    ['q:2:198'],
  );
  add(
    'ill_muzdalifah',
    'hajj',
    'hajj/muzdalifah.svg',
    text(
      'Muzdalifa (habeenka 10ka): Maqrib iyo Cishaa, nasasho, quruuruxda halkan waa laga soo qaadan karaa.',
      'Muzdalifah (night of the 10th): Maghrib and Isha, rest; pebbles may be picked up here.',
      'مُزْدَلِفَةُ (لَيْلَةَ الْعَاشِرِ): الْمَغْرِبُ وَالْعِشَاءُ، وَالْمَبِيتُ، وَيَجُوزُ الْتِقَاطُ الْحَصَى مِنْهَا.',
    ),
    [
      m(
        1,
        text(
          'Maqrib iyo Cishaa',
          'Maghrib and Isha',
          'الْمَغْرِبُ وَالْعِشَاءُ',
        ),
      ),
      m(2, text('Nasasho', 'Rest', 'الْمَبِيتُ')),
      m(3, text('Quruurux', 'Pebbles', 'الْحَصَى')),
    ],
    all('muzdalifah'),
    all('muzdalifah'),
    ['q:2:198'],
  );
  add(
    'ill_pebbles',
    'hajj',
    'hajj/pebbles.svg',
    text(
      'Quruuruxda: toddoba jamrad kasta mar kasta, yaryar sida xabbad digir ah, faraha la qabto.',
      'Pebbles: seven for each jamrah each time, small like a chickpea, held between the fingers.',
      'الْحَصَى: سَبْعٌ لِكُلِّ جَمْرَةٍ فِي كُلِّ مَرَّةٍ، صَغِيرَةٌ كَحَبَّةِ الْحِمَّصِ، تُمْسَكُ بَيْنَ الْأَصَابِعِ.',
    ),
    [
      m(1, text('Toddoba quruurux', 'Seven pebbles', 'سَبْعُ حَصَيَاتٍ')),
      m(
        2,
        text(
          'Cabbirka xabbad digir',
          'Chickpea size',
          'بِحَجْمِ حَبَّةِ الْحِمَّصِ',
        ),
      ),
    ],
    [...all('muzdalifah'), ...all('aqabah'), ...tashreeq],
    [],
    [],
  );
  add(
    'ill_hady',
    'hajj',
    'hajj/hady.svg',
    text(
      'Hadyi: xoolo la gowraco Maalinta Nafaha ama maalmaha Tashriiqa.',
      'Hady: an animal slaughtered on the Day of Sacrifice or the days of Tashreeq.',
      'الْهَدْيُ: ذَبِيحَةٌ تُذْبَحُ يَوْمَ النَّحْرِ أَوْ أَيَّامَ التَّشْرِيقِ.',
    ),
    [
      m(1, text('Xoolaha hadyiga', 'The sacrificial animal', 'الذَّبِيحَةُ')),
      m(
        2,
        text(
          '10ka ilaa 13ka',
          '10th to 13th',
          'مِنَ الْعَاشِرِ إِلَى الثَّالِثَ عَشَرَ',
        ),
      ),
    ],
    ['tamattu_hady', 'qiran_hady', 'ifrad_sacrifice'],
    ['tamattu_hady', 'qiran_hady', 'ifrad_sacrifice'],
    ['q:2:196', 'q:22:28'],
  );
  add(
    'ill_farewell_tawaf',
    'hajj',
    'hajj/farewell_tawaf.svg',
    text(
      'Dawaafka Macsalaamaynta: waa shaqada ugu dambeysa ka hor intaadan Makka ka bixin.',
      'Farewell tawaf: the last act before leaving Makkah.',
      'طَوَافُ الْوَدَاعِ: آخِرُ مَا يَفْعَلُهُ الْحَاجُّ قَبْلَ مُغَادَرَةِ مَكَّةَ.',
    ),
    [m(1, text('Ka bixidda Makka', 'Leaving Makkah', 'مُغَادَرَةُ مَكَّةَ'))],
    all('farewell'),
    all('farewell'),
    [],
  );

  // ------------------------------------------------------------ mistakes
  final List<String> tawafAll = tawafSteps;
  add(
    'ill_cm_ihram_men',
    'common_mistake',
    'common_mistakes/ihram_men_clothing.svg',
    text(
      'Ragga: labada maro ee ixraamka (sax) iyo dhar la tolay oo jirka qaabeeya (khalad).',
      'Men: the two ihram cloths (correct) and sewn, body-shaped clothes (incorrect).',
      'الرِّجَالُ: قِطْعَتَا الْإِحْرَامِ (صَحِيحٌ)، وَالْمَخِيطُ الْمُفَصَّلُ عَلَى الْبَدَنِ (خَطَأٌ).',
    ),
    [
      ok(text('Izaar iyo ridaa’', 'Izar and rida', 'إِزَارٌ وَرِدَاءٌ')),
      bad(
        text(
          'Shaati iyo surwaal la tolay',
          'Sewn shirt and trousers',
          'قَمِيصٌ وَسَرَاوِيلُ مَخِيطَةٌ',
        ),
      ),
    ],
    [
      ...ihramSteps.where((s) => s != 'tamattu_ihram_hajj'),
      'tamattu_ihram_hajj',
    ],
    [],
    ['h:bukhari:1542'],
  );
  add(
    'ill_cm_tawaf_direction',
    'common_mistake',
    'common_mistakes/tawaf_direction.svg',
    text(
      'Dawaaf ka soo horjeeda saacadda oo Kacbadu bidix tahay (sax) iyo dawaaf la socda saacadda (khalad).',
      'Tawaf counter-clockwise with the Kaaba on the left (correct) and clockwise (incorrect).',
      'الطَّوَافُ عَكْسَ عَقَارِبِ السَّاعَةِ وَالْكَعْبَةُ عَنِ الْيَسَارِ (صَحِيحٌ)، وَمَعَ عَقَارِبِ السَّاعَةِ (خَطَأٌ).',
    ),
    [
      ok(
        text(
          'Kacbada bidixda',
          'Kaaba on the left',
          'الْكَعْبَةُ عَنِ الْيَسَارِ',
        ),
      ),
      bad(
        text(
          'Kacbada midigta',
          'Kaaba on the right',
          'الْكَعْبَةُ عَنِ الْيَمِينِ',
        ),
      ),
    ],
    tawafAll,
    [],
    ['q:22:29'],
  );
  add(
    'ill_cm_tawaf_route',
    'common_mistake',
    'common_mistakes/tawaf_route_hijr.svg',
    text(
      'Ka wareegid Xijir Ismaaciil dibeddiisa (sax) iyo marid u dhexeysa Xijirka iyo Kacbada (khalad).',
      'Going round outside Hijr Ismail (correct) and passing between the Hijr and the Kaaba (incorrect).',
      'الطَّوَافُ مِنْ وَرَاءِ حِجْرِ إِسْمَاعِيلَ (صَحِيحٌ)، وَالْمُرُورُ بَيْنَ الْحِجْرِ وَالْكَعْبَةِ (خَطَأٌ).',
    ),
    [
      ok(
        text(
          'Xijirka dibeddiisa',
          'Outside the Hijr',
          'مِنْ وَرَاءِ الْحِجْرِ',
        ),
      ),
      bad(text('Gudaha Xijirka', 'Inside the Hijr', 'مِنْ دَاخِلِ الْحِجْرِ')),
    ],
    tawafAll,
    [],
    ['q:22:29'],
  );
  add(
    'ill_cm_tawaf_count',
    'common_mistake',
    'common_mistakes/tawaf_count.svg',
    text(
      'Wareeg kasta wuxuu ka bilaabmaa kuna dhammaadaa xariiqda Dhagaxa Madow (sax); meel kale ka bilaabid (khalad).',
      'Each round starts and ends at the Black Stone line (correct); starting elsewhere (incorrect).',
      'يَبْدَأُ كُلُّ شَوْطٍ وَيَنْتَهِي عِنْدَ خَطِّ الْحَجَرِ الْأَسْوَدِ (صَحِيحٌ)، وَالْبَدْءُ مِنْ غَيْرِهِ (خَطَأٌ).',
    ),
    [
      ok(
        text(
          'Ka bilow Dhagaxa Madow',
          'Start at the Black Stone',
          'الْبَدْءُ مِنَ الْحَجَرِ الْأَسْوَدِ',
        ),
      ),
      bad(
        text(
          'Ka bilaabid meel kale',
          'Starting elsewhere',
          'الْبَدْءُ مِنْ غَيْرِهِ',
        ),
      ),
    ],
    tawafAll,
    [],
    [],
    ['mis_umrah_tawaf_count'],
  );
  add(
    'ill_cm_sai_count',
    'common_mistake',
    'common_mistakes/sai_count.svg',
    text(
      'Safa ilaa Marwa waa hal socod, ka soo noqoshaduna waa mid kale (sax); tegid iyo soo noqosho in hal la tiriyo (khalad).',
      'Safa to Marwah is one passage and the return is another (correct); counting the round trip as one (incorrect).',
      'مِنَ الصَّفَا إِلَى الْمَرْوَةِ شَوْطٌ وَالرُّجُوعُ شَوْطٌ آخَرُ (صَحِيحٌ)، وَعَدُّ الذَّهَابِ وَالْإِيَابِ شَوْطًا وَاحِدًا (خَطَأٌ).',
    ),
    [
      ok(
        text(
          'Hal jiho = hal socod',
          'One way = one passage',
          'الِاتِّجَاهُ الْوَاحِدُ = شَوْطٌ',
        ),
      ),
      bad(
        text(
          'Tag iyo soo noqo = hal',
          'Round trip = one',
          'ذَهَابٌ وَإِيَابٌ = شَوْطٌ',
        ),
      ),
    ],
    saiSteps,
    [],
    ['q:2:158'],
    ['mis_umrah_sai_count'],
  );
  add(
    'ill_cm_jamarat',
    'common_mistake',
    'common_mistakes/jamarat_throws.svg',
    text(
      'Toddoba tuur oo kala gooni ah (sax); toddobada mar wada tuurid, taas oo hal tuur lagu tiriyo (khalad).',
      'Seven separate throws (correct); throwing all seven at once, which counts as one throw (incorrect).',
      'سبع رميات متفرقة (صحيح)، ورمي السبع دفعة واحدة وتُحسب رمية واحدة (خطأ).',
    ),
    [
      ok(
        text(
          'Toddoba tuur oo kala gooni ah',
          'Seven separate throws',
          'سَبْعُ رَمَيَاتٍ مُتَفَرِّقَةٍ',
        ),
      ),
      bad(text('Mar keliya oo dhammaan', 'All at once', 'دَفْعَةٌ وَاحِدَةٌ')),
    ],
    [...all('aqabah'), ...tashreeq],
    [],
    [],
  );
  add(
    'ill_cm_hair_women',
    'common_mistake',
    'common_mistakes/hair_women.svg',
    text(
      'Haweenku timaha way gaabiyaan (sax); haweenku madaxa ma xiiraan (khalad).',
      'Women shorten their hair (correct); women do not shave the head (incorrect).',
      'تقصّر المرأة شعرها (صحيح)، ولا تحلق المرأة رأسها (خطأ).',
    ),
    [
      ok(text('Gaabin', 'Shorten', 'التَّقْصِيرُ')),
      bad(text('Xiirid', 'Shaving', 'الْحَلْقُ')),
    ],
    hairSteps,
    [],
    ['h:abu_dawud:1985'],
  );
}
