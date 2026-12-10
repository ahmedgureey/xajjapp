// Draft text for the Madinah places (summary + sections), so/en/ar.
// Same rules as places_content_makkah.cjs. Drafts for scholarly review.
const T = (so, en, ar) => ({ so, en, ar });
const S = (title, paragraphs = [], bullets = []) => ({ title, paragraphs, bullets });

const SIG = T(`Muhiimadda`, `Significance`, `المكانة`);
const HIST = T(`Taariikhda`, `History`, `التاريخ`);
const VISIT = T(`Booqashada`, `Visiting`, `الزيارة`);

const NO_WORSHIP = T(
  `Ma jiro caddeyn sugan oo sheegaysa cibaado gaar ah ama fadli gaar ah oo booqashada goobtan leh, booqashaduna qayb kama aha Xajka ama Cumrada. Waxaa loo booqdaa casharka taariikhda.`,
  `No authentic evidence establishes a special act of worship or virtue for visiting this place, and visiting it is not part of Hajj or Umrah. It is visited for the lessons of its history.`,
  `لا يثبت دليل صحيح على عبادة مخصوصة أو فضل خاص لزيارة هذا المكان، وليست زيارته من مناسك الحج أو العمرة، وإنما يُزار للاعتبار بتاريخه.`,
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
  masjid_nabawi: {
    summary: T(
      `Masjidka Nabiga ﷺ waa masjidkii uu Nabiga ﷺ dhisay markuu Madiina yimid. Waa masjidka labaad ee ugu barakaysan Islaamka, waxaana ku jira Rawdada iyo qolkii Nabiga ﷺ lagu aasay.`,
      `The Prophet's Mosque was built by the Prophet ﷺ when he arrived in Madinah. It is the second holiest mosque in Islam and holds the Rawdah and the room where the Prophet ﷺ is buried.`,
      `المسجد النبوي بناه النبي ﷺ حين قدم المدينة، وهو ثاني المساجد في الفضل، ويضم الروضة الشريفة والحجرة التي دُفن فيها النبي ﷺ.`,
    ),
    sections: [
      S(SIG, [
        T(
          `Waa mid ka mid ah saddexda masjid ee loo safro cibaado ahaan (Bukhaari 1189). Salaadda lagu tukado waxay ka khayr badan tahay kun salaadood oo meel kale lagu tukado, marka laga reebo Masjidka Xaramka (Bukhaari 1190; Muslim 1394).`,
          `It is one of the three mosques to which people travel for worship (Bukhari 1189). A prayer in it is better than a thousand prayers elsewhere, except Masjid al-Haram (Bukhari 1190; Muslim 1394).`,
          `هو أحد المساجد الثلاثة التي تُشد إليها الرحال (البخاري 1189)، والصلاة فيه خير من ألف صلاة فيما سواه إلا المسجد الحرام (البخاري 1190، مسلم 1394).`,
        ),
      ], [
        T(`Rawdada: meesha u dhexeysa gurigii Nabiga ﷺ iyo minbarkiisa.`, `The Rawdah: the area between the Prophet's ﷺ house and his pulpit.`, `الروضة الشريفة: ما بين بيت النبي ﷺ ومنبره.`),
        T(`Qolka Nabiga ﷺ: waxaa ku aasan Nabiga ﷺ, Abuu Bakar iyo Cumar (RC).`, `The Prophet's ﷺ room: the Prophet ﷺ, Abu Bakr and Umar are buried there.`, `الحجرة النبوية: وفيها قبر النبي ﷺ وصاحبيه أبي بكر وعمر رضي الله عنهما.`),
        T(`Minbarka iyo mixraabka Nabiga ﷺ.`, `The pulpit and the prayer niche of the Prophet ﷺ.`, `المنبر والمحراب النبوي.`),
      ]),
      S(VISIT, [
        T(
          `Booqashada masjidka waa sunno; booqdaha wuxuu tukadaa, kadibna wuxuu salaamaa Nabiga ﷺ iyo labadiisa saaxiib si deggan. Booqashadu qayb kama aha Xajka.`,
          `Visiting the mosque is a Sunnah; the visitor prays, then calmly greets the Prophet ﷺ and his two companions. The visit is not part of Hajj.`,
          `زيارة المسجد سنة، فيصلي الزائر ثم يسلّم على النبي ﷺ وصاحبيه بسكينة، والزيارة ليست من مناسك الحج.`,
        ),
      ], [
        T(`Codka ha kor u qaadin, hana riixin dadka.`, `Do not raise your voice, and do not push people.`, `لا يُرفع الصوت ولا يُزاحَم الناس.`),
        T(`Duco Alle keliya ayaa la weydiistaa; qabriga lama taabto lamana dawaafo.`, `Supplication is made to Allah alone; the grave is not touched or circled.`, `الدعاء لله وحده، ولا يُتمسَّح بالقبر ولا يُطاف به.`),
      ]),
      S(HIST, [
        T(
          `Nabiga ﷺ iyo asxaabtiisu waxay masjidka ku dhiseen dhoobo iyo jirridda timirta sanadkii 1-aad ee hijriga. Waxaa la ballaariyay xilligii Cumar iyo Cusmaan (RC) iyo dowlado badan oo kadib yimid, ilaa ballaarintii casriga ahayd ee dalladaha waaweyn leh.`,
          `The Prophet ﷺ and his companions built the mosque from mud brick and palm trunks in 1 AH. It was expanded under Umar and Uthman and many later states, up to the modern expansion with its large umbrellas.`,
          `بنى النبي ﷺ وأصحابه المسجد باللبن وجذوع النخل في السنة الأولى للهجرة، ثم وُسِّع في عهد عمر وعثمان رضي الله عنهما ودول كثيرة بعدهم، حتى التوسعة الحديثة بمظلاتها الكبيرة.`,
        ),
      ]),
    ],
  },

  rawdah: {
    summary: T(
      `Rawdada waa qayb ka mid ah Masjidka Nabiga ﷺ oo u dhexeysa gurigiisii iyo minbarkiisa. Gogol cagaar ah ayaa lagu calaamadeeyay.`,
      `The Rawdah is the part of the Prophet's Mosque between his house and his pulpit, marked by a green carpet.`,
      `الروضة الشريفة جزء من المسجد النبوي بين بيت النبي ﷺ ومنبره، ويميزها سجاد أخضر.`,
    ),
    sections: [
      S(SIG, [
        T(
          `Nabiga ﷺ wuxuu yiri: inta u dhexeysa gurigayga iyo minbarkayga waa beer ka mid ah beeraha Jannada (Bukhaari 1196; Muslim 1391).`,
          `The Prophet ﷺ said that what lies between his house and his pulpit is one of the gardens of Paradise (Bukhari 1196; Muslim 1391).`,
          `قال النبي ﷺ: «ما بين بيتي ومنبري روضة من رياض الجنة» (البخاري 1196، مسلم 1391).`,
        ),
      ]),
      S(VISIT, [
        T(
          `Galitaanka Rawdada waxaa lagu qabtaa ballan; hubi ballanta rasmiga ah ka hor intaadan tegin. Tuko oo ducayso, kadibna u bannee dadka kale.`,
          `Entry to the Rawdah is by appointment; check the official booking before you go. Pray and supplicate, then make room for others.`,
          `دخول الروضة بموعد مسبق، فتحقق من الحجز الرسمي قبل الذهاب، وصلِّ وادعُ ثم أفسح لغيرك.`,
        ),
      ], [
        T(`Ha riixin dadka; xasilloonidu waa qayb ka mid ah edebta masjidka.`, `Do not push people; calm is part of the manners of the mosque.`, `لا تزاحم الناس، فالسكينة من أدب المسجد.`),
      ]),
    ],
  },

  masjid_quba: {
    summary: T(
      `Masjidka Qubaa waa masjidkii ugu horreeyay ee Islaamka lagu dhiso. Wuxuu ku yaal koonfurta Madiina.`,
      `Masjid Quba is the first mosque built in Islam. It lies to the south of Madinah.`,
      `مسجد قباء أول مسجد بُني في الإسلام، ويقع جنوب المدينة.`,
    ),
    sections: [
      S(SIG, [
        T(
          `Nabiga ﷺ ayaa dhisay markuu hijrada Madiina u yimid. Wuxuu u tegi jiray sabti walba, mar socod mar fardo (Bukhaari 1193; Muslim 1399). Salaadda masjidka Qubaa waxaa lagu tilmaamay ajarka Cumro (At-Tirmidhi 324; Ibn Maajah 1412).`,
          `The Prophet ﷺ built it when he arrived on the Hijra. He used to go there every Saturday, walking or riding (Bukhari 1193; Muslim 1399). A prayer in Masjid Quba is described as having the reward of an Umrah (Tirmidhi 324; Ibn Majah 1412).`,
          `بناه النبي ﷺ حين قدم مهاجرًا، وكان يأتيه كل سبت ماشيًا وراكبًا (البخاري 1193، مسلم 1399)، والصلاة فيه كعمرة (الترمذي 324، ابن ماجه 1412).`,
        ),
      ], [
        T(`Waxaa sunno ah in qofku gurigiisa ku weyso, kadibna u tago oo ku tukado.`, `It is Sunnah to make wudu at home, then go there and pray.`, `يُسن أن يتطهر في بيته ثم يأتيه فيصلي فيه.`),
      ]),
      S(HIST, [
        T(
          `Masjidka waxaa la dib u dhisay oo la ballaariyay marar badan. Dhismaha hadda jira wuxuu leeyahay qubbado cad iyo afar munaaradood.`,
          `The mosque has been rebuilt and expanded many times. The present building has white domes and four minarets.`,
          `أُعيد بناء المسجد وتوسيعه مرات كثيرة، وللبناء الحالي قباب بيضاء وأربع مآذن.`,
        ),
      ]),
    ],
  },

  masjid_qiblatayn: {
    summary: T(
      `Masjidka Al-Qiblatayn (Labada Qiblo) wuxuu ku yaal waqooyi-galbeed Madiina. Taariikh ahaan waxaa la sheegaa inuu yahay meeshii qiblada laga beddelay Baytul-Maqdis loona beddelay Kacbada.`,
      `Masjid al-Qiblatayn (the Mosque of the Two Qiblas) is in north-west Madinah. By tradition it is where the qibla was changed from Jerusalem to the Kaaba.`,
      `مسجد القبلتين في شمال غرب المدينة، ويُذكر تاريخيًا أنه الموضع الذي تحولت فيه القبلة من بيت المقدس إلى الكعبة.`,
    ),
    sections: [
      S(HIST, [
        T(
          `Qur'aanku wuxuu amray in wejiga loo jeediyo Masjidka Xaramka (Al-Baqara 2:144). Saxiixa Bukhaari (40) wuxuu sheegayaa nin u gudbay dad tukanaya oo u sheegay isbeddelka, markaasay salaadda dhexdeeda u jeesteen Kacbada. Magaca masjidka ayaa xusaya dhacdadan.`,
          `The Quran commanded turning the face towards Masjid al-Haram (Al-Baqarah 2:144). Sahih al-Bukhari (40) reports a man passing people at prayer who told them of the change, and they turned towards the Kaaba in mid-prayer. The mosque's name recalls this event.`,
          `أمر القرآن بتولية الوجه شطر المسجد الحرام (البقرة 144)، وفي صحيح البخاري (40) أن رجلًا مرّ بقوم يصلون فأخبرهم بالتحويل فاستداروا إلى الكعبة في صلاتهم، واسم المسجد يذكّر بذلك.`,
        ),
      ]),
      S(VISIT, [NO_WORSHIP]),
    ],
  },

  jannat_al_baqi: {
    summary: T(
      `Al-Baqiic waa qabuuraha ugu waaweyn ee Madiina, wuxuuna ku yaal dhinaca bari ee Masjidka Nabiga ﷺ.`,
      `Al-Baqi is the main cemetery of Madinah, on the eastern side of the Prophet's Mosque.`,
      `البقيع مقبرة المدينة الرئيسة، ويقع شرق المسجد النبوي.`,
    ),
    sections: [
      S(HIST, [
        T(
          `Waxaa halkan lagu aasay asxaab badan, qaar ka mid ah xaasaskii Nabiga ﷺ iyo qoyskiisa. Nabiga ﷺ wuxuu u bixi jiray Al-Baqiic oo salaami jiray dadka ku aasan una ducayn jiray (Muslim 974).`,
          `Many companions are buried here, along with some of the Prophet's ﷺ wives and family. The Prophet ﷺ used to go out to al-Baqi, greet those buried there and pray for them (Muslim 974).`,
          `دُفن فيه كثير من الصحابة وبعض أمهات المؤمنين وآل البيت، وكان النبي ﷺ يخرج إلى البقيع فيسلّم على أهله ويدعو لهم (مسلم 974).`,
        ),
      ]),
      S(VISIT, [GRAVES], [
        GRAVES_NO,
        T(`Saacadaha booqashada ragga ayaa loo oggol yahay; hubi waqtiyada rasmiga ah.`, `Visiting hours apply for men; check the official times.`, `للزيارة أوقات محددة للرجال، فتحقق من المواعيد الرسمية.`),
      ]),
    ],
  },

  jabal_uhud: {
    summary: T(
      `Buurta Uxud waa buur weyn oo ku taal waqooyiga Madiina. Agteeda ayuu ka dhacay dagaalkii Uxud sanadkii 3-aad ee hijriga.`,
      `Mount Uhud is a large mountain north of Madinah. The Battle of Uhud took place beside it in 3 AH.`,
      `جبل أحد جبل كبير شمال المدينة، وعنده وقعت غزوة أحد في السنة الثالثة للهجرة.`,
    ),
    sections: [
      S(HIST, [
        T(
          `Nabiga ﷺ wuxuu ka yiri Uxud: waa buur na jeceshahay oo aan jecelnahay (Bukhaari 4083). Qur'aanku wuxuu ka hadlay dagaalka iyo casharradiisa suuradda Aal Cimraan (3:121 iyo wixii ka dambeeya).`,
          `The Prophet ﷺ said of Uhud that it is a mountain that loves us and we love it (Bukhari 4083). The Quran speaks of the battle and its lessons in Surat Al Imran (3:121 onwards).`,
          `قال النبي ﷺ عن أحد: «هذا جبل يحبنا ونحبه» (البخاري 4083)، وتحدث القرآن عن الغزوة ودروسها في سورة آل عمران (من الآية 121).`,
        ),
      ], [
        T(`Buurta Rumaata (Jabal Ar-Rumaat): meeshii Nabiga ﷺ dhigay qaansoleyda.`, `Jabal al-Rumat (Archers' Hill): where the Prophet ﷺ placed the archers.`, `جبل الرماة: حيث وضع النبي ﷺ الرماة.`),
      ]),
      S(VISIT, [NO_WORSHIP]),
    ],
  },

  uhud_martyrs: {
    summary: T(
      `Qabuuraha Shuhadada Uxud waxay ku yaalaan cagta buurta Uxud. Waxaa halkan lagu aasay shuhadadii dagaalka Uxud.`,
      `The Uhud Martyrs Cemetery lies at the foot of Mount Uhud, where the martyrs of the Battle of Uhud are buried.`,
      `مقبرة شهداء أحد عند سفح جبل أحد، وفيها دُفن شهداء الغزوة.`,
    ),
    sections: [
      S(HIST, [
        T(
          `Waxaa ka mid ah shuhadada halkan ku aasan Xamza ibn Cabdul-Muddalib (RC), adeerkii Nabiga ﷺ, iyo Muscab ibn Cumayr (RC).`,
          `Among the martyrs buried here are Hamzah ibn Abd al-Muttalib, the Prophet's ﷺ uncle, and Mus'ab ibn Umayr.`,
          `من الشهداء المدفونين هنا حمزة بن عبد المطلب عم النبي ﷺ، ومصعب بن عمير رضي الله عنهما.`,
        ),
      ]),
      S(VISIT, [GRAVES], [GRAVES_NO]),
    ],
  },

  seven_mosques: {
    summary: T(
      `Aagga Toddobada Masjid wuxuu ku yaal galbeedka Madiina, agagaarka goobtii dagaalka Al-Khandaq (Godka).`,
      `The Seven Mosques area lies in west Madinah, near the site of the Battle of the Trench (al-Khandaq).`,
      `منطقة المساجد السبعة غرب المدينة، قرب موضع غزوة الخندق.`,
    ),
    sections: [
      S(HIST, [
        T(
          `Sanadkii 5-aad ee hijriga Muslimiintu waxay qodeen god si ay Madiina uga difaacaan ciidamadii isbahaysiga. Qur'aanku wuxuu dhacdadan ku xusay suuradda Al-Axzaab (33:9–27). Masaajidda yaryar waxaa loo magacaabay asxaab, waxayna ku dhisan yihiin meelo taariikh ahaan la xusay.`,
          `In 5 AH the Muslims dug a trench to defend Madinah against the allied armies. The Quran mentions the event in Surat al-Ahzab (33:9–27). The small mosques are named after companions and stand at sites recorded by tradition.`,
          `في السنة الخامسة للهجرة حفر المسلمون الخندق للدفاع عن المدينة أمام الأحزاب، وذكر القرآن ذلك في سورة الأحزاب (9–27)، والمساجد الصغيرة مسماة بأسماء صحابة وقائمة في مواضع يذكرها التاريخ.`,
        ),
      ]),
      S(VISIT, [NO_WORSHIP]),
    ],
  },

  masjid_ghamamah: {
    summary: T(
      `Masjidka Al-Ghamaama wuxuu ku yaal koonfur-galbeed Masjidka Nabiga ﷺ, meel u dhow.`,
      `Masjid al-Ghamamah stands a short distance south-west of the Prophet's Mosque.`,
      `مسجد الغمامة على مسافة قريبة جنوب غرب المسجد النبوي.`,
    ),
    sections: [
      S(HIST, [
        T(
          `Taariikh ahaan waxaa la sheegaa inuu ku yaal meeshii salaadda ciidda lagu tukan jiray (musallaha) xilligii Nabiga ﷺ. Dhismaha hadda jira wuxuu ka yimid xilligii Cusmaaniyiinta.`,
          `By tradition it stands on the open prayer ground (musalla) used for the Eid prayers in the Prophet's ﷺ time. The present building dates from the Ottoman era.`,
          `يُذكر تاريخيًا أنه في موضع المصلى الذي كانت تُصلى فيه العيدان في عهد النبي ﷺ، والبناء الحالي من العهد العثماني.`,
        ),
      ]),
      S(VISIT, [NO_WORSHIP]),
    ],
  },

  masjid_jumuah: {
    summary: T(
      `Masjidka Al-Jumuca wuxuu ku yaal waddada u dhexeysa Qubaa iyo Masjidka Nabiga ﷺ.`,
      `Masjid al-Jumu'ah is on the road between Quba and the Prophet's Mosque.`,
      `مسجد الجمعة على الطريق بين قباء والمسجد النبوي.`,
    ),
    sections: [
      S(HIST, [
        T(
          `Kutubta siirada waxay sheegaan in halkan, oo ahaa degaanka Banii Saalim ibn Cawf, uu Nabiga ﷺ ku tukaday salaaddii Jimcaha ee ugu horreysay markuu Qubaa ka soo ambabaxay una socday Madiina.`,
          `The books of sirah report that here, in the land of Banu Salim ibn Awf, the Prophet ﷺ led his first Friday prayer as he travelled from Quba into Madinah.`,
          `تذكر كتب السيرة أن النبي ﷺ صلى هنا، في ديار بني سالم بن عوف، أول جمعة له وهو في طريقه من قباء إلى المدينة.`,
        ),
      ]),
      S(VISIT, [NO_WORSHIP]),
    ],
  },

  dhul_hulayfah: {
    summary: T(
      `Dul-Xulayfa (Abyaar Cali) waa miiqaatka dadka Madiina iyo kuwa jidkeeda soo mara. Halkan ayaa ihraamka laga xirtaa.`,
      `Dhul-Hulayfah (Abyar Ali) is the miqat for the people of Madinah and those who come by its route. Ihram is entered here.`,
      `ذو الحليفة (أبيار علي) ميقات أهل المدينة ومن مرّ بطريقها، ومنه يُحرم.`,
    ),
    sections: [
      S(SIG, [
        T(
          `Nabiga ﷺ wuxuu u xaddiday dadka Madiina Dul-Xulayfa (Bukhaari 1524; Muslim 1181). Halkan ayuu Nabiga ﷺ ka xirtay ihraamka Xajkii Sagootinta.`,
          `The Prophet ﷺ set Dhul-Hulayfah as the miqat for the people of Madinah (Bukhari 1524; Muslim 1181). The Prophet ﷺ entered ihram here for the Farewell Hajj.`,
          `وقّت النبي ﷺ لأهل المدينة ذا الحليفة (البخاري 1524، مسلم 1181)، ومنه أحرم النبي ﷺ في حجة الوداع.`,
        ),
      ], [
        T(`Ka hor miiqaatka: qubeys, nadaafad iyo labiska ihraamka (ragga).`, `Before the miqat: bathe, clean yourself and put on the ihram garments (men).`, `قبل الميقات: الاغتسال والتنظف ولبس ثياب الإحرام للرجال.`),
        T(`Niyadda iyo talbiyada waxay bilaabmaan miiqaatka.`, `The intention and the Talbiyah begin at the miqat.`, `تبدأ النية والتلبية من الميقات.`),
        T(`Masjidka waxaa ku yaal meelo lagu qubeysto oo lagu labisto.`, `The mosque has facilities for bathing and changing.`, `في المسجد مرافق للاغتسال وتغيير الملابس.`),
      ]),
    ],
  },
};
