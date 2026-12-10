// Draft text for the Makkah places (summary + sections), so/en/ar.
// Rules: no Quran or hadith wording (meaning + reference only), no
// unsourced numbers, and no virtue for a place without evidence.
// Everything here is a draft for scholarly review; production hides it.
const T = (so, en, ar) => ({ so, en, ar });
const S = (title, paragraphs = [], bullets = []) => ({ title, paragraphs, bullets });

const SIG = T(`Muhiimadda`, `Significance`, `المكانة`);
const HIST = T(`Taariikhda`, `History`, `التاريخ`);
const VISIT = T(`Booqashada`, `Visiting`, `الزيارة`);
const RITE = T(`Cibaadada halkan lagu guto`, `Rites performed here`, `المناسك في هذا الموضع`);

const NO_WORSHIP = T(
  `Ma jiro caddeyn sugan oo sheegaysa cibaado gaar ah ama fadli gaar ah oo booqashada goobtan leh, booqashaduna qayb kama aha Xajka ama Cumrada. Waxaa loo booqdaa casharka taariikhda.`,
  `No authentic evidence establishes a special act of worship or virtue for visiting this place, and visiting it is not part of Hajj or Umrah. It is visited for the lessons of its history.`,
  `لا يثبت دليل صحيح على عبادة مخصوصة أو فضل خاص لزيارة هذا المكان، وليست زيارته من مناسك الحج أو العمرة، وإنما يُزار للاعتبار بتاريخه.`,
);
const NO_RUB = T(
  `Ha lagu barakaysan taabashada dhagxaanta ama derbiyada, hana lagu qorin wax.`,
  `Do not touch rocks or walls seeking blessing, and do not write on them.`,
  `لا يُتمسَّح بالصخور أو الجدران تبركًا، ولا يُكتب عليها.`,
);
const GRAVES = T(
  `Booqashada qabuuraha waa sunno: waxay xusuusisaa aakhirada (Muslim 977). Booqdaha wuxuu salaamaa dadka qabriga ku jira oo u duceeyaa.`,
  `Visiting graves is a Sunnah: it reminds of the Hereafter (Muslim 977). The visitor greets those buried there and prays for them.`,
  `زيارة القبور سنة، فهي تذكّر بالآخرة (مسلم 977)، ويسلّم الزائر على أهلها ويدعو لهم.`,
);
const GRAVES_NO = T(
  `Lama dhunkado, lama taabto, laguma dawaafo qabuuraha, waxna lagama weydiisto dadka ku aasan.`,
  `Graves are not kissed, touched or circled, and nothing is asked of those buried there.`,
  `لا تُقبَّل القبور ولا يُتمسَّح بها ولا يُطاف حولها، ولا يُطلب من أصحابها شيء.`,
);

