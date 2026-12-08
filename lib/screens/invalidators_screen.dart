import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/theme.dart';
import '../models/prayer_models.dart';
import '../providers/app_provider.dart';

class _InvalidatorItem {
  final String title;
  final String description;
  final bool isMezhepSpecific;

  const _InvalidatorItem({
    required this.title,
    required this.description,
    this.isMezhepSpecific = false,
  });
}

class InvalidatorsScreen extends StatefulWidget {
  const InvalidatorsScreen({super.key});

  static String getWhyFourMezhepLabel(String lang) {
    switch (lang) {
      case 'tr': return 'İslam\'da Neden 4 Mezhep Vardır?';
      case 'de': return 'Warum gibt es 4 Rechtsschulen?';
      case 'fr': return 'Pourquoi 4 écoles juridiques ?';
      case 'es': return '¿Por qué hay 4 escuelas?';
      case 'id': return 'Mengapa Ada 4 Mazhab?';
      case 'ru': return 'Почему 4 мазхаба?';
      case 'it': return 'Perché ci sono 4 scuole?';
      case 'ur': return 'اسلام میں 4 فقہی مذاہب کیوں ہیں؟';
      default: return 'Why Are There 4 Schools?';
    }
  }

  static void showWhyFourMezhepSheet(BuildContext context, bool isDark, String lang) {
    final String title = getWhyFourMezhepLabel(lang);
    final String body = lang == 'tr'
        ? "İslam birdir, Kur'an birdir, Peygamber birdir. Peki öyleyse neden dört farklı mezhep vardır?\n\n"
          "Mezhep, dinî hükümleri Kur'an-ı Kerim ve Peygamber Efendimizin (s.a.v.) sünneti ışığında anlamak ve uygulamak için takip edilen ilmî yoldur. Peygamber Efendimiz hayattayken Müslümanlar dinî konularda doğrudan kendisine danışabiliyordu. Peygamberimizin vefatından sonra İslamiyet farklı coğrafyalara yayıldı ve yeni meseleler ortaya çıktı. İslam âlimleri Kur'an'ı, hadisleri, Peygamberimizin uygulamalarını ve sahabelerin görüşlerini inceleyerek bu meseleleri açıklamaya çalıştılar.\n\n"
          "Âlimlerin delilleri değerlendirme yöntemleri ve bazı hadisleri yorumlama biçimleri farklılık gösterebildiği için zamanla farklı içtihatlar ortaya çıktı. Bu ilmî çalışmalar sonucunda Hanefî, Şâfiî, Mâlikî ve Hanbelî olmak üzere dört büyük fıkıh mezhebi oluştu.\n\n"
          "Bu dört mezhep ayrı dinler veya farklı inançlar değildir. Hepsi Kur'an ve Peygamberimizin sünnetini esas alır. Aralarındaki farklılıklar, dinin temel inanç esaslarında değil, bazı dinî hükümlerin anlaşılması ve uygulanması konusundadır.\n\n"
          "Kısacası mezhepler, aynı İslam dinini anlamak ve yaşamak için oluşmuş ilmî yollardır. Müslümanların farklı mezheplere mensup olması, onların farklı dinlere inandıkları anlamına gelmez. Hepimiz aynı Allah'a iman eder, aynı Peygamber'e ümmet olur ve aynı kıbleye yöneliriz."
        : lang == 'de'
        ? "Der Islam ist eins, der Koran ist eins, der Prophet (s.a.w.) ist eins. Ein Madhhab ist ein wissenschaftlicher Weg, die Gebote des Korans und der Sunna zu verstehen und anzuwenden. Nach dem Tod des Propheten breitete sich der Islam aus und Gelehrte interpretierten neue Fragen anhand derselben Quellen. So entstanden Hanafi, Schafii, Maliki und Hanbali. Es sind keine getrennten Religionen – wir alle glauben an denselben Allah und beten zur selben Qibla."
        : lang == 'fr'
        ? "L'Islam est un, le Coran est un, le Prophète (s.a.w.) est un. Un madhhab est une voie savante pour comprendre et appliquer le Coran et la Sunna. Après le décès du Prophète, l'Islam s'est répandu et les savants ont étudié les sources pour répondre aux questions pratiques. Ainsi sont nées les écoles Hanafite, Chaféite, Malikite et Hanbalite. Ce ne sont pas des religions différentes : nous croyons tous au même Allah et prions vers la même Qibla."
        : lang == 'es'
        ? "El Islam es uno, el Corán es uno, el Profeta (s.a.w.) es uno. Un madhhab es una escuela académica para comprender y aplicar el Corán y la Sunna. Tras el fallecimiento del Profeta, el Islam se expandió y los eruditos analizaron las fuentes para responder a nuevas situaciones. Así surgieron las escuelas Hanafí, Shafi'í, Malikí y Hanbalí. No son religiones distintas: todos creemos en el mismo Alá y oramos hacia la misma Qibla."
        : lang == 'id'
        ? "Islam itu satu, Al-Qur'an itu satu, Nabi (saw) itu satu. Mazhab adalah jalan keilmuan untuk memahami dan mengamalkan hukum-hukum agama berdasarkan Al-Qur'an dan Sunnah. Perbedaan antara mazhab Hanafi, Syafi'i, Maliki, dan Hanbali bukan pada pokok akidah, melainkan pada pemahaman cabang fikih. Semua berasal dari sumber yang sama dan menghadap kiblat yang sama."
        : lang == 'it'
        ? "L'Islam è uno, il Corano è uno, il Profeta (s.a.w.) è uno. Un madhhab è una via scientifica per comprendere e applicare il Corano e la Sunna. Le quattro scuole (Hanafita, Sciafeita, Malikita e Hanbalita) non sono religioni diverse: tutte si basano sulle stesse fonti e tutti preghiamo verso la stessa Qibla."
        : lang == 'ru'
        ? "Ислам един, Коран един, Пророк (с.а.в.) един. Мазхаб — это научный путь понимания и применения законов шариата на основе Корана и Сунны. Четыре мазхаба (Ханафи, Шафии, Малики и Ханбали) — это не разные религии, а единая основа веры с различиями лишь во второстепенных практических вопросах. Все мусульмане верят в одного Аллаха и обращаются к одной Кибле."
        : lang == 'ur'
        ? "اسلام ایک ہے، قرآن ایک ہے اور نبی کریم ﷺ ایک ہیں۔ فقہی مذہب قرآن و سنت کی روشنی میں دینی احکام کو سمجھنے اور ان پر عمل کرنے کا علمی راستہ ہے۔ حنفی، شافعی، مالکی اور حنبلی چاروں فقہی مذاہب الگ الگ دین نہیں بلکہ ایک ہی قرآن و سنت سے اخذ کردہ علمی اجتہادات ہیں۔ ہم سب ایک اللہ پر ایمان رکھتے ہیں اور ایک ہی قبلے کی طرف رخ کرتے ہیں۔"
        : "Islam is one, the Quran is one, and the Prophet (pbuh) is one. Why, then, are there four schools of jurisprudence?\n\n"
          "A Madhhab is a scholarly methodology for understanding and practicing Islamic rulings in light of the Quran and Sunnah. After the Prophet's passing, Islam spread across many regions, and scholars studied the Quran, Hadith, and Companions' practices to address new questions.\n\n"
          "Because scholars' methods of evaluating evidence and interpreting certain Hadiths could differ slightly, four great schools of jurisprudence emerged: Hanafi, Shafi'i, Maliki, and Hanbali.\n\n"
          "These four schools are not separate religions or beliefs—all of them are rooted in the Quran and Sunnah, differing only in minor practical rulings. All Muslims believe in the same Allah, follow the same Prophet, and face the same Qiblah.";

    final String closeLabel = lang == 'tr' ? 'Anladım' : lang == 'de' ? 'Verstanden' : lang == 'fr' ? 'Compris' : lang == 'es' ? 'Entendido' : lang == 'id' ? 'Mengerti' : lang == 'ru' ? 'Понятно' : lang == 'it' ? 'Capito' : lang == 'ur' ? 'سمجھ گیا' : 'Understood';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: DraggableScrollableSheet(
            initialChildSize: 0.72,
            maxChildSize: 0.92,
            minChildSize: 0.45,
            expand: false,
            builder: (context, scrollController) {
              return SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.emeraldGreen.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.menu_book_rounded, color: AppColors.emeraldGreen, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppColors.premiumGold : AppColors.darkEmerald,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      body,
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.55,
                        color: isDark ? Colors.white.withValues(alpha: 0.87) : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.emeraldGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(closeLabel, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  State<InvalidatorsScreen> createState() => _InvalidatorsScreenState();
}

class _InvalidatorsScreenState extends State<InvalidatorsScreen> {
  late Mezhep _activeMezhep;
  int _selectedTab = 0; // 0 = Wudu, 1 = Prayer
  int? _expandedIndex;

  @override
  void initState() {
    super.initState();
    _activeMezhep = Provider.of<AppProvider>(context, listen: false).selectedMezhep;
  }

  String _getPageTitle(String lang) {
    switch (lang) {
      case 'tr': return 'Abdest ve Namazı Bozanlar';
      case 'de': return 'Was Wudu & Gebet ungültig macht';
      case 'fr': return 'Annulatifs des Ablutions et de la Prière';
      case 'es': return 'Anuladores del Wudu y la Oración';
      case 'id': return 'Pembatal Wudhu & Shalat';
      case 'ru': return 'Нарушающее омовение и намаз';
      case 'it': return 'Ciò che annulla Wudu e Preghiera';
      case 'ur': return 'وضو اور نماز توڑنے والی چیزیں';
      default: return 'What Breaks Wudu & Prayer';
    }
  }

  String _getWuduTabLabel(String lang) {
    switch (lang) {
      case 'tr': return 'Abdesti Bozanlar';
      case 'de': return 'Wudu (Ablution)';
      case 'fr': return 'Ablutions (Wudu)';
      case 'es': return 'Wudu (Ablución)';
      case 'id': return 'Pembatal Wudhu';
      case 'ru': return 'Нарушает вуду';
      case 'it': return 'Annulla il Wudu';
      case 'ur': return 'نواقضِ وضو';
      default: return 'Breaks Wudu';
    }
  }

  String _getPrayerTabLabel(String lang) {
    switch (lang) {
      case 'tr': return 'Namazı Bozanlar';
      case 'de': return 'Gebet (Salah)';
      case 'fr': return 'Prière (Salah)';
      case 'es': return 'Oración (Salah)';
      case 'id': return 'Pembatal Shalat';
      case 'ru': return 'Нарушает намаз';
      case 'it': return 'Annulla la Preghiera';
      case 'ur': return 'مفسداتِ نماز';
      default: return 'Breaks Prayer';
    }
  }

  String _getMakruhSahwTabLabel(String lang) {
    switch (lang) {
      case 'tr': return 'Sehiv & Mekruh';
      case 'de': return 'Sahw & Makruh';
      case 'fr': return 'Sahw & Makrouh';
      case 'es': return 'Sahw y Makruh';
      case 'id': return 'Sahwi & Makruh';
      case 'ru': return 'Сахв и Макрух';
      case 'it': return 'Sahw e Makruh';
      case 'ur': return 'سجدۂ سہو و مکروہات';
      default: return 'Sahw & Makruh';
    }
  }

  String _getMezhepBadgeText(String lang, Mezhep m) {
    switch (lang) {
      case 'tr': return '${m.displayName} Mezhebine Özel';
      case 'de': return 'Spezifisch für ${m.displayName}';
      case 'fr': return 'Spécifique à ${m.displayName}';
      case 'es': return 'Específico de ${m.displayName}';
      case 'id': return 'Khusus Mazhab ${m.displayName}';
      case 'ru': return 'Особенность ${m.displayName}';
      case 'it': return 'Specifico per ${m.displayName}';
      case 'ur': return 'فقہ ${m.displayName} کے مطابق';
      default: return 'Specific to ${m.displayName}';
    }
  }

  String _getMezhepShortName(Mezhep m, String lang) {
    if (lang == 'tr') {
      switch (m) {
        case Mezhep.hanafi: return 'Hanefî';
        case Mezhep.shafii: return 'Şâfiî';
        case Mezhep.maliki: return 'Mâlikî';
        case Mezhep.hanbali: return 'Hanbelî';
      }
    } else if (lang == 'ur') {
      switch (m) {
        case Mezhep.hanafi: return 'حنفی';
        case Mezhep.shafii: return 'شافعی';
        case Mezhep.maliki: return 'مالکی';
        case Mezhep.hanbali: return 'حنبلی';
      }
    } else if (lang == 'ru') {
      switch (m) {
        case Mezhep.hanafi: return 'Ханафи';
        case Mezhep.shafii: return 'Шафии';
        case Mezhep.maliki: return 'Малики';
        case Mezhep.hanbali: return 'Ханбали';
      }
    }
    return m.displayName;
  }

  List<_InvalidatorItem> _getWuduInvalidators(Mezhep mezhep, String lang) {
    if (lang == 'tr') {
      final List<_InvalidatorItem> list = [
        const _InvalidatorItem(
          title: '1. İdrar, Dışkı veya Yellenme',
          description: 'Ön ve arka yollardan idrar, dışkı, kan, meni, mezi, vedi veya sesli/sessiz yel çıkması bütün mezheplerde abdesti bozar.',
        ),
        const _InvalidatorItem(
          title: '2. Derin Uyku, Bayılma veya Sarhoşluk',
          description: 'Yatarak, yaslanarak veya kendini bilmeyecek şekilde uyumak, bayılmak, sara nöbeti geçirmek ya da aklı örten sarhoşluk abdesti bozar. (Otururken yere sağlam basarak hafifçe uyuklamak abdesti bozmaz).',
        ),
      ];

      if (mezhep == Mezhep.hanafi) {
        list.addAll([
          const _InvalidatorItem(
            title: '3. Vücuttan Kan, İrin veya Sarı Su Akması (Hanefî)',
            description: 'Vücudun herhangi bir yerinden kan, irin veya sarı su çıkıp yaranın kenarına taşarak etrafa yayılması/akması Hanefî mezhebinde abdesti bozar. Çıktığı yerde nokta halinde kalıp akmazsa bozmaz.',
            isMezhepSpecific: true,
          ),
          const _InvalidatorItem(
            title: '4. Ağız Dolusu Kusmak (Hanefî)',
            description: 'Yemek, su, safra veya pıhtılaşmış kanı ağız dolusu (tutulamayacak kadar çok) kusmak Hanefî mezhebinde abdesti bozar. Aynı sebeple peş peşe gelip toplamı ağız dolusuna ulaşan kusmuk da bozar.',
            isMezhepSpecific: true,
          ),
          const _InvalidatorItem(
            title: '5. Ağızdan Tükürükten Fazla Kan Gelmesi (Hanefî)',
            description: 'Ağızdan çıkan kan tükürükten fazla veya tükürüğe eşit (kırmızı renkte) ise abdesti bozar; sadece hafif sarılık/pembeleşme varsa bozmaz.',
            isMezhepSpecific: true,
          ),
          const _InvalidatorItem(
            title: '6. Namazda Kahkaha ile Gülmek (Hanefî)',
            description: 'Rükû ve secdesi bulunan namazda iken yanındakilerin duyacağı şekilde kahkahayla gülmek Hanefî mezhebinde hem namazı hem abdesti bozar. (Tebessüm veya sadece kendi duyacağı gülme abdesti bozmaz).',
            isMezhepSpecific: true,
          ),
          const _InvalidatorItem(
            title: '7. Karşı Cinse Dokunmak (Hanefî)',
            description: 'Hanefî mezhebinde eşe veya namahrem karşı cinse sadece ten temasıyla dokunmak abdesti bozmaz (ancak aşırı yakınlaşma ile yaşlık/mezi gelirse bozulur).',
            isMezhepSpecific: true,
          ),
          const _InvalidatorItem(
            title: '8. Mübâşeret-i Fâhişe / Çıplak Aşırı Yakınlaşma (Hanefî)',
            description: 'Arada örtü olmadan eşlerin şehvetle aşırı yakınlaşması (tenlerin sürtünmesi) yaşlık çıkmasa bile Hanefî mezhebinde abdesti bozar.',
            isMezhepSpecific: true,
          ),
        ]);
      } else if (mezhep == Mezhep.shafii) {
        list.addAll([
          const _InvalidatorItem(
            title: '3. Namahrem Karşı Cinse Ten Teması (Şâfiî)',
            description: 'Şâfiî mezhebinde nikâh düşen (evlenilmesi haram olmayan, eş dahil) karşı cinsten birine arada örtü olmadan doğrudan ten temasıyla dokunmak şehvetsiz bile olsa abdesti bozar. (Saç, tırnak ve diş teması bozmaz).',
            isMezhepSpecific: true,
          ),
          const _InvalidatorItem(
            title: '4. Avret Yerine Dokunmak (Şâfiî)',
            description: 'Kendi veya başkasının ön ya da arka avret yerine elin iç (avuç/parmak içi) kısmıyla arada örtü olmadan doğrudan dokunmak Şâfiî mezhebinde abdesti bozar.',
            isMezhepSpecific: true,
          ),
          const _InvalidatorItem(
            title: '5. Kan Akması ve Kusmak (Şâfiî)',
            description: 'Şâfiî mezhebinde vücudun başka bir yerinden (elden, burundan vs.) kan akması veya ağızdan kusmak abdesti bozmaz; ancak namaz kılmadan önce bulaşan kan/kusmuk yıkanarak temizlenir.',
            isMezhepSpecific: true,
          ),
          const _InvalidatorItem(
            title: '6. Çocuğun Altını Temizlerken Dokunmak (Şâfiî)',
            description: 'Annenin veya babanın küçük çocuğunun altını temizlerken avret yerine elin içiyle doğrudan dokunması Şâfiî (ve Hanbelî) mezhebinde abdesti bozar; eldiven veya bezle tutmak bozmaz.',
            isMezhepSpecific: true,
          ),
        ]);
      } else if (mezhep == Mezhep.maliki) {
        list.addAll([
          const _InvalidatorItem(
            title: '3. Şehvetle Dokunmak (Mâlikî)',
            description: 'Mâlikî mezhebinde karşı cinse şehvet kastıyla veya lezzet duyarak dokunmak (örtü üzerinden bile olsa) abdesti bozar. Şehvetsiz ve kasıtsız temas bozmaz.',
            isMezhepSpecific: true,
          ),
          const _InvalidatorItem(
            title: '4. Avret Yerine Dokunmak (Mâlikî)',
            description: 'Erkeğin kendi avret yerine elin içi veya parmak içiyle doğrudan dokunması abdesti bozar.',
            isMezhepSpecific: true,
          ),
          const _InvalidatorItem(
            title: '5. Kan ve Kusma Durumu (Mâlikî)',
            description: 'Mâlikî mezhebinde normal yollardan çıkanlar dışında vücuttan kan akması veya kusmak abdesti bozmaz.',
            isMezhepSpecific: true,
          ),
          const _InvalidatorItem(
            title: '6. Abdestin Bozulduğundan Şüphe Etmek (Mâlikî)',
            description: 'Abdestli olduğunu kesin bilip sonradan bozulup bozulmadığından şüphe eden kişinin abdesti Mâlikî mezhebinde bozulur (namazda değilse). Diğer üç mezhepte ise kesin bilgi şüpheyle bozulmaz.',
            isMezhepSpecific: true,
          ),
        ]);
      } else {
        list.addAll([
          const _InvalidatorItem(
            title: '3. Deve Eti Yemek (Hanbelî)',
            description: 'Hanbelî mezhebine göre pişmiş veya çiğ deve eti yemek abdesti bozar (koyun, sığır gibi diğer etler ve deve sütü bozmaz).',
            isMezhepSpecific: true,
          ),
          const _InvalidatorItem(
            title: '4. Şehvetle Dokunmak & Avret Yeri (Hanbelî)',
            description: 'Karşı cinse şehvetle dokunmak veya avret yerine elin içiyle doğrudan dokunmak Hanbelî mezhebinde abdesti bozar.',
            isMezhepSpecific: true,
          ),
          const _InvalidatorItem(
            title: '5. Çok Miktarda Kan veya Kusma (Hanbelî)',
            description: 'Vücuttan çok miktarda (fahiş) kan veya irin çıkması ya da çok kusmak Hanbelî mezhebinde abdesti bozar; az miktarı bozmaz.',
            isMezhepSpecific: true,
          ),
          const _InvalidatorItem(
            title: '6. Cenaze Yıkamak & Dinden Çıkmak (Hanbelî)',
            description: 'Hanbelî mezhebinde ölüyü (cenazeyi) yıkamak ve İslam\'dan çıkmak (ridde) da abdesti bozan haller arasında sayılır.',
            isMezhepSpecific: true,
          ),
        ]);
      }

      list.addAll([
        const _InvalidatorItem(
          title: '• Teyemmümlünün Su Bulması & Özür Vaktinin Çıkması',
          description: 'Su bulamadığı için teyemmüm alan kişi suyu görünce/kullanma imkânı bulunca teyemmümü bozulur. Sürekli özür sahibi (devamlı kanama/idrar damlaması vb.) olan kişinin abdesti ise Hanefî\'de namaz vakti çıkınca bozulur; Şâfiî ve Hanbelî\'de her farz namaz için vakit girdikten sonra abdest alınır.',
        ),
        const _InvalidatorItem(
          title: '• Mestlerin Çıkması veya Süresinin Dolması',
          description: 'Mest üzerine mesh etmiş olan kişinin ayağından mestin çıkması veya mesh süresinin (mukim için 24 saat, yolcu için 72 saat) dolması halinde sadece ayakları yıkamak gerekir.',
        ),
        const _InvalidatorItem(
          title: '✓ Abdesti Bozmayan Durumlar (Karıştırılanlar)',
          description: 'Ağlamak (gözyaşı), tükürük, burun akıntısı, tırnak veya saç kesmek, vücuttan kabuk/deri soyulması, iğne/aşı yaptırmak (kan akmadıkça) ve vesvese abdesti BOZMAZ.',
        ),
      ]);
      return list;
    }

    return _getLocalizedWuduInvalidators(mezhep, lang);
  }

  List<_InvalidatorItem> _getLocalizedWuduInvalidators(Mezhep mezhep, String lang) {
    final bool isEn = lang != 'de' && lang != 'fr' && lang != 'es' && lang != 'id' && lang != 'ru' && lang != 'it' && lang != 'ur';

    if (lang == 'de') {
      final list = [
        const _InvalidatorItem(title: '1. Ausscheidungen & Blähungen', description: 'Urin, Stuhl, Blähungen oder andere Ausscheidungen aus den natürlichen Körperöffnungen machen das Wudu in allen Rechtsschulen ungültig.'),
        const _InvalidatorItem(title: '2. Tiefer Schlaf & Bewusstlosigkeit', description: 'Tiefer Schlaf (bei dem man die Kontrolle verliert), Ohnmacht oder Verlust des Bewusstseins machen das Wudu ungültig.'),
      ];
      if (mezhep == Mezhep.hanafi) {
        list.add(const _InvalidatorItem(title: '3. Fließendes Blut oder Eiter (Hanafi)', description: 'Blut oder Eiter, das aus einer Wunde austritt und über die Wundstelle hinausfließt, bricht das Wudu.', isMezhepSpecific: true));
        list.add(const _InvalidatorItem(title: '4. Mundvolles Erbrechen (Hanafi)', description: 'Starkes, mundvolles Erbrechen bricht im Hanafi-Madhhab das Wudu.', isMezhepSpecific: true));
        list.add(const _InvalidatorItem(title: '5. Lautes Lachen im Gebet (Hanafi)', description: 'Hörbares Lachen während des Gebets macht sowohl das Gebet als auch das Wudu ungültig.', isMezhepSpecific: true));
      } else if (mezhep == Mezhep.shafii) {
        list.add(const _InvalidatorItem(title: '3. Hautkontakt mit Nicht-Mahram (Schafii)', description: 'Direkter Hautkontakt zwischen Mann und Frau (die heiraten dürften) ohne Barriere bricht das Wudu.', isMezhepSpecific: true));
        list.add(const _InvalidatorItem(title: '4. Berühren des Intimbereichs (Schafii)', description: 'Direktes Berühren des Intimbereichs mit der Handinnenfläche bricht das Wudu.', isMezhepSpecific: true));
        list.add(const _InvalidatorItem(title: '5. Blut & Erbrechen (Schafii)', description: 'Blut aus anderen Körperstellen oder Erbrechen brechen im Schafii-Madhhab das Wudu nicht.', isMezhepSpecific: true));
      } else if (mezhep == Mezhep.maliki) {
        list.add(const _InvalidatorItem(title: '3. Berührung mit Begierde (Maliki)', description: 'Körperkontakt mit dem anderen Geschlecht mit Begierde/Lust bricht das Wudu.', isMezhepSpecific: true));
        list.add(const _InvalidatorItem(title: '4. Berühren des Intimbereichs (Maliki)', description: 'Direktes Berühren des eigenen Intimbereichs mit der Handinnenfläche bricht das Wudu.', isMezhepSpecific: true));
      } else {
        list.add(const _InvalidatorItem(title: '3. Verzehr von Kamelfleisch (Hanbali)', description: 'Im Hanbali-Madhhab bricht der Verzehr von Kamelfleisch das Wudu.', isMezhepSpecific: true));
        list.add(const _InvalidatorItem(title: '4. Berührung mit Begierde & Intimbereich (Hanbali)', description: 'Berührung mit Begierde oder direktes Berühren des Intimbereichs sowie starkes Bluten brechen das Wudu.', isMezhepSpecific: true));
      }
      return list;
    }

    if (lang == 'fr') {
      final list = [
        const _InvalidatorItem(title: '1. Émissions naturelles', description: 'Urine, selles, gaz ou tout autre liquide sortant des voies naturelles annulent les ablutions dans toutes les écoles.'),
        const _InvalidatorItem(title: '2. Sommeil profond & perte de conscience', description: 'Le sommeil profond (perte de conscience), l\'évanouissement ou l\'ivresse annulent les ablutions.'),
      ];
      if (mezhep == Mezhep.hanafi) {
        list.add(const _InvalidatorItem(title: '3. Sang ou pus qui coule (Hanafite)', description: 'Le sang ou le pus sortant d\'une blessure et coulant au-delà de son point de sortie annule les ablutions.', isMezhepSpecific: true));
        list.add(const _InvalidatorItem(title: '4. Vomissement abondant (Hanafite)', description: 'Le vomissement remplissant la bouche annule les ablutions selon l\'école hanafite.', isMezhepSpecific: true));
        list.add(const _InvalidatorItem(title: '5. Rire aux éclats en prière (Hanafite)', description: 'Rire à haute voix pendant la prière annule la prière et les ablutions.', isMezhepSpecific: true));
      } else if (mezhep == Mezhep.shafii) {
        list.add(const _InvalidatorItem(title: '3. Contact peau à peau (Chaféite)', description: 'Le contact direct de la peau entre un homme et une femme non-mahram annule les ablutions.', isMezhepSpecific: true));
        list.add(const _InvalidatorItem(title: '4. Toucher les parties intimes (Chaféite)', description: 'Toucher les parties intimes directement avec la paume de la main annule les ablutions.', isMezhepSpecific: true));
      } else if (mezhep == Mezhep.maliki) {
        list.add(const _InvalidatorItem(title: '3. Toucher avec désir (Malikite)', description: 'Toucher le sexe opposé avec désir ou plaisir annule les ablutions.', isMezhepSpecific: true));
        list.add(const _InvalidatorItem(title: '4. Toucher les parties intimes (Malikite)', description: 'Toucher directement les parties intimes avec l\'intérieur de la main annule les ablutions.', isMezhepSpecific: true));
      } else {
        list.add(const _InvalidatorItem(title: '3. Viande de chameau (Hanbalite)', description: 'Manger de la viande de chameau annule les ablutions selon l\'école hanbalite.', isMezhepSpecific: true));
        list.add(const _InvalidatorItem(title: '4. Désir, parties intimes & saignement abondant', description: 'Toucher avec désir, toucher les parties intimes ou un saignement abondant annulent les ablutions.', isMezhepSpecific: true));
      }
      return list;
    }

    if (lang == 'es') {
      final list = [
        const _InvalidatorItem(title: '1. Secreciones y gases', description: 'Orina, heces, gases o cualquier secreción por las vías naturales anulan el wudu en todas las escuelas.'),
        const _InvalidatorItem(title: '2. Sueño profundo y pérdida de conciencia', description: 'Dormir profundamente, desmayarse o perder la conciencia anula el wudu.'),
      ];
      if (mezhep == Mezhep.hanafi) {
        list.add(const _InvalidatorItem(title: '3. Sangre o pus que fluye (Hanafí)', description: 'La sangre o pus que sale de una herida y fluye fuera de ella anula el wudu.', isMezhepSpecific: true));
        list.add(const _InvalidatorItem(title: '4. Vómito abundante y risa en oración (Hanafí)', description: 'Vomitar llenando la boca o reír audiblemente durante la oración anulan el wudu.', isMezhepSpecific: true));
      } else if (mezhep == Mezhep.shafii) {
        list.add(const _InvalidatorItem(title: '3. Contacto piel con piel (Shafi\'í)', description: 'El contacto directo de piel con una persona del sexo opuesto no mahram anula el wudu.', isMezhepSpecific: true));
        list.add(const _InvalidatorItem(title: '4. Tocar las partes íntimas (Shafi\'í)', description: 'Tocar directamente las partes íntimas con la palma de la mano anula el wudu.', isMezhepSpecific: true));
      } else if (mezhep == Mezhep.maliki) {
        list.add(const _InvalidatorItem(title: '3. Contacto con deseo (Malikí)', description: 'Tocar al sexo opuesto con deseo o placer anula el wudu.', isMezhepSpecific: true));
      } else {
        list.add(const _InvalidatorItem(title: '3. Carne de camello y sangrado abundante (Hanbalí)', description: 'Comer carne de camello, tocar con deseo o un sangrado abundante anulan el wudu.', isMezhepSpecific: true));
      }
      return list;
    }

    if (lang == 'id') {
      final list = [
        const _InvalidatorItem(title: '1. Keluarnya Sesuatu dari Qubul & Dubur', description: 'Buang air kecil, buang air besar, kentut, atau cairan lainnya membatalkan wudhu dalam semua mazhab.'),
        const _InvalidatorItem(title: '2. Tidur Nyenyak & Hilang Akal', description: 'Tidur lelap (tidak dalam posisi duduk mantap), pingsan, atau hilang akal membatalkan wudhu.'),
      ];
      if (mezhep == Mezhep.hanafi) {
        list.add(const _InvalidatorItem(title: '3. Mengalirnya Darah atau Nanah (Hanafi)', description: 'Keluarnya darah atau nanah dari luka dan mengalir melewati area luka membatalkan wudhu.', isMezhepSpecific: true));
        list.add(const _InvalidatorItem(title: '4. Muntah Penuh Mulut & Tertawa dalam Shalat (Hanafi)', description: 'Muntah sepenuh mulut atau tertawa terbahak-bahak saat shalat membatalkan wudhu.', isMezhepSpecific: true));
      } else if (mezhep == Mezhep.shafii) {
        list.add(const _InvalidatorItem(title: '3. Bersentuhan Kulit Non-Mahram (Syafi\'i)', description: 'Bersentuhan kulit secara langsung antara laki-laki dan perempuan bukan mahram tanpa penghalang membatalkan wudhu.', isMezhepSpecific: true));
        list.add(const _InvalidatorItem(title: '4. Menyentuh Kemaluan (Syafi\'i)', description: 'Menyentuh kemaluan dengan telapak tangan bagian dalam tanpa penghalang membatalkan wudhu.', isMezhepSpecific: true));
        list.add(const _InvalidatorItem(title: '5. Darah & Muntah (Syafi\'i)', description: 'Keluarnya darah dari selain qubul/dubur dan muntah tidak membatalkan wudhu dalam mazhab Syafi\'i.', isMezhepSpecific: true));
      } else if (mezhep == Mezhep.maliki) {
        list.add(const _InvalidatorItem(title: '3. Sentuhan Disertai Syahwat (Maliki)', description: 'Menyentuh lawan jenis dengan syahwat atau menyentuh kemaluan dengan telapak tangan membatalkan wudhu.', isMezhepSpecific: true));
      } else {
        list.add(const _InvalidatorItem(title: '3. Makan Daging Unta (Hanbali)', description: 'Memakan daging unta, menyentuh dengan syahwat, atau keluar darah dalam jumlah banyak membatalkan wudhu.', isMezhepSpecific: true));
      }
      return list;
    }

    if (lang == 'it') {
      final list = [
        const _InvalidatorItem(title: '1. Escrezioni e gas', description: 'Urina, feci, gas o altre emissioni dalle vie naturali annullano il wudu in tutte le scuole.'),
        const _InvalidatorItem(title: '2. Sonno profondo e perdita di coscienza', description: 'Dormire profondamente, svenire o perdere la ragione annulla il wudu.'),
      ];
      if (mezhep == Mezhep.hanafi) {
        list.add(const _InvalidatorItem(title: '3. Sangue o pus che scorre (Hanafita)', description: 'Sangue o pus che esce e scorre oltre la ferita, o vomito abbondante, annullano il wudu.', isMezhepSpecific: true));
      } else if (mezhep == Mezhep.shafii) {
        list.add(const _InvalidatorItem(title: '3. Contatto diretto pelle a pelle (Sciafeita)', description: 'Il contatto diretto della pelle con un non-mahram o toccare le parti intime con il palmo annulla il wudu.', isMezhepSpecific: true));
      } else if (mezhep == Mezhep.maliki) {
        list.add(const _InvalidatorItem(title: '3. Contatto con desiderio (Malikita)', description: 'Toccare il sesso opposto con desiderio o toccare le parti intime annulla il wudu.', isMezhepSpecific: true));
      } else {
        list.add(const _InvalidatorItem(title: '3. Carne di cammello (Hanbalita)', description: 'Mangiare carne di cammello, toccare con desiderio o sanguinamento abbondante annullano il wudu.', isMezhepSpecific: true));
      }
      return list;
    }

    if (lang == 'ru') {
      final list = [
        const _InvalidatorItem(title: '1. Естественные выделения и газы', description: 'Моча, кал, газы и другие выделения из естественных путей нарушают омовение во всех мазхабах.'),
        const _InvalidatorItem(title: '2. Глубокий сон и потеря сознания', description: 'Глубокий сон, обморок или потеря рассудка нарушают омовение.'),
      ];
      if (mezhep == Mezhep.hanafi) {
        list.add(const _InvalidatorItem(title: '3. Кровь или гной (Ханафи)', description: 'Кровь или гной, вытекшие за пределы раны, полная рвота и смех в голос в намазе нарушают омовение.', isMezhepSpecific: true));
      } else if (mezhep == Mezhep.shafii) {
        list.add(const _InvalidatorItem(title: '3. Прикосновение к немахраму (Шафии)', description: 'Прямое прикосновение кожи к противоположному полу (не махраму) или к интимным местам нарушает омовение.', isMezhepSpecific: true));
      } else if (mezhep == Mezhep.maliki) {
        list.add(const _InvalidatorItem(title: '3. Прикосновение со страстью (Малики)', description: 'Прикосновение к противоположному полу со страстью или к интимным местам нарушает омовение.', isMezhepSpecific: true));
      } else {
        list.add(const _InvalidatorItem(title: '3. Верблюжье мясо (Ханбали)', description: 'Употребление верблюжьего мяса, прикосновение со страстью или обильное кровотечение нарушают омовение.', isMezhepSpecific: true));
      }
      return list;
    }

    if (lang == 'ur') {
      final list = [
        const _InvalidatorItem(title: '1. پاخانہ، پیشاب یا ہوا کا خارج ہونا', description: 'پیشاب، پاخانہ، ریح (ہوا) یا کسی بھی ناپاک چیز کا شرمگاہ سے نکلنا تمام مذاہب میں وضو توڑ دیتا ہے۔'),
        const _InvalidatorItem(title: '2. گہری نیند، بے ہوشی یا دیوانگی', description: 'ایسی گہری نیند جس میں قابو نہ رہے، بے ہوشی یا عقل زائل ہو جانے سے وضو ٹوٹ جاتا ہے۔'),
      ];
      if (mezhep == Mezhep.hanafi) {
        list.add(const _InvalidatorItem(title: '3. خون یا پیپ کا بہنا (حنفی)', description: 'جسم کے کسی حصے سے خون یا پیپ نکل کر زخم سے بہہ جانا وضو توڑ دیتا ہے۔', isMezhepSpecific: true));
        list.add(const _InvalidatorItem(title: '4. منہ بھر کر قے اور نماز میں قہقہہ (حنفی)', description: 'منہ بھر کر قے آنا اور رکوع و سجدے والی نماز میں آواز کے ساتھ قہقہہ لگانا وضو توڑ دیتا ہے۔', isMezhepSpecific: true));
      } else if (mezhep == Mezhep.shafii) {
        list.add(const _InvalidatorItem(title: '3. نامحرم کو بلا حائل چھونا (شافعی)', description: 'بغیر کسی کپڑے یا حائل کے نامحرم مرد یا عورت کی جلد کو براہ راست چھونے سے وضو ٹوٹ جاتا ہے۔', isMezhepSpecific: true));
        list.add(const _InvalidatorItem(title: '4. شرمگاہ کو چھونا (شافعی)', description: 'ہتھیلی کے اندرونی حصے سے شرمگاہ کو براہ راست چھونے سے وضو ٹوٹ جاتا ہے۔', isMezhepSpecific: true));
      } else if (mezhep == Mezhep.maliki) {
        list.add(const _InvalidatorItem(title: '3. شہوت کے ساتھ چھونا (مالکی)', description: 'شہوت کے ساتھ مخالف جنس کو چھونا یا شرمگاہ کو ہاتھ کے اندرونی حصے سے چھونا وضو توڑ دیتا ہے۔', isMezhepSpecific: true));
      } else {
        list.add(const _InvalidatorItem(title: '3. اونٹ کا گوشت کھانا (حنبلی)', description: 'حنبلی فقہ میں اونٹ کا گوشت کھانے، شہوت سے چھونے یا زیادہ خون بہنے سے وضو ٹوٹ جاتا ہے۔', isMezhepSpecific: true));
      }
      return list;
    }

    // English (default)
    if (isEn) {
      final list = [
        const _InvalidatorItem(
          title: '1. Discharge from Private Parts & Passing Wind',
          description: 'Urine, stool, passing wind, or any discharge from the natural passages invalidates wudu in all four schools.',
        ),
        const _InvalidatorItem(
          title: '2. Deep Sleep & Loss of Consciousness',
          description: 'Deep sleep (where awareness/control is lost), fainting, or losing consciousness invalidates wudu.',
        ),
      ];
      if (mezhep == Mezhep.hanafi) {
        list.add(const _InvalidatorItem(
          title: '3. Flowing Blood or Pus (Hanafi)',
          description: 'Blood or pus emerging from the body and flowing past the wound site breaks wudu. If it stays in place without flowing, it does not.',
          isMezhepSpecific: true,
        ));
        list.add(const _InvalidatorItem(
          title: '4. Mouthful Vomiting (Hanafi)',
          description: 'Vomiting a mouthful of food, water, bile, or clotted blood invalidates wudu in the Hanafi school.',
          isMezhepSpecific: true,
        ));
        list.add(const _InvalidatorItem(
          title: '5. Audible Laughing in Prayer (Hanafi)',
          description: 'Laughing aloud (audible to those nearby) during a full prayer breaks both the prayer and wudu.',
          isMezhepSpecific: true,
        ));
      } else if (mezhep == Mezhep.shafii) {
        list.add(const _InvalidatorItem(
          title: '3. Direct Skin Contact with Non-Mahram (Shafi\'i)',
          description: 'Direct skin-to-skin contact between a man and a marriageable (non-mahram) woman without a barrier invalidates wudu.',
          isMezhepSpecific: true,
        ));
        list.add(const _InvalidatorItem(
          title: '4. Touching Private Parts (Shafi\'i)',
          description: 'Directly touching the private parts with the inner palm or fingers invalidates wudu in the Shafi\'i school.',
          isMezhepSpecific: true,
        ));
        list.add(const _InvalidatorItem(
          title: '5. Blood & Vomiting (Shafi\'i)',
          description: 'Bleeding from a wound or vomiting does not break wudu in the Shafi\'i school (though impurity is washed before prayer).',
          isMezhepSpecific: true,
        ));
      } else if (mezhep == Mezhep.maliki) {
        list.add(const _InvalidatorItem(
          title: '3. Touching with Desire (Maliki)',
          description: 'Touching the opposite gender with desire or pleasure invalidates wudu. Unintentional touch without desire does not.',
          isMezhepSpecific: true,
        ));
        list.add(const _InvalidatorItem(
          title: '4. Touching Private Parts (Maliki)',
          description: 'Directly touching one\'s private parts with the inner palm or fingers breaks wudu.',
          isMezhepSpecific: true,
        ));
      } else {
        list.add(const _InvalidatorItem(
          title: '3. Eating Camel Meat (Hanbali)',
          description: 'According to the Hanbali school, eating camel meat invalidates wudu (other meats do not).',
          isMezhepSpecific: true,
        ));
        list.add(const _InvalidatorItem(
          title: '4. Touching with Desire & Excessive Bleeding (Hanbali)',
          description: 'Touching with desire, touching private parts directly, or excessive bleeding/vomiting invalidate wudu.',
          isMezhepSpecific: true,
        ));
      }
      return list;
    }

    return [];
  }

  List<_InvalidatorItem> _getPrayerInvalidators(Mezhep mezhep, String lang) {
    if (lang == 'tr') {
      return [
        const _InvalidatorItem(
          title: '1. Namazda Konuşmak',
          description: 'Kasıtlı, unutarak veya yanlışlıkla dünyalık bir söz söylemek (en az iki harf veya anlamlı bir ses çıkarmak) namazı bozar. Birine selam vermek veya verilen selamı dille almak da namazı bozar.',
        ),
        const _InvalidatorItem(
          title: '2. Bir Şey Yemek veya İçmek',
          description: 'Namaz esnasında az da olsa dışarıdan bir şey yemek veya içmek namazı bozar. Dişler arasında kalmış nohut tanesinden büyük bir artığı yutmak da namazı bozar (susamsa bozmaz).',
        ),
        const _InvalidatorItem(
          title: '3. Kıbleden Göğsünü Çevirmek',
          description: 'Özürsüz olarak göğsü kıble istikametinden başka bir yöne çevirmek namazı bozar. (Sadece göz ucuyla veya başı hafifçe çevirmeden bakmak mekruhtur ama namazı bozmaz).',
        ),
        const _InvalidatorItem(
          title: '4. Amel-i Kesîr (Çok ve Peş Peşe Hareket Etmek)',
          description: 'Dışarıdan bakan bir kimsenin "bu kişi namaz kılmıyor" diyeceği kadar peş peşe veya iki elle namaz dışı hareketler yapmak (telefonu eline alıp mesaj okumak, yürümek vb.) namazı bozar.',
        ),
        const _InvalidatorItem(
          title: '5. Gülmek',
          description: 'Kendi duyacağı kadar gülmek (dahn) bütün mezheplerde namazı bozar. Hanefî mezhebinde yanındakinin duyacağı kadar kahkaha atmak hem namazı hem abdesti bozar. (Sessiz tebessüm bozmaz).',
        ),
        const _InvalidatorItem(
          title: '6. Abdestin Bozulması',
          description: 'Namaz içinde iken abdesti bozan bir durum meydana gelirse namaz da hemen bozulur; abdest alıp namazı yeniden kılmak gerekir.',
        ),
        const _InvalidatorItem(
          title: '7. Farzlardan (Rükünlerden) Birini Terk Etmek',
          description: 'Kıyam, kıraat, rükû veya secdelerden birini özürsüz terk etmek ya da son oturuşa oturmadan selam vermek namazı geçersiz kılar.',
        ),
        const _InvalidatorItem(
          title: '8. Setr-i Avretin Açılması',
          description: 'Namaz esnasında örtülmesi farz olan avret yerlerinden birinin (örneğin sırt, diz veya başörtüsü) bir rükün (yaklaşık 3 saniye/Sübhânallah diyecek kadar) süreyle açılması namazı bozar.',
        ),
        const _InvalidatorItem(
          title: '9. İmamın Önüne Geçmek veya Başkasından Tutturulmuş Okumak',
          description: 'Cemaatle kılarken rükünlerde imamdan önce davranmak (özellikle iftitah tekbirini imamdan önce almak) namazı geçersiz kılar. Ayrıca namazda olmayan birinin dışarıdan düzelttiği ayeti okuyup devam etmek de namazı bozar.',
        ),
        if (mezhep == Mezhep.hanafi)
          const _InvalidatorItem(
            title: '10. Özürsüz Ah, Vah Etmek veya Üflemek (Hanefî)',
            description: 'Hanefî mezhebinde ağrı veya dünyevî bir sıkıntı sebebiyle sesli olarak "ah, oh, uf" demek, inlemek veya üflemek namazı bozar. (Allah korkusu veya ahiret düşüncesiyle ağlamak bozmaz).',
            isMezhepSpecific: true,
          )
        else
          _InvalidatorItem(
            title: '10. İmamdan İki Rükün Geri Kalmak / Öne Geçmek (${_getMezhepShortName(mezhep, lang)})',
            description: 'Cemaatle kılarken özürsüz olarak imamdan iki fiilî rükün öne geçmek veya iki rükün geri kalmak namazı bozar.',
            isMezhepSpecific: true,
          ),
        const _InvalidatorItem(
          title: '11. Vaktin Çıkması (Sabah, Cuma ve Bayram)',
          description: 'Sabah namazını kılarken güneşin doğması, Cuma namazını kılarken ikindi vaktinin girmesi (Hanefî) namazı bozar; güneş doğduktan sonra kaza edilir.',
        ),
        const _InvalidatorItem(
          title: '12. Niyeti Bozmak / Namazı Kesmeye Karar Vermek',
          description: 'Namaz içindeyken kalben "namazı bozdum" diye kesin niyet etmek veya bir şarta bağlı olmadan namazdan çıkmaya karar vermek dört mezhepte de namazı bozar.',
        ),
        if (mezhep == Mezhep.hanafi || mezhep == Mezhep.hanbali)
          _InvalidatorItem(
            title: '13. Teyemmümlünün Namazda Su Bulması (${_getMezhepShortName(mezhep, lang)})',
            description: 'Teyemmüm ile namaza duran kişi namaz bitmeden su bulur veya kullanma imkânına kavuşursa ${_getMezhepShortName(mezhep, lang)} mezhebinde namazı bozulur; su ile abdest alıp yeniden kılar.',
            isMezhepSpecific: true,
          )
        else
          _InvalidatorItem(
            title: '13. Teyemmümlünün Namazda Su Bulması (${_getMezhepShortName(mezhep, lang)})',
            description: '${_getMezhepShortName(mezhep, lang)} mezhebinde teyemmümle başlanan namaz esnasında su görülse bile başlanmış olan namaz bozulmaz, tamamlanır.',
            isMezhepSpecific: true,
          ),
        if (mezhep == Mezhep.hanafi)
          const _InvalidatorItem(
            title: '14. Kadının Aynı Safta Erkeğin Hizasında Durması (Hanefî)',
            description: 'Cemaatle namazda imam kadınlara da imamlık etmeye niyet etmişse ve bir kadın arada perde/boşluk olmadan aynı safta veya önde erkeğin hizasında (bir rükün süresi) durursa Hanefî mezhebinde erkeğin namazı bozulur. Diğer üç mezhepte bozmaz.',
            isMezhepSpecific: true,
          ),
        if (mezhep == Mezhep.hanafi)
          const _InvalidatorItem(
            title: '15. Mushaf\'tan / Telefondan Bakarak Okumak (Hanefî)',
            description: 'Ebû Hanîfe\'ye göre namazdayken Mushaf\'a veya telefona bakarak Kur\'an okumak dışarıdan öğrenme sayıldığı için namazı bozar. Şâfiî, Mâlikî ve Hanbelî\'de ise (özellikle nafilelerde) bozmaz.',
            isMezhepSpecific: true,
          )
        else
          _InvalidatorItem(
            title: '15. Mushaf\'tan Bakarak Okumak (${_getMezhepShortName(mezhep, lang)})',
            description: '${_getMezhepShortName(mezhep, lang)} mezhebinde (özellikle teravih ve nafile namazlarda) Mushaf\'a bakarak Kur\'an okumak amel-i kesîr olmadıkça namazı bozmaz. Hanefî mezhebinde ise Ebû Hanîfe\'ye göre bozar.',
            isMezhepSpecific: true,
          ),
        const _InvalidatorItem(
          title: '16. Anlamı Bozacak Derecede Yanlış Okumak (Zelletü\'l-Kârî)',
          description: 'Kıraatte manayı tamamen bozacak veya zıt/küfür anlama götürecek şekilde ağır telaffuz hatası yapmak namazı bozar. Anlamı değiştirmeyen küçük hareke hataları bozmaz.',
        ),
        const _InvalidatorItem(
          title: '17. İmamdan Önce Selam Vermek / İmamın Abdesti',
          description: 'Cemaatle namazda imama uyan kişinin imamdan önce selam vermesi namazı bozar. Ayrıca Hanefî\'de imamın namazda abdesti bozulur ve yerine birini geçirmezse cemaatin de namazı bozulur.',
        ),
        const _InvalidatorItem(
          title: '18. Zaruret Hâlleri (Yılan/Akrep & Can Kurtarma)',
          description: 'Namazda yılan/akrep gibi zararlıyı öldürmek için bir-iki hamle yapmak amel-i kesîr olmazsa namazı bozmaz. Ancak boğulma, yanma veya bir çocuğun/körün tehlikeye düşmesi gibi can kurtarma hâllerinde namazı bozmak farz olur.',
        ),
        const _InvalidatorItem(
          title: '✓ Namazı Bozmayan Durumlar (Karıştırılanlar)',
          description: 'İçinden dünyevî bir şey düşünmek, sessizce tebessüm etmek, Allah korkusuyla ağlamak, özürsüz hafif öksürmek/yutkunmak, tek elle küçük bir sineği kovmak veya saçı/elbisesini tek seferde düzeltmek namazı BOZMAZ.',
        ),
      ];
    }

    if (lang == 'de') {
      return const [
        _InvalidatorItem(title: '1. Sprechen im Gebet', description: 'Absichtliches oder versehentliches Sprechen weltlicher Worte macht das Gebet ungültig.'),
        _InvalidatorItem(title: '2. Essen oder Trinken', description: 'Das Essen oder Trinken während des Gebets macht es ungültig.'),
        _InvalidatorItem(title: '3. Abwenden von der Qibla', description: 'Die Brust ohne gültigen Grund von der Gebetsrichtung (Kaaba) abzuwenden bricht das Gebet.'),
        _InvalidatorItem(title: '4. Übermäßige Bewegung (Amal-i Kathir)', description: 'Viele gebetsfremde Bewegungen hintereinander machen das Gebet ungültig.'),
        _InvalidatorItem(title: '5. Lachen & Ungültigwerden des Wudu', description: 'Hörbares Lachen oder der Verlust des Wudu während des Gebets machen das Gebet ungültig.'),
        _InvalidatorItem(title: '6. Auslassen einer Säule (Rukn)', description: 'Das Auslassen von Ruku, Sajda oder einer anderen Pflichtsäule macht das Gebet ungültig.'),
      ];
    }

    if (lang == 'fr') {
      return const [
        _InvalidatorItem(title: '1. Parler pendant la prière', description: 'Prononcer volontairement ou par erreur des paroles profanes annule la prière.'),
        _InvalidatorItem(title: '2. Manger ou boire', description: 'Manger ou boire quoi que ce soit pendant la prière l\'annule.'),
        _InvalidatorItem(title: '3. Se détourner de la Qibla', description: 'Détourner la poitrine de la direction de la Kaaba sans excuse valide annule la prière.'),
        _InvalidatorItem(title: '4. Mouvements excessifs', description: 'Faire de nombreux gestes étrangers à la prière de façon continue annule la prière.'),
        _InvalidatorItem(title: '5. Rire ou perdre les ablutions', description: 'Rire à haute voix ou perdre son wudu pendant la prière l\'annule immédiatement.'),
        _InvalidatorItem(title: '6. Omettre un pilier', description: 'Omettre le Ruku, le Sujud ou tout autre pilier obligatoire rend la prière invalide.'),
      ];
    }

    if (lang == 'es') {
      return const [
        _InvalidatorItem(title: '1. Hablar durante la oración', description: 'Decir palabras mundanas intencionalmente o por error anula la oración.'),
        _InvalidatorItem(title: '2. Comer o beber', description: 'Comer o beber cualquier cosa durante la oración la invalida.'),
        _InvalidatorItem(title: '3. Desviarse de la Qibla', description: 'Girar el pecho fuera de la dirección de la Kaaba sin excusa válida anula la oración.'),
        _InvalidatorItem(title: '4. Movimientos excesivos', description: 'Realizar movimientos continuos ajenos a la oración la invalida.'),
        _InvalidatorItem(title: '5. Reír o perder el wudu', description: 'Reír en voz alta o perder el wudu durante la oración la anula.'),
        _InvalidatorItem(title: '6. Omitir un pilar obligatorio', description: 'Omitir el Ruku, el Sujud o la cobertura del Awrah anula la oración.'),
      ];
    }

    if (lang == 'id') {
      return const [
        _InvalidatorItem(title: '1. Berbicara dengan Sengaja', description: 'Mengucapkan kata-kata selain bacaan shalat secara sengaja membatalkan shalat.'),
        _InvalidatorItem(title: '2. Makan atau Minum', description: 'Makan atau minum meskipun sedikit saat shalat membatalkan shalat.'),
        _InvalidatorItem(title: '3. Membelakangi Kiblat', description: 'Memalingkan dada dari arah kiblat tanpa uzur membatalkan shalat.'),
        _InvalidatorItem(title: '4. Banyak Bergerak Berturut-turut', description: 'Melakukan gerakan di luar gerakan shalat secara terus-menerus membatalkan shalat.'),
        _InvalidatorItem(title: '5. Tertawa & Batal Wudhu', description: 'Tertawa terbahak-bahak atau batal wudhu di tengah shalat membatalkan shalat.'),
        _InvalidatorItem(title: '6. Meninggalkan Rukun Shalat', description: 'Meninggalkan salah satu rukun seperti rukuk atau sujud, atau terbuka aurat, membatalkan shalat.'),
      ];
    }

    if (lang == 'it') {
      return const [
        _InvalidatorItem(title: '1. Parlare durante la preghiera', description: 'Pronunciare parole mondane intenzionalmente o per errore annulla la preghiera.'),
        _InvalidatorItem(title: '2. Mangiare o bere', description: 'Mangiare o bere qualsiasi cosa durante la preghiera la annulla.'),
        _InvalidatorItem(title: '3. Allontanarsi dalla Qibla', description: 'Girare il petto dalla direzione della Kaaba senza valida scusa annulla la preghiera.'),
        _InvalidatorItem(title: '4. Movimenti eccessivi', description: 'Fare molti movimenti estranei alla preghiera in modo continuo la annulla.'),
        _InvalidatorItem(title: '5. Ridere o perdere il wudu', description: 'Ridere ad alta voce o perdere il wudu durante la preghiera la annulla.'),
        _InvalidatorItem(title: '6. Omettere un pilastro', description: 'Omettere il Ruku, il Sujud o un altro pilastro obbligatorio invalida la preghiera.'),
      ];
    }

    if (lang == 'ru') {
      return const [
        _InvalidatorItem(title: '1. Разговор во время намаза', description: 'Произнесение мирских слов намеренно или случайно нарушает намаз.'),
        _InvalidatorItem(title: '2. Еда или питье', description: 'Прием пищи или воды во время намаза делает его недействительным.'),
        _InvalidatorItem(title: '3. Отворачивание от Киблы', description: 'Поворот груди в сторону от Каабы без уважительной причины нарушает намаз.'),
        _InvalidatorItem(title: '4. Лишние движения (Амаль Касир)', description: 'Частые и непрерывные движения, не относящиеся к намазу, нарушают его.'),
        _InvalidatorItem(title: '5. Смех и нарушение омовения', description: 'Громкий смех или потеря омовения (вуду) во время намаза нарушают намаз.'),
        _InvalidatorItem(title: '6. Пропуск столпа (рукна)', description: 'Пропуск руку, сужду или другого обязательного столпа делает намаз недействительным.'),
      ];
    }

    if (lang == 'ur') {
      return const [
        _InvalidatorItem(title: '1. نماز میں بات چیت کرنا', description: 'جان بوجھ کر یا بھولے سے دنیاوی بات کرنا نماز کو توڑ دیتا ہے۔'),
        _InvalidatorItem(title: '2. کچھ کھانا یا پینا', description: 'نماز کی حالت میں تھوڑا سا بھی کھانے یا پینے سے نماز ٹوٹ جاتی ہے۔'),
        _InvalidatorItem(title: '3. قبلہ سے سینہ پھیرنا', description: 'بغیر کسی شرعی عذر کے قبلہ کی سمت سے سینہ پھیر لینا نماز کو توڑ دیتا ہے۔'),
        _InvalidatorItem(title: '4. عملِ کثیر (زیادہ حرکت کرنا)', description: 'نماز سے باہر کی ایسی مسلسل حرکات کرنا کہ دیکھنے والا سمجھے یہ نماز نہیں پڑھ رہا، نماز توڑ دیتا ہے۔'),
        _InvalidatorItem(title: '5. ہنسنا یا وضو ٹوٹ جانا', description: 'آواز سے ہنسنا یا نماز کے دوران وضو ٹوٹ جانا نماز کو باطل کر دیتا ہے۔'),
        _InvalidatorItem(title: '6. کسی فرض رکن کا ترک کرنا', description: 'رکوع، سجدہ یا کسی رکن کو چھوڑ دینا یا ستر کھل جانا نماز کو فاسد کر دیتا ہے۔'),
      ];
    }

    // English
    return const [
      _InvalidatorItem(
        title: '1. Speaking During Prayer',
        description: 'Uttering worldly words intentionally or by mistake invalidates the prayer.',
      ),
      _InvalidatorItem(
        title: '2. Eating or Drinking',
        description: 'Eating or drinking anything (even a small amount) during prayer invalidates it.',
      ),
      _InvalidatorItem(
        title: '3. Turning Away from the Qiblah',
        description: 'Turning the chest away from the direction of the Kaaba without a valid excuse breaks the prayer.',
      ),
      _InvalidatorItem(
        title: '4. Excessive Movement (Amal Kathir)',
        description: 'Performing continuous non-prayer movements such that an observer would think one is not praying invalidates the prayer.',
      ),
      _InvalidatorItem(
        title: '5. Laughing',
        description: 'Laughing audibly invalidates the prayer in all schools (and in Hanafi, laughing aloud also breaks wudu).',
      ),
      _InvalidatorItem(
        title: '6. Breaking Wudu',
        description: 'If anything that invalidates wudu occurs during the prayer, the prayer becomes invalid immediately.',
      ),
      _InvalidatorItem(
        title: '7. Omitting a Pillar (Rukn)',
        description: 'Omitting bowing, prostration, or uncovering the Awrah for an extended period invalidates the prayer.',
      ),
    ];
  }

  List<_InvalidatorItem> _getMakruhAndSahwItems(Mezhep mezhep, String lang) {
    final name = _getMezhepShortName(mezhep, lang);
    if (lang == 'tr') {
      return [
        _InvalidatorItem(
          title: '1. Sehiv Secdesi Nasıl Yapılır? ($name)',
          description: mezhep == Mezhep.hanafi
              ? 'Hanefî mezhebinde son oturuşta sadece Ettehiyyâtü okunup sağ tarafa selam verildikten sonra iki defa secdeye gidilir (Allahu Ekber denilerek), ardından tekrar oturulup Ettehiyyâtü, Salli-Bârik ve Rabbenâ okunarak iki tarafa selam verilir.'
              : (mezhep == Mezhep.maliki
                  ? 'Mâlikî mezhebinde namazda bir eksiklik varsa selamdan ÖNCE iki secde yapılıp selam verilir; fazlalık varsa selamdan SONRA iki secde yapılıp tekrar teşehhüd ve selam verilir.'
                  : '$name mezhebinde sehiv secdesi son oturuşta tahiyyat ve salli-bârik okunduktan sonra selam vermeden ÖNCE iki secde olarak yapılır, ardından selam verilir.'),
          isMezhepSpecific: true,
        ),
        const _InvalidatorItem(
          title: '2. İlk Oturuşu (Ka\'de-i Ûlâ) Unutmak',
          description: 'Dört veya üç rekâtlı namazların ikinci rekâtından sonra oturmayı unutup ayağa kalkıldığında: tam doğrulmadan hatırlanırsa geri oturulur (sehiv secdesi gerekmez); tamamen ayağa kalkılmışsa geri oturulmaz, namazın sonunda sehiv secdesi yapılır.',
        ),
        const _InvalidatorItem(
          title: '3. Fatiha, Zamm-ı Sure veya Vacibi Unutmak',
          description: 'Hanefî mezhebinde farz namazların ilk iki rekâtında Fatiha\'yı veya zamm-ı sureyi unutmak, rükû/secde sırasını şaşırmak ya da sesli okunacak yerde gizli (veya tersini) okumak sehiv secdesi gerektirir. Şâfiî\'de Fatiha farz olduğu için unutulursa o rekât sayılmaz.',
        ),
        const _InvalidatorItem(
          title: '4. Rekât Sayısında Şüpheye Düşmek',
          description: 'Namazda 2 mi yoksa 3 rekât mı kıldığından şüphe eden kişi, önce galip zannına göre hareket eder; eğer ikisi de eşitse az olanı (2\'yi) esas alır ve namazı tamamlayıp sonunda sehiv secdesi yapar.',
        ),
        const _InvalidatorItem(
          title: '5. Sıkışık Hâlde Namaza Durmak (Mekruh)',
          description: 'İdrar, dışkı veya yel sıkıştırması varken namaza durmak huşûyu bozduğu için tahrîmen mekruhtur. Önce abdest tazelenip ihtiyaç giderilmelidir.',
        ),
        const _InvalidatorItem(
          title: '6. Gözleri Yummak veya Etrafa Bakmak (Mekruh)',
          description: 'Namazda göğsü çevirmeden göz ucuyla sağa sola bakmak veya dikkati dağıtacak bir sebep yokken gözleri tamamen yummak mekruhtur. Bakışlar ayakta secde yerine, rükûda ayaklara, oturuşta kucağa çevrilir.',
        ),
        const _InvalidatorItem(
          title: '7. Elbise, Sakal veya Parmaklarla Oynamak (Mekruh)',
          description: 'Namaz içinde özürsüz olarak elbiseyi düzeltmek, saat/yüzükle oynamak, parmak çıtlatmak, kolları sıvamak veya secde yerindeki tozu/taşı üfleyip silmek mekruhtur (namazı bozmaz ama sevabını azaltır).',
        ),
        const _InvalidatorItem(
          title: '8. Canlı Resmi Bulunan Yerde / Kıyafetle Kılmak (Mekruh)',
          description: 'Üzerinde canlı (insan veya hayvan) resmi olan kıyafetle namaz kılmak ya da kıble yönünde tam karşıda canlı resmi/heykeli bulunması mekruhtur.',
        ),
        const _InvalidatorItem(
          title: '9. Abdestin Sünnet ve Âdâbı (İlmihal Hatırlatması)',
          description: 'Abdeste besmele ile başlamak, misvak kullanmak, azaları üçer defa yıkamak, sağdan başlamak, suyu israf etmemek ve kıbleye dönük abdest almak sünnettir. Namazı geciktirmemek ve vaktin başında kılmak en faziletli ameldir.',
        ),
      ];
    }

    return [
      _InvalidatorItem(
        title: '1. Prostration of Forgetfulness (Sujud al-Sahw — $name)',
        description: mezhep == Mezhep.hanafi
            ? 'In the Hanafi school, after reciting Tashahhud in the final sitting, give salam to the right, perform two prostrations, re-sit to recite Tashahhud, Salawat & Dua, then end with salam.'
            : (mezhep == Mezhep.maliki
                ? 'In the Maliki school, perform two prostrations BEFORE salam for an omission, and AFTER salam for an addition (followed by another Tashahhud & salam).'
                : 'In the $name school, perform two prostrations right BEFORE giving the final salam.'),
        isMezhepSpecific: true,
      ),
      const _InvalidatorItem(
        title: '2. Forgetting the First Sitting or a Pillar/Wajib',
        description: 'If you stand up forgetting the first sitting and have fully stood, do not sit back down; complete the prayer and perform Sujud al-Sahw at the end.',
      ),
      const _InvalidatorItem(
        title: '3. Doubting the Number of Rak\'ahs',
        description: 'When uncertain between two numbers (e.g., 2 or 3 rak\'ahs), build upon certainty (the lesser number), complete the prayer, and perform Sujud al-Sahw.',
      ),
      const _InvalidatorItem(
        title: '4. Disliked Acts (Makruh) in Prayer',
        description: 'Praying while suppressing the urge to use the restroom, looking around unnecessarily, closing eyes without reason, cracking knuckles, or fiddling with clothes reduces the reward of prayer.',
      ),
    ];
  }

  String _getFourSchoolsSubtitle(String lang) {
    switch (lang) {
      case 'tr': return 'Dört Mezhebe Göre';
      case 'de': return 'Nach vier Rechtsschulen';
      case 'fr': return 'Selon les quatre écoles';
      case 'es': return 'Según las cuatro escuelas';
      case 'id': return 'Menurut Empat Mazhab';
      case 'ru': return 'По четырем мазхабам';
      case 'it': return 'Secondo le quattro scuole';
      case 'ur': return 'چاروں فقہی مذاہب کے مطابق';
      default: return 'According to Four Schools';
    }
  }

  String _getBannerTitle(Mezhep m, String lang) {
    final name = _getMezhepShortName(m, lang);
    switch (lang) {
      case 'tr': return '$name Mezhebine Göre';
      case 'de': return 'Nach $name-Rechtsschule';
      case 'fr': return 'Selon l\'école $name';
      case 'es': return 'Según la escuela $name';
      case 'id': return 'Menurut Mazhab $name';
      case 'ru': return 'По мазхабу $name';
      case 'it': return 'Secondo la scuola $name';
      case 'ur': return 'فقہ $name کے مطابق';
      default: return 'According to $name School';
    }
  }

  String _getBannerDesc(Mezhep m, String lang, int tab) {
    final name = _getMezhepShortName(m, lang);
    if (lang == 'tr') {
      if (tab == 0) {
        return 'Abdesti bozan haller $name mezhebinin fıkhî hükümlerine göre aşağıda detaylıca açıklanmıştır.';
      } else if (tab == 1) {
        return 'Namazı geçersiz kılan durumlar $name mezhebine göre aşağıda detaylıca açıklanmıştır.';
      }
      return 'Sehiv secdesi, namazın mekruhları ve ilmihal ölçüleri $name mezhebine göre aşağıda özetlenmiştir.';
    }
    if (tab == 2) {
      return 'Sujud al-Sahw and disliked (Makruh) acts according to the $name school are summarized below.';
    }
    if (lang == 'de') {
      return tab == 0
          ? 'Die Umstände, die Wudu nach $name ungültig machen, werden unten erklärt.'
          : 'Die Handlungen, die das Gebet nach $name ungültig machen, sind unten aufgeführt.';
    }
    if (lang == 'fr') {
      return tab == 0
          ? 'Les actes annulant le wudu selon l\'école $name sont détaillés ci-dessous.'
          : 'Les actes annulant la prière selon l\'école $name sont détaillés ci-dessous.';
    }
    if (lang == 'es') {
      return tab == 0
          ? 'Las situaciones que anulan el wudu según la escuela $name se detallan a continuación.'
          : 'Las acciones que invalidan la oración según la escuela $name se detallan abajo.';
    }
    if (lang == 'id') {
      return tab == 0
          ? 'Hal-hal yang membatalkan wudhu menurut mazhab $name dijelaskan secara rinci di bawah ini.'
          : 'Hal-hal yang membatalkan shalat menurut mazhab $name dijelaskan secara rinci di bawah ini.';
    }
    if (lang == 'it') {
      return tab == 0
          ? 'Le situazioni che annullano il wudu secondo la scuola $name sono spiegate di seguito.'
          : 'Le azioni che invalidano la preghiera secondo la scuola $name sono spiegate di seguito.';
    }
    if (lang == 'ru') {
      return tab == 0
          ? 'Обстоятельства, нарушающие омовение по мазхабу $name, подробно описаны ниже.'
          : 'Действия, нарушающие намаз по мазхабу $name, подробно описаны ниже.';
    }
    if (lang == 'ur') {
      return tab == 0
          ? 'فقہ $name کے مطابق وضو توڑنے والی صورتیں نیچے تفصیل سے بیان کی گئی ہیں۔'
          : 'فقہ $name کے مطابق نماز فاسد کرنے والی چیزیں نیچے تفصیل سے بیان کی گئی ہیں۔';
    }
    return tab == 0
        ? 'Situations that invalidate wudu according to the $name school are detailed below.'
        : 'Actions that invalidate prayer according to the $name school are detailed below.';
  }

  String _getFooterNote(Mezhep m, String lang) {
    final name = _getMezhepShortName(m, lang);
    switch (lang) {
      case 'tr': return 'Not: Bu bilgiler, $name mezhebine göre hazırlanmıştır. Diğer mezhepler için farklı hükümler geçerli olabilir.';
      case 'de': return 'Hinweis: Diese Angaben gelten für die $name-Rechtsschule. In anderen Rechtsschulen können Abweichungen bestehen.';
      case 'fr': return 'Note : Ces informations concernent l\'école $name. D\'autres écoles peuvent avoir des avis différents.';
      case 'es': return 'Nota: Esta información corresponde a la escuela $name. Otras escuelas pueden tener normas distintas.';
      case 'id': return 'Catatan: Informasi ini disusun menurut mazhab $name. Mazhab lain mungkin memiliki ketentuan berbeda.';
      case 'ru': return 'Примечание: Информация подготовлена по мазхабу $name. В других мазхабах возможны отличия.';
      case 'it': return 'Nota: Queste informazioni seguono la scuola $name. Altre scuole possono prevedere norme diverse.';
      case 'ur': return 'نوٹ: یہ معلومات فقہ $name کے مطابق تیار کی گئی ہیں۔ دیگر مذاہب میں بعض احکام مختلف ہو سکتے ہیں۔';
      default: return 'Note: This information is prepared according to the $name school. Different rulings may apply in other schools.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final lang = appProvider.languageCode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 360;
    final isLarge = screenWidth >= 410;
    final hPad = isCompact ? 12.0 : (isLarge ? 20.0 : 16.0);

    final items = _selectedTab == 0
        ? _getWuduInvalidators(_activeMezhep, lang)
        : (_selectedTab == 1
            ? _getPrayerInvalidators(_activeMezhep, lang)
            : _getMakruhAndSahwItems(_activeMezhep, lang));

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : const Color(0xFFFAF4E1),
      body: Stack(
        children: [
          // Subtle bottom mosque silhouette accent
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Opacity(
                opacity: isDark ? 0.04 : 0.06,
                child: Icon(
                  Icons.mosque_rounded,
                  size: isCompact ? 120 : 150,
                  color: AppColors.darkEmerald,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // 1. Custom Ornate Header (Back button + Centered Serif Title + Gold-lined Subtitle)
                Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 10, hPad, 8),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          width: isCompact ? 36 : 40,
                          height: isCompact ? 36 : 40,
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurface : Colors.white.withValues(alpha: 0.92),
                            shape: BoxShape.circle,
                            boxShadow: isDark
                                ? null
                                : [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.06),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                          ),
                          child: Icon(
                            Icons.arrow_back_rounded,
                            size: isCompact ? 18 : 20,
                            color: isDark ? Colors.white : AppColors.darkEmerald,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _getPageTitle(lang),
                                maxLines: 1,
                                style: TextStyle(
                                  fontFamily: 'serif',
                                  fontSize: isCompact ? 19 : 21,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                  color: isDark ? Colors.white : AppColors.darkEmerald,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 1,
                                    margin: const EdgeInsets.only(right: 8, left: 14),
                                    color: AppColors.premiumGold.withValues(alpha: 0.55),
                                  ),
                                ),
                                Text(
                                  _getFourSchoolsSubtitle(lang),
                                  style: TextStyle(
                                    fontSize: isCompact ? 11.5 : 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? AppColors.premiumGold : AppColors.darkEmerald.withValues(alpha: 0.85),
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    height: 1,
                                    margin: const EdgeInsets.only(left: 8, right: 14),
                                    color: AppColors.premiumGold.withValues(alpha: 0.55),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: isCompact ? 44 : 48), // Balance the back button
                    ],
                  ),
                ),

                // 2. Scrollable Body (Mezhep pills + Tab + Mosque Banner + List + Footer Note)
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 24),
                    children: [
                      // 4 Mezhep Pill Buttons
                      Row(
                        children: Mezhep.values.map((m) {
                          final isSelected = m == _activeMezhep;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: GestureDetector(
                                onTap: () => setState(() {
                                  _activeMezhep = m;
                                  _expandedIndex = null;
                                }),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: EdgeInsets.symmetric(vertical: isCompact ? 8.5 : 10),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.darkEmerald
                                        : (isDark ? AppColors.darkSurface : const Color(0xFFFDF9ED)),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.darkEmerald
                                          : AppColors.champagneGold.withValues(alpha: 0.35),
                                    ),
                                    boxShadow: isSelected
                                        ? [
                                            BoxShadow(
                                              color: AppColors.darkEmerald.withValues(alpha: 0.25),
                                              blurRadius: 8,
                                              offset: const Offset(0, 3),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  alignment: Alignment.center,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4),
                                      child: Text(
                                        _getMezhepShortName(m, lang),
                                        style: TextStyle(
                                          fontSize: isCompact ? 12 : 13,
                                          fontWeight: FontWeight.bold,
                                          color: isSelected
                                              ? Colors.white
                                              : (isDark ? Colors.white70 : AppColors.darkEmerald),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),

                      // 3. Three-Tab Switcher (Abdesti Bozanlar / Namazı Bozanlar / Sehiv & Mekruh)
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : const Color(0xFFFDF9ED),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.champagneGold.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() {
                                  _selectedTab = 0;
                                  _expandedIndex = null;
                                }),
                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: isCompact ? 8.5 : 10),
                                  decoration: BoxDecoration(
                                    color: _selectedTab == 0 ? AppColors.emeraldGreen : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4),
                                      child: Text(
                                        _getWuduTabLabel(lang),
                                        style: TextStyle(
                                          fontSize: isCompact ? 11.2 : (isLarge ? 13 : 12.2),
                                          fontWeight: FontWeight.bold,
                                          color: _selectedTab == 0
                                              ? Colors.white
                                              : (isDark ? Colors.white70 : AppColors.darkEmerald),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() {
                                  _selectedTab = 1;
                                  _expandedIndex = null;
                                }),
                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: isCompact ? 8.5 : 10),
                                  decoration: BoxDecoration(
                                    color: _selectedTab == 1 ? AppColors.emeraldGreen : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4),
                                      child: Text(
                                        _getPrayerTabLabel(lang),
                                        style: TextStyle(
                                          fontSize: isCompact ? 11.2 : (isLarge ? 13 : 12.2),
                                          fontWeight: FontWeight.bold,
                                          color: _selectedTab == 1
                                              ? Colors.white
                                              : (isDark ? Colors.white70 : AppColors.darkEmerald),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() {
                                  _selectedTab = 2;
                                  _expandedIndex = null;
                                }),
                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: isCompact ? 8.5 : 10),
                                  decoration: BoxDecoration(
                                    color: _selectedTab == 2 ? AppColors.emeraldGreen : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4),
                                      child: Text(
                                        _getMakruhSahwTabLabel(lang),
                                        style: TextStyle(
                                          fontSize: isCompact ? 11.2 : (isLarge ? 13 : 12.2),
                                          fontWeight: FontWeight.bold,
                                          color: _selectedTab == 2
                                              ? Colors.white
                                              : (isDark ? Colors.white70 : AppColors.darkEmerald),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 4. Responsive Mosque Banner Card (Outer cream frame + strict left-aligned mosque fade, never overlaps text)
                      Container(
                        padding: EdgeInsets.all(isCompact ? 4 : 5),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : const Color(0xFFFFFCF2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.champagneGold.withValues(alpha: 0.45),
                            width: 1,
                          ),
                          boxShadow: isDark
                              ? null
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: Container(
                          constraints: BoxConstraints(
                            minHeight: isCompact ? 108 : (isLarge ? 128 : 118),
                          ),
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1A2822) : const Color(0xFFE7EFE0),
                            borderRadius: BorderRadius.circular(15.5),
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final bannerWidth = constraints.maxWidth;
                              final mosqueAreaWidth = bannerWidth * (isCompact ? 0.42 : 0.44);
                              return IntrinsicHeight(
                                child: Stack(
                                  children: [
                                    // Mosque kept strictly on the left side so it never collides with text
                                    Positioned(
                                      left: 0,
                                      top: 0,
                                      bottom: 0,
                                      width: mosqueAreaWidth + 24,
                                      child: Image.asset(
                                        'assets/images/mezhep_banner_cami.png',
                                        fit: BoxFit.cover,
                                        alignment: Alignment.centerLeft,
                                      ),
                                    ),
                                    // Smooth horizontal blend from mosque into clean sage-cream text background
                                    Positioned.fill(
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.centerLeft,
                                            end: Alignment.centerRight,
                                            colors: isDark
                                                ? [
                                                    Colors.black.withValues(alpha: 0.15),
                                                    const Color(0xFF1A2822).withValues(alpha: 0.92),
                                                    const Color(0xFF1A2822),
                                                  ]
                                                : [
                                                    Colors.transparent,
                                                    const Color(0xFFE7EFE0).withValues(alpha: 0.85),
                                                    const Color(0xFFEBF2E4),
                                                  ],
                                            stops: const [0.30, 0.45, 0.54],
                                          ),
                                        ),
                                      ),
                                    ),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        SizedBox(width: mosqueAreaWidth - 6),
                                        // Ornate vertical gold divider with center diamond
                                        Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                child: Container(
                                                  width: 1.3,
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      begin: Alignment.topCenter,
                                                      end: Alignment.bottomCenter,
                                                      colors: [
                                                        AppColors.premiumGold.withValues(alpha: 0.15),
                                                        AppColors.premiumGold.withValues(alpha: 0.85),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.symmetric(vertical: 3),
                                                child: Transform.rotate(
                                                  angle: 0.785398,
                                                  child: Container(
                                                    width: 6,
                                                    height: 6,
                                                    decoration: BoxDecoration(
                                                      color: AppColors.premiumGold,
                                                      borderRadius: BorderRadius.circular(1),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: Container(
                                                  width: 1.3,
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      begin: Alignment.topCenter,
                                                      end: Alignment.bottomCenter,
                                                      colors: [
                                                        AppColors.premiumGold.withValues(alpha: 0.85),
                                                        AppColors.premiumGold.withValues(alpha: 0.15),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: Padding(
                                            padding: EdgeInsets.fromLTRB(
                                              isCompact ? 9 : (isLarge ? 14 : 11),
                                              isCompact ? 11 : 13,
                                              isCompact ? 10 : (isLarge ? 16 : 13),
                                              isCompact ? 11 : 13,
                                            ),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  alignment: Alignment.centerLeft,
                                                  child: Text(
                                                    _getBannerTitle(_activeMezhep, lang),
                                                    maxLines: 1,
                                                    style: TextStyle(
                                                      fontFamily: 'serif',
                                                      fontSize: isCompact ? 14 : (isLarge ? 16.5 : 15.2),
                                                      fontWeight: FontWeight.w700,
                                                      color: isDark ? AppColors.premiumGold : AppColors.darkEmerald,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 5),
                                                Text(
                                                  _getBannerDesc(_activeMezhep, lang, _selectedTab),
                                                  style: TextStyle(
                                                    fontSize: isCompact ? 10.6 : (isLarge ? 12.0 : 11.2),
                                                    height: 1.34,
                                                    fontWeight: FontWeight.w500,
                                                    color: isDark
                                                        ? Colors.white.withValues(alpha: 0.92)
                                                        : AppColors.darkEmerald.withValues(alpha: 0.9),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 5. Expandable Cards List (airy, breathable typography & smooth expansion)
                      ...List.generate(items.length, (index) {
                        final item = items[index];
                        final bool isExpanded = _expandedIndex == index;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _expandedIndex = isExpanded ? null : index;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: EdgeInsets.symmetric(
                              horizontal: isCompact ? 14 : 18,
                              vertical: isCompact ? 14 : 16,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurface
                                  : (isExpanded ? const Color(0xFFFFFDF7) : const Color(0xFFFFFCF3)),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isExpanded
                                    ? AppColors.emeraldGreen.withValues(alpha: 0.45)
                                    : (item.isMezhepSpecific
                                        ? AppColors.premiumGold.withValues(alpha: 0.55)
                                        : AppColors.champagneGold.withValues(alpha: 0.26)),
                                width: isExpanded ? 1.3 : 1,
                              ),
                              boxShadow: isDark
                                  ? null
                                  : [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: isExpanded ? 0.05 : 0.025),
                                        blurRadius: isExpanded ? 10 : 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                            ),
                            child: Row(
                              crossAxisAlignment: isExpanded ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: AnimatedSize(
                                    duration: const Duration(milliseconds: 220),
                                    curve: Curves.easeInOut,
                                    alignment: Alignment.topLeft,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        if (item.isMezhepSpecific) ...[
                                          Padding(
                                            padding: const EdgeInsets.only(bottom: 5),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Container(
                                                  width: 6,
                                                  height: 6,
                                                  decoration: BoxDecoration(
                                                    color: AppColors.premiumGold,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Flexible(
                                                  child: Text(
                                                    _getMezhepBadgeText(lang, _activeMezhep),
                                                    style: TextStyle(
                                                      fontSize: 10.8,
                                                      fontWeight: FontWeight.w600,
                                                      letterSpacing: 0.15,
                                                      color: isDark
                                                          ? AppColors.premiumGold
                                                          : const Color(0xFF967527),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                        Text(
                                          item.title,
                                          style: TextStyle(
                                            fontSize: isCompact ? 14.5 : 15.2,
                                            height: 1.32,
                                            fontWeight: FontWeight.w700,
                                            color: isDark ? Colors.white : AppColors.darkEmerald,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          item.description,
                                          maxLines: isExpanded ? null : 2,
                                          overflow: isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: isExpanded
                                                ? (isCompact ? 12.8 : 13.4)
                                                : (isCompact ? 12.2 : 12.8),
                                            height: isExpanded ? 1.52 : 1.45,
                                            color: isDark
                                                ? Colors.white70
                                                : (isExpanded
                                                    ? const Color(0xFF33403A)
                                                    : const Color(0xFF55635C)),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Padding(
                                  padding: EdgeInsets.only(top: isExpanded ? 2 : 0),
                                  child: Container(
                                    width: isCompact ? 28 : 30,
                                    height: isCompact ? 28 : 30,
                                    decoration: BoxDecoration(
                                      color: isExpanded
                                          ? AppColors.darkEmerald
                                          : (isDark ? Colors.white12 : const Color(0xFFE5EFE0)),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isExpanded ? Icons.keyboard_arrow_down_rounded : Icons.chevron_right_rounded,
                                      color: isExpanded
                                          ? Colors.white
                                          : (isDark ? AppColors.premiumGold : AppColors.darkEmerald),
                                      size: isCompact ? 18 : 20,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),

                      const SizedBox(height: 8),

                      // 6. Bottom Info Note Box
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isCompact ? 13 : 16,
                          vertical: isCompact ? 12 : 14,
                        ),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : const Color(0xFFF3F4E4),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AppColors.emeraldGreen.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: const BoxDecoration(
                                color: AppColors.darkEmerald,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                'i',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _getFooterNote(_activeMezhep, lang),
                                style: TextStyle(
                                  fontSize: isCompact ? 11.5 : 12,
                                  height: 1.35,
                                  color: isDark ? Colors.white70 : AppColors.darkEmerald,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