module.exports = {
  masjid_al_haram: {
    summary: T(
      `Masjidka Xaramka waa goobta ugu barakaysan Islaamka. Kacbada ayaa ku taal bartamihiisa, waxaana ku jira Maqaamka Ibraahim, ceelka Zamzam iyo Safa iyo Marwa.`,
      `Masjid al-Haram is the holiest place in Islam. The Kaaba stands at its centre, and it holds the Station of Ibrahim, the Zamzam well, and Safa and Marwa.`,
      `المسجد الحرام أقدس بقاع الإسلام، تتوسطه الكعبة المشرفة، ويضم مقام إبراهيم وبئر زمزم والصفا والمروة.`,
    ),
    sections: [
      S(T(`Baytka Alle`, `The House of Allah`, `بيت الله الحرام`), [
        T(
          `Qur'aanku wuxuu sheegay in gurigii ugu horreeyay ee dadka loo dhigay uu yahay kan Makka ku yaal, isagoo barakaysan oo hanuun u ah caalamka (Aal Cimraan 3:96). Muslimiinta adduunka oo dhan waxay salaadda u jeestaan Kacbada.`,
          `The Quran states that the first house set up for people is the one at Makkah, blessed and a guidance for the worlds (Al Imran 3:96). Muslims all over the world face the Kaaba in prayer.`,
          `أخبر القرآن أن أول بيت وُضع للناس هو الذي بمكة مباركًا وهدى للعالمين (آل عمران 96)، وإليه يتوجه المسلمون في صلاتهم في كل مكان.`,
        ),
      ]),
      S(SIG, [
        T(
          `Waa mid ka mid ah saddexda masjid ee loo safro cibaado ahaan (Bukhaari 1189). Salaadda lagu tukado waxay ka khayr badan tahay boqol kun oo salaadood oo meel kale lagu tukado (Ibn Maajah 1406). Waa xaram: dhibaatada nafleyda iyo goynta dhirteeda waa la mamnuucay.`,
          `It is one of the three mosques to which people travel for worship (Bukhari 1189). A prayer in it is better than a hundred thousand prayers elsewhere (Ibn Majah 1406). It is a sanctuary: harming its living creatures and cutting its plants is forbidden.`,
          `هو أحد المساجد الثلاثة التي تُشد إليها الرحال (البخاري 1189)، والصلاة فيه أفضل من مائة ألف صلاة فيما سواه (ابن ماجه 1406). وهو حرم يُمنع فيه إيذاء الصيد وقطع الشجر.`,
        ),
      ], [
        T(`Kacbada: qiblada Muslimiinta, dawaafkuna hareeraheeda ayuu ka dhacaa.`, `The Kaaba: the qibla of Muslims, around which tawaf is performed.`, `الكعبة المشرفة: قبلة المسلمين، ويُطاف حولها.`),
        T(`Dhagaxa Madow: dawaafka wuxuu ka bilaabmaa aagiisa.`, `The Black Stone: tawaf begins in line with it.`, `الحجر الأسود: يبدأ الطواف من محاذاته.`),
        T(`Maqaamka Ibraahim: dhagaxii Nabi Ibraahim (CS) ku istaagay markuu dhisayay Kacbada; waxaa la amray in loo yeesho meel salaadeed (Al-Baqara 2:125).`, `The Station of Ibrahim: the stone Prophet Ibrahim stood on while building the Kaaba; believers were told to take it as a place of prayer (Al-Baqarah 2:125).`, `مقام إبراهيم: الحجر الذي قام عليه إبراهيم عليه السلام عند بناء الكعبة، وأُمرنا باتخاذه مصلى (البقرة 125).`),
        T(`Ceelka Zamzam: biyaha barakaysan ee ka soo burqaday Nabi Ismaaciil (CS) iyo hooyadiis Haajar.`, `The Zamzam well: the blessed water that sprang up for Prophet Ismail and his mother Hajar.`, `بئر زمزم: الماء المبارك الذي نبع لإسماعيل عليه السلام وأمه هاجر.`),
        T(`Safa iyo Marwa: labada buur ee Saciga, xusuusta socodkii Haajar ee ay biyo u raadinaysay.`, `Safa and Marwa: the two hills of Sa'i, recalling Hajar's search for water.`, `الصفا والمروة: موضع السعي، تذكيرًا بسعي هاجر بحثًا عن الماء.`),
      ]),
      S(HIST, [
        T(
          `Masjidka waxaa la ballaariyay marar badan. Ballaarintii ugu horreysay waxay dhacday xilligii Khaliifka Cumar ibn Al-Khaddaab (RC). Qaar ka mid ah barxadihii xilligii Cusmaaniyiinta ayaa weli ku jira, ballaarintii casriga ahaydna waxay masjidka ka dhigtay mid qaada malaayiin tukadayaal ah.`,
          `The mosque has been expanded many times. The first expansion was under Caliph Umar ibn al-Khattab. Parts of the Ottoman porticoes still stand, and modern expansions made room for millions of worshippers.`,
          `وُسِّع المسجد مرات كثيرة، وكانت أول توسعة في عهد الخليفة عمر بن الخطاب رضي الله عنه، ولا تزال أجزاء من الأروقة العثمانية قائمة، ثم جاءت التوسعات الحديثة فاتسع لملايين المصلين.`,
        ),
      ]),
    ],
  },

  kaaba: {
    summary: T(
      `Kacbada waa guriga Alle ee ku yaal bartamaha Masjidka Xaramka. Waa qiblada Muslimiinta, hareeraheedana dawaafka ayaa lagu guto.`,
      `The Kaaba is the House of Allah at the centre of Masjid al-Haram. It is the qibla of Muslims, and tawaf is performed around it.`,
      `الكعبة المشرفة بيت الله في وسط المسجد الحرام، وهي قبلة المسلمين، ويُطاف حولها.`,
    ),
    sections: [
      S(SIG, [
        T(
          `Nabi Ibraahim iyo wiilkiisa Ismaaciil (CS) ayaa kor u qaaday aasaaskeeda (Al-Baqara 2:127). Alle wuxuu amray in gurigiisa loo nadiifiyo dawaafeyaasha iyo tukadayaasha (Al-Baqara 2:125), iyo in lagu dawaafo guriga qadiimiga ah (Al-Xajj 22:29).`,
          `Prophet Ibrahim and his son Ismail raised its foundations (Al-Baqarah 2:127). Allah commanded that His House be kept pure for those who circle it and pray (Al-Baqarah 2:125), and that pilgrims circle the Ancient House (Al-Hajj 22:29).`,
          `رفع إبراهيم وإسماعيل عليهما السلام قواعدها (البقرة 127)، وأمر الله بتطهير بيته للطائفين والقائمين (البقرة 125)، وبالطواف بالبيت العتيق (الحج 29).`,
        ),
      ], [
        T(`Dhagaxa Madow: wuxuu ku yaal geeska bari; dawaafku halkiisa ayuu ka bilaabmaa.`, `The Black Stone: set in the eastern corner; tawaf starts in line with it.`, `الحجر الأسود: في الركن الشرقي، ومنه يبدأ الطواف.`),
        T(`Rukunka Yamaani: geeska koonfur-galbeed ee Kacbada.`, `The Yemeni Corner: the south-western corner of the Kaaba.`, `الركن اليماني: الركن الجنوبي الغربي من الكعبة.`),
        T(`Xijir Ismaaciil (Xadiim): darbiga wareegsan ee waqooyiga; inta badan waa qayb ka mid ah Kacbada, dawaafkuna wuu ka baxsan yahay.`, `Hijr Ismail (Hatim): the curved wall on the north side; most of it is part of the Kaaba, so tawaf goes around it.`, `حِجر إسماعيل (الحطيم): الجدار المقوّس في الجهة الشمالية، وأكثره من الكعبة، فيكون الطواف من ورائه.`),
        T(`Kiswada: dahaarka madow ee Kacbada, sanad walba waa la beddelaa.`, `The Kiswa: the black cover of the Kaaba, replaced every year.`, `الكسوة: الغطاء الأسود للكعبة، ويُستبدل كل عام.`),
      ]),
      S(HIST, [
        T(
          `Qurayshi waxay dib u dhiseen Kacbada ka hor nabiyinimada, Nabiga ﷺ ayaana dhigay Dhagaxa Madow meeshiisa. Waxaa markale dhisay Cabdullaahi ibn Az-Zubayr, waxaana dib loo hagaajiyay xilligii Cusmaaniyiinta kadib daad.`,
          `Quraysh rebuilt the Kaaba before the prophethood, and the Prophet ﷺ set the Black Stone in its place. It was rebuilt again by Abdullah ibn al-Zubayr and restored in the Ottoman era after a flood.`,
          `أعادت قريش بناء الكعبة قبل البعثة، ووضع النبي ﷺ الحجر الأسود في موضعه، ثم بناها عبد الله بن الزبير، ورُمِّمت في العهد العثماني بعد سيل.`,
        ),
      ]),
    ],
  },

  jabal_al_nour: {
    summary: T(
      `Jabal An-Nuur waa buur ku taal waqooyi-bari Makka. Dusheeda waxaa ku yaal Godka Xiraa, halkaas oo waxyigii ugu horreeyay uu ku soo degay.`,
      `Jabal al-Nour is a mountain north-east of Makkah. Near its top is the Cave of Hira, where the first revelation came.`,
      `جبل النور جبل في شمال شرق مكة، وفي أعلاه غار حراء الذي نزل فيه أول الوحي.`,
    ),
    sections: [
      S(HIST, [
        T(
          `Nabiga ﷺ ka hor nabiyinimada wuxuu ku cibaadaysan jiray Godka Xiraa. Halkaas ayuu Jibriil (CS) ugu yimid aayadihii ugu horreeyay ee suuradda Al-Calaq (96:1–5), sida ku xusan Saxiixa Bukhaari (3).`,
          `Before the prophethood, the Prophet ﷺ used to seclude himself for worship in the Cave of Hira. There Jibril brought him the first verses of Surat al-Alaq (96:1–5), as reported in Sahih al-Bukhari (3).`,
          `كان النبي ﷺ يتعبد في غار حراء قبل البعثة، وفيه جاءه جبريل عليه السلام بأول آيات سورة العلق (1–5)، كما في صحيح البخاري (3).`,
        ),
      ]),
      S(VISIT, [NO_WORSHIP], [
        T(`Fuulitaanku waa adag yahay oo jaranjaro dheer leh; qaado biyo, ka fogow kulaylka maalinta.`, `The climb is steep with long stairs; carry water and avoid the midday heat.`, `الصعود شاق وطويل الدرج؛ احمل الماء وتجنب حرّ الظهيرة.`),
        NO_RUB,
      ]),
    ],
  },

  ghar_hira: {
    summary: T(
      `Godka Xiraa waa god yar oo u dhow dusha Jabal An-Nuur. Halkaas ayaa waxyigii ugu horreeyay ku soo degay.`,
      `The Cave of Hira is a small cave near the top of Jabal al-Nour, where the first revelation came down.`,
      `غار حراء غار صغير قرب قمة جبل النور، وفيه نزل أول الوحي.`,
    ),
    sections: [
      S(HIST, [
        T(
          `Nabiga ﷺ wuxuu habeenno ku cibaadaysan jiray godkan. Jibriil (CS) ayaa halkan ugu yimid oo u akhriyay bilowga suuradda Al-Calaq (96:1–5); sheekadan waxay ku jirtaa Saxiixa Bukhaari (3).`,
          `The Prophet ﷺ would spend nights worshipping in this cave. Jibril came to him here and recited the opening of Surat al-Alaq (96:1–5); the account is in Sahih al-Bukhari (3).`,
          `كان النبي ﷺ يتعبد في هذا الغار الليالي، وفيه جاءه جبريل عليه السلام فأقرأه أول سورة العلق (1–5)، والخبر في صحيح البخاري (3).`,
        ),
      ]),
      S(VISIT, [NO_WORSHIP], [NO_RUB]),
    ],
  },

  jabal_thawr: {
    summary: T(
      `Jabal Thawr waa buur ku taal koonfurta Makka. Godka Thawr ee dusheeda ayuu Nabiga ﷺ iyo Abuu Bakar (RC) ku dhuuntay hijradii.`,
      `Jabal Thawr is a mountain south of Makkah. In the Cave of Thawr near its top, the Prophet ﷺ and Abu Bakr hid during the Hijra.`,
      `جبل ثور جبل في جنوب مكة، وفي غاره اختبأ النبي ﷺ وأبو بكر رضي الله عنه في الهجرة.`,
    ),
    sections: [
      S(HIST, [
        T(
          `Markii ay Makka ka hijrooday, Nabiga ﷺ iyo Abuu Bakar waxay godka ku jireen saddex habeen. Qur'aanku wuxuu xusay "labadii godka ku jiray" iyo xasilloonidii Alle soo dejiyay (At-Tawba 9:40). Abuu Bakar wuxuu sheegay in haddii raadiyayaashu cagahooda hoos u eegi lahaayeen ay arki lahaayeen (Bukhaari 3653).`,
          `Leaving Makkah on the Hijra, the Prophet ﷺ and Abu Bakr stayed in the cave for three nights. The Quran mentions "the two in the cave" and the calm Allah sent down (At-Tawbah 9:40). Abu Bakr said that had the pursuers looked down at their feet they would have seen them (Bukhari 3653).`,
          `لما هاجر النبي ﷺ وأبو بكر من مكة مكثا في الغار ثلاث ليال، وذكر القرآن «ثاني اثنين إذ هما في الغار» والسكينة التي أنزلها الله (التوبة 40)، وقال أبو بكر: لو نظر أحدهم تحت قدميه لأبصرنا (البخاري 3653).`,
        ),
      ]),
      S(VISIT, [NO_WORSHIP], [
        T(`Fuulitaanku waa dheer yahay oo adag; qaado biyo.`, `The climb is long and hard; carry water.`, `الصعود طويل وشاق؛ احمل الماء.`),
        NO_RUB,
      ]),
    ],
  },

  ghar_thawr: {
    summary: T(
      `Godka Thawr waa godkii Nabiga ﷺ iyo Abuu Bakar (RC) ku dhuuntay saddex habeen markii ay Madiina u hijroonayeen.`,
      `The Cave of Thawr is where the Prophet ﷺ and Abu Bakr hid for three nights on their Hijra to Madinah.`,
      `غار ثور هو الغار الذي اختبأ فيه النبي ﷺ وأبو بكر رضي الله عنه ثلاث ليال في هجرتهما إلى المدينة.`,
    ),
    sections: [
      S(HIST, [
        T(
          `Qur'aanku wuxuu xusay xilligan: Nabiga ﷺ wuxuu saaxiibkiis ku yiri ha murugoon, Alle waa nala jiraa (At-Tawba 9:40).`,
          `The Quran records this moment: the Prophet ﷺ told his companion not to grieve, for Allah was with them (At-Tawbah 9:40).`,
          `سجّل القرآن هذا الموقف حين قال النبي ﷺ لصاحبه: لا تحزن إن الله معنا (التوبة 40).`,
        ),
      ]),
      S(VISIT, [NO_WORSHIP], [NO_RUB]),
    ],
  },

  jannat_al_mualla: {
    summary: T(
      `Jannat Al-Mucallaa waa qabuuraha taariikhiga ah ee Makka, waxayna ku taal xaafadda Al-Xajuun.`,
      `Jannat al-Mualla is the historic cemetery of Makkah, in the al-Hajun district.`,
      `مقبرة المعلاة مقبرة مكة التاريخية، وتقع في حي الحجون.`,
    ),
    sections: [
      S(HIST, [
        T(
          `Sida ku xusan kutubta taariikhda, waxaa halkan lagu aasay Umul Mu'miniin Khadiija bint Khuwaylid (RC) iyo qaar ka mid ah qaraabada Nabiga ﷺ.`,
          `According to the history books, Khadijah bint Khuwaylid, Mother of the Believers, and some of the Prophet's ﷺ relatives are buried here.`,
          `تذكر كتب التاريخ أن أم المؤمنين خديجة بنت خويلد رضي الله عنها وبعض أقارب النبي ﷺ دُفنوا فيها.`,
        ),
      ]),
      S(VISIT, [GRAVES], [GRAVES_NO]),
    ],
  },

  mina: {
    summary: T(
      `Mina waa dooxo u dhexeysa Makka iyo Muzdalifa. Xujaajtu waxay halkan joogaan maalinta Tarwiyada iyo maalmaha Tashriiqa.`,
      `Mina is a valley between Makkah and Muzdalifah. Pilgrims stay here on the Day of Tarwiyah and the Days of Tashriq.`,
      `منى وادٍ بين مكة ومزدلفة، يقيم فيه الحجاج يوم التروية وأيام التشريق.`,
    ),
    sections: [
      S(RITE, [
        T(
          `Alle wuxuu amray in maalmo tirsan lagu xuso (Al-Baqara 2:203). Nabiga ﷺ wuxuu Mina ku tukaday shanta salaadood maalintii 8-aad, wuxuuna halkan ku laabtay maalmaha Tashriiqa (Muslim 1218).`,
          `Allah commanded that He be remembered on the appointed days (Al-Baqarah 2:203). The Prophet ﷺ prayed five prayers in Mina on the 8th and returned here for the Days of Tashriq (Muslim 1218).`,
          `أمر الله بذكره في أيام معدودات (البقرة 203)، وصلى النبي ﷺ بمنى الصلوات الخمس يوم الثامن، ورجع إليها أيام التشريق (مسلم 1218).`,
        ),
      ], [
        T(`Maalinta 8-aad (Tarwiyada): joogitaanka Mina.`, `The 8th (Tarwiyah): staying in Mina.`, `اليوم الثامن (التروية): المبيت بمنى.`),
        T(`Maalinta 10-aad: tuurista Jamaraatul Caqaba, gowracidda iyo timo-jarka.`, `The 10th: stoning Jamrat al-Aqabah, the sacrifice and cutting the hair.`, `اليوم العاشر: رمي جمرة العقبة والنحر والحلق.`),
        T(`Maalmaha 11–13: habeennimada Mina iyo tuurista saddexda Jamaraat.`, `The 11th–13th: spending the nights in Mina and stoning the three Jamarat.`, `أيام 11–13: المبيت بمنى ورمي الجمرات الثلاث.`),
      ]),
      S(HIST, [
        T(
          `Maanta Mina waxay leedahay kumanaan teendho oo dab-u-adkaysi leh, kuwaas oo xujaajta u diyaarsan maalmaha Xajka.`,
          `Today Mina holds tens of thousands of fire-resistant tents prepared for pilgrims during the days of Hajj.`,
          `تضم منى اليوم عشرات الآلاف من الخيام المقاومة للحريق المهيأة للحجاج في أيام الحج.`,
        ),
      ]),
    ],
  },

  jamarat: {
    summary: T(
      `Jamaraatku waa saddexda meelood ee Mina lagu tuuro dhagxaanta yaryar: Jamarada Yar, tan Dhexe iyo Jamaraatul Caqaba.`,
      `The Jamarat are the three places in Mina where pebbles are thrown: the Small, the Middle and Jamrat al-Aqabah.`,
      `الجمرات ثلاثة مواضع بمنى تُرمى فيها الحصى: الصغرى والوسطى وجمرة العقبة.`,
    ),
    sections: [
      S(RITE, [
        T(
          `Nabiga ﷺ wuxuu tuuray Jamaraatul Caqaba maalinta gowracidda, wuxuuna yiri cibaadadiinna iga qaata (Muslim 1297). Maalmaha Tashriiqa saddexdaba waa la tuuraa, mid walbana toddobo dhagax.`,
          `The Prophet ﷺ stoned Jamrat al-Aqabah on the Day of Sacrifice and said to take the rites from him (Muslim 1297). On the Days of Tashriq all three are stoned, seven pebbles each.`,
          `رمى النبي ﷺ جمرة العقبة يوم النحر وقال: لتأخذوا مناسككم (مسلم 1297)، وفي أيام التشريق تُرمى الجمرات الثلاث، كل واحدة بسبع حصيات.`,
        ),
      ], [
        T(`Dhagxaantu waa yaryar, qiyaasta lawska.`, `The pebbles are small, about the size of a chickpea.`, `الحصى صغيرة بقدر حبة الحمص.`),
        T(`Ha tuurin kabo ama dhagxaan waaweyn, hana riixin dadka.`, `Do not throw shoes or large stones, and do not push people.`, `لا تُرمى النعال أو الحجارة الكبيرة، ولا يُزاحَم الناس.`),
      ]),
      S(HIST, [
        T(
          `Si loo yareeyo isku-buuqa, waxaa la dhisay buundo dhowr dabaq leh oo leh albaabbo badan oo laga galo laguna baxo.`,
          `To reduce crowding, a multi-level bridge was built with many entrances and exits.`,
          `للتخفيف من الزحام شُيّد جسر متعدد الطوابق بمداخل ومخارج كثيرة.`,
        ),
      ]),
    ],
  },

  masjid_al_khayf: {
    summary: T(
      `Masjidka Al-Khayf waa masjidka weyn ee Mina, wuxuuna ku yaal cagta buurta koonfureed ee dooxada.`,
      `Masjid al-Khayf is the main mosque of Mina, at the foot of the southern mountain of the valley.`,
      `مسجد الخيف هو المسجد الكبير بمنى، ويقع في سفح الجبل الجنوبي من الوادي.`,
    ),
    sections: [
      S(HIST, [
        T(
          `Masjidku wuxuu ku dhisan yahay meel taariikh ahaan lagu xusay inuu Nabiga ﷺ ku tukaday maalmihii Mina. Waxaa la dib u dhisay marar badan.`,
          `The mosque stands where history reports the Prophet ﷺ prayed during the days of Mina. It has been rebuilt several times.`,
          `يقوم المسجد في موضع تذكر كتب التاريخ أن النبي ﷺ صلى فيه أيام منى، وقد أعيد بناؤه مرات.`,
        ),
      ]),
      S(VISIT, [
        T(
          `Xujaajtu waxay ku tukadaan salaadaha maalmaha Mina. Ma jiro fadli gaar ah oo caddeyn sugan leh oo looga safro.`,
          `Pilgrims pray there during the days in Mina. No authentic evidence establishes a special virtue for travelling to it.`,
          `يصلي فيه الحجاج أيام منى، ولا يثبت دليل صحيح على فضل خاص لقصده.`,
        ),
      ]),
    ],
  },

  muzdalifah: {
    summary: T(
      `Muzdalifa waa bannaanka u dhexeeya Mina iyo Carafaad. Xujaajtu waxay halkan ku hoydaan habeenka 10-aad kadib Carafaad.`,
      `Muzdalifah is the open land between Mina and Arafat. Pilgrims spend the night of the 10th here after Arafat.`,
      `مزدلفة أرض بين منى وعرفات، يبيت فيها الحجاج ليلة العاشر بعد عرفة.`,
    ),
    sections: [
      S(RITE, [
        T(
          `Alle wuxuu amray in markii laga dhaqaaqo Carafaad la xuso Alle agtiisa Al-Mashcar Al-Xaraam (Al-Baqara 2:198). Nabiga ﷺ wuxuu halkan ku isku daray Maqrib iyo Cishaa, wuu hoyday, kadibna wuxuu taagnaa oo ducaysanayay ilaa ay iftiimisay ka hor qorrax-soobaxa (Muslim 1218).`,
          `Allah commanded that He be remembered at al-Mash'ar al-Haram after leaving Arafat (Al-Baqarah 2:198). The Prophet ﷺ combined Maghrib and Isha here, spent the night, then stood in supplication until it was bright before sunrise (Muslim 1218).`,
          `أمر الله بذكره عند المشعر الحرام بعد الإفاضة من عرفات (البقرة 198)، وجمع النبي ﷺ فيها بين المغرب والعشاء وبات بها، ثم وقف يدعو حتى أسفر قبل طلوع الشمس (مسلم 1218).`,
        ),
      ], [
        T(`Isku darka Maqrib iyo Cishaa markaad timaado.`, `Combine Maghrib and Isha on arrival.`, `الجمع بين المغرب والعشاء عند الوصول.`),
        T(`Dhagxaanta tuurista meel kasta waa laga soo qaadan karaa.`, `Pebbles for stoning may be collected anywhere.`, `يجوز التقاط حصى الرمي من أي مكان.`),
        T(`Dadka tabarta yar waxaa loo oggol yahay inay ka dhaqaaqaan habeenka dambe.`, `The weak are allowed to leave in the later part of the night.`, `يُرخَّص للضعفة في الدفع آخر الليل.`),
      ]),
    ],
  },

  mashar_al_haram: {
    summary: T(
      `Masjidka Al-Mashcar Al-Xaraam wuxuu ku yaal Muzdalifa, meeshii Nabiga ﷺ ku taagnaa ducada subaxnimadii 10-aad.`,
      `Al-Mash'ar al-Haram Mosque is in Muzdalifah, where the Prophet ﷺ stood in supplication on the morning of the 10th.`,
      `مسجد المشعر الحرام في مزدلفة، حيث وقف النبي ﷺ يدعو صبيحة يوم العاشر.`,
    ),
    sections: [
      S(RITE, [
        T(
          `Qur'aanku wuxuu xusay xuska Alle ee Al-Mashcar Al-Xaraam (Al-Baqara 2:198). Kadib salaadda subax, Nabiga ﷺ wuxuu u jeestay qiblada oo ducaystay ilaa ay iftiimisay (Muslim 1218). Muzdalifa oo dhan waa meel istaag.`,
          `The Quran mentions remembering Allah at al-Mash'ar al-Haram (Al-Baqarah 2:198). After Fajr the Prophet ﷺ faced the qibla and supplicated until it was bright (Muslim 1218). All of Muzdalifah is a place of standing.`,
          `ذكر القرآن ذكر الله عند المشعر الحرام (البقرة 198)، وبعد صلاة الفجر استقبل النبي ﷺ القبلة ودعا حتى أسفر (مسلم 1218)، ومزدلفة كلها موقف.`,
        ),
      ]),
    ],
  },

  arafat: {
    summary: T(
      `Carafaad waa bannaan ku yaal bariga Makka. Istaagga Carafaad maalinta 9-aad ee Dul-Xijja waa tiirka ugu weyn ee Xajka.`,
      `Arafat is a plain east of Makkah. Standing at Arafat on the 9th of Dhul-Hijjah is the greatest pillar of Hajj.`,
      `عرفات سهل في شرق مكة، والوقوف بعرفة يوم التاسع من ذي الحجة أعظم أركان الحج.`,
    ),
    sections: [
      S(RITE, [
        T(
          `Nabiga ﷺ wuxuu yiri Xajku waa Carafaad (At-Tirmidhi 889; Abuu Daawuud 1949). Qur'aanku wuxuu xusay dhaqaaqa laga sameeyo Carafaad (Al-Baqara 2:198–199). Waxaa la joogaa laga bilaabo duhurka ilaa qorrax-dhaca, waxaana lagu mashquulaa duco iyo xusid.`,
          `The Prophet ﷺ said that Hajj is Arafah (Tirmidhi 889; Abu Dawud 1949). The Quran mentions the departure from Arafat (Al-Baqarah 2:198–199). Pilgrims stay from noon until sunset, busy with supplication and remembrance.`,
          `قال النبي ﷺ: «الحج عرفة» (الترمذي 889، أبو داود 1949)، وذكر القرآن الإفاضة من عرفات (البقرة 198–199). ويقف الحجاج من الظهر إلى الغروب مشتغلين بالدعاء والذكر.`,
        ),
      ], [
        T(`Hubi inaad ku jirto xuduudda Carafaad; calaamado ayaa tilmaamaya.`, `Make sure you are inside the boundary of Arafat; signs mark it.`, `تأكد أنك داخل حدود عرفة، وعليها علامات.`),
        T(`Dooxada Curana qayb kama aha Carafaad.`, `Wadi Uranah is not part of Arafat.`, `وادي عُرنة ليس من عرفة.`),
        T(`Carafaad oo dhan waa meel istaag; buurta looma baahna in la fuulo.`, `All of Arafat is a place of standing; there is no need to climb the hill.`, `عرفة كلها موقف، ولا حاجة لصعود الجبل.`),
      ]),
      S(HIST, [
        T(
          `Halkan ayuu Nabiga ﷺ ku jeediyay khudbaddii Xajka Sagootinta, wuxuuna ku isku daray Duhur iyo Casar (Muslim 1218).`,
          `Here the Prophet ﷺ delivered the sermon of the Farewell Hajj and combined Zuhr and Asr (Muslim 1218).`,
          `هنا خطب النبي ﷺ خطبة حجة الوداع، وجمع بين الظهر والعصر (مسلم 1218).`,
        ),
      ]),
    ],
  },

  jabal_al_rahmah: {
    summary: T(
      `Jabal Ar-Raxma waa buur yar oo ku taal Carafaad. Nabiga ﷺ wuxuu ku istaagay dhagxaanta cagteeda.`,
      `Jabal al-Rahmah is a small hill in Arafat. The Prophet ﷺ stood by the rocks at its foot.`,
      `جبل الرحمة جبل صغير في عرفات، وقف النبي ﷺ عند الصخرات في سفحه.`,
    ),
    sections: [
      S(HIST, [
        T(
          `Nabiga ﷺ wuxuu ku istaagay agagaarka dhagxaanta cagta buurta, wuxuuna sheegay in Carafaad oo dhan ay tahay meel istaag (Muslim 1218).`,
          `The Prophet ﷺ stood near the rocks at the foot of the hill and said that all of Arafat is a place of standing (Muslim 1218).`,
          `وقف النبي ﷺ عند الصخرات أسفل الجبل، وأخبر أن عرفة كلها موقف (مسلم 1218).`,
        ),
      ]),
      S(VISIT, [
        T(
          `Fuulitaanka buurta qayb kama aha cibaadada Xajka, mana jiro fadli gaar ah oo caddeyn sugan leh.`,
          `Climbing the hill is not part of the rites of Hajj, and no authentic evidence gives it a special virtue.`,
          `صعود الجبل ليس من مناسك الحج، ولا يثبت له فضل خاص.`,
        ),
      ], [NO_RUB]),
    ],
  },

  masjid_namirah: {
    summary: T(
      `Masjidka Namira wuxuu ku yaal xadka galbeed ee Carafaad, meeshii Nabiga ﷺ ku khudbeeyay oo ku tukaday maalinta Carafaad.`,
      `Masjid Namirah lies at the western edge of Arafat, where the Prophet ﷺ gave the sermon and prayed on the Day of Arafah.`,
      `مسجد نمرة على الحد الغربي لعرفات، حيث خطب النبي ﷺ وصلى يوم عرفة.`,
    ),
    sections: [
      S(SIG, [
        T(
          `Nabiga ﷺ wuxuu dooxada Curana ku khudbeeyay, kadibna wuxuu isku daray Duhur iyo Casar (Muslim 1218). Qaybta hore ee masjidku waxay ka baxsan tahay xuduudda Carafaad, calaamado ayaana gudaha masjidka ku yaal.`,
          `The Prophet ﷺ gave the sermon in Wadi Uranah, then combined Zuhr and Asr (Muslim 1218). The front part of the mosque lies outside the boundary of Arafat, and signs inside the mosque mark it.`,
          `خطب النبي ﷺ في بطن وادي عرنة ثم جمع بين الظهر والعصر (مسلم 1218)، ومقدمة المسجد خارج حدود عرفة، وعليها علامات داخل المسجد.`,
        ),
      ]),
    ],
  },

  masjid_aisha: {
    summary: T(
      `Masjidka Caa'isha wuxuu ku yaal At-Tanciim, meesha ugu dhow xadka Xaramka. Dadka Makka jooga waxay halkan ka xirtaan ihraamka Cumrada.`,
      `Masjid Aisha is at al-Tan'im, the nearest point outside the Haram boundary. People staying in Makkah enter ihram for Umrah from here.`,
      `مسجد عائشة في التنعيم، أقرب موضع من حدود الحرم، ومنه يُحرم المقيمون بمكة للعمرة.`,
    ),
    sections: [
      S(HIST, [
        T(
          `Nabiga ﷺ wuxuu amray in Cabdiraxmaan ibn Abii Bakar uu walaashiis Caa'isha (RC) geeyo At-Tanciim si ay uga xirato ihraamka Cumrada (Bukhaari 1784).`,
          `The Prophet ﷺ told Abd al-Rahman ibn Abi Bakr to take his sister Aisha to al-Tan'im so she could enter ihram for Umrah (Bukhari 1784).`,
          `أمر النبي ﷺ عبد الرحمن بن أبي بكر أن يُعمر أخته عائشة رضي الله عنها من التنعيم (البخاري 1784).`,
        ),
      ], [
        T(`Qofka Makka jooga ee Cumro rabaa wuxuu u baxaa xilliga xaramka dibaddiisa, sida At-Tanciim.`, `Someone in Makkah who wants Umrah goes outside the Haram, such as to al-Tan'im.`, `من كان بمكة وأراد العمرة خرج إلى الحل كالتنعيم.`),
      ]),
    ],
  },

  masjid_al_jinn: {
    summary: T(
      `Masjidka Al-Jinn wuxuu ku yaal xaafadda Al-Xajuun ee Makka, agagaarka qabuuraha Al-Mucallaa.`,
      `Masjid al-Jinn is in the al-Hajun district of Makkah, near the al-Mualla cemetery.`,
      `مسجد الجن في حي الحجون بمكة، قرب مقبرة المعلاة.`,
    ),
    sections: [
      S(HIST, [
        T(
          `Taariikh ahaan waxaa la sheegaa in halkan ay tahay meeshii jinni ay ku dhageysteen Qur'aanka Nabiga ﷺ. Qur'aanku wuxuu xusay dhacdadan (Al-Jinn 72:1), sheekada habeenka jinnigana waxay ku jirtaa Saxiix Muslim (450). Goobta saxda ah waxaa lagu yaqaan taariikh.`,
          `By tradition this is where the jinn listened to the Quran from the Prophet ﷺ. The Quran mentions the event (Al-Jinn 72:1), and the night of the jinn is reported in Sahih Muslim (450). The exact site is known by tradition.`,
          `يُذكر تاريخيًا أنه الموضع الذي استمع فيه الجن القرآن من النبي ﷺ، وقد ذكر القرآن ذلك (الجن 1)، وخبر ليلة الجن في صحيح مسلم (450)، وتعيين الموضع مأخوذ من التاريخ.`,
        ),
      ]),
      S(VISIT, [NO_WORSHIP]),
    ],
  },

  hudaybiyyah: {
    summary: T(
      `Xudaybiya waa goobta galbeedka Makka ee lagu saxiixay Heshiiskii Xudaybiya sanadkii 6-aad ee hijriga.`,
      `Hudaybiyyah is the site west of Makkah where the Treaty of Hudaybiyyah was made in 6 AH.`,
      `الحديبية موضع غرب مكة عُقد فيه صلح الحديبية سنة 6 هـ.`,
    ),
    sections: [
      S(HIST, [
        T(
          `Nabiga ﷺ iyo asxaabtiisu waxay u yimaadeen Cumro, Qurayshna way ka hor istaageen. Halkan waxaa ka dhacay Bayca Ar-Ridwaan oo geedka hoostiisa ah, taas oo Qur'aanku xusay (Al-Fatx 48:18), waxaana la saxiixay heshiiska (Bukhaari 2731).`,
          `The Prophet ﷺ and his companions came for Umrah, and Quraysh blocked them. Here the Pledge of Ridwan took place under the tree, mentioned in the Quran (Al-Fath 48:18), and the treaty was made (Bukhari 2731).`,
          `جاء النبي ﷺ وأصحابه معتمرين فصدّتهم قريش، وهنا كانت بيعة الرضوان تحت الشجرة التي ذكرها القرآن (الفتح 18)، وعُقد الصلح (البخاري 2731).`,
        ),
      ]),
      S(VISIT, [NO_WORSHIP]),
    ],
  },
};
