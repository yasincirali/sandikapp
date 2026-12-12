// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'sandık';

  @override
  String get loginTagline => 'Hazineni birlikte büyüt.';

  @override
  String get email => 'E-posta';

  @override
  String get emailInvalid => 'Geçerli bir e-posta gir';

  @override
  String get password => 'Şifre';

  @override
  String get passwordShow => 'Şifreyi göster';

  @override
  String get passwordHide => 'Şifreyi gizle';

  @override
  String get passwordMin6 => 'En az 6 karakter';

  @override
  String get passwordRequired => 'Şifre gerekli';

  @override
  String get rememberMe => 'Beni hatırla';

  @override
  String get forgotPassword => 'Şifremi unuttum';

  @override
  String get signIn => 'Giriş yap';

  @override
  String get noAccountRegister => 'Hesabın yok mu? Kayıt ol';

  @override
  String get register => 'Kayıt ol';

  @override
  String get registerWelcome => 'Sandığına hoş geldin.';

  @override
  String get registerSubtitle => 'Birkaç adımda hesabını oluştur.';

  @override
  String get fullName => 'Ad soyad';

  @override
  String get passwordsMismatch => 'Şifreler eşleşmiyor';

  @override
  String get sifreKuralUzunluk => 'En az 8 karakter';

  @override
  String get sifreKuralHarf => 'En az bir harf';

  @override
  String get sifreKuralRakam => 'En az bir rakam';

  @override
  String get haveAccountSignIn => 'Zaten hesabın var mı? Giriş yap';

  @override
  String get exit => 'Çık';

  @override
  String get tabHome => 'Ana';

  @override
  String get tabPortfolio => 'Portföy';

  @override
  String get tabPerformance => 'Performans';

  @override
  String get tabProfile => 'Profil';

  @override
  String get addAsset => 'Varlık ekle';

  @override
  String get lockTitle => 'sandık kilitli';

  @override
  String get lockFailed => 'Doğrulama yapılamadı. Tekrar dene.';

  @override
  String get lockPrompt => 'Portföyünü görmek için kimliğini doğrula.';

  @override
  String get lockVerifying => 'Doğrulanıyor…';

  @override
  String get lockNoDeviceCredential =>
      'Cihazında ekran kilidi (Face ID, parmak izi ya da şifre) tanımlı değil. Doğrulama yapılamıyor.';

  @override
  String get lockDisableAndContinue => 'Kilidi kapat ve devam et';

  @override
  String get lockSwitchAccount => 'Farklı hesapla giriş yap';

  @override
  String get lockSwitchAccountTitle => 'Oturumu kapat';

  @override
  String get lockSwitchAccountBody =>
      'Bu hesaptan çıkılacak ve giriş ekranına döneceksin. Verilerin silinmez; tekrar giriş yaptığında yerinde olur.';

  @override
  String get unlock => 'Kilidi aç';

  @override
  String get disclaimerTitle => 'Yasal Uyarı';

  @override
  String get disclaimerIntro =>
      'Uygulamayı kullanmaya devam etmek için aşağıdaki yasal uyarıyı oku ve onayla.';

  @override
  String get disclaimerAcceptRow =>
      'Yukarıdaki yasal uyarıyı okudum ve kabul ediyorum.';

  @override
  String get disclaimerMustAccept =>
      'Devam etmek için yasal uyarıyı kabul etmelisin.';

  @override
  String get accept => 'Kabul ediyorum';

  @override
  String get forgotTitle => 'Şifremi unuttum';

  @override
  String get forgotIntro => 'Kod göndereceğimiz e-posta adresini gir.';

  @override
  String get sendCode => 'Kod gönder';

  @override
  String codeSentTo(String email) {
    return '$email adresine kod gönderdik. Kodu ve yeni şifreni gir.';
  }

  @override
  String get code => 'Kod';

  @override
  String get codeInvalid => 'Kod eksik veya geçersiz';

  @override
  String get newPassword => 'Yeni şifre';

  @override
  String get newPasswordRepeat => 'Yeni şifre tekrar';

  @override
  String get updatePassword => 'Şifreyi güncelle';

  @override
  String get tryAnotherEmail => 'Farklı bir e-posta ile tekrar dene';

  @override
  String get passwordUpdatedTitle => 'Şifre güncellendi';

  @override
  String get passwordUpdatedMessage =>
      'Yeni şifrenle giriş yapabilirsin. Şimdi ana ekrana yönlendirileceksin.';

  @override
  String get otpTitle => 'E-postanı doğrula';

  @override
  String get otpExpired => 'Kodun süresi doldu. Yeni kod iste.';

  @override
  String get otpEnterFull => '6 haneli kodun tamamını gir.';

  @override
  String get otpSentTitle => 'Kod gönderildi';

  @override
  String get otpSentMessage => 'Yeni 6 haneli kod e-postana gönderildi.';

  @override
  String get otpExpiredShort => 'Kodun süresi doldu';

  @override
  String otpExpiresIn(String time) {
    return 'Kod $time sonra geçersiz olur';
  }

  @override
  String get sending => 'Gönderiliyor…';

  @override
  String get requestNewCode => 'Yeni kod iste';

  @override
  String get verify => 'Doğrula';

  @override
  String get otpNotReceived => 'Kodu almadın mı? ';

  @override
  String get resend => 'Yeniden gönder';

  @override
  String resendIn(int seconds) {
    return 'Yeniden gönder (${seconds}s)';
  }

  @override
  String get settings => 'Ayarlar';

  @override
  String get settingsAppearance => 'Görünüm';

  @override
  String get settingsNotifications => 'Bildirimler';

  @override
  String get settingsAccount => 'Hesap & güvenlik';

  @override
  String get settingsHelp => 'Yardım & yasal';

  @override
  String get settingsAppearanceSubtitle =>
      'Tema, baz para birimi, dil, yatırımcı seviyesi';

  @override
  String get settingsAccountSubtitle =>
      'Kilit, cihazlar, veri indirme, hesap silme';

  @override
  String get settingsHelpSubtitle =>
      'Sık sorulanlar, bize ulaş, yenilikler ve yasal belgeler';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get language => 'Dil';

  @override
  String get languageSystem => 'Sistem';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageNote =>
      'İngilizce beta: yasal metinler, tanıtım turu ve altın/fon alt kategori adları Türkçe kalır.';

  @override
  String get textSize => 'Yazı boyutu';

  @override
  String get textSizeSmall => 'Küçük';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Büyük';

  @override
  String get textSizeXLarge => 'Çok büyük';

  @override
  String get textSizeNote =>
      'Telefonunun yazı boyutu ayarının üstüne uygulanır. Ekranlar bozulmasın diye büyütmenin bir sınırı var.';

  @override
  String textSizeSemantics(String name) {
    return '$name yazı boyutu';
  }

  @override
  String get investorLevel => 'Yatırımcı seviyesi';

  @override
  String get investorLevelNote =>
      'Yalnızca hangi metriklerin gösterileceğini değiştirir; hesaplar ve verilerin aynı kalır.';

  @override
  String get levelBeginner => 'Başlangıç';

  @override
  String get levelIntermediate => 'Orta';

  @override
  String get levelAdvanced => 'İleri';

  @override
  String get levelIntermediateDesc =>
      'Bugünkü görünüm: teknik sinyaller, yüzdelik dilim, sağlık kartı ve başlangıçtan beri yıllık getiri.';

  @override
  String get levelAdvancedDesc =>
      'Orta + riske göre getiri, alım zamanlamanın etkisi ve düşüşten toparlanma (Özet › 1 yıl).';

  @override
  String get noAssetsYet => 'Henüz varlık eklenmemiş';

  @override
  String get addAssetVazgecBaslik => 'Girdiklerin silinsin mi?';

  @override
  String get addAssetVazgecMetin =>
      'Miktar, komisyon ya da not kaydedilmedi. Çıkarsan kaybolur.';

  @override
  String get addAssetVazgecSil => 'Sil ve çık';

  @override
  String get addAssetVazgecKal => 'Düzenlemeye dön';

  @override
  String get addAssetTitle => 'Varlık ekle';

  @override
  String get editAsset => 'Düzenle';

  @override
  String get add => 'Ekle';

  @override
  String get update => 'Güncelle';

  @override
  String get save => 'Kaydet';

  @override
  String get assetType => 'Varlık türü';

  @override
  String get assetName => 'Varlık adı';

  @override
  String get nameRequired => 'Ad zorunlu';

  @override
  String get quantity => 'Miktar';

  @override
  String get quantityInvalid => 'Geçerli miktar';

  @override
  String get purchasePrice => 'Alış fiyatı';

  @override
  String get optional => '· opsiyonel';

  @override
  String get auto => 'Otomatik';

  @override
  String get invalid => 'Geçersiz';

  @override
  String get commission => 'Komisyon / masraf';

  @override
  String get cannotBeNegative => 'Negatif olamaz';

  @override
  String get allTypes => 'Tümü';

  @override
  String scopeCategory(String label) {
    return 'Kategori: $label';
  }

  @override
  String get retry => 'Tekrar dene';

  @override
  String get cancel => 'Vazgeç';

  @override
  String quickAllChip(String qty) {
    return 'Hepsi ($qty)';
  }

  @override
  String quickLastBuyChip(String miktar) {
    return 'Son alımın · $miktar';
  }

  @override
  String quickLastBuyChipSemantics(String miktar) {
    return 'Son alımın, $miktar';
  }

  @override
  String quickPrincipalChip(String miktar) {
    return 'Anaparam · $miktar';
  }

  @override
  String quickPrincipalChipSemantics(String miktar) {
    return 'Anaparam, $miktar';
  }

  @override
  String get quickPrincipalChipLocked => 'Anaparam';

  @override
  String get quickPrincipalChipLockedSemantics => 'Anaparam, kilitli, Premium';

  @override
  String quickPrincipalNote(String tutar) {
    return 'Bu kadar satarsan maliyetin kadar $tutar eline geçer';
  }

  @override
  String quickAmountQtyApprox(String miktar) {
    return '≈ $miktar';
  }

  @override
  String get quickAmountNeedsPrice => 'Tutarla girmek için birim fiyat gerekli';

  @override
  String get quickHolding => 'Mevcut';

  @override
  String quickAvgShort(String price) {
    return 'ort. $price';
  }

  @override
  String quickSaleGain(String tutar, String yuzde) {
    return 'Bu satıştan kâr $tutar · $yuzde';
  }

  @override
  String quickSaleLoss(String tutar, String yuzde) {
    return 'Bu satıştan zarar $tutar · $yuzde';
  }

  @override
  String quickBuyAvgCost(String yeni, String simdi) {
    return 'Yeni ortalama maliyetin $yeni (şimdi $simdi)';
  }

  @override
  String get fiyatBosIpucu => 'Boş bırakırsan o günün fiyatı yazılır';

  @override
  String get toplamKomisyonDahil => 'komisyon dahil';

  @override
  String get quickTargetAvg => 'Hedef ortalama';

  @override
  String get quickTargetAvgField => 'Hedef ortalama maliyet';

  @override
  String quickTargetAvgResult(String hedef, String adet, String birim) {
    return 'Ortalamayı $hedef seviyesine indirmek için ~$adet $birim';
  }

  @override
  String get quickTargetAvgUnreachable => 'Bu fiyattan bu ortalamaya inilemez.';

  @override
  String get quickTargetAvgFillHint => 'Dokununca miktar alanına yazılır';

  @override
  String get quickSaleFundTaxNote =>
      'Brüt tutar; fon stopajı kârdan kesilebilir.';

  @override
  String get quickUnitPrice => 'Birim fiyat';

  @override
  String get quickTotalCost => 'Toplam maliyet';

  @override
  String get delete => 'Sil';

  @override
  String get sell => 'Sat';

  @override
  String get dividend => 'Temettü';

  @override
  String get profile => 'Profil';

  @override
  String get portfolio => 'Portföy';

  @override
  String get myAssets => 'Varlıklarım';

  @override
  String get watchlist => 'Takip listesi';

  @override
  String get priceUpdateFailed =>
      'Fiyatlar güncellenemedi, eski veriler gösteriliyor.';

  @override
  String offlinePricesAt(String saat, String ek) {
    return 'İnternet yok · fiyatlar $saat\'$ek hâli';
  }

  @override
  String get offlinePricesUnknown => 'İnternet yok · son fiyatlar gösteriliyor';

  @override
  String get otpSentPrefix => '6 haneli kodu\n';

  @override
  String get otpSentSuffix => '\nadresine gönderdik.';

  @override
  String get registerEmailInvalid => 'Geçerli bir e-posta gir.';

  @override
  String get refreshPrices => 'Fiyatları yenile';

  @override
  String get portfolioActivity => 'Portföy hareketleri';

  @override
  String get seeAllTransactions => 'Tüm hareketleri gör';

  @override
  String get signalDeleteFailed =>
      'Bildirim silinemedi. Bağlantını kontrol et.';

  @override
  String get clearAllSignals => 'Tüm sinyalleri temizle';

  @override
  String get clearAllLower => 'Tümünü temizle';

  @override
  String clearAllSignalsBody(int count) {
    return '$count bildirim geçmişe taşınacak. Kalıcı silmek için geçmişteki \"Geçmişi Sil\" düğmesini kullan.';
  }

  @override
  String get clearVerb => 'Temizle';

  @override
  String get clearAllUpper => 'Temizle';

  @override
  String get noActiveSignals => 'Yeni bildirim yok';

  @override
  String get historyUpper => 'Geçmiş';

  @override
  String deleteHistoryCount(int count) {
    return 'Geçmişteki $count bildirimi kalıcı olarak sil';
  }

  @override
  String get deleteHistoryTitle => 'Geçmişi sil';

  @override
  String deleteHistoryBody(int count) {
    return '$count bildirim kalıcı olarak silinecek. Bu işlem geri alınamaz.';
  }

  @override
  String get permanentDeleteUpper => 'Kalıcı sil';

  @override
  String get deleteHistoryButton => 'Geçmişi sil';

  @override
  String get signalNeutral => 'Nötr';

  @override
  String signalDeletedAt(String date) {
    return '$date · silindi';
  }

  @override
  String signalConfidence(int count) {
    return '$count gösterge aynı yönde';
  }

  @override
  String get showBalance => 'Bakiyeyi göster';

  @override
  String get hideBalance => 'Bakiyeyi gizle';

  @override
  String get sortCriterion => 'Sıralama kriteri';

  @override
  String tabSemanticsCount(String label, int count) {
    return '$label, $count varlık';
  }

  @override
  String get noChange => 'Değişim yok';

  @override
  String get buyAction => 'Al';

  @override
  String get sellAction => 'Sat';

  @override
  String get deleteAction => 'Sil';

  @override
  String activeAlertsCount(int count) {
    return '$count aktif fiyat alarmı';
  }

  @override
  String get lastMonth => 'Son 1 ay';

  @override
  String get firstPurchase => 'İlk alış';

  @override
  String get avgCost => 'Ort. maliyet';

  @override
  String get totalCost => 'Toplam maliyet';

  @override
  String get currentValue => 'Güncel tutar';

  @override
  String get dividendReceived => 'Tahsil edilen temettü';

  @override
  String lotSummary(int buys, int sells) {
    String _temp0 = intl.Intl.pluralLogic(
      sells,
      locale: localeName,
      other: '$buys alım · $sells çıkarma',
      zero: '$buys alım',
    );
    return '$_temp0';
  }

  @override
  String get sortMarketValue => 'Piyasa değeri';

  @override
  String get sortHighToLow => 'Büyükten küçüğe';

  @override
  String get sortLowToHigh => 'Küçükten büyüğe';

  @override
  String get sortGainTry => 'Kazanç (TL)';

  @override
  String get sortGainPct => 'Kazanç (%)';

  @override
  String get sortHighestFirst => 'En yüksek önce';

  @override
  String get sortLowestFirst => 'En düşük önce';

  @override
  String get assetFullName => 'Tam adı';

  @override
  String get fundReportTitleUpper => 'Fon karnesi';

  @override
  String fundReportCategory(String category, String count) {
    return '$category · $count fon';
  }

  @override
  String get fundReportPeriod1m => '1 ay';

  @override
  String get fundReportPeriodYtd => 'Yılbaşından beri';

  @override
  String get fundReportPeriod1y => '1 yıl';

  @override
  String fundReportRank(String count, String rank) {
    return '$count fondan $rank.';
  }

  @override
  String fundReportReturnVsMedian(String ret, String median) {
    return 'Getirisi $ret · kategori ortancası $median';
  }

  @override
  String fundReportAboveMedian(String pts) {
    return 'Ortancanın $pts puan üstünde';
  }

  @override
  String fundReportBelowMedian(String pts) {
    return 'Ortancanın $pts puan altında';
  }

  @override
  String get fundReportAtMedian => 'Ortancayla aynı';

  @override
  String get fundReportFootnote =>
      'Kaynak: TEFAS. Geçmiş getiri geleceği göstermez.';

  @override
  String fundReportRisk(String value, String level) {
    return 'Risk değeri $value/7 · $level';
  }

  @override
  String fundReportRiskSemantics(String value, String level) {
    return 'Risk değeri 7 üzerinden $value, $level';
  }

  @override
  String get fundReportRiskLow => 'düşük';

  @override
  String get fundReportRiskMedium => 'orta';

  @override
  String get fundReportRiskHigh => 'yüksek';

  @override
  String fundReportPanelLine(String count, String rank, String period) {
    return 'Kategorisinde $count fondan $rank. ($period)';
  }

  @override
  String get assetTypeStock => 'Hisse';

  @override
  String get assetTypeFund => 'Fon';

  @override
  String get assetTypeFx => 'Döviz';

  @override
  String get assetTypeGold => 'Altın';

  @override
  String get assetTypeCrypto => 'Kripto';

  @override
  String get assetTypeCommodity => 'Emtia';

  @override
  String get assetTypeOther => 'Diğer';

  @override
  String get tickerHintStock =>
      'Örn: THYAO.IS, GARAN.IS  (Borsa İstanbul için .IS ekle)';

  @override
  String get tickerHintFund =>
      'Yahoo Finance kodu yoksa boş bırak, fiyatı elle gir';

  @override
  String get tickerHintFx => 'Örn: USDTRY=X, EURTRY=X, GBPTRY=X';

  @override
  String get tickerHintGold =>
      'Örn: XAUTRY=X (gram altın TL) veya GC=F (ons, USD)';

  @override
  String get tickerHintCrypto => 'Listeden seç, örn. BTC, ETH';

  @override
  String get tickerHintCommodity =>
      'Örn: CL=F (petrol), NG=F (doğalgaz), GC=F (altın ons)';

  @override
  String get tickerHintOther => 'Yahoo Finance sembolü ya da boş bırak';

  @override
  String assetTypeSemantics(String type) {
    return '$type türü';
  }

  @override
  String get miktarModuAdet => 'Adet';

  @override
  String miktarModuTutar(String sembol) {
    return 'Tutar ($sembol)';
  }

  @override
  String miktarModuSemantik(String mod) {
    return 'Miktarı $mod olarak gir';
  }

  @override
  String get tutarAlani => 'Tutar';

  @override
  String get tutarGecersiz => 'Geçerli tutar';

  @override
  String get tutarFiyatGerekli => 'Adet için fiyat gerekli';

  @override
  String tutardanAdetSatiri(String miktar) {
    return 'Hesaplanan miktar: $miktar';
  }

  @override
  String get tutardanAdetFiyatYok =>
      'Fiyat gelince miktar hesaplanır. Fiyatı elle de girebilirsin.';

  @override
  String get fonAdetIpucu =>
      'Bankadaki adet farklıysa adedi düzelt. Fon ertesi gün fiyatıyla alındıysa tarihi o gün seç.';

  @override
  String fiyatBirimBasina(String fiyat) {
    return '$fiyat / birim';
  }

  @override
  String kuyumcuFarkiAltin(String fark, String tutar) {
    return 'Kuyumcu farkı $fark. Bugün bozdursan $tutar.';
  }

  @override
  String kuyumcuFarkiDoviz(String fark, String tutar) {
    return 'Alış-satış farkı $fark. Bugün bozdursan $tutar.';
  }

  @override
  String get tegPaylas => 'Grafiği paylaş';

  @override
  String tegPaylasimMetni(String ad, String donem) {
    return '$ad · $donem · sandık ile çizildi';
  }

  @override
  String tegPaylasimZamani(String zaman) {
    return '$zaman itibarıyla';
  }

  @override
  String tegPaylasimDonem(String aralik, String tarihler) {
    return '$aralik mumlar, $tarihler';
  }

  @override
  String get tegYanCevirIpucu => 'Detaylı grafik için telefonu yan çevir';

  @override
  String tegOzelPanelDikte(String ad) {
    return '$ad · ayrı panel dik ekranda';
  }

  @override
  String get total => 'toplam';

  @override
  String get bulkAdd => 'Toplu ekle';

  @override
  String get symbolHint => 'Sembol yaz (örn: AAPL, THYAO.IS)';

  @override
  String get companyNameHint =>
      'Şirket adı (opsiyonel, sembolden otomatik çekilir)';

  @override
  String goldSemantics(String kind) {
    return '$kind altın';
  }

  @override
  String get commissionNote =>
      'Alım-satım komisyonu maliyete eklenir; kâr/zarar gerçek rakamı gösterir.';

  @override
  String get commissionGold => 'İşçilik / masraf';

  @override
  String get commissionNoteGold =>
      'Kuyumcuya ödediğin işçiliği buraya yaz; gram fiyatı piyasa fiyatıyla kalır, kâr/zarar doğru başlar.';

  @override
  String totalCostTlEquivalent(String amount, String currency, String rate) {
    return '≈ $amount · 1 $currency = $rate';
  }

  @override
  String get totalCostUpper => 'Toplam maliyet';

  @override
  String get transactionDate => 'İşlem tarihi';

  @override
  String get addNote => 'Not ekle';

  @override
  String get notesHint => 'Notların...';

  @override
  String txBalanceChange(String once, String sonra) {
    return '$once → $sonra';
  }

  @override
  String txBalanceSemantics(String once, String sonra) {
    return 'Bakiye $once iken $sonra oldu';
  }

  @override
  String txPortfolioValueChange(String once, String sonra) {
    return 'Portföy $once → $sonra';
  }

  @override
  String txPortfolioValueSemantics(String once, String sonra) {
    return 'Portföy $once iken $sonra oldu';
  }

  @override
  String get txHasNote => 'Not var';

  @override
  String txOpenNote(String name) {
    return '$name işlemi, not ekle';
  }

  @override
  String txOpenNoteWithNote(String name) {
    return '$name işlemi, notu var, notu aç';
  }

  @override
  String txNoteMatchSemantics(String note) {
    return 'Notta geçiyor: $note';
  }

  @override
  String get noteSaved => 'Not kaydedildi';

  @override
  String get noteRemoved => 'Not silindi';

  @override
  String get noteSaveFailed => 'Not kaydedilemedi';

  @override
  String get noteRemove => 'Notu sil';

  @override
  String get txBuyAgain => 'Bunu tekrar al';

  @override
  String get noteNone => 'Bu işleme not yazılmamış.';

  @override
  String get noteAddHint => 'Neden aldın, hedefin ne? Kısa bir not yaz.';

  @override
  String get alertTargetAtCurrent =>
      'Hedef güncel fiyata eşit, alarm hemen çalışır. Biraz üstünü ya da altını yaz.';

  @override
  String get notifTypeDividend => 'Temettü';

  @override
  String get dividendHistoryUpper => 'Son 12 ay temettü';

  @override
  String dividendRecordedTotal(String amount) {
    return 'Kaydettiğin (net): $amount';
  }

  @override
  String dividendYieldOnCost(String pct) {
    return 'Maliyetine göre yıllık verim $pct';
  }

  @override
  String dividendYieldOnCostA11y(String pct) {
    return 'Son 12 ayda kaydettiğin net temettü, bugünkü maliyetinin $pct kadarı. Maliyetine göre yıllık verim.';
  }

  @override
  String get dividendYieldOnCostLocked =>
      'Maliyetine göre yıllık verimin Premium\'da';

  @override
  String eldeTutmaSureYilAy(String yil, String ay) {
    return '$yil yıl $ay ay';
  }

  @override
  String eldeTutmaSureYil(String yil) {
    return '$yil yıl';
  }

  @override
  String eldeTutmaSatiri(String sure, String pct) {
    return '${sure}dır tutuyorsun · yıllık ortalama $pct';
  }

  @override
  String eldeTutmaA11y(String sure, String pct) {
    return '${sure}dır tutuyorsun. Alış, satış ve temettüler hesaba katılınca yıllık ortalama getirin $pct.';
  }

  @override
  String gunlukGetiriSatiri(String tutar) {
    return 'Son 30 günde günde ortalama ~$tutar';
  }

  @override
  String gunlukGetiriA11y(String tutar) {
    return 'Son 30 günde günde ortalama yaklaşık $tutar.';
  }

  @override
  String eldeTutmaKilitli(String sure) {
    return '${sure}dır tutuyorsun · yıllık ortalaman Premium\'da';
  }

  @override
  String eldeTutmaTufeSatiri(String tufe, String reel) {
    return 'Aynı sürede TÜFE yıllık $tufe · reel $reel';
  }

  @override
  String eldeTutmaTufeA11yKazanc(String tufe, String reel) {
    return 'Aynı sürede enflasyon yıllık yüzde $tufe, reel getiri yüzde $reel kazanç.';
  }

  @override
  String eldeTutmaTufeA11yKayip(String tufe, String reel) {
    return 'Aynı sürede enflasyon yıllık yüzde $tufe, reel getiri yüzde $reel kayıp.';
  }

  @override
  String eldeTutmaTufeA11yBasaBas(String tufe) {
    return 'Aynı sürede enflasyon yıllık yüzde $tufe, reel getiri başa baş.';
  }

  @override
  String get fxSplitPrice => 'Fiyattan';

  @override
  String get fxSplitFx => 'Kurdan';

  @override
  String fxSplitA11y(String price, String fx) {
    return 'Kârının fiyattan gelen kısmı $price, kurdan gelen kısmı $fx.';
  }

  @override
  String get fxSplitLocked =>
      'Kârının ne kadarı fiyattan, ne kadarı kurdan: Premium\'da';

  @override
  String get fxSplitMissingRate =>
      'Alış günündeki kur henüz bulunamadı; her gün yeniden denenir';

  @override
  String get fxSplitSheetTitle => 'Kâr nereden geldi';

  @override
  String get fxSplitSheetRate => 'Alış kuru → bugünkü kur';

  @override
  String fxSplitSheetRateValue(String from, String to) {
    return '$from → $to';
  }

  @override
  String fxSplitSheetPriceBody(String gain, String rate) {
    return 'Döviz bazında kâr $gain × alış kuru $rate';
  }

  @override
  String fxSplitSheetFxBody(String value, String diff) {
    return 'Bugünkü döviz değeri $value × kur farkı $diff';
  }

  @override
  String get fxSplitSheetAvg => 'Döviz bazında alış ortalaman → bugün';

  @override
  String fxSplitSheetAvgChange(String pct) {
    return 'Alıştan beri döviz bazında $pct';
  }

  @override
  String get fxSplitSheetTotal => 'İkisinin toplamı: TL kâr';

  @override
  String get fxSplitLockedLoss =>
      'Zararının ne kadarı fiyattan, ne kadarı kurdan: Premium\'da';

  @override
  String fxSplitA11yLoss(String price, String fx) {
    return 'Zararının fiyattan gelen kısmı $price, kurdan gelen kısmı $fx.';
  }

  @override
  String get fxSplitSheetTitleLoss => 'Zarar nereden geldi';

  @override
  String get fxSplitSheetTotalLoss => 'İkisinin toplamı: TL zarar';

  @override
  String get kurVeBasaBasKilitli =>
      'Kurun payı ve başa baş için gereken yükseliş Premium\'da';

  @override
  String get fxSplitOpenHint => 'Hesabın ayrıntısını açar';

  @override
  String get gecmisFiyatlarSatiri => 'Tablo olarak gör';

  @override
  String get gecmisFiyatlarKilitli => 'Geçmiş fiyat tablosu Premium\'da';

  @override
  String gecmisFiyatlarKilitliOzet(String donem, String sayi, String tarih) {
    return '$donem · $sayi kapanış · en yüksek $tarih · tablo Premium\'da';
  }

  @override
  String gecmisFiyatlarSonAlis(String tarih, String pct) {
    return 'Son alışın $tarih · o günden beri $pct';
  }

  @override
  String gecmisFiyatlarAlis(String miktar) {
    return 'Alış · $miktar';
  }

  @override
  String gecmisFiyatlarSatis(String miktar) {
    return 'Satış · $miktar';
  }

  @override
  String get gecmisFiyatlarAlisSatis => 'Alış ve satış';

  @override
  String gecmisFiyatlarIslemA11y(String satir, String islem) {
    return '$satir. Senin işlem günün: $islem';
  }

  @override
  String get gecmisFiyatlarBaslik => 'Geçmiş fiyatlar';

  @override
  String gecmisFiyatlarAltMetin(String donem, String sayi) {
    return '$donem · $sayi kapanış, en yeni üstte';
  }

  @override
  String get gecmisFiyatlarTarih => 'Tarih';

  @override
  String get gecmisFiyatlarKapanis => 'Kapanış';

  @override
  String get gecmisFiyatlarDegisim => 'Değişim';

  @override
  String get gecmisFiyatlarDipnot =>
      'Kapanış o günün son fiyatı; bugünün satırı son fiyattır. Değişim bir önceki kapanışa (alttaki satır) göre.';

  @override
  String gecmisFiyatlarSatirA11y(String tarih, String fiyat, String degisim) {
    return '$tarih, kapanış $fiyat, $degisim';
  }

  @override
  String gecmisFiyatlarArtis(String yuzde) {
    return 'önceki kapanışa göre $yuzde artış';
  }

  @override
  String gecmisFiyatlarDusus(String yuzde) {
    return 'önceki kapanışa göre $yuzde düşüş';
  }

  @override
  String get gecmisFiyatlarDegismedi => 'önceki kapanışla aynı';

  @override
  String get gecmisFiyatlarOncekiYok => 'önceki kapanış yok';

  @override
  String gecmisFiyatlarAltMetinSon(String donem, String sayi) {
    return '$donem · son $sayi kapanış, en yeni üstte';
  }

  @override
  String gecmisFiyatlarAltMetinHaftalik(String donem, String sayi) {
    return '$donem · $sayi haftalık kapanış';
  }

  @override
  String gecmisFiyatlarAltMetinSonHaftalik(String donem, String sayi) {
    return '$donem · son $sayi haftalık kapanış, en yeni üstte';
  }

  @override
  String get gecmisFiyatlarDipnotHaftalik =>
      'Her satır o haftanın son fiyatı; değişim bir önceki haftaya göre.';

  @override
  String gecmisFiyatlarArtisHaftalik(String yuzde) {
    return 'önceki haftaya göre $yuzde artış';
  }

  @override
  String gecmisFiyatlarDususHaftalik(String yuzde) {
    return 'önceki haftaya göre $yuzde düşüş';
  }

  @override
  String get gecmisFiyatlarDegismediHaftalik => 'önceki haftayla aynı';

  @override
  String get gecmisFiyatlarOncekiYokHaftalik => 'önceki hafta yok';

  @override
  String get basaBasIcin => 'Başa baş için';

  @override
  String basaBasYukselmeli(String oran) {
    return '$oran yükselmeli';
  }

  @override
  String basaBasCumle(String oran) {
    return 'Başa baş için $oran yükselmeli';
  }

  @override
  String get basaBasIcinTemettuDahil => 'Başa baş için (temettü dahil)';

  @override
  String basaBasYakin(String oran) {
    return 'Başa başa $oran kaldı';
  }

  @override
  String get basaBasKilitli => 'Başa baş için gereken yükseliş Premium\'da';

  @override
  String get portfoyAcikPozisyonYok => 'Şu an açık pozisyonun yok';

  @override
  String portfoyHedefKayitliKilit(String portfoy) {
    return '$portfoy hedefin kayıtlı · ilerlemesi Premium\'da';
  }

  @override
  String get kopyalaKod => 'Kodu kopyala';

  @override
  String get kopyalaFiyat => 'Fiyatı kopyala';

  @override
  String get kopyalandi => 'Kopyalandı';

  @override
  String get kopyalaIpucu => 'kopyalama seçenekleri';

  @override
  String dividendEventLine(String lot, String perShare) {
    return '$lot lot × $perShare';
  }

  @override
  String dividendGrossAmount(String amount) {
    return '$amount brüt';
  }

  @override
  String get dividendRecorded => 'Kaydedildi';

  @override
  String get dividendRecordAction => 'Kaydet';

  @override
  String get dugmeBasarili => 'Kaydedildi';

  @override
  String get dividendSourceNote =>
      'Kaynak: Yahoo Finance · olay tutarları brüt';

  @override
  String dividendRecordActionA11y(String tarih) {
    return '$tarih temettüsünü kaydet';
  }

  @override
  String dividendSuggestionLine(String ticker, String date) {
    return '$ticker · hak tarihi $date';
  }

  @override
  String dividendSuggestionGross(String lot, String perShare, String gross) {
    return '$lot lot × $perShare = $gross brüt';
  }

  @override
  String dividendWithholdingAssumed(String rate, String cut, String net) {
    return 'Stopaj $rate (−$cut) düşüldü: net $net. Farklıysa düzelt.';
  }

  @override
  String dividendEnterNet(String gross) {
    return 'Brüt $gross. Stopaj sonrası eline geçeni yaz.';
  }

  @override
  String get noteReadOnlyPartner =>
      'Bu kayıt ortağına ait; notunu yalnızca o düzenleyebilir.';

  @override
  String get noteReadOnlyDeleted => 'Silinmiş kaydın notu düzenlenemez.';

  @override
  String get notesSection => 'Notlar';

  @override
  String moreNotesCount(int count) {
    return '+$count not daha · Tüm hareketler\'de';
  }

  @override
  String get searchAssetSymbolOrNote => 'Varlık, sembol veya not ara';

  @override
  String quantitySemantics(String value) {
    return 'Miktar $value';
  }

  @override
  String get quickEntryTitle => 'Hızlı giriş';

  @override
  String get quickEntryHelp =>
      'Her satıra bir varlık yaz. Fiyat opsiyonel; boş bırakırsan güncel fiyat otomatik çekilir.\nÖrn:  100 dolar  /  10 gram altın 4500 lira  /  GARAN 500 adet';

  @override
  String get quickEntryPlaceholder =>
      '100 dolar\n10 gram altın 4500 lira\nGARAN 500 adet 105 lira';

  @override
  String saveNAssets(int count) {
    return '$count varlığı kaydet';
  }

  @override
  String get fillTheForm => 'Formu doldur';

  @override
  String get bistStocks => 'BIST hisseleri';

  @override
  String get pickerInPortfolio => 'Portföyündekiler';

  @override
  String pickerFundReturn1y(String pct) {
    return '1 yıl $pct';
  }

  @override
  String get tefasFunds => 'TEFAS fonları';

  @override
  String get fundsLoading => 'Fonlar yükleniyor...';

  @override
  String get nominalReturnInWindow => 'Bu aralıkta senin getirin';

  @override
  String rangeChip(String start, String end) {
    return '$start - $end';
  }

  @override
  String get rangeToday => 'bugün';

  @override
  String get rangeSinceFirstBuy => 'İlk alımdan bugüne';

  @override
  String sinceCpiWindowEnd(String month) {
    return '$month sonundan bugüne';
  }

  @override
  String get demoBannerTitle => 'Örnek portföy';

  @override
  String get demoBannerSubtitle => 'Varlıklar örnek, fiyatlar canlı';

  @override
  String get demoCreateAccount => 'Hesap oluştur';

  @override
  String get demoExit => 'Örnekten çık';

  @override
  String get demoAccountCardTitle => 'Kendi portföyünü kur';

  @override
  String get demoAccountCardBody =>
      'Burada gördüğün her şey kendi varlıklarınla da çalışır. Varlık eklemek, not ve alarm kaydetmek için hesap oluştur.';

  @override
  String get demoAccountCardSignIn => 'Zaten hesabım var';

  @override
  String get demoSaveSheetTitle => 'Kaydetmek için hesap oluştur';

  @override
  String get demoSaveSheetBody =>
      'Bu bir örnek portföy; burada yaptığın değişiklik kaydedilmez. Kendi portföyünü kurmak için hesap oluştur.';

  @override
  String get demoSaveSheetContinue => 'Örneğe devam et';

  @override
  String get demoPremiumSheetTitle => 'Premium için önce hesap oluştur';

  @override
  String get demoPremiumSheetBody =>
      'Premium hesabına bağlanır, telefonunu değiştirsen de seninle gelir. Örnek portföyde satın alınmaz.';

  @override
  String get fundsEmptyRetry =>
      'Fon listesi şu an alınamadı. Birazdan yeniden dene.';

  @override
  String get fundsLoadFailed => 'Fonlar yüklenemedi';

  @override
  String get searchEllipsis => 'Ara';

  @override
  String get clearSearch => 'Aramayı temizle';

  @override
  String get pickStockPrompt => 'Listeden bir hisse seç ya da sembolünü yaz';

  @override
  String get pickStock => 'Hisse seç';

  @override
  String get pickStockTap => 'Hisse seçmek için dokun...';

  @override
  String get pickFundPrompt => 'Bir fon seç';

  @override
  String get pickFund => 'Fon seç';

  @override
  String get pickFundTap => 'Fon seç';

  @override
  String get noResults => 'Sonuç bulunamadı';

  @override
  String get priceNotAvailable => 'Fiyat bilgisi yok';

  @override
  String get assetFallbackName => 'Varlık';

  @override
  String get commodityHint => 'Örn: Petrol (Brent)';

  @override
  String get identityStock => 'Hisse';

  @override
  String get identityFund => 'Fon';

  @override
  String get identityGoldKind => 'Altın türü';

  @override
  String get goldSearchHint => 'Ara: çeyrek, 22 ayar, reşat…';

  @override
  String get goldTypes => 'Altın türleri';

  @override
  String get goldGroupGram => 'Gram';

  @override
  String get goldGroupZiynet => 'Ziynet';

  @override
  String get goldGroupSikke => 'Sikke';

  @override
  String get goldGroupOns => 'Ons';

  @override
  String get goldUnitGram => 'gr';

  @override
  String get commodityUnitPound => 'libre';

  @override
  String get commodityUnitBarrel => 'varil';

  @override
  String get commodityUnitMmbtu => 'MMBtu';

  @override
  String get commodityOther => 'Diğer (sembol yaz)';

  @override
  String get pickCommodityPrompt => 'Bir emtia seç ya da Diğer ile sembol yaz';

  @override
  String get pickCommodityTap => 'Emtia seç';

  @override
  String get commodityOtherSelected => 'Diğer (sembolü aşağıya yaz)';

  @override
  String commoditySelectedSemantics(String name) {
    return 'Seçili emtia: $name. Değiştirmek için çift dokun.';
  }

  @override
  String get goldUnitOunce => 'ons';

  @override
  String get identityCurrency => 'Para birimi';

  @override
  String get identityCommodity => 'Emtia';

  @override
  String noResultsFor(String q) {
    return '\"$q\" bulunamadı';
  }

  @override
  String get periodDaily => 'Bugün';

  @override
  String get period1W => '1 hf';

  @override
  String get period1M => '1 ay';

  @override
  String get period3M => '3 ay';

  @override
  String get period6M => '6 ay';

  @override
  String get periodYtd => 'YB';

  @override
  String get periodYtdLong => 'Yıl başından beri';

  @override
  String get period1Y => '1 yıl';

  @override
  String assetPerformanceSemantics(String name) {
    return 'Performans: $name';
  }

  @override
  String get setPriceAlert => 'Fiyat alarmı kur';

  @override
  String get priceHistoryFailed =>
      'Bu varlığın fiyat geçmişi şu an çekilemedi. Bağlantını kontrol edip tekrar dene.';

  @override
  String get otherTab => 'Diğer';

  @override
  String get noResultsShort => 'Sonuç yok.';

  @override
  String get compare => 'Karşılaştır';

  @override
  String get clearShort => 'Temizle';

  @override
  String get searchTickerOrName => 'Ticker veya isim ara…';

  @override
  String get myPortfolioTab => 'Portföyüm';

  @override
  String get deleteAccountTitle => 'Hesabını silmek üzeresin';

  @override
  String get deleteAccountBody =>
      'Bu işlem geri alınamaz.\n\nTüm portföy kayıtların, performans geçmişin ve ortaklık bağlantıların hemen ve kalıcı olarak silinecek.\n\nDevam etmek istiyor musun?';

  @override
  String get continueAction => 'Devam et';

  @override
  String get verifyIdentityTitle => 'Kimliğini doğrula';

  @override
  String get verifyIdentityBody =>
      'Hesabın Apple/Google ile açılmış. Silmeden önce aynı hesapla bir kez daha giriş yapman istenecek.';

  @override
  String get confirmWithPassword => 'Şifrenle onayla';

  @override
  String get confirmWithPasswordBody =>
      'Güvenliğin için şifrenle onay vermen gerekiyor.';

  @override
  String get deleteAccountSubscriptionNote =>
      'Not: App Store / Google Play aboneliğin hesap silinince kendiliğinden iptal olmaz. Yenilemeyi mağazanın abonelikler sayfasından kapat.';

  @override
  String get deleteAccountUpper => 'Hesabı sil';

  @override
  String get accountDeletedTitle => 'Hesabın silindi';

  @override
  String get accountDeletedBody => 'Görüşmek üzere.';

  @override
  String get investmentDisclaimer => 'Yatırım Tavsiyesi Reddi';

  @override
  String get close => 'Kapat';

  @override
  String get feedbackTitle => 'Şikayet & tavsiye';

  @override
  String get feedbackHint => 'Mesajını yaz…';

  @override
  String get send => 'Gönder';

  @override
  String get deletingAccount => 'Hesabın siliniyor…';

  @override
  String get deletingAccountBody =>
      'Bu işlem birkaç saniye sürebilir. Uygulamayı kapatma.';

  @override
  String get diagnosticsUpper => 'Tanılama';

  @override
  String get pushDiagnostics => 'Push teşhisi';

  @override
  String get pushDiagnosticsSubtitle =>
      'Bildirim zincirinin neresi kopuk; cihaz APNs/FCM token durumu';

  @override
  String get signalNotifications => 'Teknik sinyal bildirimleri';

  @override
  String get signalNotificationsSubtitle =>
      'AL/SAT göstergesi tetiklendiğinde bildirim al';

  @override
  String get signalSettings => 'Sinyal ayarları';

  @override
  String get priceAlerts => 'Fiyat alarmları';

  @override
  String get partnerInviteNotifications => 'Ortaklık daveti bildirimleri';

  @override
  String get partnerInviteNotificationsSubtitle =>
      'Yeni ortaklık isteği geldiğinde bildirim al';

  @override
  String get canliEtkinlikAltBaslik => 'Canlı etkinlikler';

  @override
  String get biometricLock => 'Biyometrik kilit';

  @override
  String biometricLockYontem(String yontem) {
    String _temp0 = intl.Intl.selectLogic(
      yontem,
      {
        'faceId': 'Face ID ile kilitle',
        'touchId': 'Touch ID ile kilitle',
        'biyometrik': 'Biyometrik kilit',
        'other': 'Ekran kilidiyle kilitle',
      },
    );
    return '$_temp0';
  }

  @override
  String get downloadMyData => 'Verilerimi indir';

  @override
  String get downloadMyDataSubtitle =>
      'Hareketlerini Excel, tüm verilerini JSON olarak al';

  @override
  String get downloadMyDataExcel => 'Excel (tüm hareketler)';

  @override
  String get downloadMyDataExcelSubtitle =>
      'Her alış, satış ve temettü; tablo olarak açılır';

  @override
  String get downloadMyDataJson => 'JSON (tüm veriler)';

  @override
  String get downloadMyDataJsonSubtitle =>
      'Tüm kayıtlarının makine okunur tam kopyası';

  @override
  String get deleteMyAccount => 'Hesabımı sil';

  @override
  String get deleteMyAccountSubtitle => 'Tüm verilerin kalıcı olarak silinir';

  @override
  String get contactUs => 'Bize ulaş';

  @override
  String get sssFonSoru => 'Fon fiyatım neden gün içinde değişmiyor?';

  @override
  String get sssFonCevap =>
      'TEFAS fon fiyatını günde bir kez, iş günü akşamı açıklar. sandık o gün açıklanan fiyatı gösterir; fiyat gün içinde değişmez.';

  @override
  String get sssSiklikSoru => 'Fiyatlar ne sıklıkta güncellenir?';

  @override
  String get sssSiklikCevap =>
      'Uygulama açıkken fiyatlar yaklaşık 30 saniyede bir yenilenir. Listeyi aşağı çekerek hemen yenileyebilirsin. Borsa kapalıyken son kapanış fiyatı görünür.';

  @override
  String get sssKriptoSoru => 'Kripto fiyatları nereden geliyor?';

  @override
  String get sssKriptoCevap =>
      'Kripto fiyatları Binance\'ten gelir ve hafta sonu dahil her gün güncellenir.';

  @override
  String get sssVeriSoru => 'Verilerim nerede saklanıyor, nasıl silerim?';

  @override
  String get sssVeriCevap =>
      'Hesabın ve portföyün sandık\'ın bulut sunucularında saklanır; hangi ülkede tutulduğu Yasal belgeler\'deki Aydınlatma Metni\'nde yazar. Profil › Hesap & Güvenlik\'ten verilerini indirebilir ya da hesabını tüm verileriyle silebilirsin.';

  @override
  String get sssOrtakSoru => 'Ortak portföy nasıl çalışır?';

  @override
  String get sssOrtakCevap =>
      'Profil\'de Ortak portföy\'e dokun, kodunu yakınına gönder ya da onun kodunu gir. Onaydan sonra ikinizin portföyü tek ekranda birleşik görünür. İstediğin an ayrılabilirsin.';

  @override
  String get sssPremiumSoru => 'Premium\'da neler var, nasıl iptal ederim?';

  @override
  String get sssPremiumCevap =>
      'Premium\'un içeriği ve güncel fiyatı Profil\'deki Sandık Premium sayfasında yazar. Abonelik mağaza üzerinden yürür; iptal için App Store ya da Google Play\'deki abonelik ayarlarını kullan.';

  @override
  String get sssBizeYaz => 'Çözülmedi mi? Bize yaz';

  @override
  String get replayTour => 'Tanıtım turunu yeniden izle';

  @override
  String get yasalBelgelerBaslik => 'Yasal belgeler';

  @override
  String get yasalBelgelerAlt =>
      'Gizlilik, kullanım koşulları, KVKK, açık rıza, yatırım uyarısı';

  @override
  String get feedbackDogrudanEposta => 'E-postayla yaz';

  @override
  String get legalUpper => 'Yasal';

  @override
  String get privacyPolicy => 'Gizlilik Politikası';

  @override
  String get privacyPolicySubtitle => 'Verilerin nasıl işleniyor';

  @override
  String get termsOfUse => 'Kullanım Koşulları';

  @override
  String get termsOfUseSubtitle => 'Hizmet sözleşmesi';

  @override
  String get kvkkNotice => 'KVKK Aydınlatma Metni';

  @override
  String get kvkkNoticeSubtitle => 'Kişisel veri işleme aydınlatması';

  @override
  String get disclaimerSubtitle => 'Onayladığın yasal uyarı metnini görüntüle';

  @override
  String themeSemantics(String name) {
    return '$name tema';
  }

  @override
  String baseCurrencySemantics(String name) {
    return 'Baz para birimi $name';
  }

  @override
  String levelSemantics(String name) {
    return '$name seviye';
  }

  @override
  String get showAllDay => 'Gün boyu göster';

  @override
  String get showAllDaySubtitle =>
      'Kapalıyken yalnızca seçtiğin saat aralığında görünür.';

  @override
  String get displayWindow => 'Gösterim aralığı';

  @override
  String get startTime => 'Başlangıç';

  @override
  String get endTime => 'Bitiş';

  @override
  String get showOnWeekend => 'Hafta sonu da göster';

  @override
  String get showOnWeekendSubtitle =>
      'Hafta sonu BIST kapalı. Yalnız hisse ve fon varsa son kapanış görünür; altın, döviz ya da kripto varsa canlı kalır.';

  @override
  String get showAmounts => 'Tutarları göster';

  @override
  String get showAmountsSubtitle =>
      'Kilit ekranında ve Canlı Etkinlik\'te tutarlar görünür. Kilit ekranı herkese açık olduğu için varsayılan kapalı.';

  @override
  String get lockWidgetHowTo =>
      'Kilit ekranına da ekleyebilirsin: kilit ekranına basılı tut → Özelleştir → Kilit Ekranı → widget alanına dokun → sandık.';

  @override
  String get anaEkranWidgetBaslik => 'Ana ekran widget\'ı';

  @override
  String get anaEkranaWidgetEkle => 'Ana ekrana widget ekle';

  @override
  String get anaEkranWidgetHowTo =>
      'Ana ekrana eklemek için: ana ekranda boş bir yere basılı tut → + simgesine dokun → sandık\'ı seç.';

  @override
  String get partnerActivityNotifications => 'Ortak hareketi bildirimleri';

  @override
  String get partnerActivityNotificationsSubtitle =>
      'Ortağın portföyüne ekleme yaptığında günlük özette an';

  @override
  String get summaryPushTitle => 'Dönem özeti bildirimleri';

  @override
  String get watchlistSortMine => 'Benim sıram';

  @override
  String get watchlistSortGainers => 'En çok yükselen';

  @override
  String get watchlistSortLosers => 'En çok düşen';

  @override
  String get watchlistSortMineHint => 'Uzun basıp sürükleyerek sırala';

  @override
  String get watchlistSortChangeHint => 'Seçili dönemin değişimine göre';

  @override
  String watchlistSortSemantics(String secim) {
    return 'Sıralama: $secim';
  }

  @override
  String get watchlistMoveUp => 'Yukarı taşı';

  @override
  String get watchlistMoveDown => 'Aşağı taşı';

  @override
  String get summaryPushSubtitle =>
      'Haftalık ve aylık portföy özetin. Ayın enflasyon duyurusu bundan ayrı gelir';

  @override
  String get quietHours => 'Sessiz saatler';

  @override
  String get biometricLockSubtitleIos =>
      'Uygulamayı açarken Face ID ya da şifre iste';

  @override
  String get biometricLockSubtitleAndroid =>
      'Uygulamayı açarken parmak izi ya da ekran kilidi iste';

  @override
  String get doneTitle => 'Tamamlandı';

  @override
  String get alreadyPartners => 'Zaten ortaksınız';

  @override
  String get ownCode => 'Kendi kodun';

  @override
  String get expiredTitle => 'Süresi doldu';

  @override
  String get waitABit => 'Biraz bekle';

  @override
  String get somethingWentWrong => 'Bir sorun oluştu';

  @override
  String get cancelInviteTitle => 'Ortaklık isteğini iptal et';

  @override
  String get cancelInviteBody =>
      'Gönderdiğin ortaklık isteğini iptal etmek istediğine emin misin?';

  @override
  String get yesCancel => 'Evet, iptal et';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get partnerActionsUpper => 'Ortaklık işlemleri';

  @override
  String get myPartnersUpper => 'Ortaklarım';

  @override
  String get generateInviteCode => 'Davet kodu üret';

  @override
  String get shareInviteCode => 'Davet kodunu paylaş';

  @override
  String get generateInviteCodeBody =>
      'Kodu ortağına gönder. Ortağın kodu girince sana onay isteği gelir.';

  @override
  String get enterPartnerCode => 'Ortak kodunu gir';

  @override
  String get enterPartnerCodeBody =>
      'Ortağının sana gönderdiği kodu gir (örn: KRHNJ-8P2SW). Onay vermesi beklenir.';

  @override
  String tooManyAttempts(String wait) {
    return 'Çok fazla deneme. $wait sonra tekrar deneyebilirsin.';
  }

  @override
  String awaitingApproval(String name) {
    return '$name onayı bekleniyor...';
  }

  @override
  String get removePartnerSemantics => 'Ortağı sil';

  @override
  String get removePartnerTitle => 'Ortaklığı kaldır';

  @override
  String removePartnerBody(String name) {
    return '$name ile ortaklığı kaldırmak istediğine emin misin?';
  }

  @override
  String get removeWord => 'Kaldır';

  @override
  String get pendingRequestsUpper => 'Bekleyen ortaklık istekleri';

  @override
  String get wantsToPartner => 'Ortaklık istiyor';

  @override
  String get rejectRequest => 'Ortaklık isteğini reddet';

  @override
  String get acceptRequest => 'Ortaklık isteğini kabul et';

  @override
  String get sandikPremium => 'Sandık Premium';

  @override
  String get codeCopied => 'Kod üretildi ve panoya kopyalandı';

  @override
  String tooManyFailedAttempts(String wait) {
    return 'Çok fazla başarısız deneme.\n$wait sonra tekrar deneyebilirsin.';
  }

  @override
  String partnershipCreated(String name) {
    return '$name ile ortaklık kuruldu.';
  }

  @override
  String get requestRejected => 'Ortaklık isteği reddedildi.';

  @override
  String get requestCancelled => 'Ortaklık isteği iptal edildi.';

  @override
  String get partnershipAccepted => 'Ortaklık kabul edildi.';

  @override
  String get sendingEllipsis => 'Gönderiliyor...';

  @override
  String waitFor(String wait) {
    return 'Bekle: $wait';
  }

  @override
  String get requestPartnership => 'Ortaklık iste';

  @override
  String get generateCode => 'Kod üret';

  @override
  String get tabChart => 'Grafik';

  @override
  String get tabSummary => 'Özet';

  @override
  String modeInfoSemantics(String mode) {
    return '$mode modu hakkında bilgi';
  }

  @override
  String get noChartData => 'Grafik verisi yok';

  @override
  String get noAssetsYetTitle => 'Henüz varlığın yok';

  @override
  String noAssetsOfTypeTitle(String type) {
    return 'Portföyünde $type yok';
  }

  @override
  String get noAssetsChartBody =>
      'Varlık ekledikçe portföyünün performansı burada grafiğe dönüşecek.';

  @override
  String get noAssetsOfTypeChartBody =>
      'Bu türden bir varlık eklediğinde performansı burada görünecek. Başka bir tür seçebilirsin.';

  @override
  String get noHistoryAllBody =>
      'Portföyündeki varlıkların fiyat geçmişi izlenmiyor; değerleri toplamda görünür ama zaman grafiği çizilemiyor.';

  @override
  String get youngPortfolioTitle => 'Bu dönem için henüz geçmiş yok';

  @override
  String get youngPortfolioBody =>
      'Portföyün seçtiğin dönemden daha yeni. Grafik işlem günleri geçtikçe dolacak. Bugünkü hareketi “Bugün” görünümünde görebilirsin.';

  @override
  String get forceUpdateTitle => 'Güncelleme gerekli';

  @override
  String get forceUpdateBody =>
      'Sandık\'ın bu sürümü artık desteklenmiyor. Devam etmek için uygulamayı güncelle; verilerin yerinde.';

  @override
  String get forceUpdateButton => 'Güncelle';

  @override
  String get serverMovedTitle => 'Sandık yenilendi';

  @override
  String get serverMovedBodyAndroid =>
      'Daha hızlı sunucumuza geçtik. Devam etmek için uygulamayı kapatıp yeniden aç. Bir kez giriş yapman istenecek; şifren ve verilerin aynı.';

  @override
  String get serverMovedBodyIos =>
      'Daha hızlı sunucumuza geçtik. Devam etmek için uygulamayı kapatıp (yukarı kaydırarak) yeniden aç. Bir kez giriş yapman istenecek; şifren ve verilerin aynı.';

  @override
  String get serverMovedCloseButton => 'Uygulamayı kapat';

  @override
  String noHistoryTypeBody(String type) {
    return '$type için fiyat geçmişi izlenmiyor. Değeri portföy toplamına dahil, ama zaman grafiği çizilemiyor.';
  }

  @override
  String get simModeTitle => 'Bugünkü portföyle';

  @override
  String get simModeBody =>
      'Bugünkü portföyünü dönem boyunca hiç değiştirmeden tutsaydın grafik böyle olurdu. Geçmiş alım ve satışlar yok sayılır.';

  @override
  String get chartDataFailed => 'Grafik verisi alınamadı';

  @override
  String get chartDataFailedBody =>
      'Fiyat geçmişi şu an getirilemedi. Bağlantını kontrol edip tekrar deneyebilirsin.';

  @override
  String get changeByTypeUpper => 'Türe göre · fiyat etkisi';

  @override
  String get noData => 'Veri yok';

  @override
  String get tooltipReturn => '\nGetiri ';

  @override
  String get tooltipBuy => '\nAlım  +';

  @override
  String get tooltipSell => '\nSatış −';

  @override
  String get tooltipNet => '\nNet ';

  @override
  String get tooltipInvested => '\nToplam yatırım ';

  @override
  String chartTxBuy(String when, String price) {
    return 'Alım $when · $price';
  }

  @override
  String chartTxSell(String when, String price) {
    return 'Satış $when · $price';
  }

  @override
  String crosshairNetBuy(String amount) {
    return 'Net alım +$amount';
  }

  @override
  String crosshairNetSell(String amount) {
    return 'Net satış −$amount';
  }

  @override
  String get crosshairNetFlat => 'Net değişim yok';

  @override
  String crosshairTxCount(int count) {
    return '$count işlem';
  }

  @override
  String crosshairBuySellDetail(String buy, String sell) {
    return 'Alım $buy · Satış $sell';
  }

  @override
  String get performanceTitle => 'Performans';

  @override
  String get intervalWeekly => 'Haftalık';

  @override
  String get intervalMonthly => 'Aylık';

  @override
  String get intervalYearly => 'Yıllık';

  @override
  String lastNWeeksNet(int n) {
    return 'son $n hafta · net';
  }

  @override
  String lastNMonthsNet(int n) {
    return 'son $n ay · net';
  }

  @override
  String lastNYearsNet(int n) {
    return 'son $n yıl · net';
  }

  @override
  String get avgContributingWeek => 'Katkı yaptığın hafta ortalaması';

  @override
  String get avgContributingMonth => 'Katkı yaptığın ay ortalaması';

  @override
  String get avgContributingYear => 'Katkı yaptığın yıl ortalaması';

  @override
  String get vsLastWeek => 'Geçen haftaya göre';

  @override
  String get vsLastMonth => 'Geçen aya göre';

  @override
  String get vsLastYear => 'Geçen yıla göre';

  @override
  String get ongoingWeek => ', devam eden hafta';

  @override
  String get ongoingMonth => ', devam eden ay';

  @override
  String get ongoingYear => ', devam eden yıl';

  @override
  String get trendUpWeek => 'Son hafta önceki katkılarının üzerinde.';

  @override
  String get trendUpMonth => 'Son ay önceki katkılarının üzerinde.';

  @override
  String get trendUpYear => 'Son yıl önceki katkılarının üzerinde.';

  @override
  String get trendDownWeek => 'Son hafta önceki katkılarının altında.';

  @override
  String get trendDownMonth => 'Son ay önceki katkılarının altında.';

  @override
  String get trendDownYear => 'Son yıl önceki katkılarının altında.';

  @override
  String get trendFlatWeek => 'Katkın haftadan haftaya istikrarlı.';

  @override
  String get trendFlatMonth => 'Katkın aydan aya istikrarlı.';

  @override
  String get trendFlatYear => 'Katkın yıldan yıla istikrarlı.';

  @override
  String get biggestMoverToday => 'Günün en çok hareket edeni';

  @override
  String get weekExtremes => 'Haftanın uçları';

  @override
  String get lastMonthPeriod => 'son 1 ay';

  @override
  String get last6MonthsPeriod => 'son 6 ay';

  @override
  String get ytdExtremes => 'Yılın uçları';

  @override
  String get ytdPeriod => 'yıl başından beri';

  @override
  String get sixMonthExtremes => 'Altı ayın uçları';

  @override
  String get lastYearPeriod => 'son 1 yıl';

  @override
  String get yearCurve => 'Yıl eğrisi';

  @override
  String get last3MonthsPeriod => 'son 3 ay';

  @override
  String get threeMonthExtremes => 'Üç ayın uçları';

  @override
  String get last5YearsPeriod => 'son 5 yıl';

  @override
  String get fiveYearExtremes => 'Beş yılın uçları';

  @override
  String get fiveYearCurve => 'Beş yıl eğrisi';

  @override
  String moneyReturnPeriod(String period) {
    return 'Paranın getirisi · $period';
  }

  @override
  String get whereItCameFrom => 'Nereden geldi';

  @override
  String get periodStart => 'Dönem başı';

  @override
  String get commissionPaid => 'Ödenen komisyon';

  @override
  String get contributionNotReturn =>
      'Yüzde yalnızca fiyat etkisinden hesaplanır. Nakit temettü de getiriye dahildir; cebine girdiği için köprüde ayrı satırda, çıkış olarak durur.';

  @override
  String annualRatePct(String pct) {
    return '$pct yıllık';
  }

  @override
  String periodTotalPct(String pct) {
    return 'Dönem toplamı $pct';
  }

  @override
  String get periodCourse => 'Dönem içi seyir';

  @override
  String greenDaysOfTotal(int total, int up) {
    return '$total işlem gününün $up\'ü artıda kapandı.';
  }

  @override
  String get againstInflation => 'Enflasyona karşı';

  @override
  String get nominalReturn => 'Senin getirin';

  @override
  String cpiWindowRange(String start, String end) {
    return 'Ölçüm aralığı: $start - $end';
  }

  @override
  String cpiWindowMonth(String month) {
    return 'Ölçülen ay: $month';
  }

  @override
  String get periodCpi => 'Enflasyon (TÜFE)';

  @override
  String get realReturn => 'Reel getiri';

  @override
  String get cpiNotLoaded => 'TÜFE verisi henüz yüklenmedi.';

  @override
  String get cpiNotLoadedBody =>
      'Enflasyon endeksi geldiğinde portföyünün reel getirisi burada görünecek. Tahmini bir sayı gösterilmiyor.';

  @override
  String get allocationChange => 'Dağılım değişimi';

  @override
  String get sixMonthComparison => 'Altı aylık karşılaştırma';

  @override
  String get portfolioCharacter => 'Portföyünün karakteri';

  @override
  String get mostPatientAsset => 'En sabırlı varlığın';

  @override
  String nDays(int n) {
    return '$n gün';
  }

  @override
  String get shareSummary => 'Özetini paylaş';

  @override
  String get savingDiscipline => 'Birikim disiplinin';

  @override
  String get noNewMoney => 'Bu pencerede portföyüne yeni para girmemiş.';

  @override
  String get highestWord => 'En yüksek';

  @override
  String get contributingPeriods => 'Katkı yapılan dönem';

  @override
  String portfolioHealthPeriod(String period) {
    return 'Portföy sağlığı · $period';
  }

  @override
  String get maxDrawdown => 'En büyük düşüş';

  @override
  String get volatility => 'Oynaklık';

  @override
  String get volatilityBody =>
      'Portföyünün değeri yıl boyunca ortalama bu ölçüde dalgalandı. Yüksek olması iyi ya da kötü değil; daha çok inip çıktığı anlamına gelir.';

  @override
  String get concentration => 'Yoğunlaşma';

  @override
  String get moneyReturnAnnual => 'Başlangıçtan beri (yıllık)';

  @override
  String get xirrBody =>
      'Yatırdığın paranın yıllık bileşik getirisi. Hesap, parayı hangi tarihlerde yatırdığını dikkate alır.';

  @override
  String get periodMarketReturnLabel => 'Seçili dönemin getirisi';

  @override
  String get xirrVsMarketBody =>
      'İki sayı çelişmez: üstteki ilk alımından bugüne, alım zamanlarını da hesaba katarak ölçer; alttaki yalnızca seçili dönemde piyasanın hareketini ölçer.';

  @override
  String get advancedMetricsYear => 'İleri metrikler · son 1 yıl';

  @override
  String notEnoughHistory(String period) {
    return '$period için yeterli geçmiş yok';
  }

  @override
  String get notEnoughHistoryBody =>
      'Bu dönem dolduğunda özet kendiliğinden görünür.';

  @override
  String nAssetsPeriod(int count, String period) {
    return '$count varlık · $period';
  }

  @override
  String get chartLoadFailed => 'Grafik yüklenemedi.';

  @override
  String get notEnoughPriceHistory => 'Grafik için yeterli fiyat geçmişi yok.';

  @override
  String portfolioLineInfoDaily(String name) {
    return 'Günlük görünümde $name çizgisi gerçek değerini gösterir: Performans ekranındaki günlük grafiğin aynısı.';
  }

  @override
  String get portfolioLineInfoSim =>
      'Bu çizgi bugünkü varlıklarını dönem başından tutsaydın ne olurdu, onu gösterir; gerçekleşmiş getirin değildir.';

  @override
  String addToPortfolioSemantics(String name) {
    return '$name portföyüme ekle';
  }

  @override
  String get noWatchlistYet => 'Henüz izlediğin varlık yok';

  @override
  String get noWatchlistBody =>
      'Almadan önce takibe al. Fiyatını portföyüne dokunmadan izle.';

  @override
  String get addToWatchlist => 'Takibe varlık ekle';

  @override
  String get notInPortfolioNote => 'Bu varlıklar portföyüne dahil değildir.';

  @override
  String get addAssetsToCompare => 'Karşılaştırmak için varlık ekle';

  @override
  String get addAssetsToCompareBody =>
      'Portföyünde olmayan varlıkları da ekleyebilirsin.';

  @override
  String get inMyPortfolio => 'Portföyümde';

  @override
  String get noDataShort => 'veri yok';

  @override
  String get addToMyPortfolio => 'Portföyüme ekle';

  @override
  String get comparisonDisclaimer =>
      'Geçmiş performans gelecek getiri için gösterge değildir. Grafikteki değerler dönem başına göre yüzde değişimi gösterir; komisyon, vergi ve temettü dahil değildir.';

  @override
  String get searchAssetsHint => 'Hisse, fon, altın veya endeks ara';

  @override
  String get noResultsFound => 'Sonuç bulunamadı';

  @override
  String get portfolioSeriesNote =>
      'Portföyler hesaplanan serilerdir, piyasada kote değiller. Getirileri, tıpkı bir varlık gibi dönem başına göre yüzde olarak çizilir.';

  @override
  String get portfolioActivityTitle => 'Portföy hareketleri';

  @override
  String get clearFilters => 'Filtreleri temizle';

  @override
  String watchlistRowUp(String pct) {
    return 'artış $pct';
  }

  @override
  String watchlistRowDown(String pct) {
    return 'düşüş $pct';
  }

  @override
  String get watchlistRowFollowing => 'takip ediliyor';

  @override
  String get watchlistSparklineWindow => '1 ay';

  @override
  String get watchlistPeriodSinceAdded => 'Eklediğimden beri';

  @override
  String watchlistSinceDate(String tarih) {
    return '$tarih beri';
  }

  @override
  String watchlistRowSinceUp(String tarih, String pct) {
    return '$tarih beri $pct arttı';
  }

  @override
  String watchlistRowSinceDown(String tarih, String pct) {
    return '$tarih beri $pct düştü';
  }

  @override
  String watchlistRowSinceFlat(String tarih) {
    return '$tarih beri değişmedi';
  }

  @override
  String get watchlistRowSinceUnknown => 'eklendiği günün kapanışı bulunamadı';

  @override
  String notificationsNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yeni bildirim',
      one: '1 yeni bildirim',
    );
    return '$_temp0';
  }

  @override
  String get signOutAction => 'Çıkış yap';

  @override
  String get baseCurrencyNameLira => 'Lira';

  @override
  String get baseCurrencyNameDollar => 'Dolar';

  @override
  String get baseCurrencyNameEuro => 'Euro';

  @override
  String get baseCurrencyNameGold => 'Gram altın';

  @override
  String get datePickerHelp => 'Tarih seç';

  @override
  String get datePickerConfirm => 'Seç';

  @override
  String get sortAssetsSemantics => 'Varlıkları sırala';

  @override
  String get showDetailsSemantics => 'Ayrıntıları göster';

  @override
  String get hideDetailsSemantics => 'Ayrıntıları gizle';

  @override
  String pricePreviewClose(String date) {
    return '$date kapanışı. Kayıtta bu fiyat kullanılacak';
  }

  @override
  String pricePreviewLastTradingClose(String date) {
    return 'Son işlem günü kapanışı ($date). Kayıtta bu fiyat kullanılacak';
  }

  @override
  String priceAssignedClose(String date, String price) {
    return '$date kapanışı $price olarak atandı';
  }

  @override
  String priceAssignedLastTradingClose(String date, String price) {
    return 'Son işlem günü ($date) kapanışı $price olarak atandı';
  }

  @override
  String todayRealAhead(String pts) {
    return '$pts puan önde';
  }

  @override
  String todayRealBehind(String pts) {
    return '$pts puan geride';
  }

  @override
  String get todayRealEven => 'başa baş';

  @override
  String recapPointsAhead(String n) {
    return 'Enflasyonu $n puan geçtin';
  }

  @override
  String recapPointsBehind(String n) {
    return 'Enflasyonun $n puan gerisinde kaldın';
  }

  @override
  String get loadingEllipsis => 'Yükleniyor…';

  @override
  String get widenDateRangeHint =>
      'Tarih aralığını genişletmeyi veya aramayı temizlemeyi dene.';

  @override
  String get quickActionSearch => 'Ara';

  @override
  String get createAlert => 'Alarm kur';

  @override
  String get noAlertsYet => 'Henüz alarmın yok';

  @override
  String get noAlertsBody =>
      'Bir varlığın ekranındaki zile dokun ya da buradan kur; uygulama kapalıyken bile haber verelim.';

  @override
  String get recreateAlert => 'Yeniden kur';

  @override
  String get raceTitle => 'Yarış';

  @override
  String get raceOptions => 'Yarış seçenekleri';

  @override
  String get leaveRace => 'Yarıştan ayrıl';

  @override
  String get leaveRaceBody =>
      'Sıralamadan çıkarsın; ortakların yüzdeni artık göremez. İstediğin zaman yeniden katılabilirsin.';

  @override
  String get leaveWord => 'Ayrıl';

  @override
  String get howReturnCalculated => 'Getiri nasıl hesaplanıyor?';

  @override
  String get selectedPeriodReturn => 'Seçimlerinin getirisi';

  @override
  String get depositsDontChangeRank => 'Para eklemek sıralamayı değiştirmez';

  @override
  String get everyoneMeasuredSame => 'Herkes aynı şekilde ölçülür';

  @override
  String get rankVsPortfolioNote =>
      'Kendi satırının altındaki \"Paranın getirisi\" Performans ekranındaki sayıdır: ne zaman, ne kadar para eklediğini de hesaba katar. Sıralama ise yalnız seçimlerini ölçer; iki sayı farklı olabilir.';

  @override
  String get rankSwapNote =>
      'Yeni katılan, yalnız portföyünü tuttuğu süre kadar ölçülür. Fiyat geçmişi bulunamayan portföyler sıralamada yer almaz.';

  @override
  String get notInRace => 'Yarış\'a katılmadın';

  @override
  String get notInRaceBody =>
      'Ortaklarınla getiri sıralamasında yer almak için katılmayı aç. Sadece kaydolan ortaklar birbirinin yüzdesini görebilir. Varlıkların ve toplam TRY değerin asla paylaşılmaz.';

  @override
  String get joinRace => 'Yarış\'a katıl';

  @override
  String get addPartnerToRace => 'Ortak ekle, aranızda da yarış';

  @override
  String get raceNoListShared =>
      'Kimsenin varlık listesi paylaşılmaz, yalnız getiri yüzdeleri sıralanır.';

  @override
  String get yourReturnUpper => 'Seçimlerinin getirisi';

  @override
  String get dataNotReady => 'Veri hazır değil.';

  @override
  String get leaderUpper => 'Lider';

  @override
  String get loadingUpper => 'Yükleniyor';

  @override
  String get globalRanking => 'Genel sıralama';

  @override
  String get checkingAnonPool => 'Anonim havuz kontrol ediliyor…';

  @override
  String get comingSoonUpper => 'Yakında';

  @override
  String get globalRankingSoon =>
      'Yeterli katılımcı olunca sıran açılacak. Anonim, KVKK uyumlu';

  @override
  String topPercentile(String period, int pct) {
    return '$period sıralamada ilk %$pct\'desin';
  }

  @override
  String get topPortfolios => 'Zirvedeki Portföyler';

  @override
  String get selectedPeriodReturnBody =>
      'Dönem günlere bölünür; getiri, varlıkları elinde tuttuğun günlerden hesaplanır. Dönem seçimi sonucu değiştirir.';

  @override
  String get depositsDontChangeRankBody =>
      'Ölçülen, hangi varlığı hangi günler tuttuğun. Ne zaman ve ne kadar para eklediğin bu oranı etkilemez; her şey piyasa fiyatıyla değerlenir.';

  @override
  String everyoneMeasuredSameBody(int gun) {
    return 'Herkes aynı formül ve aynı fiyatlarla ölçülür. Sıralamaya girmek için ilk varlığını edinmenin üzerinden en az $gun gün geçmeli. Anonim sıralamalarda 3 günden fazla geriye tarihli girilen alım ya da satışın getirisi girildiği günden ölçülür.';
  }

  @override
  String get planYearly => 'Yıllık';

  @override
  String get planMonthly => 'Aylık';

  @override
  String get subscriptionTerms =>
      'Ödeme App Store hesabından alınır. Abonelik, dönem bitmeden en az 24 saat önce iptal edilmezse aynı süre ve fiyatla otomatik yenilenir. Ayarlar › Apple ID › Abonelikler\'den yönetebilir ya da iptal edebilirsin.';

  @override
  String get premiumUnlocked => 'Premium açıldı';

  @override
  String get pwAcildiDon => 'Kaldığın yere dön';

  @override
  String pwAcildiRapor(String ay) {
    return '$ay raporun hazır';
  }

  @override
  String pwAcildiRaporSes(String ay) {
    return '$ay raporun hazır. Dokunursan rapor açılır.';
  }

  @override
  String pwAcildiTemettu(int n) {
    return 'Temettü tahmini: $n hisse';
  }

  @override
  String pwAcildiTemettuSes(int n) {
    return 'Temettü tahmini $n hissen için hazır. Dokunursan tahmin açılır.';
  }

  @override
  String pwAcildiSattiklarin(int n) {
    return 'Sattıkların: $n kapanmış pozisyon';
  }

  @override
  String pwAcildiSattiklarinSes(int n) {
    return 'Sattıkların listesinde $n kapanmış pozisyon var. Dokunursan liste açılır.';
  }

  @override
  String pwAcildiAylikGetiri(int n) {
    return 'Aylık getiri tablon: $n ay';
  }

  @override
  String pwAcildiAylikGetiriSes(int n) {
    return 'Aylık getiri tablon $n ayı kapsıyor. Dokunursan Performans sekmesi açılır.';
  }

  @override
  String pwAcildiSinir(int n) {
    return 'Varlık sınırı kalktı: $n varlık yerine sınırsız';
  }

  @override
  String get sandikPremiumUpper => 'Sandık Premium';

  @override
  String get restorePurchase => 'Satın alımı geri yükle';

  @override
  String get recapTitle => 'sandık özetin';

  @override
  String recapInYear(int year) {
    return '$year yılında';
  }

  @override
  String get recapSubtitle => 'Bir yılın kısa hikâyesi.';

  @override
  String recapDays(int n) {
    return '$n gün';
  }

  @override
  String myRecapYear(int year) {
    return 'Özetim $year';
  }

  @override
  String recapReady(int year) {
    return '$year Özetin hazır';
  }

  @override
  String recapCardSubtitle(String character) {
    return 'Bir yılın kısa hikâyesi: $character';
  }

  @override
  String medianAhead(String pts) {
    return 'medyandan $pts puan önde';
  }

  @override
  String get returnRanking => 'Getiri sıralaması';

  @override
  String returnRankingWith(String detail) {
    return 'Getiri sıralaması · $detail';
  }

  @override
  String percentileSemantics(int pct, String detail) {
    return 'Son 30 günde katılımcıların yüzde $pct kadarının üstündesin. $detail';
  }

  @override
  String get last30DaysLike => 'Son 30 günde senin gibi ';

  @override
  String nPeople(int n) {
    return '$n kişi';
  }

  @override
  String medianBehind(String pts) {
    return 'medyandan $pts puan geride';
  }

  @override
  String pointsAhead(String pts) {
    return '$pts puan önündesin';
  }

  @override
  String pointsBehind(String pts) {
    return '$pts puan gerisindesin';
  }

  @override
  String get noChangeLower => 'değişim yok';

  @override
  String get totalNetHidden => 'Toplam net varlık gizli';

  @override
  String totalNetWorth(String amount) {
    return 'Toplam net varlık $amount';
  }

  @override
  String get realisedFromSales => 'Satışlardan gerçekleşen: ';

  @override
  String get includedDividend => 'Bunun temettüsü: ';

  @override
  String deletedNRecords(int n) {
    return 'Silindi · $n kayıt';
  }

  @override
  String get txDeleted => 'Silindi';

  @override
  String get txVoided => 'silindi';

  @override
  String get seeAllShort => 'Tümünü gör';

  @override
  String nTransactions(int n) {
    return '$n hareket';
  }

  @override
  String ayNetKatki(String tutar) {
    return 'Net $tutar';
  }

  @override
  String get txSell => 'Satım';

  @override
  String get txDividend => 'Temettü';

  @override
  String get txBuy => 'Alım';

  @override
  String get gainWord => 'kazanç';

  @override
  String get costBasisGain => 'Maliyetine göre kâr';

  @override
  String get costBasisLoss => 'Maliyetine göre zarar';

  @override
  String get lossWord => 'kayıp';

  @override
  String get realisedFromSalesSemantics => 'satışlardan gerçekleşen ';

  @override
  String get raceNoPartnerBody =>
      'Henüz ortağın yok. Kendi dönem getirini ve küresel dilimini şimdiden görebilirsin.';

  @override
  String get viewWord => 'Gör';

  @override
  String get newUpper => 'Yeni';

  @override
  String get racePitch =>
      'Ortaklarınla getiri sıralaması. Kim daha iyi kazanıyor?';

  @override
  String get joinWord => 'Katıl';

  @override
  String get raceCalculating => 'Yarış hesaplanıyor…';

  @override
  String rankFirst(String period) {
    return '$period sıralamada 1.\'sin';
  }

  @override
  String rankNth(String period, String rank) {
    return '$period sıralamada $rank sıradasın';
  }

  @override
  String widenTheGap(String gap) {
    return 'Farkı büyüt, ikinci +$gap% geride';
  }

  @override
  String get atTheTop => 'Zirvedesin, farkı koru';

  @override
  String toPassPerson(String name, String diff) {
    return '$name\'i geçmen için +$diff%';
  }

  @override
  String get higherInOtherPeriods =>
      'Diğer periyotlarda daha üsttesin. Dokun, bak';

  @override
  String get deleteAssetTitle => 'Varlığı sil';

  @override
  String deleteAssetMulti(String name, int n) {
    return '\"$name\" için $n işlem kaydı (alım/satım/temettü) kalıcı olarak silinsin mi?';
  }

  @override
  String deleteAssetSingle(String name) {
    return '\"$name\" kalıcı olarak silinsin mi?';
  }

  @override
  String get deleteAnyway => 'Yine de sil';

  @override
  String get deleteAssetWarning =>
      'Bu satış değil: varlık toplamlardan ve geçmiş grafikten çıkar, hareketleri \"Silinenler\"de kalır. Sattıysan \"Sat\"ı kullan.';

  @override
  String alarmAlsoDeleteTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n alarm da silinsin mi?',
      one: 'Alarm da silinsin mi?',
    );
    return '$_temp0';
  }

  @override
  String alarmAlsoDeleteBody(int n, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$name silindi. $n alarmın duruyor ve fiyatı izlemeye devam eder.',
      one: '$name silindi. Alarmın duruyor ve fiyatı izlemeye devam eder.',
    );
    return '$_temp0';
  }

  @override
  String alarmAlsoDeleteConfirm(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Alarmları sil',
      one: 'Alarmı sil',
    );
    return '$_temp0';
  }

  @override
  String get alarmKeep => 'Alarm kalsın';

  @override
  String get alarmDeleteFailed => 'Alarmlar silinemedi';

  @override
  String get enterValidAmount => 'Geçerli bir tutar gir';

  @override
  String get dividendPayDate => 'Temettü ödeme tarihi';

  @override
  String get addDividend => 'Temettü ekle';

  @override
  String netAmountReceived(String name) {
    return '$name · ele geçen net tutar';
  }

  @override
  String paymentDate(String date) {
    return 'Ödeme tarihi: $date';
  }

  @override
  String get dividendNote =>
      'Temettü miktarı değiştirmez; toplam getirine eklenir.';

  @override
  String get enterValidQuantity => 'Geçerli bir miktar gir';

  @override
  String get enterValidUnitPrice => 'Geçerli bir birim fiyat gir';

  @override
  String cannotExceedQuantity(String qty) {
    return 'Mevcut miktarı ($qty) aşamazsın';
  }

  @override
  String get depositAmountLabel => 'Tutar';

  @override
  String cannotExceedBalance(String amount) {
    return 'Mevcut bakiyeyi ($amount) aşamazsın';
  }

  @override
  String transactionFailed(String error) {
    return 'İşlem başarısız. $error';
  }

  @override
  String get sellAllWarning =>
      'Tümünü satıyorsun. Pozisyon listeden kalkar, satış ve kâr/zarar kaydı korunur.';

  @override
  String get saleValue => 'Satış değeri';

  @override
  String get deleteAlertTitle => 'Alarmı sil';

  @override
  String deleteAlertAbove(String price) {
    return '$price üstüne çıkınca alarmı silinsin mi?';
  }

  @override
  String triggeredAlertSemantics(String price) {
    return 'Çalışmış alarm $price, yeniden kurmak için dokun';
  }

  @override
  String alertAboveSemantics(String price) {
    return 'Üstüne çıkınca $price, silmek için dokun';
  }

  @override
  String alertTriggered(String price) {
    return '$price · çaldı';
  }

  @override
  String deleteAlertBelow(String price) {
    return '$price altına inince alarmı silinsin mi?';
  }

  @override
  String alertBelowSemantics(String price) {
    return 'Altına inince $price, silmek için dokun';
  }

  @override
  String get addAssetFirst =>
      'Önce portföyüne ya da takip listene bir varlık ekle.';

  @override
  String alertSetAbove(String name, String price) {
    return '$name için alarm kuruldu: $price üstüne çıkınca';
  }

  @override
  String get alertSetFailed => 'Alarm kurulamadı';

  @override
  String get enterValidPrice => 'Geçerli bir fiyat gir';

  @override
  String alertForAsset(String name) {
    return '$name için alarm';
  }

  @override
  String currentlyPrice(String price) {
    return 'Şu an $price';
  }

  @override
  String get currentPriceUnknown => 'Güncel fiyat bilinmiyor';

  @override
  String targetPctSemantics(String sign, int pct) {
    return 'Hedef yüzde $sign $pct';
  }

  @override
  String get setAlert => 'Alarmı kur';

  @override
  String alertSetBelow(String name, String price) {
    return '$name için alarm kuruldu: $price altına inince';
  }

  @override
  String get plusWord => 'artı';

  @override
  String get minusWord => 'eksi';

  @override
  String get widgetStepHold => 'Ana ekranda boş bir yere basılı tut';

  @override
  String get widgetStepPlus => 'Sol üstteki + işaretine dokun';

  @override
  String get widgetStepPickIos => 'Listeden \"sandık\"ı seç ve ekle';

  @override
  String get widgetStepPickAndroid => '\"sandık\"ı bulup ana ekrana sürükle';

  @override
  String get widgetInstallTitle => 'Portföyünü ana ekranda gör';

  @override
  String get widgetInstallBody =>
      'Uygulamayı açmadan toplamını ve günlük değişimini görürsün.';

  @override
  String get gotIt => 'Anladım';

  @override
  String get widgetStepWidgetsTab => '\"Widget\'lar\"a dokun';

  @override
  String get disclaimerText =>
      'Bu uygulama yalnızca bilgilendirme amaçlıdır. Gösterilen veriler, analizler ve bildirimler kesinlikle yatırım tavsiyesi, alım-satım önerisi veya finansal danışmanlık niteliği taşımaz. Yatırım kararlarınızı yetkili bir mali danışmana danışarak veriniz. Geçmiş performans gelecekteki sonuçları garanti etmez.';

  @override
  String get justNow => 'az önce';

  @override
  String minutesAgo(int n) {
    return '$n dk önce';
  }

  @override
  String hoursAgo(int n) {
    return '$n sa önce';
  }

  @override
  String daysAgo(int n) {
    return '$n gün önce';
  }

  @override
  String get signalCalculating => 'Sinyal hesaplanıyor…';

  @override
  String get trendUp => 'Yukarı trend';

  @override
  String get trendDown => 'Aşağı trend';

  @override
  String get trendFlat => 'Yatay';

  @override
  String get sinyalAsiriSatim => 'Aşırı satım';

  @override
  String get sinyalAsiriAlim => 'Aşırı alım';

  @override
  String indicatorsConfidence(int lehte, int total) {
    return '$lehte/$total gösterge aynı yönde';
  }

  @override
  String get technicalPrefix => 'Teknik:';

  @override
  String get arrowUp => '▲ yukarı';

  @override
  String get arrowDown => '▼ aşağı';

  @override
  String get arrowFlat => '◆ yatay';

  @override
  String get indicatorsCalculating => 'Göstergeler hesaplanıyor…';

  @override
  String get indicatorsNoHistory =>
      'Bu varlığın fiyat geçmişi şu an çekilemedi, göstergeler hesaplanamıyor.';

  @override
  String get noIndicatorsSelected =>
      'Bu varlık türü için hiçbir gösterge seçilmemiş. Profil → Sinyal Ayarları\'ndan aktifleştir.';

  @override
  String get technicalAnalysisUpper => 'Teknik analiz · günlük';

  @override
  String nOfMIndicators(int on, int all) {
    return '$on/$all gösterge açık';
  }

  @override
  String get configureIndicators => 'Göstergeleri ayarla';

  @override
  String buySellNeutralCounts(int buy, int sell, int neutral) {
    return '$buy yukarı · $sell aşağı · $neutral nötr';
  }

  @override
  String get csvImportTitle => 'Ekstreden ekle';

  @override
  String get csvImportBody =>
      'Ekstreni seç ya da tabloyu yapıştır. Sembol, adet, fiyat ve tarihi biz buluruz.';

  @override
  String get pasteHere => 'Buraya yapıştır';

  @override
  String get importPickFile => 'Dosyadan seç (PDF, Excel, CSV)';

  @override
  String get importReading => 'Dosya okunuyor…';

  @override
  String get importMappingTitle => 'Sütunlar böyle eşlendi';

  @override
  String get importLowConfidence =>
      'Bu dosyanın sütunlarından tam emin değiliz; eşlemeyi kontrol et, gerekirse düzelt.';

  @override
  String get importFixColumns => 'Sütunları düzelt';

  @override
  String get importCopyDiagnostic => 'Tanılama metnini kopyala';

  @override
  String get importDiagnosticHint =>
      'Okunamayan ekstreyi düzeltebilmemiz için tablonun yapısını kopyalar. Ad, numara ve tutarlar maskelenir.';

  @override
  String get importDiagnosticCopied => 'Tanılama metni kopyalandı.';

  @override
  String get importAiButton => 'Yapay zekâyla eşle';

  @override
  String get importAiHint =>
      'Tablonun yalnız yapısı gönderilir: ad, numara ve tutarlar gizlenir, belge telefonundan çıkmaz.';

  @override
  String get importAiHintText =>
      'Tablodaki sütun ve varlık adları yapay zekâya gönderilir; tutar, adet ve hesap/kimlik numaraları gizlenir.';

  @override
  String get importAiRizaBaslik => 'Ekstreni yapay zekâyla oku';

  @override
  String get importAiRizaMetin =>
      'Sütunları bulmak için tablodaki kelimeler (sütun ve varlık adları) sunucumuz üzerinden Anthropic\'e (ABD) gönderilir. Tutar, adet, hesap ve kimlik numaraları gönderilmez; ad ve adres gibi etiketli bilgiler gizlenir. Gönderilen metin saklanmaz. Onayını bu ekrandan istediğin zaman geri çekebilirsin.';

  @override
  String get importAiRizaKabul => 'Onaylıyorum';

  @override
  String get importAiRizaGeriCek => 'Yapay zekâ onayını geri çek';

  @override
  String get importAiRizaGeriCekildi =>
      'Onayını geri çektin. Yapay zekâyla eşle\'ye yeniden basarsan tekrar sorarız.';

  @override
  String get importAiRizaGerekli =>
      'Yapay zekâyla eşleme için onayın gerekiyor; düğmeye yeniden bas.';

  @override
  String get importAiSuggested =>
      'Sütunları yapay zekâ önerdi; eşlemeyi kontrol et, gerekirse düzelt.';

  @override
  String get importAiNoMatch =>
      'Yapay zekâ da bu dosyada varlık tablosu bulamadı.';

  @override
  String get importAiNoMatchDuzelt => 'Sütunları düzelt ile elle seçebilirsin.';

  @override
  String get importAiNoMatchGorsel =>
      'Portföy ekranının görüntüsünden de ekleyebilirsin.';

  @override
  String get importAiLimit =>
      'Bugünlük yapay zekâ eşleme hakkın doldu; yarın yeniden dene.';

  @override
  String get importAiFailed =>
      'Yapay zekâ eşlemesi şu an yapılamadı. Biraz sonra yeniden dene.';

  @override
  String importTradesApplied(int count) {
    return '$count varlığın alım satımları gerçek tarih ve fiyatıyla hesap hareketlerinden alındı.';
  }

  @override
  String get importScreenshotAdd => 'Ekran görüntüsünden ekle';

  @override
  String get importScreenshotFillCosts =>
      'Maliyetleri ekran görüntüsünden doldur';

  @override
  String get importScreenshotHint =>
      'Portföy ekranının görüntüsünü seç; adet ve ortalama maliyet görünsün. Görüntüler telefonunda okunur.';

  @override
  String get importScreenshotNone =>
      'Görüntüde varlık bulunamadı. Varlığın kodunun ya da adının, adedinin ve maliyetinin göründüğü ekranı seç.';

  @override
  String get importScreenshotNoCost =>
      'Görüntüde ortalama maliyet bulunamadı; satırlar olduğu gibi kaldı.';

  @override
  String importScreenshotCostsApplied(int count) {
    return '$count varlığın ortalama maliyeti ekran görüntüsünden yazıldı.';
  }

  @override
  String importScreenshotRead(int count) {
    return 'Ekran görüntüsünden $count varlık okundu; aşağıdan kontrol et.';
  }

  @override
  String importScreenshotSkipped(String codes) {
    return 'Alım satımı ayrı satır olan varlıklara dokunulmadı: $codes';
  }

  @override
  String importScreenshotNotInStatement(String codes) {
    return 'Ekstrede olmadığı için eklenmedi: $codes';
  }

  @override
  String importDepositRow(String name, String amount, String rate, int days) {
    return '$name · $amount · $rate faiz · $days gün vade';
  }

  @override
  String importFundNotRecognized(String name) {
    return 'Fon tanınmadı, eklenmedi: $name';
  }

  @override
  String get importFundListFailed =>
      'TEFAS fon listesi alınamadı; adıyla yazılmış fonlar eklenemedi. Bağlantını kontrol edip dosyayı yeniden seç.';

  @override
  String importFundPriceMissing(String name) {
    return '$name: ekstre günündeki fiyatı alınamadı, eklenmedi.';
  }

  @override
  String importAmountOnly(String date) {
    return 'Bu belge adet yazmıyor: adet, tutarın $date günündeki birim fiyata bölünmesiyle bulundu. Maliyet o günün fiyatı sayıldı.';
  }

  @override
  String importDepositsFound(int n) {
    return '$n vadeli mevduat bulundu (vadesiz hesaplar alınmaz)';
  }

  @override
  String importStatementDate(String date) {
    return 'Ekstre tarihi $date: fonların maliyeti o günkü birim fiyat sayıldı.';
  }

  @override
  String cartDepositSubtitle(String rate, int days) {
    return 'Vadeli · $rate · $days gün';
  }

  @override
  String get importColumnNone => 'Yok';

  @override
  String get importApply => 'Uygula';

  @override
  String get importOrPaste => 'ya da tabloyu yapıştır';

  @override
  String get preview => 'Önizle';

  @override
  String csvRowsRead(int n) {
    return '$n satır okundu';
  }

  @override
  String csvRowsSkipped(int n) {
    return ', $n satır atlandı';
  }

  @override
  String get closePriceWillBeFetched => 'kapanış çekilecek';

  @override
  String get unitPiece => 'adet';

  @override
  String assetLimitReachedFor(String name) {
    return '$name: varlık limitine ulaşıldı';
  }

  @override
  String get iktKotaBaslik => 'Ücretsiz kota dolacak';

  @override
  String iktKotaGovde(int bulunan, int sigan) {
    return 'Sepette $bulunan kalem var, ücretsiz kotaya $sigan tanesi sığıyor. Kalanı Premium\'la hemen ya da sonra ekleyebilirsin.';
  }

  @override
  String iktKotaGovdeDolu(int sinir, int bulunan) {
    return 'Ücretsiz plandaki $sinir varlık dolu. Sepetteki $bulunan kalem Premium\'la eklenir; sepet bekler.';
  }

  @override
  String iktSepetteBekliyor(int n) {
    return '$n kalem sepette bekliyor';
  }

  @override
  String get iktKotaPremium => 'Premium\'a geç, hepsini ekle';

  @override
  String iktKotaSiganlar(int sigan) {
    return '$sigan kalemi kaydet, kalanı sepette bırak';
  }

  @override
  String get someAssetsNotAdded => 'Bazı varlıklar eklenemedi';

  @override
  String bulkAddSavingProgress(int saved, int total) {
    return 'Kaydediliyor $saved / $total';
  }

  @override
  String bulkAddPartialResult(int saved, int failed) {
    return '$saved varlık eklendi, $failed varlık eklenemedi. Eklenemeyenler sepette duruyor; tekrar denersen yalnızca onlar eklenir.';
  }

  @override
  String importSellExceedsHolding(String name) {
    return '$name: satış miktarı o tarihte elindekinden fazla; kaydedilmedi.';
  }

  @override
  String importSellNoPrice(String name) {
    return '$name: satış fiyatı bulunamadı; fiyatı yazıp tekrar dene.';
  }

  @override
  String get cartSellTag => 'Satış';

  @override
  String get kapLinkLabel => 'KAP bildirimleri';

  @override
  String get kapLinkHint => 'Şirketin KAP sayfası tarayıcıda açılır';

  @override
  String get kapLinkFailed =>
      'KAP sayfası açılamadı. İnternet bağlantını kontrol et.';

  @override
  String get clearCartConfirm =>
      'Sepetteki tüm varlıklar silinecek. Emin misin?';

  @override
  String get pasteCsv => 'CSV yapıştır';

  @override
  String get cartEmpty => 'Sepet boş';

  @override
  String get cartCostLater => 'Maliyet sonra girilecek';

  @override
  String bulkScreenshotAdded(int count) {
    return '$count varlık sepete eklendi.';
  }

  @override
  String bulkScreenshotCostLater(int count) {
    return '$count varlığın maliyeti okunamadı: bugünkü fiyatla kaydedilir, satıra dokunup maliyetini girebilirsin.';
  }

  @override
  String bulkScreenshotNoQuantity(String codes) {
    return 'Adedi okunamadı, eklenmedi: $codes';
  }

  @override
  String get cartEmptyBody =>
      'Aşağıdaki + Varlık Ekle butonuyla art arda varlık ekleyip hepsini tek seferde kaydedebilirsin.';

  @override
  String get pasteFromStatement => 'Ekstreden ekle';

  @override
  String saveAllCount(int n) {
    return 'Tümünü kaydet ($n)';
  }

  @override
  String watchlistRowAdded(String ad) {
    return '$ad listeye eklendi';
  }

  @override
  String get removeFromWatchlist => 'Takipten çıkar';

  @override
  String get removeFromWatchlistFailed =>
      'Takipten çıkarılamadı. Bağlantını kontrol et.';

  @override
  String get currentPriceUpper => 'Güncel fiyat';

  @override
  String periodNoChange(String period) {
    return '$period · değişim yok';
  }

  @override
  String get unitPriceDiffNote =>
      'Değişim birim fiyat farkıdır; bu varlığa sahip değilsin.';

  @override
  String get notEnoughHistoryForAsset =>
      'Bu varlık için yeterli fiyat geçmişi yok.';

  @override
  String get searchingEllipsis => 'Aranıyor…';

  @override
  String noResultForQuery(String q) {
    return '\"$q\" için sonuç yok.';
  }

  @override
  String get watchlistInListLabel => 'Takipte';

  @override
  String get watchlistFullShort => 'Dolu';

  @override
  String watchlistCountOfLimit(int n, int limit) {
    return '$n/$limit takipte';
  }

  @override
  String get watchlistAddShort => 'Ekle';

  @override
  String watchlistLimitReached(int n) {
    return 'En fazla $n varlık takip edebilirsin. Yeni eklemek için birini çıkar.';
  }

  @override
  String watchlistLimitFree(int n) {
    return 'Ücretsiz planda en fazla $n varlık takip edebilirsin. Yer açmak için birini çıkar.';
  }

  @override
  String get partnershipAcceptedShort => 'Ortaklık kabul edildi.';

  @override
  String get partnershipRejectedShort => 'Ortaklık isteği reddedildi.';

  @override
  String get partnershipApprovalTitle => 'Ortaklık onayı';

  @override
  String get partnershipApprovalBody =>
      'Ortaklık kodunu giren kişileri buradan görüp onaylayabilirsin.';

  @override
  String get noPendingRequests => 'Bekleyen ortaklık isteği yok.';

  @override
  String get userWord => 'Kullanıcı';

  @override
  String get enteredYourCode => 'Ortaklık kodunuzu girdi ve onay bekliyor.';

  @override
  String get portfolioChange => 'Portföy değişimi';

  @override
  String aheadOfInflationPts(String pts) {
    return 'Enflasyonun $pts puan önünde';
  }

  @override
  String get trackingWithSandik => 'sandık ile takip ediyorum';

  @override
  String get shareCardNoAmounts =>
      'Kartta tutar yok; yalnızca yüzde ve etiketler.';

  @override
  String get preparingEllipsis => 'Hazırlanıyor…';

  @override
  String get shareAsImage => 'Görsel olarak paylaş';

  @override
  String get shareAsText => 'Metin olarak paylaş';

  @override
  String behindInflationPts(String pts) {
    return 'Enflasyonun $pts puan gerisinde';
  }

  @override
  String get assetNotFound => 'Varlık bulunamadı';

  @override
  String get myMarketReturn => 'Piyasa getirim';

  @override
  String mailAppFailed(String email) {
    return 'Mail uygulaması açılamadı. Lütfen $email adresine yaz.';
  }

  @override
  String get notifSubtitleIos => 'Sinyal, alarm, sessiz saat, Canlı Etkinlik';

  @override
  String get notifSubtitleAndroid =>
      'Sinyaller, fiyat alarmları, sessiz saatler';

  @override
  String get alertSetFromAssetScreen => 'Varlık ekranındaki zil ile kurulur';

  @override
  String lockOfferTitle(String yontem) {
    String _temp0 = intl.Intl.selectLogic(
      yontem,
      {
        'faceId': 'Face ID ile koru',
        'touchId': 'Touch ID ile koru',
        'biyometrik': 'Biyometrik kilitle koru',
        'other': 'Ekran kilidiyle koru',
      },
    );
    return '$_temp0';
  }

  @override
  String get lockOfferBody =>
      'Portföyün cebinde. Kilit açıkken uygulama araya girmeden seni tanır.';

  @override
  String get lockOfferBenefitPrivacy => 'Portföyün görünmez';

  @override
  String get lockOfferBenefitPrivacyBody =>
      'Telefonun başkasının eline geçerse tutarların senin doğrulaman olmadan açılmaz.';

  @override
  String lockOfferAccept(String yontem) {
    String _temp0 = intl.Intl.selectLogic(
      yontem,
      {
        'faceId': 'Face ID\'yi aç',
        'touchId': 'Touch ID\'yi aç',
        'biyometrik': 'Biyometrik kilidi aç',
        'other': 'Uygulama kilidini aç',
      },
    );
    return '$_temp0';
  }

  @override
  String get lockOfferDecline => 'Şimdi değil';

  @override
  String get lockOfferLater =>
      'Bunu sonra Ayarlar › Gizlilik\'ten açabilirsin.';

  @override
  String get noBiometricOnDevice =>
      'Bu cihazda biyometrik doğrulama ya da PIN tanımlı değil.';

  @override
  String get biometricPrompt =>
      'Biyometrik kilidi açmak için kimliğini doğrula';

  @override
  String get rateNotFetched =>
      'Kur henüz çekilmedi; tutarlar şimdilik ₺ görünür.';

  @override
  String baseCurrencyNote(String unit) {
    return 'Tutarlar bugünkü kurla $unit cinsinden gösterilir; hesaplar ₺ üzerinden yapılır.';
  }

  @override
  String get startHour => 'Başlangıç saati';

  @override
  String get endHour => 'Bitiş saati';

  @override
  String get liveActivityIosNote =>
      'iOS, Live Activity oturumunu en fazla 8 saat açık tutar. Uygulamayı açtıkça süre yenilenir; hiç açmazsanız kilit ekranından düşebilir.';

  @override
  String get marketClosedNote =>
      'Borsa kapalıyken hisse ve fonlar son kapanıştan, altın, döviz ve kripto canlı gösterilir.';

  @override
  String get hiddenWeekend =>
      'Şu an görünmüyor: hafta sonu gösterimi kapalı. Açmak için yukarıdaki anahtarı kullan.';

  @override
  String hiddenOutsideWindow(String start, String end) {
    return 'Şu an görünmüyor: saat $start-$end aralığının dışındasın. Banner $start\'da görünecek. Hemen görmek için \"Gün boyu göster\"i aç.';
  }

  @override
  String get quietStart => 'Sessizlik başlangıcı';

  @override
  String get quietEnd => 'Sessizlik bitişi';

  @override
  String quietHoursOn(String start, String end) {
    return '$start-$end arası bildirim gelmez';
  }

  @override
  String get quietHoursOff =>
      'Gece belirli saatlerde hiçbir proaktif bildirim gelmesin';

  @override
  String get passwordLabel => 'Şifre';

  @override
  String aheadOfInflationPeriod(String pts) {
    return 'Bu dönem enflasyonun $pts puan önünde.';
  }

  @override
  String percentileSentence(int pct) {
    return 'Katılımcıların %$pct kadarının üstündesin.';
  }

  @override
  String get noDrawdown => 'Bu pencerede portföyün zirvesinden gerilemedi.';

  @override
  String concentrationBody(String pct, String label, int n, String tail) {
    return 'Portföyünün %$pct\'i $label içinde; toplam $n pozisyonun var.$tail';
  }

  @override
  String get riskAdjustedReturn => 'Risk-ayarlı getiri';

  @override
  String get riskAdjustedBody =>
      'Yıllık getiri ÷ yıllık oynaklık. Sharpe oranının risksiz oransız hâli: aldığın her birim dalgalanma için kaç puan getiri.';

  @override
  String get timingEffectBody =>
      'Paranın getirisi (XIRR) − piyasa getirisi. Pozitifse alım tarihlerin piyasayı yendi; negatifse pahalıya girmişsin.';

  @override
  String recoveryDays(int n) {
    return '$n gün';
  }

  @override
  String get recoveryBody =>
      'En büyük düşüşün dibinden eski zirveye dönüş süresi.';

  @override
  String get notYet => 'Henüz yok';

  @override
  String get notRecoveredBody =>
      'En büyük düşüşün ardından eski zirveye henüz dönülmedi.';

  @override
  String get timingEffect => 'Zamanlama etkisi';

  @override
  String get recoveryWord => 'Toparlanma';

  @override
  String get intradayWord => 'Gün içi';

  @override
  String get todayWord => 'Bugün';

  @override
  String get nowWord => 'Şimdi';

  @override
  String behindInflationPeriod(String pts) {
    return 'Bu dönem enflasyonun $pts puan gerisinde.';
  }

  @override
  String nPeopleParen(int n) {
    return '($n kişi)';
  }

  @override
  String recoveredInDays(int n) {
    return ' ve $n günde toparladı';
  }

  @override
  String get notRecoveredYet => ' ve henüz o seviyeye dönmedi';

  @override
  String get singleAssetHeavy =>
      'Tek varlığın hareketi portföyünü belirgin etkiler.';

  @override
  String drawdownBody(String pct, String tail) {
    return 'Portföyün, gördüğü en yüksek seviyeden en fazla %$pct geriledi$tail.';
  }

  @override
  String get rangeAllTime => 'Tüm zamanlar';

  @override
  String get rangeLast7 => 'Son 7 gün';

  @override
  String get rangeLast30 => 'Son 30 gün';

  @override
  String get rangeLast90 => 'Son 90 gün';

  @override
  String get rangeThisYear => 'Bu yıl';

  @override
  String get rangeCustom => 'Özel';

  @override
  String get noRecords => 'Kayıt yok';

  @override
  String nRecords(int n) {
    return '$n kayıt';
  }

  @override
  String nShown(int n) {
    return ' · $n gösteriliyor';
  }

  @override
  String hareketToplamAlim(String tutar) {
    return 'Alım $tutar';
  }

  @override
  String hareketToplamSatis(String tutar) {
    return 'Satış $tutar';
  }

  @override
  String hareketToplamTemettu(String tutar) {
    return 'Temettü $tutar';
  }

  @override
  String get noMatchingRecords => 'Filtreye uyan kayıt yok';

  @override
  String get noTransactionsYet => 'Henüz işlem yok';

  @override
  String sinceDateToToday(String date) {
    return '$date → bugün';
  }

  @override
  String periodChangeSim(String period) {
    return '$period değişim · bugünkü portföyle';
  }

  @override
  String rowExpandedSemantics(String label) {
    return '$label, açık. Kapatmak için çift dokun.';
  }

  @override
  String gainAmount(String amount) {
    return 'kazanç $amount';
  }

  @override
  String flowBuyLower(String amount) {
    return 'dönem içi alım $amount';
  }

  @override
  String rowCollapsedSemantics(String label) {
    return '$label, kapalı. İçindeki ürünleri görmek için çift dokun.';
  }

  @override
  String lossAmount(String amount) {
    return 'kayıp $amount';
  }

  @override
  String flowSellLower(String amount) {
    return 'dönem içi satış $amount';
  }

  @override
  String get raceWhatIsNeverShared => 'Neler paylaşılmaz?';

  @override
  String get calculatingEllipsis => 'Hesaplanıyor…';

  @override
  String nThousandPeople(String n) {
    return '${n}K kişi';
  }

  @override
  String nPeopleUpper(int n) {
    return '$n kişi';
  }

  @override
  String get toneTop5 => 'Zirvedeki azınlıktasın';

  @override
  String get toneTop10 => 'Sandık\'ın en iyi %10\'undasın';

  @override
  String get toneTop25 => 'Ortalamanın çok üstündesin';

  @override
  String get toneTop50 => 'Ortalamanın üstündesin';

  @override
  String get toneTop75 => 'Ortalamaya yakınsın';

  @override
  String get toneRest => 'Daha iyisini yapabilirsin, 30G takip et';

  @override
  String get recapYourPortfolio => 'Portföyün';

  @override
  String get recapGrewThisYear => 'Bu yıl böyle büyüdün.';

  @override
  String get recapToughYear => 'Zor bir yıl oldu.';

  @override
  String get recapVsInflation => 'Enflasyona karşı · son 12 ay';

  @override
  String get recapKeptPower => 'Alım gücünü korudun ve üstüne koydun.';

  @override
  String get recapInflationWon => 'Son 12 ayda enflasyon öndeydi.';

  @override
  String recapInflationWindow(String start, String end) {
    return 'Ölçüm: $start - $end (TÜFE aylık yayımlandığı için pencere son açıklanan ayda biter)';
  }

  @override
  String get recapBestAsset => 'En çok kazandıran';

  @override
  String recapReturnedPct(String pct) {
    return 'Bugüne kadar %$pct getirdi.';
  }

  @override
  String get recapMostPatient => 'En sabırlı olduğun';

  @override
  String recapInPortfolioDays(int n) {
    return '$n gündür portföyünde.';
  }

  @override
  String recapTypeCount(int n) {
    return '$n türde varlık ile.';
  }

  @override
  String get recapForAYear => 'Bir yıl boyunca.';

  @override
  String get recapPremiumSatiri => 'Yeni yılı aylık raporla izle';

  @override
  String recapShareTitle(int year) {
    return 'sandık özetim $year';
  }

  @override
  String get shareWord => 'Paylaş';

  @override
  String get scopeTogether => 'Birlikte';

  @override
  String get scopeMe => 'Ben';

  @override
  String get scopeLabel => 'Kapsam';

  @override
  String get scopeSearch => 'Ortak ara';

  @override
  String scopePeopleCount(int n) {
    return '$n kişi';
  }

  @override
  String get scopeSwipeHint => 'Kartı sağa/sola kaydırarak da geçebilirsin';

  @override
  String get scopeNoMatch => 'Eşleşen ortak yok';

  @override
  String get scopeWho => 'Kimin portföyü';

  @override
  String get scopePartners => 'Ortaklar';

  @override
  String get chartTypeTooltip => 'Grafik tipi';

  @override
  String get chartIndicatorsButton => 'Göstergeler';

  @override
  String chartIndicatorsOn(int n) {
    return '$n açık';
  }

  @override
  String chartIndicatorsSemantics(int n) {
    return 'Göstergeler, $n açık';
  }

  @override
  String get chartIndicatorsHint =>
      'Gösterge ve grafik katmanlarını açar ya da kapatır';

  @override
  String get chartCandleChip => 'Mum';

  @override
  String get chartIntervalM1 => '1 dk';

  @override
  String get chartIntervalH1 => '1 sa';

  @override
  String get chartIntervalH4 => '4 sa';

  @override
  String get chartIntervalD1 => 'Gün';

  @override
  String get chartIntervalW1 => 'Hafta';

  @override
  String get chartIntervalMo1 => 'Ay';

  @override
  String get chartIntervalM1Long => '1 dakikalık';

  @override
  String get chartIntervalH1Long => '1 saatlik';

  @override
  String get chartIntervalH4Long => '4 saatlik';

  @override
  String get chartIntervalD1Long => 'günlük';

  @override
  String get chartIntervalW1Long => 'haftalık';

  @override
  String get chartIntervalMo1Long => 'aylık';

  @override
  String chartIntervalSemantics(String aralik) {
    return 'Mum aralığı: $aralik mumlar';
  }

  @override
  String get chartCandleFromCloses =>
      'Bu varlık günde tek fiyat yayımlar; mumlar günlük fiyatlardan kurulur.';

  @override
  String chartOhlcLine(
      String acilis, String yuksek, String dusuk, String kapanis) {
    return 'A $acilis · Y $yuksek · D $dusuk · K $kapanis';
  }

  @override
  String get whatsNewTitle => 'Yenilikler';

  @override
  String get whatsNewEmpty => 'Bu sürüm için not yok.';

  @override
  String appVersionLabel(String surum) {
    return 'sandık · sürüm $surum';
  }

  @override
  String get shareCardBest => 'En iyi';

  @override
  String get shareCardWorst => 'En zayıf';

  @override
  String get shareCardUpDays => 'Artıda gün';

  @override
  String shareCardUpDaysValue(int up, int total) {
    return '$up/$total';
  }

  @override
  String shareCardReal(String pct) {
    return 'reel $pct';
  }

  @override
  String get shareCardXirr => 'Yıllık getiri';

  @override
  String get shareCardDrawdown => 'En derin düşüş';

  @override
  String get shareCardPatient => 'En sabırlı';

  @override
  String get shareCardAllocation => 'Dağılım';

  @override
  String get shareCardTracked => 'Takip';

  @override
  String get shareCardInvestors => 'Yatırımcıların';

  @override
  String shareCardBetterThanPct(int pct, String ek) {
    return '%$pct\'$ek iyi';
  }

  @override
  String shareCardRange(String start, String end) {
    return '$start - $end';
  }

  @override
  String get notifTypePartner => 'Ortaklık';

  @override
  String get notifTypeDailyBrief => 'Günlük';

  @override
  String get notifTypeWeekly => 'Haftalık';

  @override
  String get notifTypeReminder => 'Hatırlatma';

  @override
  String notifToday(String time) {
    return 'Bugün $time';
  }

  @override
  String get reviewPromptTitle => 'sandık\'ı seviyor musun?';

  @override
  String get reviewPromptBody =>
      'Kısa bir puan, uygulamanın daha çok yatırımcıya ulaşmasını sağlar. İstersen sonra da verebilirsin.';

  @override
  String get reviewPromptYes => 'Evet, değerlendir';

  @override
  String get reviewPromptLater => 'Sonra';

  @override
  String get reviewPromptIssue => 'Bir sorun var';

  @override
  String get rateAppTitle => 'sandık\'ı değerlendir';

  @override
  String get todayMarketOnly => 'sadece fiyat etkisi';

  @override
  String todayOpensAt(String when) {
    return '$when açılır';
  }

  @override
  String get todayClosedWord => 'Piyasa kapalı';

  @override
  String todayHalfDayClose(String time) {
    return 'Bugün borsa $time\'da kapanır.';
  }

  @override
  String todayHolidayTomorrow(String date) {
    return 'Yarın borsa kapalı. Sonraki işlem günü: $date.';
  }

  @override
  String get todayLiveWord => 'Canlı';

  @override
  String get todayNoDataYet => 'Bugünün verisi henüz gelmedi';

  @override
  String get todayLoading => 'Gün içi veri geliyor';

  @override
  String get todayRealLabel => 'Enflasyona göre';

  @override
  String get todayGoalLabel => 'Hedef';

  @override
  String get todayGoalDone => 'Ulaşıldı';

  @override
  String todayGoalDoneHint(String goal) {
    return 'Hedefin $goal · yenisini seç';
  }

  @override
  String get todayTitle => 'Bugün';

  @override
  String todayScopeOf(String name) {
    return '$name bugünü';
  }

  @override
  String todayAt(String time) {
    return 'bugün $time';
  }

  @override
  String todayCloseAt(String close) {
    return '$close kapanış';
  }

  @override
  String get todayClosedShort => 'Kapalı';

  @override
  String get todayGoalNewAction => 'Yenisini seç';

  @override
  String get todayVerdictUp => 'Yükseldi';

  @override
  String get todayVerdictDown => 'Geriledi';

  @override
  String get todayVerdictFlat => 'Yerinde saydı';

  @override
  String get todayChipWeek => 'Hafta';

  @override
  String get todayChipMonth => 'Ay';

  @override
  String get todayChipYear => 'Yıl';

  @override
  String get todayMoversTitle => 'Bugün en çok oynayanlar';

  @override
  String get todayMoversAll => 'Tümü';

  @override
  String get todayPurchasingQuestion => 'Paran fiyatlara yetişiyor mu?';

  @override
  String get todayHundredBefore => 'Geçen yılki 100 liran bugün ';

  @override
  String todayHundredAmount(String amount) {
    return '$amount lira';
  }

  @override
  String get todayPricesAhead => 'Fiyatlar önde';

  @override
  String get todayYouAhead => 'Sen öndesin';

  @override
  String todayPurchasingDetail(String you, String cpi) {
    return 'Paran $you büyüdü, fiyatlar $cpi arttı';
  }

  @override
  String get todayLast12Months => 'son 12 ay';

  @override
  String get todayGoalSetAction => 'Hedef belirle';

  @override
  String todayGoalProgressTitle(int pct) {
    return 'Hedefe %$pct';
  }

  @override
  String todayGoalLeftShort(String left) {
    return '$left kaldı';
  }

  @override
  String get goalTitle => 'Portföy hedefi';

  @override
  String get goalHint =>
      'Ana sayfada ilerlemeni gösterir; hesapları değiştirmez.';

  @override
  String get goalInvalid => 'Geçerli bir tutar gir';

  @override
  String get goalRemove => 'Hedefi kaldır';

  @override
  String partnerInviteMessage(String code, String link) {
    return 'Merhaba! sandık portföy uygulamasında seninle ortak olmak istiyorum.\n\nOrtak kodun: $code\n\nUygulamayı indir, Profil → \"Ortak Kodu Gir\" bölümünden bu kodu gir:\n$link';
  }

  @override
  String get partnerInviteSubject => 'sandık ortak daveti';

  @override
  String get notifTypeMonthly => 'Aylık';

  @override
  String get marketDollar => 'Dolar';

  @override
  String get marketEuro => 'Euro';

  @override
  String get marketGold => 'Gram altın';

  @override
  String get marketBist => 'BIST 100';

  @override
  String get marketBitcoin => 'Bitcoin';

  @override
  String get notifTypeWatchlist => 'Takip';

  @override
  String get notifTypeInflation => 'TÜFE';

  @override
  String alarmSuggest(String name) {
    return '$name eklendi. Fiyatı izlemek için alarm kur?';
  }

  @override
  String get alarmSuggestAction => 'Alarm kur';

  @override
  String get briefSlotTitle => 'Brifing saati';

  @override
  String get briefSlotMorning => 'Sabah 09:45';

  @override
  String get briefSlotEvening => 'Akşam 18:30 (kapanış)';

  @override
  String get sectionResult => 'Ne oldu?';

  @override
  String get sectionWhy => 'Neden böyle?';

  @override
  String get sectionDetail => 'Ayrıntılar';

  @override
  String get sectionDepth => 'Daha fazlası';

  @override
  String get sectionDepthHint => 'Yıllık getiri, sağlık, karakter';

  @override
  String get myAlarms => 'Alarmlarım';

  @override
  String get identityCrypto => 'Kripto para';

  @override
  String get pickCryptoTap => 'Kripto seçmek için dokun';

  @override
  String get pickCryptoPrompt => 'Bir kripto para seç';

  @override
  String cryptoSelectedSemantics(String name) {
    return 'Seçili kripto: $name. Değiştirmek için çift dokun.';
  }

  @override
  String get cryptoPickerTitle => 'Kripto paralar';

  @override
  String get cryptoSearchHint => 'Ad ya da kod ara (BTC, Ethereum…)';

  @override
  String get cryptoLoading => 'Kripto listesi yükleniyor';

  @override
  String get cryptoLoadFailed => 'Kripto listesi yüklenemedi';

  @override
  String get cryptoSourceNote =>
      'Fiyatlar Binance\'ten, dakikada bir güncellenir. Yatırım tavsiyesi değildir.';

  @override
  String get priceDelayed => 'Gecikmeli';

  @override
  String priceDelayedSemantics(String time) {
    return 'Fiyat gecikmeli, son güncelleme $time';
  }

  @override
  String get period5Y => '5 yıl';

  @override
  String get vsPeriodReturnUpper => 'Dönem getirisi';

  @override
  String get vsTodayUpper => 'Bugün';

  @override
  String get vsMaxDrawdownUpper => 'En büyük düşüş';

  @override
  String get vsVolatilityUpper => 'Oynaklık (yıllık)';

  @override
  String vsRangePosition(String pct) {
    return 'Fiyat dönem aralığının %$pct noktasında';
  }

  @override
  String vsDayRangePosition(String pct) {
    return 'Fiyat gün aralığının %$pct noktasında';
  }

  @override
  String get adPositionUpper => 'Pozisyonun';

  @override
  String adPositionLine(String amount, String pct) {
    return 'Pozisyonun: $amount ($pct)';
  }

  @override
  String get adCrossedAboveCost => 'Maliyetinin üstüne çıktı';

  @override
  String get adCrossedBelowCost => 'Maliyetinin altına indi';

  @override
  String adInflationThrough(String month) {
    return '$month TÜFE\'sine kadar';
  }

  @override
  String chartOpenLabel(String time, String value) {
    return 'Açılış · $time · $value';
  }

  @override
  String get posQuantity => 'Miktar';

  @override
  String get posBuyPrice => 'Alış fiyatın (ortalama)';

  @override
  String get posTodayPrice => 'Bugünkü fiyat';

  @override
  String get posTotalCost => 'Ödediğin toplam';

  @override
  String get posCurrentValue => 'Bugünkü değer';

  @override
  String get posPortfolioShare => 'Portföyündeki payı';

  @override
  String get posTotalPnl => 'Toplam kâr/zarar';

  @override
  String posPeriodPnl(String period) {
    return '$period kâr/zarar';
  }

  @override
  String chartPrevCloseLabel(String value) {
    return 'Önceki kapanış · $value';
  }

  @override
  String chartDayStartLabel(String value) {
    return 'Gün başı · $value';
  }

  @override
  String chartStartLabel(String date, String value) {
    return 'Başlangıç · $date · $value';
  }

  @override
  String chartAlarmLabel(String price, String arrow, String detail) {
    return '$price $arrow $detail';
  }

  @override
  String chartAlarmMore(int count) {
    return '+$count';
  }

  @override
  String chartAlarmA11y(String price, String detail) {
    return 'Fiyat alarmı $price, $detail';
  }

  @override
  String get chartAlarmRises => 'üstüne çıkınca';

  @override
  String get chartAlarmFalls => 'altına inince';

  @override
  String get chartAlarmAboveChart => 'grafiğin üstünde';

  @override
  String get chartAlarmBelowChart => 'grafiğin altında';

  @override
  String chartCostLabel(String price) {
    return 'Maliyetin $price';
  }

  @override
  String chartCostOutside(String price, String detail) {
    return 'Maliyetin $price $detail';
  }

  @override
  String chartCostA11yAbove(String price, String pct) {
    return 'Maliyetin $price. Fiyat maliyetinin $pct üstünde.';
  }

  @override
  String chartCostA11yBelow(String price, String pct) {
    return 'Maliyetin $price. Fiyat maliyetinin $pct altında.';
  }

  @override
  String chartCostA11yAt(String price) {
    return 'Maliyetin $price. Fiyat maliyetinde.';
  }

  @override
  String get configureShort => 'Ayarla';

  @override
  String get posAvgCost => 'Ortalama maliyet';

  @override
  String get costsEmptyRow => 'Masraflar · kaydedilmemiş';

  @override
  String get costsHowToAdd => 'Nasıl eklenir';

  @override
  String get costsEmptyA11y =>
      'Masraflar kaydedilmemiş. Nasıl ekleneceğini görmek için aç.';

  @override
  String get costsNoAmountA11y => 'tutar kaydı yok';

  @override
  String pricesRefreshedAt(String time) {
    return 'Fiyatlar güncellendi · $time';
  }

  @override
  String get todayGoalNone => 'Hedefin yok';

  @override
  String get pfModeTotal => 'Toplam';

  @override
  String get pfModeToday => 'Bugün';

  @override
  String pfModeA11y(String mode) {
    return 'Kartlarda gösterilen: $mode';
  }

  @override
  String pfAssetsHeader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count varlık',
      one: '1 varlık',
    );
    return '$_temp0';
  }

  @override
  String pfAltinGramSatiri(String gram, String has) {
    return 'Toplam $gram gr · 24 ayar karşılığı $has gr';
  }

  @override
  String pfAltinGramSemantik(String gram, String has) {
    return 'Altının toplamı $gram gram, 24 ayar karşılığı $has gram';
  }

  @override
  String get pfTodayTraded => 'Bugün işlem var';

  @override
  String get pfTodayNoData => 'Gün içi veri yok';

  @override
  String get pfTodayWaiting => 'Veri bekleniyor';

  @override
  String get sortTodayMove => 'Bugünkü hareket';

  @override
  String get sortTodayMoveSub => 'En çok oynayan önce';

  @override
  String get sortName => 'Ada göre';

  @override
  String get sortNameSub => 'A\'dan Z\'ye';

  @override
  String get chartNowLabel => 'Şimdi';

  @override
  String get vsWatch => 'Takip et';

  @override
  String get vsSelect => 'Bunu seç';

  @override
  String get vsGoToPosition => 'Pozisyonuma git';

  @override
  String get vsOwnedNote =>
      'Bu varlık portföyünde. Al ve sat pozisyon ekranından yapılır.';

  @override
  String vsRemovedFromWatchlist(String name) {
    return '$name takipten çıkarıldı';
  }

  @override
  String vsChartSemantics(String name, String period) {
    return '$name fiyat grafiği, $period';
  }

  @override
  String vsOpenDetailSemantics(String name) {
    return '$name grafiğini ve istatistiklerini gör';
  }

  @override
  String vsWatchSemantics(String name) {
    return '$name takibe al';
  }

  @override
  String vsUnwatchSemantics(String name) {
    return '$name takipten çıkar';
  }

  @override
  String get vsLoadFailed =>
      'Fiyat geçmişi alınamadı. Bağlantını kontrol edip dönemi yeniden seç.';

  @override
  String vsSheetSemantics(String name) {
    return '$name varlık sayfası';
  }

  @override
  String get searchRecentUpper => 'Son baktıkların';

  @override
  String get searchMarketsUpper => 'Piyasalar';

  @override
  String searchShowAll(int count) {
    return 'Tümü ($count)';
  }

  @override
  String get searchInPortfolioTag => 'Portföyünde';

  @override
  String get searchAssetsSemantics => 'Varlık ara';

  @override
  String get searchChip => 'Ara';

  @override
  String get aramaIpucuOrnekli => 'ör. THYAO ya da 5 çeyrek';

  @override
  String aramaHizliHesap(String miktar, String ad, String tutar) {
    return '$miktar $ad ≈ $tutar';
  }

  @override
  String get aramaHizliHesapEkle => 'Portföyüne ekle';

  @override
  String aramaHizliHesapTers(String tutar, String miktar, String ad) {
    return '$tutar ≈ $miktar $ad';
  }

  @override
  String get aramaHizliHesapKuyumcuSatis => 'Kuyumcu satış fiyatından';

  @override
  String get aramaHizliHesapSatis => 'Satış fiyatından';

  @override
  String get hataBizeYaz => 'Sorun sürüyorsa bize yaz';

  @override
  String get hataBizeYazEtiket => 'Sorun sürüyorsa bize e-posta yaz';

  @override
  String get hataMailAcilamadi =>
      'E-posta uygulaması açılamadı. Bu adrese yazabilirsin:';

  @override
  String get hataAdresiKopyala => 'Adresi kopyala';

  @override
  String get hataAdresKopyalandi => 'Adres kopyalandı';

  @override
  String get hataBaslik => 'Hata';

  @override
  String get hataBaglanti =>
      'Bağlantı kurulamadı. İnternetini kontrol et; VPN kullanıyorsan kapatıp tekrar dene.';

  @override
  String get hataBilinmeyen => 'Bilinmeyen bir hata oluştu.';

  @override
  String get hataGenel => 'Bir şeyler ters gitti, tekrar dene.';

  @override
  String get hataVeriOkunamadi => 'Sunucudan gelen veri okunamadı.';

  @override
  String get hataKayitVar => 'Bu kayıt zaten var.';

  @override
  String get hataYetkiYok => 'Bu işlem için yetkin yok.';

  @override
  String get hataVeriIslemi => 'Veri işlemi başarısız oldu.';

  @override
  String get hataDosyaIslemi => 'Dosya işlemi başarısız oldu.';

  @override
  String get hataOturumDoldu => 'Oturumun süresi doldu. Tekrar giriş yap.';

  @override
  String get hataCokDeneme =>
      'Çok fazla deneme. Lütfen birkaç dakika sonra tekrar dene.';

  @override
  String get hataIslemTamamlanamadi =>
      'İşlem tamamlanamadı. Biraz sonra tekrar dene.';

  @override
  String get grafikYukleniyor => 'Grafik yükleniyor';

  @override
  String get searchRecentRemove => 'Listeden kaldır';

  @override
  String get searchAllActions => 'Tüm eylemler';

  @override
  String get searchShortHint => 'Hisse, fon, altın, döviz, kripto';

  @override
  String get kullaniciAdiBaslik => 'Kullanıcı adını seç';

  @override
  String get kullaniciAdiAciklama =>
      'Ortağın seni bu adla görür, uygulamada da bu ad görünür. Sonra Ayarlar > Hesap\'tan değiştirebilirsin.';

  @override
  String get kullaniciAdiZorunluNot =>
      'Devam etmek için bir kullanıcı adı gerekiyor. Uygun bir ad seçtiğin an devam edebilirsin.';

  @override
  String get kullaniciAdiUygunDevam => 'Bu ad uygun. Devam edebilirsin.';

  @override
  String get kullaniciAdiEtiket => 'Kullanıcı adı';

  @override
  String get kullaniciAdiKurallar =>
      '3-20 karakter: harf, rakam, nokta ve alt çizgi. Harfle başlar, boşluk olmaz.';

  @override
  String get kullaniciAdiHataBicim =>
      '3-20 karakter olmalı; harfle başlar, yalnız harf, rakam, . ve _ içerir.';

  @override
  String get kullaniciAdiHataUygunsuz =>
      'Bu ad uygun değil. Başka bir ad dene.';

  @override
  String get kullaniciAdiHataAyrilmis => 'Bu ad ayrılmış. Başka bir ad dene.';

  @override
  String get kullaniciAdiHataAlinmis => 'Bu ad alınmış. Başka bir ad dene.';

  @override
  String get kullaniciAdiHataBilinmiyor =>
      'Kaydedilemedi. Biraz sonra tekrar dene.';

  @override
  String get kullaniciAdiUygun => 'Bu ad kullanılabilir.';

  @override
  String get kullaniciAdiDevam => 'Devam et';

  @override
  String get kullaniciAdiSecilmedi => 'Henüz seçilmedi';

  @override
  String get kullaniciAdiCikis => 'Çıkış yap';

  @override
  String get deletedFilter => 'Silinenler';

  @override
  String get deletedEmptyTitle => 'Silinmiş kayıt yok';

  @override
  String get deletedEmptyBody =>
      'Bir varlığı sildiğinde alım, satım ve silinme tarihleri burada durur; portföy toplamına girmez.';

  @override
  String get ipoTitle => 'Halka arzlar';

  @override
  String get ipoProfileRowSubtitle => 'Takvim, fiyat ve katılım kaydı';

  @override
  String get ipoGroupTalep => 'Talep toplanıyor';

  @override
  String get ipoGroupYaklasan => 'Yaklaşan';

  @override
  String get ipoGroupIslemBekliyor => 'İşlem görmeyi bekliyor';

  @override
  String get ipoGroupIslemGoruyor => 'İşlem görüyor';

  @override
  String get ipoGroupBilinmiyor => 'Tarihi belirsiz';

  @override
  String ipoOfflineNote(String tarih) {
    return 'Çevrimdışı: $tarih tarihli liste gösteriliyor.';
  }

  @override
  String get ipoOfflineNoDate => 'Çevrimdışı: kayıtlı liste gösteriliyor.';

  @override
  String ipoListDate(String tarih) {
    return 'Liste tarihi: $tarih';
  }

  @override
  String get ipoEmpty => 'Şu an listede halka arz yok.';

  @override
  String get ipoDisclaimer =>
      'Bilgi amaçlıdır, yatırım tavsiyesi değildir. Tarih ve fiyatı aracı kurumundan doğrula.';

  @override
  String ipoRowTalep(String aralik) {
    return 'Talep: $aralik';
  }

  @override
  String ipoRowIslem(String tarih) {
    return 'İşlem: $tarih';
  }

  @override
  String get ipoFieldTalep => 'Talep toplama';

  @override
  String get ipoFieldFiyat => 'Halka arz fiyatı';

  @override
  String get ipoFieldDagitim => 'Dağıtım';

  @override
  String get ipoFieldIslem => 'İşlem başlangıcı';

  @override
  String get ipoFieldPazar => 'Pazar';

  @override
  String get ipoFieldGuncelleme => 'Bilgi tarihi';

  @override
  String get ipoDagitimEsit => 'Eşit';

  @override
  String get ipoDagitimOransal => 'Oransal';

  @override
  String get ipoOpenSource => 'Kaynağı aç';

  @override
  String get ipoSourceFailed => 'Bağlantı açılamadı.';

  @override
  String get ipoAddToCalendar => 'Takvime ekle';

  @override
  String get ipoAddToCalendarA11y =>
      'Talep son günü ve işlem başlangıcını takvime ekle';

  @override
  String ipoCalendarDeadline(String kod) {
    return '$kod talep son günü';
  }

  @override
  String ipoCalendarFirstTrade(String kod) {
    return '$kod işlem başlangıcı';
  }

  @override
  String ipoCalendarSubject(String kod) {
    return '$kod halka arz tarihleri';
  }

  @override
  String get addToCalendar => 'Takvime ekle';

  @override
  String get calendarDepositMaturity => 'Vadeli mevduat vade günü';

  @override
  String calendarCouponDay(String ad) {
    return '$ad kupon günü';
  }

  @override
  String calendarDividendEstimated(String kod) {
    return '$kod temettü günü (tahmini)';
  }

  @override
  String get calendarDividendNote =>
      'Geçen yılın hak gününün yıl dönümü. Şirketin açıkladığı bir tarih değil.';

  @override
  String get ipoParticipate => 'Katıldım, portföye ekle';

  @override
  String get ipoParticipateHint =>
      'Sana düşen lot sayısını yaz; alış fiyatı ve tarih hazır gelir. İşlem başlayana kadar hisse portföyünde halka arz fiyatıyla görünür.';

  @override
  String get ipoParticipateHintTraded =>
      'Sana düşen lot sayısını yaz; alış fiyatı (halka arz fiyatı) ve ilk işlem günü hazır gelir. Hisse portföyünde canlı fiyatıyla görünür.';

  @override
  String get ipoParticipateNoPrice =>
      'Halka arz fiyatı listede yok: formda alış fiyatını kendin yaz. İşlem görmeyen hissenin fiyatı bulunamaz; boş bırakırsan maliyet 0 kaydedilir.';

  @override
  String get ipoParticipateLater =>
      'Dağıtım sonuçları talep toplama bitince açıklanır. Katıldıysan o zaman buradan portföyüne ekleyebilirsin.';

  @override
  String get ipoParticipationSaved => 'Halka arz lotun portföyüne eklendi.';

  @override
  String txDateLabeled(String tur, String tarih) {
    return '$tur: $tarih';
  }

  @override
  String deletedOnDate(String tarih) {
    return 'Silinme: $tarih';
  }

  @override
  String get pickGoldPrompt => 'Bir altın türü seç';

  @override
  String get pickCurrencyPrompt => 'Bir döviz seç';

  @override
  String get raceLive => 'Canlı';

  @override
  String get raceLiveJustNow => 'Canlı · az önce güncellendi';

  @override
  String raceLiveSecondsAgo(int n) {
    return 'Canlı · $n sn önce güncellendi';
  }

  @override
  String raceLiveMinutesAgo(int n) {
    return 'Canlı · $n dk önce güncellendi';
  }

  @override
  String get raceYou => 'Sen';

  @override
  String get raceYouTag => 'Sen';

  @override
  String get raceVs => 'VS';

  @override
  String raceGapToLeader(String fark) {
    return 'Lidere $fark puan';
  }

  @override
  String get duelTied => 'Başa baş gidiyorsunuz';

  @override
  String duelAhead(String ad, String adIyelik, String fark) {
    return '$adIyelik $fark puan önündesin';
  }

  @override
  String raceRankUp(int n) {
    return '$n sıra yükseldi';
  }

  @override
  String raceRankDown(int n) {
    return '$n sıra düştü';
  }

  @override
  String get filterButton => 'Filtrele';

  @override
  String filterButtonActive(int n) {
    return 'Filtrele, $n etkin';
  }

  @override
  String get filterReset => 'Sıfırla';

  @override
  String get filterPeriodHeader => 'Dönem';

  @override
  String get filterTypeHeader => 'Tür';

  @override
  String filterShowN(int n) {
    return '$n kaydı göster';
  }

  @override
  String get filterNoMatch => 'Eşleşen kayıt yok';

  @override
  String filterRemove(String ad) {
    return '$ad filtresini kaldır';
  }

  @override
  String get assetTypeDeposit => 'Mevduat';

  @override
  String get assetTypePension => 'BES';

  @override
  String get tickerHintDeposit => 'Sözleşmeden hesaplanır';

  @override
  String get tickerHintPension => 'TEFAS emeklilik fonu kodu';

  @override
  String get depositBank => 'Banka';

  @override
  String get depositPrincipal => 'Yatırdığın tutar';

  @override
  String get depositRate => 'Yıllık faiz (brüt, %)';

  @override
  String get depositKindTerm => 'Vadeli';

  @override
  String get depositKindDaily => 'Günlük faizli';

  @override
  String get depositTerm => 'Vade';

  @override
  String depositDays(int n) {
    return '$n gün';
  }

  @override
  String get depositCustomDays => 'Özel';

  @override
  String get depositCustomDaysHint => 'Gün sayısı';

  @override
  String get depositStart => 'Başlangıç';

  @override
  String get depositWithholding => 'Stopaj (%)';

  @override
  String get depositWithholdingHint =>
      'Vadeye göre önerildi. Bankan farklı uyguluyorsa düzelt.';

  @override
  String get depositMaturity => 'Vade sonu';

  @override
  String get depositNetReturn => 'Net getiri';

  @override
  String get depositAtMaturity => 'Vade sonunda';

  @override
  String get depositDailyNet => 'Günlük net';

  @override
  String get depositErrorBank => 'Banka adını yaz.';

  @override
  String get depositErrorPrincipal => 'Tutarı yaz.';

  @override
  String get depositErrorRate => 'Faiz oranını yaz.';

  @override
  String get depositErrorDays => 'Vadeyi gün olarak yaz.';

  @override
  String get depositErrorWithholding => 'Stopaj 0 ile 100 arasında olmalı.';

  @override
  String get depositAccrualNote =>
      'Faiz vade sonunda anaparaya eklenir; o güne kadar değer anaparada kalır. Vadeyi erken bozarsan banka faizi ödemeyebilir.';

  @override
  String depositPeriodN(int n) {
    return '$n. dönem';
  }

  @override
  String depositDaysLeft(int n) {
    return 'Vadeye $n gün';
  }

  @override
  String get depositMatured => 'Vadesi doldu';

  @override
  String get depositMaturedBody =>
      'Faiz eklendi. Yeni dönemi başlatmak için yeni faizi gir; girmezsen değer olduğu gibi kalır.';

  @override
  String get depositThisPeriod => 'Bu dönem net';

  @override
  String get depositRenew => 'Yenile';

  @override
  String get depositWithdraw => 'Çektim';

  @override
  String get depositRenewTitle => 'Yeni dönem';

  @override
  String get depositRenewSaved => 'Yeni dönem başladı';

  @override
  String get depositRateUpdate => 'Oranı güncelle';

  @override
  String get depositWithdrawTitle => 'Parayı çektin mi?';

  @override
  String depositWithdrawBody(String amount) {
    return 'Mevduat bugünkü değeriyle ($amount) satılmış olarak kaydedilir.';
  }

  @override
  String get depositWithdrawConfirm => 'Çektim, kapat';

  @override
  String get depositWithdrawn => 'Mevduat kapatıldı';

  @override
  String get pensionCompany => 'Emeklilik şirketi';

  @override
  String get pensionCompanyHint => 'Örn. Anadolu Hayat';

  @override
  String get pensionEntryDate => 'Sisteme giriş';

  @override
  String get pensionEntryDateHint =>
      'Devlet katkısının hak ediş oranı buna bağlı.';

  @override
  String get pensionFunds => 'Fon dağılımı';

  @override
  String get pensionAddFund => 'Fon ekle';

  @override
  String pensionShareTotal(String pct) {
    return 'Toplam $pct';
  }

  @override
  String get pensionShareError => 'Fon payları toplamı %100 olmalı.';

  @override
  String get pensionFundError => 'En az bir emeklilik fonu seç.';

  @override
  String get pensionGov => 'Devlet katkısı';

  @override
  String get pensionGovFund => 'Devlet katkısı fonu';

  @override
  String get pensionGovFundHint =>
      'Bilmiyorsan boş bırak; devlet katkısı eklenmez.';

  @override
  String get pensionMonthly => 'Aylık katkı';

  @override
  String get pensionDay => 'Katkı günü';

  @override
  String get pensionErrorCompany => 'Şirket adını yaz.';

  @override
  String get pensionErrorBalance =>
      'Ana para ile getirinin toplamı sıfırdan büyük olmalı.';

  @override
  String get pensionErrorGovFund => 'Devlet katkısı birikimi için fonu da seç.';

  @override
  String pensionPriceMissing(String code) {
    return '$code fonunun fiyatı alınamadı. Birazdan tekrar dene.';
  }

  @override
  String get pensionPickFund => 'Emeklilik fonu seç';

  @override
  String get pensionPickGovFund => 'Devlet katkısı fonu seç';

  @override
  String get pensionSearchFund => 'Fon kodu ya da adı';

  @override
  String get pensionNoFundFound => 'Eşleşen emeklilik fonu yok';

  @override
  String get pensionCardTitle => 'BES';

  @override
  String pensionYear(int n) {
    return '$n. yıl';
  }

  @override
  String get pensionTotal => 'Toplam birikim';

  @override
  String get pensionOwn => 'Senin katkın';

  @override
  String get pensionGovShort => 'Devlet';

  @override
  String get pensionReturn => 'Getiri';

  @override
  String get pensionIfLeave => 'Bugün çıkarsan (vergi öncesi)';

  @override
  String get pensionVesting => 'Devlet katkısı hak ediş';

  @override
  String get currentValueUpper => 'Güncel değer';

  @override
  String get depositCardRate => 'Faiz';

  @override
  String depositCardRateValue(String rate, String wht) {
    return '%$rate brüt · stopaj %$wht';
  }

  @override
  String get depositWithholdingManual =>
      'Bu oranı sen girdin; vade ya da tarih değişince öneri üstüne yazılmaz.';

  @override
  String get depositAccrualNoteDaily =>
      'Faiz her gün sonunda net olarak eklenir; gün içinde değer değişmez.';

  @override
  String depositAlreadyMatured(String date) {
    return 'Bu dönemin vadesi $date tarihinde dolmuş. Kaydettikten sonra karttan yeni dönemi başlatabilirsin.';
  }

  @override
  String get depositRenewStartHint =>
      'Banka vadeli hesabı vade gününde yeniler. Başka bir günde yenilediysen tarihi değiştir; aradaki günler faizsiz sayılır.';

  @override
  String pensionVestingNextIn(String now, String duration, String next) {
    return '$now · $duration sonra $next';
  }

  @override
  String pensionVestingSoon(String now, String next) {
    return '$now · bir ay içinde $next';
  }

  @override
  String pensionYears(int n) {
    return '$n yıl';
  }

  @override
  String pensionMonths(int n) {
    return '$n ay';
  }

  @override
  String pensionYearsMonths(int years, int months) {
    return '$years yıl $months ay';
  }

  @override
  String dividendAboveGross(String gross) {
    return 'Net tutar brütten ($gross) büyük olamaz. Alanı kontrol et.';
  }

  @override
  String get pensionAddContribution => 'Bu ayın katkısını ekle';

  @override
  String get pensionContributionTitle => 'Katkı ekle';

  @override
  String get pensionContributionAmount => 'Katkı tutarı';

  @override
  String get pensionContributionGovCapped =>
      'Bu yılın devlet katkısı sınırı doldu.';

  @override
  String get pensionContributionSaved => 'Katkı eklendi';

  @override
  String get pensionContributionDue => 'Bu ayın katkısı henüz eklenmedi.';

  @override
  String get pensionNoGovFund =>
      'Devlet katkısı fonu seçilmedi; devlet katkısı eklenmez.';

  @override
  String get pensionPrincipal => 'Ana para (ödediğin katkı)';

  @override
  String get pensionPrincipalHint =>
      'Bugüne kadar cebinden yatırdığın toplam; ekstrende \"katkı payı\" diye geçer.';

  @override
  String get pensionGain => 'Getiri (kâr)';

  @override
  String get pensionGainHint => 'Ekstrendeki getiri. Zarardaysan eksiyle yaz.';

  @override
  String get pensionHistoryHint =>
      'Grafik, bugünkü fon paylarını fonlarının gerçek fiyat geçmişiyle değerler; geçmişte dağılımın farklıydıysa eski dönemler birebir tutmaz.';

  @override
  String get pensionGovPrincipal => 'Devlet katkısı ana parası';

  @override
  String get pensionGovGain => 'Devlet katkısı getirisi';

  @override
  String get pensionErrorPrincipal => 'Ana parayı yaz.';

  @override
  String get pensionSwitchFunds => 'Fon değiştir';

  @override
  String get pensionSwitchTitle => 'Fon dağılımını değiştir';

  @override
  String get pensionSwitchHint =>
      'Birikimin bugünkü fiyatlarla yeni dağılıma taşınır. Ana para ve kâr değişmez; grafik bugünden sonra yeni fonlarla yürür.';

  @override
  String get pensionSwitchContributions =>
      'Yeni katkılar da bu dağılımla gitsin';

  @override
  String pensionSwitchCount(int n) {
    return 'Bu yıl $n/12 fon değişikliği';
  }

  @override
  String get pensionSwitchSaved => 'Fon dağılımı değişti';

  @override
  String get pensionSwitchSame => 'Dağılım zaten böyle.';

  @override
  String get pensionSwitchNote => 'Fon değişikliği';

  @override
  String get contractManagedNotice =>
      'Bu varlık sözleşmeden yönetilir. Değiştirmek için varlık sayfasındaki sözleşme kartını kullan.';

  @override
  String raceMoneyReturn(String pct) {
    return 'Paranın getirisi $pct';
  }

  @override
  String get raceMoneyReturnHint =>
      'Para ekleme zamanı dahil · Performans ile aynı';

  @override
  String get kiyasBaslik => 'Başka yere koysaydın';

  @override
  String get kiyasAciklama => 'Aynı paraları aynı günlerde buraya yatırsaydın.';

  @override
  String get kiyasSenin => 'Senin portföyün';

  @override
  String get kiyasMevduat => 'Mevduatta';

  @override
  String get kiyasBasaBas => 'Başa baş';

  @override
  String get kiyasTemettuNotu =>
      'Bu dönemdeki nakit temettüler iki tarafta da cebine giren para sayıldı.';

  @override
  String get kiyasVeriYok => 'Kıyas için fiyat verisi şu an alınamadı.';

  @override
  String get pensionDayHint => 'Örn. 15';

  @override
  String get pensionDayNote =>
      'Aylık katkının her ay hesabından çekildiği gün. 29-31 her ayda olmadığı için en fazla 28; ay sonunda çekiliyorsa 28 yaz.';

  @override
  String get pensionDayError => '1 ile 28 arasında bir gün yaz.';

  @override
  String get pensionAuto => 'Katkıyı otomatik ekle';

  @override
  String get pensionAutoNote =>
      'Katkı günü gelince aylık katkını o günün fon fiyatıyla ekleriz, sonra tutarı sana sorarız. Kapalıysa yalnızca hatırlatırız.';

  @override
  String chartLastUpdated(String time) {
    return 'Son güncelleme: $time · şu an yenilenemedi';
  }

  @override
  String get pensionAutoNeedsPlan =>
      'Otomatik ekleme için aylık katkıyı ve katkı gününü yaz.';

  @override
  String get pensionAutoLotNote => 'Otomatik katkı';

  @override
  String pensionAutoAdded(String date, String amount) {
    return '$date katkın otomatik eklendi: $amount. Tutarı güncellemek ister misin?';
  }

  @override
  String get pensionAutoConfirm => 'Tutar doğru';

  @override
  String get pensionAutoUpdate => 'Tutarı güncelle';

  @override
  String get pensionAutoUpdateTitle => 'Otomatik katkıyı güncelle';

  @override
  String get pensionAutoUpdatePlan => 'Sonraki aylar da bu tutarla eklensin';

  @override
  String get pensionAutoUpdated => 'Katkı güncellendi';

  @override
  String pensionAutoSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aylık BES katkın eklendi.',
      one: 'BES katkın eklendi.',
    );
    return '$_temp0';
  }

  @override
  String get pensionAddExtraContribution => 'Ek katkı ekle';

  @override
  String pensionFundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fon',
      one: '1 fon',
    );
    return '$_temp0';
  }

  @override
  String get pensionFundsNowHint =>
      'Paylar fonların bugünkü değerinden; fiyatlar farklı yürüdüğü için katkı talimatından ayrışabilir.';

  @override
  String pensionContributionPlan(String plan) {
    return 'Yeni katkılar: $plan';
  }

  @override
  String pensionFundRowSemantics(String code, String share, String amount) {
    return '$code, sözleşmenin $share kadarı, $amount';
  }

  @override
  String get pensionPickCompany => 'Emeklilik şirketini seç';

  @override
  String pensionCompanyUseTyped(String name) {
    return '\"$name\" olarak kullan';
  }

  @override
  String get pensionCompanyListUnavailable =>
      'Şirket listesi şu an yüklenemedi. Şirketin adını yazıp kullanabilirsin.';

  @override
  String pensionCompanyFunds(String company) {
    return '$company fonları';
  }

  @override
  String get pensionAllFunds => 'Tüm fonlar';

  @override
  String cpiSentenceMonth(String month, String change, String cpi) {
    return '$month ayında birikimin $change, aylık enflasyon $cpi oldu.';
  }

  @override
  String cpiSentenceRange(String start, String end, String change, String cpi) {
    return '$start - $end arasında birikimin $change, enflasyon $cpi oldu.';
  }

  @override
  String cpiSentenceYear(String start, String end, String change, String cpi) {
    return 'Son bir yılda ($start - $end) birikimin $change, enflasyon $cpi oldu.';
  }

  @override
  String cpiSentenceSinceFirstBuy(
      String date, String end, String change, String cpi) {
    return 'İlk alımından ($date) $end sonuna birikimin $change, enflasyon $cpi oldu.';
  }

  @override
  String savingsRose(String pct) {
    return '$pct arttı';
  }

  @override
  String savingsFell(String pct) {
    return '$pct azaldı';
  }

  @override
  String get savingsFlat => 'değişmedi';

  @override
  String get purchasingPowerUp => 'alım gücün arttı.';

  @override
  String get purchasingPowerDown => 'alım gücün geriledi.';

  @override
  String get purchasingPowerKept => 'alım gücün korundu.';

  @override
  String cpiNextNote(String month, String date) {
    return '$month TÜFE\'si $date tarihinde açıklanınca karşılaştırma $month ayını da kapsar.';
  }

  @override
  String cpiNextNoteLate(String month) {
    return '$month TÜFE\'si yüklenince karşılaştırma $month ayını da kapsar.';
  }

  @override
  String cpiShortenedNote(String month) {
    return 'Bu kadar geriye giden TÜFE verisi yok; karşılaştırma $month ayından başlıyor.';
  }

  @override
  String get cpiHowComputed => 'Nasıl hesaplandı';

  @override
  String get compoundRealReturn => 'Bileşik reel getiri';

  @override
  String get cpiSourceLabel => 'Kaynak';

  @override
  String get cpiSourceValue => 'TÜİK TÜFE';

  @override
  String vsInflationIn(String window) {
    return 'Enflasyona göre ($window)';
  }

  @override
  String get investedRow => 'Yatırdığın';

  @override
  String get marketAddedRow => 'Fiyat etkisi';

  @override
  String get dividendPocketRow => 'Cebine aldığın temettü';

  @override
  String flowBuyBalance(String flow, String change) {
    return 'Alım +$flow · toplam $change';
  }

  @override
  String flowSellBalance(String flow, String change) {
    return 'Satış −$flow · toplam $change';
  }

  @override
  String ofLastNMonths(String n) {
    return 'Son $n ayın';
  }

  @override
  String ofLastNWeeks(String n) {
    return 'Son $n haftanın';
  }

  @override
  String ofLastNYears(String n) {
    return 'Son $n yılın';
  }

  @override
  String inMonthPhrase(String month) {
    return '$month ayında';
  }

  @override
  String inWeekPhrase(String date) {
    return '$date haftasında';
  }

  @override
  String inYearPhrase(String year) {
    return '$year yılında';
  }

  @override
  String singleContribution(String period, String bucket, String amount) {
    return '$period yalnızca birinde para yatırdın: $bucket $amount.';
  }

  @override
  String singleWithdrawal(String bucket, String amount) {
    return '$bucket $amount çektin.';
  }

  @override
  String onlySalesInWindow(String bucket, String amount) {
    return 'Bu pencerede yeni para girmedi; satış var: $bucket $amount.';
  }

  @override
  String onlySalesInWindowTotal(String amount) {
    return 'Bu pencerede yeni para girmedi; toplam $amount satış var.';
  }

  @override
  String get marketPound => 'Sterlin';

  @override
  String get depositInterestAtMaturity => 'Vade sonunda net faiz';

  @override
  String get depositInterestAdded => 'Eklenen net faiz';

  @override
  String get depositPaidAtMaturityNote =>
      'Faiz vade sonunda eklenir; o güne kadar değer anaparada kalır. Vade içinde oranı güncellersen kazanç son girdiğin orana göre hesaplanır.';

  @override
  String get depositRateMidTermHint =>
      'Vade ve başlangıç aynı kalır. Vade sonundaki kazanç bu yeni orana göre hesaplanır.';

  @override
  String depositRateSavedMidTerm(String rate) {
    return 'Oran %$rate oldu. Vade sonundaki kazanç bu orana göre hesaplanacak.';
  }

  @override
  String depositStripRate(String rate) {
    return '%$rate brüt faiz';
  }

  @override
  String get cihazOtpBaslik => 'Bu cihazı doğrula';

  @override
  String get cihazOtpAciklama =>
      'Hesabın listede olmayan bir cihazda açılıyor. Güvenliğin için e-postana gönderdiğimiz kodu gir.';

  @override
  String get cihazOtpIpucu =>
      'Bu sen değilsen vazgeç ve şifreni değiştir. Doğrulanan cihaz, diğer cihazlardaki oturumu kapatır.';

  @override
  String get cihazOtpVazgec => 'Vazgeç ve çıkış yap';

  @override
  String get cihazKapisiHata =>
      'Bu cihaz doğrulanamadı. Bağlantını kontrol edip tekrar dene.';

  @override
  String get baskaCihazdaAcildi =>
      'Hesabın başka bir cihazda açıldı. Bu cihazda oturum kapatıldı.';

  @override
  String get kayitliCihazlar => 'Giriş yaptığın cihazlar';

  @override
  String get kayitliCihazlarAlt => 'Hesabın aynı anda tek cihazda açık kalır';

  @override
  String get kayitliCihazlarAciklama =>
      'Listede olmayan cihazdan girişte e-postana kod gelir. Tanımadığın cihazı kaldır ve şifreni değiştir.';

  @override
  String get buCihaz => 'Bu cihaz';

  @override
  String cihazSonKullanim(String tarih) {
    return 'Son kullanım: $tarih';
  }

  @override
  String get cihazKaldir => 'Kaldır';

  @override
  String get cihazKaldirBaslik => 'Cihaz kaldırılsın mı?';

  @override
  String cihazKaldirMesaj(String ad) {
    return '$ad bir sonraki girişte e-posta koduyla yeniden doğrulanmak zorunda kalır.';
  }

  @override
  String get cihazKaldirildi => 'Cihaz kaldırıldı';

  @override
  String get cihazListesiBos => 'Kayıtlı cihaz yok.';

  @override
  String get ePostaKesinHata => 'Alan adında yazım hatası var, aşağıdan düzelt';

  @override
  String get ePostaOneriSoru => 'Bunu mu demek istedin? ';

  @override
  String get otpEpostayiDegistir => 'E-postayı değiştir';

  @override
  String otpAdresKontrol(String eposta) {
    return 'Kod hâlâ gelmediyse adresi kontrol et: $eposta';
  }

  @override
  String get otpSpamIpucu => 'Kod gelmediyse Gereksiz / Spam klasörüne de bak.';

  @override
  String get welcomeSkip => 'Atla';

  @override
  String get welcomeNext => 'Devam';

  @override
  String get welcomeCreateAccount => 'Hesap oluştur';

  @override
  String get welcomeTryDemo => 'Örnek portföye göz at';

  @override
  String get welcomeHaveAccount => 'Hesabım var, giriş yap';

  @override
  String welcomePageOf(int sayfa, int toplam) {
    return 'Tanıtım, sayfa $sayfa / $toplam';
  }

  @override
  String get welcomeP1Title => 'Tüm birikimin tek ekranda';

  @override
  String get welcomeP1Body =>
      'Ne aldığını bir kez yaz, fiyatları sandık güncellesin. Toplamını, kârını ve dağılımını her an gör.';

  @override
  String get welcomeP2Title => 'Gerçekten kazanıyor musun?';

  @override
  String get welcomeP2Body =>
      'Getirini enflasyonla, dolarla ve altınla kıyasla. Yeni alımlar değil, paranın kendisinin ne getirdiğini gör.';

  @override
  String get welcomeP3Title => 'Uygulamayı açmadan takip et';

  @override
  String get welcomeP3Body =>
      'Ana ekran widget\'ı ve sabah özeti portföyünü sana getirir. iPhone\'da kilit ekranında canlı takip edersin.';

  @override
  String get welcomeP4Title => 'Alarm kur, birlikte takip et';

  @override
  String get welcomeP4Body =>
      'Hedef fiyata gelince haber verelim. Eşinle ya da ailenle ortak portföyü birlikte izle.';

  @override
  String get welcomeTagStock => 'Hisse';

  @override
  String get welcomeTagFund => 'Fon';

  @override
  String get welcomeTagGold => 'Altın';

  @override
  String get welcomeTagFx => 'Döviz';

  @override
  String get welcomeTagCrypto => 'Kripto';

  @override
  String get welcomeTagPension => 'BES';

  @override
  String get welcomeTagInflation => 'Enflasyon';

  @override
  String get welcomeTagUsd => 'Dolar';

  @override
  String get welcomeTagWidget => 'Widget';

  @override
  String get welcomeTagLock => 'Kilit ekranı';

  @override
  String get welcomeTagBrief => 'Sabah özeti';

  @override
  String get welcomeTagAlarm => 'Fiyat alarmı';

  @override
  String get welcomeTagPartner => 'Ortak portföy';

  @override
  String get levelBeginnerDescSade =>
      'Sade görünüm: yalnızca temel rakamlar. Teknik sinyaller, grafik araçları ve ileri metrikler gizlenir.';

  @override
  String get levelSurveyIntro =>
      'Üç kısa soru; ekranları sana göre ayarlayalım.';

  @override
  String levelSurveyProgress(int no, int toplam) {
    return 'Soru $no / $toplam';
  }

  @override
  String get levelSurveyQ1 => 'Ne kadar süredir yatırım yapıyorsun?';

  @override
  String get levelSurveyQ1A0 => 'Yeni başlıyorum';

  @override
  String get levelSurveyQ1A1 => '1-3 yıldır';

  @override
  String get levelSurveyQ1A2 => '3 yıldan fazla';

  @override
  String get levelSurveyQ2 => 'Birikimin daha çok nerede?';

  @override
  String get levelSurveyQ2A0 => 'Altın, döviz, mevduat';

  @override
  String get levelSurveyQ2A1 => 'Fon ve hisse';

  @override
  String get levelSurveyQ2A2 => 'Aktif hisse ve kripto alım satımı';

  @override
  String get levelSurveyQ3 => 'Bu terimlerden hangileri sana tanıdık?';

  @override
  String get levelSurveyQ3A0 => 'Pek tanıdık değil';

  @override
  String get levelSurveyQ3A1 => 'Enflasyona göre getiri, dağılım';

  @override
  String get levelSurveyQ3A2 => 'Oynaklık, XIRR, RSI';

  @override
  String levelSurveyResult(String seviye) {
    return 'Sana $seviye görünümü uygun.';
  }

  @override
  String get levelSurveyResultNote =>
      'İstediğin an Ayarlar › Görünüm\'den değiştirebilirsin.';

  @override
  String get levelSurveyRetake => 'Anketi yeniden yap';

  @override
  String get levelSurveyOpen => '3 soruyla seviyemi bul';

  @override
  String get levelSurveyBack => 'Geri';

  @override
  String get todaysReturn => 'Bugünkü getirin';

  @override
  String returnSince(String date) {
    return '$date itibarıyla getirin';
  }

  @override
  String get balanceChangeInclBuys => 'Toplam değişim (alımlar dahil)';

  @override
  String get firstAssetGoldGram => 'Gram altın';

  @override
  String get firstAssetUsd => 'Dolar';

  @override
  String get firstAssetEur => 'Euro';

  @override
  String get addDetails => 'Ayrıntı ekle (komisyon, not)';

  @override
  String get addByTyping => 'Yazarak ekle';

  @override
  String get importFromStatement => 'Ekstreden ekle';

  @override
  String get orWithEmail => 'veya e-postayla';

  @override
  String get todayTopMoverLabel => 'En çok oynayan';

  @override
  String get vitrinWelcome => 'Hoş geldin';

  @override
  String get vitrinTitle => 'Neye sahipsin?';

  @override
  String get vitrinHint =>
      'Dokun, miktarını yaz. Fiyat canlı gelir, sandığın kendini günceller.';

  @override
  String get vitrinLive => 'Fiyatlar canlı';

  @override
  String get vitrinQuarterGold => 'Çeyrek altın';

  @override
  String get vitrinFundHint => 'TEFAS\'taki tüm fonlar';

  @override
  String get vitrinStockHint => 'Borsa İstanbul';

  @override
  String get vitrinOtherTypes => 'Kripto, emtia, mevduat, BES ve diğerleri';

  @override
  String get vitrinOtherTypesShort => 'Kripto, BES ve diğer türler';

  @override
  String get vitrinStatementHint =>
      'Aracı kurum PDF, Excel ya da CSV; hepsi tek seferde';

  @override
  String get vitrinStatementHintShort => 'PDF, Excel ya da CSV; tek seferde';

  @override
  String get watchlistSuggestGold => 'Gram altın';

  @override
  String get watchlistSuggestUsd => 'Dolar';

  @override
  String get watchlistSuggestBist => 'BIST 100';

  @override
  String get watchlistSuggestGoldSemantics => 'Gram altını takibe al';

  @override
  String get watchlistSuggestUsdSemantics => 'Doları takibe al';

  @override
  String get watchlistSuggestBistSemantics => 'BIST 100\'ü takibe al';

  @override
  String get watchlistSuggestFailed =>
      'Takibe alınamadı. Bağlantını kontrol et.';

  @override
  String watchlistAlertSet(String price) {
    return '$price için alarm kurulu';
  }

  @override
  String watchlistYuzdeAlarmSet(String etiket) {
    return '$etiket alarmı kurulu';
  }

  @override
  String get watchlistYuzdeAlarmCaldi => 'bugün çaldı, yarın yeniden kurulur';

  @override
  String watchlistAlertMore(int count) {
    return 've $count alarm daha';
  }

  @override
  String watchlistAlertExtra(int count) {
    return '+$count';
  }

  @override
  String get watchlistOpenAlerts => 'Alarmları aç';

  @override
  String get vitrinTapToAdd => 'Eklemek için dokun';

  @override
  String get vitrinPriceUnknown => 'Fiyat henüz yok';

  @override
  String get rankingTitle => 'Sıralama';

  @override
  String get rankingTabPartners => 'Ortaklarım';

  @override
  String get rankingTabEveryone => 'Zirvedekiler';

  @override
  String get todaysPortfolioBadge => 'Bugünkü portföyle';

  @override
  String get todaysPortfolioBadgeHint =>
      'Bu görünümü Ayarlar › Görünüm\'den kapatabilirsin.';

  @override
  String get todaysPortfolioSettingTitle => 'Bugünkü portföyle göster';

  @override
  String get todaysPortfolioSettingSubtitle =>
      'Performans, bugünkü varlıklarını dönem boyunca elinde tutmuşsun gibi çizilir. Kapalıyken gerçek geçmişin görünür.';

  @override
  String get settingsGroupGeneral => 'Genel';

  @override
  String get settingsGroupPortfolioView => 'Portföy görünümü';

  @override
  String get settingsGroupData => 'Veri';

  @override
  String get settingsGroupAbout => 'Uygulama hakkında';

  @override
  String get settingsAdvancedUpper => 'Gelişmiş';

  @override
  String get settingsAdvancedSemantics => 'Gelişmiş ayarlar';

  @override
  String get settingsThemeLabel => 'Tema';

  @override
  String get settingsBaseCurrencyLabel => 'Baz para birimi';

  @override
  String get tekOnayBaslik => 'Yasal Koşullar';

  @override
  String tekOnayAciklama(String ulke) {
    return 'Uygulama yatırım tavsiyesi değildir; gösterilen fiyatlar ve teknik analiz bilgi amaçlıdır. Verilerin Supabase ($ulke) ve Firebase (ABD/Küresel) üzerinde saklanır; ayrıntısı Gizlilik Politikası ve KVKK Aydınlatma Metni\'nde.';
  }

  @override
  String get tekOnayUlkeBilinmiyor => 'yurt dışı';

  @override
  String tekOnayCumle(String kosullar, String gizlilik, String kvkk) {
    return '$kosullar\'nı kabul ediyorum ve 18 yaşından büyüğüm. $gizlilik ve $kvkk ile bilgilendirildim.';
  }

  @override
  String get tekOnayKosullarBaglanti => 'Kullanım Koşulları';

  @override
  String get tekOnayKvkkBaglanti => 'KVKK Aydınlatma Metni';

  @override
  String get tekOnayGerekli =>
      'Devam etmek için kutuyu işaretleyip Kullanım Koşulları\'nı kabul etmelisin.';

  @override
  String get arenaMeasuring => 'Fark ölçülüyor…';

  @override
  String arenaBehind(String ad, String fark) {
    return '$ad $fark puan önde · yetişebilirsin';
  }

  @override
  String get arenaNoDataYet => 'Henüz veri yok';

  @override
  String get arenaWaiting => 'Getiriler ölçülünce düello başlar';

  @override
  String get arenaStripDaily => 'Gün gün önde olan';

  @override
  String get arenaStripMonthly => 'Ay ay önde olan';

  @override
  String arenaSwaps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kez yer değişti',
      zero: 'Yer hiç değişmedi',
    );
    return '$_temp0';
  }

  @override
  String get yasalKapiBaslikGuncel => 'Güncellenen belgeler';

  @override
  String get yasalKapiBaslikIlk => 'Yasal belgeler';

  @override
  String get yasalKapiAciklamaGuncel =>
      'Yasal belgelerimizi güncelledik. Devam etmek için aşağıdaki kutuları işaretle.';

  @override
  String get yasalKapiAciklamaIlk =>
      'Uygulamayı kullanmaya başlamadan önce aşağıdaki kutuları işaretle.';

  @override
  String get yasalKapiNelerDegisti => 'Neler değişti';

  @override
  String get yasalKapiDegisiklikNotu =>
      'Sürüm 1.15: Açık rıza ve yatırım uyarısı artık metnin sonunda değil, her birine ait ayrı onay kutusuyla veriliyor; verilerinin işlenişinde bir şey değişmedi.';

  @override
  String get yasalBelgeKosullar => 'Kullanım Koşulları';

  @override
  String get yasalBelgeGizlilik => 'Gizlilik Politikası';

  @override
  String get yasalBelgeKvkk => 'KVKK Aydınlatma Metni';

  @override
  String get yasalBelgeKvkkKisa => 'KVKK Metni';

  @override
  String get yasalBelgelerTurkce => 'Belgeler Türkçedir.';

  @override
  String get yasalKapiOnayla => 'Okudum, kabul ediyorum';

  @override
  String get yasalKapiOnaylaKisa => 'Kabul ediyorum';

  @override
  String get yasalKapiKayitHatasi =>
      'Onayın kaydedilemedi. Bağlantını kontrol edip tekrar dene.';

  @override
  String get yasalKapiCikis => 'Çıkış yap';

  @override
  String get yasalBelgeAcikRiza => 'Açık Rıza Metni';

  @override
  String get yasalBelgeAcikRizaAciklama => 'Yurt dışına veri aktarımı';

  @override
  String get zorunluOkumaIpucu => 'Onaylamak için metni sona kadar oku';

  @override
  String get zorunluOkumaIpucuKisa => 'Sona kadar oku';

  @override
  String get zorunluOkumaIlerleme => 'Okuma ilerlemesi';

  @override
  String get zorunluOkumaOnayla => 'Okudum ve onaylıyorum';

  @override
  String get zorunluOkumaOnaylaKisa => 'Onaylıyorum';

  @override
  String get zorunluOkumaRizaVer => 'Okudum ve açık rıza veriyorum';

  @override
  String get zorunluOkumaRizaVerKisa => 'Açık rıza veriyorum';

  @override
  String zorunluOkumaEksik(String belgeler) {
    return 'Devam etmek için şunları onaylamalısın: $belgeler';
  }

  @override
  String get yasalBelgeYatirimUyarisi => 'Yatırım Uyarısı';

  @override
  String get flowTitleUpper => 'Para akışı';

  @override
  String flowRange(String from, String to) {
    return '$from - $to';
  }

  @override
  String get flowChartCaption => 'Haftalık net akış · son 8 hafta';

  @override
  String flowChartSemantics(String amount) {
    return 'Son 8 haftanın haftalık net para akışı. Son hafta $amount.';
  }

  @override
  String get flowFundSize => 'Fon büyüklüğü';

  @override
  String get flowInvestors => 'Yatırımcı sayısı';

  @override
  String flowEventIn(String date) {
    return 'Büyük giriş · $date';
  }

  @override
  String flowEventOut(String date) {
    return 'Büyük çıkış · $date';
  }

  @override
  String flowEventEvidence(String amount, String pct, String times) {
    return '$amount · fon büyüklüğüne oranı $pct · olağan günlük hareketin $times katı';
  }

  @override
  String flowEventInvestors(String delta) {
    return 'Aynı gün yatırımcı sayısı $delta';
  }

  @override
  String get flowNoEvents =>
      'Son 30 günde olağandışı büyüklükte bir giriş ya da çıkış yok.';

  @override
  String flowStreakIn(String count) {
    return '$count haftadır üst üste net giriş';
  }

  @override
  String flowStreakOut(String count) {
    return '$count haftadır üst üste net çıkış';
  }

  @override
  String get flowPeriod1m => 'Son 1 ay';

  @override
  String get flowPeriod3m => 'Son 3 ay';

  @override
  String flowPeriodValue(String amount, String pct) {
    return '$amount · $pct';
  }

  @override
  String flowEventEvidenceMulti(String amount, String pct, String days) {
    return '$amount · fon büyüklüğüne oranı $pct · $days işlem günü üst üste';
  }

  @override
  String get weekTitle => 'Haftanın özeti';

  @override
  String get weekEmptyNoData =>
      'Bu hafta gösterecek bir şey yok. Fonlarının para akışı ve hisse ya da kriptolarının hacmi, verisi gelince burada görünür.';

  @override
  String get weekLink => 'Tüm fonlarımın haftası';

  @override
  String get volTitleUpper => 'Hacim radarı';

  @override
  String volVsAverage(String times) {
    return 'Önceki 20 günün ortalamasının $times katı';
  }

  @override
  String get volChartCaption => 'Günlük para hacmi · son 20 işlem günü';

  @override
  String volChartSemantics(String amount) {
    return 'Son 20 işlem gününün günlük para hacmi. Son gün $amount.';
  }

  @override
  String volEventTitle(String date) {
    return 'Olağandışı hacim · $date';
  }

  @override
  String volEventEvidence(String amount, String times, String pct) {
    return '$amount · ortalamanın $times katı · fiyat $pct';
  }

  @override
  String get volNoEvents => 'Son 30 günde olağandışı hacim günü yok.';

  @override
  String get cryTitleUpper => 'Alıcı baskısı';

  @override
  String cryVolumeLabel(String amount) {
    return 'İşlem hacmi $amount';
  }

  @override
  String cryEventEvidence(
      String amount, String times, String pct, String share) {
    return '$amount · ortalamanın $times katı · fiyat $pct · alıcı payı $share';
  }

  @override
  String get tekOnayGizlilikBaglanti => 'Gizlilik Politikası';

  @override
  String get yasalBelgeAcildi => 'Açıldı';

  @override
  String yasalAdimKayitBaslik(int sayi) {
    return 'Kayıt için $sayi onay';
  }

  @override
  String yasalAdimKapiBaslik(int sayi) {
    return '$sayi onay';
  }

  @override
  String get yasalAdimKutuBaslik => 'Kullanım Koşulları\'nı kabul et';

  @override
  String yasalAdimGuncellendi(String belgeler) {
    return '$belgeler güncellendi';
  }

  @override
  String yasalAdimListeVe(String onceki, String son) {
    return '$onceki ve $son';
  }

  @override
  String get yasalAdimKosulGuncelAciklama =>
      'Değişiklikleri belgeden okuyabilirsin; okuman zorunlu değil. Devam etmek için kutuyu işaretle.';

  @override
  String get yasalAdimBilgiGuncelAciklama =>
      'Bilgilendirme amaçlıdır; okuman zorunlu değil. Kutuyu işaretleyerek bilgilendirildiğini belirt.';

  @override
  String yasalAdimDigerBelgeler(int sayi) {
    return 'Diğer belgeler (bilgi amaçlı) · $sayi';
  }

  @override
  String yasalSadeUyariCumle(String belge) {
    return '$belge\'nı okudum ve onaylıyorum.';
  }

  @override
  String yasalSadeRizaCumle(String belge) {
    return '$belge\'ni okudum, verilerimin yurt dışına aktarılmasına açık rıza veriyorum.';
  }

  @override
  String yasalAdimSayac(int tamam, int toplam) {
    return '$tamam/$toplam onay verildi';
  }

  @override
  String get yasalKapiBaslikGuncelTek => 'Güncellenen belge';

  @override
  String get streakTitle => 'Birikim serin';

  @override
  String streakMonths(String n) {
    return '$n ay art arda';
  }

  @override
  String get streakRestarted => 'Seri yeniden başladı';

  @override
  String get streakLongest => 'En uzun seri';

  @override
  String streakMonthsValue(String n) {
    return '$n ay';
  }

  @override
  String get streakPause => 'Mola hakkı';

  @override
  String get streakPauseAvailable => '1 ay, kullanılabilir';

  @override
  String streakPauseUsed(String month) {
    return 'Kullanıldı · $month ayında açılır';
  }

  @override
  String get streakOpenMonth => 'Bu ay henüz ekleme yok; ay sonuna kadar açık.';

  @override
  String get streakExplain =>
      'Portföyüne para eklediğin ayları sayar. Son 12 ayda bir boş ay seriyi bozmaz.';

  @override
  String get streakBesIncluded => 'BES otomatik katkıları dahil.';

  @override
  String get streakLegendSaving => 'birikim';

  @override
  String get streakLegendPause => 'mola';

  @override
  String get streakLegendGap => 'ara';

  @override
  String get streakLegendOpen => 'bu ay';

  @override
  String streakStripSemantics(String total, String saved) {
    return 'Son $total ay: $saved birikim ayı';
  }

  @override
  String get savingReminderTitle => 'Maaş günü hatırlatması';

  @override
  String get savingReminderOff => 'Kapalı';

  @override
  String savingReminderOn(String day) {
    return 'Ayın $day. günü, 10:30 · o ay ekleme yoksa';
  }

  @override
  String get savingReminderSheetBody =>
      'O ay hiç ekleme yapmadıysan seçtiğin gün bir hatırlatma gelir. Gün o ayda yoksa ayın son günü gelir.';

  @override
  String savingReminderDay(String day) {
    return 'Ayın $day. günü';
  }

  @override
  String get rdrKademeSakin => 'sakin';

  @override
  String get rdrKademeHareketli => 'hareketli';

  @override
  String get rdrKademeCok => 'çok hareketli';

  @override
  String get rdrHaftaSakin => 'Sakin hafta';

  @override
  String get rdrHaftaHareketli => 'Hareketli hafta';

  @override
  String get rdrHaftaCok => 'Çok hareketli hafta';

  @override
  String get rdrGunSakin => 'Sakin gün';

  @override
  String get rdrGunHareketli => 'Hareketli gün';

  @override
  String get rdrGunCok => 'Çok hareketli gün';

  @override
  String rdrOlcekSemantics(String kademe) {
    return 'Kendi olağanına göre: $kademe';
  }

  @override
  String get rdrAyrinti => 'Ayrıntı';

  @override
  String rdrKaynakSatiri(String kaynak, String tarih) {
    return '$kaynak · $tarih · tavsiye değildir';
  }

  @override
  String rdrYasal(String kaynak) {
    return 'Veriler $kaynak kaynaklıdır ve kimin alıp sattığını göstermez. Geçmişteki hareket gelecekteki getiriyi göstermez; yatırım tavsiyesi değildir.';
  }

  @override
  String get rdrNasilOkunur => 'Nasıl okunur';

  @override
  String get rdrKoc1 =>
      'Üstteki cümle bu varlığın son durumunu tek satırda anlatır. Altındaki sayı o cümlenin kanıtıdır.';

  @override
  String get rdrKoc2 =>
      'Ölçek, sayının bu varlığın kendi olağanına göre ne kadar büyük olduğunu gösterir: sakin, hareketli, çok hareketli.';

  @override
  String get rdrKoc3 =>
      'Altı noktalı kelimelere dokunursan ne anlama geldiğini görürsün.';

  @override
  String rdrKocAdim(String adim) {
    return '$adim / 3';
  }

  @override
  String get rdrIleri => 'İleri';

  @override
  String get rdrAnladim => 'Anladım';

  @override
  String get rdrTerimNetAkis => 'Net akış';

  @override
  String get rdrTerimNetAkisTanim =>
      'Fona giren paradan çıkan para düşülünce kalan tutar. Fon fiyatının artması ya da düşmesi buna girmez; yalnız yatırımcıların koyduğu ve çektiği para sayılır.';

  @override
  String get rdrTerimBuyukluk => 'Fon büyüklüğü';

  @override
  String get rdrTerimBuyuklukTanim =>
      'Fondaki toplam paranın bugünkü değeri. Hem yeni para girince hem de fonun içindekiler değer kazanınca büyür.';

  @override
  String get rdrTerimAyristirma => 'Fiyat ve yeni para';

  @override
  String get rdrTerimAyristirmaTanim =>
      'Fon büyüklüğündeki değişim iki kaynaktan gelir: fondaki varlıkların değerinin değişmesi (fiyat) ve yatırımcıların koyup çektiği para (yeni para). İkisinin toplamı büyüklük değişimidir.';

  @override
  String get rdrTerimYatirimci => 'Yatırımcı sayısı';

  @override
  String get rdrTerimYatirimciTanim =>
      'Fonda payı olan kişi sayısı. Aynı tutar az kişiden büyük paralarla da, çok kişiden küçük paralarla da gelebilir; bu sayı farkı gösterir.';

  @override
  String get rdrTerimSira => 'Kategoride akış sırası';

  @override
  String get rdrTerimSiraTanim =>
      'Aynı TEFAS kategorisindeki fonların, aynı hafta en çok net para girişi olandan en çok net çıkışı olana sırası. Yalnız o haftanın her gününde verisi olan fonlar sıralanır.';

  @override
  String get rdrTerimBuyukHareket => 'Büyük hareket';

  @override
  String get rdrTerimBuyukHareketTanim =>
      'Bir günde fona olağanın çok üstünde para girmesi ya da çıkması. Eşik: fon büyüklüğünün en az %3\'ü ve olağan günlük hareketin en az 4 katı.';

  @override
  String get rdrTerimOlcek => 'Ölçek';

  @override
  String get rdrTerimOlcekTanim =>
      'Sayının bu varlığın kendi geçmişine göre ne kadar büyük olduğu. Kriptoda alıcı payı %50\'den 2 puan uzaksa hareketli, 5 puan uzaksa çok hareketli.';

  @override
  String get rdrTerimHacim => 'Para hacmi';

  @override
  String get rdrTerimHacimTanim =>
      'O gün el değiştiren hisselerin toplam tutarı. Her işlemin bir alıcısı ve bir satıcısı vardır; yüksek hacim tek başına para girişi demek değildir.';

  @override
  String get rdrTerimKat => 'Ortalamanın katı';

  @override
  String get rdrTerimKatTanim =>
      'Son günün hacminin önceki 20 işlem gününün ortalamasına oranı. 1 kat olağan bir gün demektir.';

  @override
  String get rdrTerimOlagandisi => 'Olağandışı hacim';

  @override
  String get rdrTerimOlagandisiTanim =>
      'Hacmin önceki 20 günün ortalamasının en az 2 katı olduğu ve bu sıçramanın o varlığın olağan dalgalanmasının çok dışında kaldığı gün.';

  @override
  String get rdrTerimAliciPayi => 'Alıcı payı';

  @override
  String get rdrTerimAliciPayiTanim =>
      'İşlem hacminin piyasa emriyle hemen alanlardan gelen payı. %50\'nin üstü alıcıların, altı satıcıların daha istekli olduğunu gösterir.';

  @override
  String get rdrTerimNetAlim => 'Net alım';

  @override
  String get rdrTerimNetAlimTanim =>
      'Piyasa emriyle alanların hacminden satanların hacmi düşülünce kalan tutar (USDT). Yalnız Binance\'teki işlemleri kapsar.';

  @override
  String rdrTerimOrnek(String deger) {
    return 'Bu varlıkta: $deger';
  }

  @override
  String get rdrFonGirisSakin => 'Bu fona son hafta olağan ölçüde para girdi.';

  @override
  String get rdrFonGirisHareketli =>
      'Bu fona son hafta olağandan fazla para girdi.';

  @override
  String get rdrFonGirisCok =>
      'Bu fona son hafta olağanın çok üstünde para girdi.';

  @override
  String get rdrFonCikisSakin =>
      'Bu fondan son hafta olağan ölçüde para çıktı.';

  @override
  String get rdrFonCikisHareketli =>
      'Bu fondan son hafta olağandan fazla para çıktı.';

  @override
  String get rdrFonCikisCok =>
      'Bu fondan son hafta olağanın çok üstünde para çıktı.';

  @override
  String get rdrFonGiris => 'Bu fona son hafta para girdi.';

  @override
  String get rdrFonCikis => 'Bu fondan son hafta para çıktı.';

  @override
  String get rdrFonDenge =>
      'Bu fonda son hafta giren ve çıkan para dengedeydi.';

  @override
  String get rdrFonKarisik => 'Bu fonda son hafta büyük para hareketi oldu.';

  @override
  String rdrFonNetAralik(String aralik) {
    return 'net akış · $aralik';
  }

  @override
  String get rdrSon8Hafta => 'son 8 hafta';

  @override
  String rdrBuyukHareketSayisi(String sayi) {
    return '$sayi büyük hareket';
  }

  @override
  String get rdrBuyukHareketYok => 'büyük hareket yok';

  @override
  String rdrFonDetayBaslik(String kod) {
    return '$kod · Para akışı';
  }

  @override
  String get rdrHaftayaDokun =>
      'Bir haftaya dokun, o haftanın rakamı burada görünür.';

  @override
  String rdrSecilenHafta(String aralik) {
    return '$aralik haftası';
  }

  @override
  String get rdrVeriYok => 'veri yok';

  @override
  String rdrAyristirmaCumle(String yuzde) {
    return 'Son 1 ayda fon büyüklüğü $yuzde değişti.';
  }

  @override
  String rdrFiyat(String yuzde) {
    return 'fiyat $yuzde';
  }

  @override
  String rdrYeniPara(String yuzde) {
    return 'yeni para $yuzde';
  }

  @override
  String rdrOlaganinKati(String kat) {
    return 'olağan haftanın $kat katı';
  }

  @override
  String get rdrDonemUpper => 'Dönem';

  @override
  String get rdrBaglamUpper => 'Bağlam';

  @override
  String get rdrSiraUpper => 'Kategoride akış sırası';

  @override
  String rdrSiraAlt(String kategori) {
    return '$kategori · aynı haftanın net akışına göre sıra';
  }

  @override
  String get rdrSiraBuFon => 'bu fon';

  @override
  String rdrSiraToplam(String sayi) {
    return '$sayi fon içinde';
  }

  @override
  String get rdrHareketlerUpper => 'Büyük hareketler · son 30 gün';

  @override
  String rdrHisseSakin(String tarih) {
    return '$tarih günü bu hissede olağan miktarda işlem yapıldı.';
  }

  @override
  String rdrHisseHareketli(String tarih) {
    return '$tarih günü bu hissede olağandan fazla işlem yapıldı.';
  }

  @override
  String rdrHisseCok(String tarih) {
    return '$tarih günü bu hissede olağanın çok üstünde işlem yapıldı.';
  }

  @override
  String rdrHisseYalin(String tarih, String tutar) {
    return '$tarih günü bu hissede $tutar tutarında işlem yapıldı.';
  }

  @override
  String rdrHacimAlt(String yuzde) {
    return 'para hacmi · fiyat $yuzde';
  }

  @override
  String get rdrHacimAltFiyatsiz => 'para hacmi';

  @override
  String get rdrOrtalamaCizgisi => 'kesikli çizgi: önceki 20 günün ortalaması';

  @override
  String rdrHacimDetayBaslik(String kod) {
    return '$kod · Hacim radarı';
  }

  @override
  String get rdrGuneDokun =>
      'Bir güne dokun, o günün hacmi ve fiyatı burada görünür.';

  @override
  String rdrSecilenGun(String tarih, String tutar, String yuzde) {
    return '$tarih: $tutar · fiyat $yuzde';
  }

  @override
  String rdrSecilenGunFiyatsiz(String tarih, String tutar) {
    return '$tarih: $tutar';
  }

  @override
  String get rdrOlagandisiUpper => 'Olağandışı hacim günleri · son 30 gün';

  @override
  String rdrKriptoAlici(String tarih) {
    return '$tarih günü alanlar satanlardan daha istekliydi.';
  }

  @override
  String rdrKriptoAliciCok(String tarih) {
    return '$tarih günü alanlar satanlardan belirgin biçimde daha istekliydi.';
  }

  @override
  String rdrKriptoSatici(String tarih) {
    return '$tarih günü satanlar alanlardan daha istekliydi.';
  }

  @override
  String rdrKriptoSaticiCok(String tarih) {
    return '$tarih günü satanlar alanlardan belirgin biçimde daha istekliydi.';
  }

  @override
  String rdrKriptoDenge(String tarih) {
    return '$tarih günü alanlar ile satanlar dengedeydi.';
  }

  @override
  String rdrAlici(String yuzde) {
    return 'Alıcı $yuzde';
  }

  @override
  String rdrSatici(String yuzde) {
    return 'Satıcı $yuzde';
  }

  @override
  String rdrYediGunOrt(String yuzde) {
    return '7 günde alıcı payı: $yuzde';
  }

  @override
  String get rdrSaatlikUpper => 'Son 24 saat · saat saat net alım';

  @override
  String rdrEnIstekliSaat(String aralik, String tutar) {
    return '$aralik alıcıların en istekli olduğu saat · $tutar net alım';
  }

  @override
  String get rdrIstekliSaatYok =>
      'Son 24 saatte alıcıların ağır bastığı bir saat olmadı.';

  @override
  String rdrSonMum(String saat) {
    return 'son mum $saat';
  }

  @override
  String rdrKriptoDetayBaslik(String kod) {
    return '$kod · Alıcı baskısı';
  }

  @override
  String get rdrIslemHacmiUpper => 'İşlem hacmi · son 20 gün';

  @override
  String rdrHaftaBaslikVar(String sayi) {
    return 'Son haftada $sayi varlığında olağandışı hareket var.';
  }

  @override
  String get rdrHaftaBaslikYok =>
      'Son haftada varlıklarında olağandışı bir hareket yok.';

  @override
  String get rdrRozetBuyukGiris => 'Büyük giriş';

  @override
  String get rdrRozetBuyukCikis => 'Büyük çıkış';

  @override
  String get rdrRozetHacim => 'Olağandışı hacim';

  @override
  String get rdrRozetAlici => 'Alıcı istekli';

  @override
  String get rdrRozetSatici => 'Satıcı istekli';

  @override
  String get rdrRozetHareketli => 'Hareketli';

  @override
  String get rdrRozetSakin => 'Sakin';

  @override
  String rdrSatirFon(String tutar, String yuzde) {
    return 'Net $tutar · büyüklüğün $yuzde';
  }

  @override
  String rdrSatirFonOransiz(String tutar) {
    return 'Net $tutar';
  }

  @override
  String rdrSatirHacim(String tarih, String kat, String yuzde) {
    return '$tarih · hacim $kat kat · fiyat $yuzde';
  }

  @override
  String rdrSatirKripto(String ort, String yuzde) {
    return '7 günde alıcı payı $ort · son gün $yuzde';
  }

  @override
  String rdrYatirimciHafta(String sayi, String fark) {
    return '$sayi · son hafta $fark';
  }

  @override
  String rdrKartHaftaOlayi(String olay) {
    return 'Son 7 günde olağandışı gün: $olay';
  }

  @override
  String rdrDunAralik(String aralik) {
    return 'Dün $aralik';
  }

  @override
  String get rdrSaateDokun =>
      'Bir saate dokun, o saatin net alımı ve alıcı payı burada görünür.';

  @override
  String get anzYararli => 'İşime yaradı';

  @override
  String get anzYararsiz => 'İşime yaramadı';

  @override
  String rdrSatirKriptoOrtsuz(String yuzde) {
    return 'Son gün alıcı payı $yuzde';
  }

  @override
  String rdrSatirNot(String metin) {
    return 'Not: $metin';
  }

  @override
  String get rdrHaftaKaynak =>
      'Fon akışı TEFAS · hacim Yahoo Finance · kripto Binance · tavsiye değildir';

  @override
  String get rdrOku => 'Oku';

  @override
  String get rdrOkuKilitliSemantics => 'Oku, Premium';

  @override
  String rdrHaftaSakinGizli(int sayi) {
    return '$sayi varlık bu hafta sakin';
  }

  @override
  String get rdrHaftaSakinGoster => 'Göster';

  @override
  String rdrSeritSayi(String sayi) {
    return '$sayi varlığında son haftada olağandışı hareket var';
  }

  @override
  String get rdrAyarHareketSatiri => 'Pazartesi özetinde hareket satırı';

  @override
  String get rdrAyarHareketSatiriAlt =>
      'Haftalık bildirimde fonlarındaki büyük giriş-çıkışı ve olağandışı hacmi de yaz.';

  @override
  String get rdrAyarSakinGoster => 'Sakin varlıkları özette göster';

  @override
  String get rdrAyarSakinGosterAlt =>
      'Haftanın özetinde hareketsiz geçen varlıkları da listele.';

  @override
  String get prmSinirsiz => 'sınırsız';

  @override
  String get prmSinyalUcretsiz => '3 gösterge, günde 1 bildirim';

  @override
  String prmYillikTasarruf(String oran) {
    return '%$oran tasarruf';
  }

  @override
  String get prmAkisUcretsiz => 'son hafta';

  @override
  String get prmAkisPremium => '8 hafta + olaylar';

  @override
  String get prmHacimUcretsiz => 'son gün';

  @override
  String get prmHacimPremium => '20 gün';

  @override
  String get prmNotUcretsiz => 'ilk cümle';

  @override
  String get prmNotPremium => 'tamamı';

  @override
  String prmKilitAkis(String sayi) {
    return '8 haftalık seyir ve $sayi büyük hareket Premium\'da';
  }

  @override
  String get prmKilitAyrinti => 'Ayrıntılar Premium\'da';

  @override
  String get prmKilitNot => 'Notun tamamı Premium\'da';

  @override
  String prmKilitHacim(int gun, int n) {
    return '$gun günlük hacim grafiği ve $n olağan dışı gün Premium\'da';
  }

  @override
  String prmKilitHacimSayisiz(int gun) {
    return '$gun günlük hacim grafiği Premium\'da';
  }

  @override
  String get prmKilitKriptoBaski => 'Saat saat alıcı baskısı Premium\'da';

  @override
  String prmKilitKriptoBaskiGunlu(int gun) {
    return '$gun günlük alıcı-satıcı grafiği ve son 24 saat saat saat Premium\'da';
  }

  @override
  String anzKilitMaddeli(int n) {
    return '$n maddelik notun tamamı Premium\'da';
  }

  @override
  String get prmKilitEkstreAi => 'Yapay zekâyla eşleme Premium\'da';

  @override
  String get prmHediyeBaslik => 'İlk kullanıcılarımızdansın';

  @override
  String prmHediyeGovde(String gun, String tarih) {
    return '$gun gün Premium senin; kart bilgisi gerekmez. $tarih tarihinde biter, bitince verilerinden hiçbiri silinmez.';
  }

  @override
  String get prmTesekkurler => 'Teşekkürler';

  @override
  String prmHediyeKalan(String tarih, int gun) {
    return '$tarih tarihinde biter · $gun gün kaldı';
  }

  @override
  String get prmHediyeDevam => 'Premium\'la devam et';

  @override
  String get prmBittiHediyeBaslik => 'Hediye süren doldu';

  @override
  String prmBittiHediyeGovde(int sayi) {
    return 'Verilerinden hiçbiri silinmedi; $sayi varlık ve temel özellikler ücretsiz kalır. Raporlar, sinyaller ve sınırsız varlık için Premium\'la kaldığın yerden devam edebilirsin.';
  }

  @override
  String get prmBittiBaslik => 'Premium süren doldu';

  @override
  String prmBittiGovde(String tarih, int sayi) {
    return 'Premium\'un $tarih tarihinde bitti. Verilerinden hiçbiri silinmedi; $sayi varlık ve temel özellikler ücretsiz kalır.';
  }

  @override
  String get prmBittiGor => 'Premium\'u gör';

  @override
  String get prmBittiSonra => 'Şimdi değil';

  @override
  String prmKullanim(String liste) {
    return 'Premium\'la kullandıkların: $liste';
  }

  @override
  String prmKullanimVarlik(int sayi) {
    String _temp0 = intl.Intl.pluralLogic(
      sayi,
      locale: localeName,
      other: '$sayi varlık',
    );
    return '$_temp0';
  }

  @override
  String prmKullanimTakip(int sayi) {
    String _temp0 = intl.Intl.pluralLogic(
      sayi,
      locale: localeName,
      other: '$sayi takip',
    );
    return '$_temp0';
  }

  @override
  String prmKullanimFiyatAlarmi(int sayi) {
    String _temp0 = intl.Intl.pluralLogic(
      sayi,
      locale: localeName,
      other: '$sayi fiyat alarmı',
    );
    return '$_temp0';
  }

  @override
  String prmKullanimGostergeAlarmi(int sayi) {
    String _temp0 = intl.Intl.pluralLogic(
      sayi,
      locale: localeName,
      other: '$sayi gösterge alarmı',
    );
    return '$_temp0';
  }

  @override
  String prmKullanimCizgiAlarmi(int sayi) {
    String _temp0 = intl.Intl.pluralLogic(
      sayi,
      locale: localeName,
      other: '$sayi çizgi alarmı',
    );
    return '$_temp0';
  }

  @override
  String prmKullanimPortfoy(int sayi) {
    String _temp0 = intl.Intl.pluralLogic(
      sayi,
      locale: localeName,
      other: '$sayi portföy',
    );
    return '$_temp0';
  }

  @override
  String get denemeHatirlatmaBaslik => 'Ücretsiz deneme hatırlatması';

  @override
  String denemeHatirlatmaGovde(String tarih, String tutar) {
    return 'Ücretsiz denemen $tarih tarihinde bitiyor; sonra $tutar. Devam etmek istemezsen mağazanın abonelik sayfasından iptal edebilirsin.';
  }

  @override
  String denemeHatirlatmaGovdeTutarsiz(String tarih) {
    return 'Ücretsiz denemen $tarih tarihinde bitiyor; sonra abonelik ücreti başlar. Devam etmek istemezsen mağazanın abonelik sayfasından iptal edebilirsin.';
  }

  @override
  String denemeHatirlatmaKullandiklarin(String liste) {
    return 'Denemede kullandıkların: $liste.';
  }

  @override
  String prmYillikGecTasarruf(String tutar) {
    return 'Yıllığa geçersen yılda $tutar az ödersin';
  }

  @override
  String get prmAbonelikAylik => 'Premium · aylık';

  @override
  String get prmAbonelikYillik => 'Premium · yıllık';

  @override
  String get prmAbonelikHediye => 'Premium · erken kullanıcı hediyesi';

  @override
  String prmYenileme(String tarih, String magaza) {
    return 'Yenileme $tarih · $magaza';
  }

  @override
  String prmDenemeIlkOdeme(String tarih, String magaza) {
    return 'Ücretsiz deneme · ilk ödeme $tarih · $magaza';
  }

  @override
  String prmDenemeIlkOdemeTutar(String tarih, String tutar, String magaza) {
    return 'Ücretsiz deneme · ilk ödeme $tarih, $tutar · $magaza';
  }

  @override
  String prmBitis(String tarih) {
    return '$tarih tarihinde biter';
  }

  @override
  String get prmYonet => 'Yönet';

  @override
  String get aboneligiYonet => 'Aboneliği yönet';

  @override
  String get prmGeriYukle => 'Satın alımları geri yükle';

  @override
  String get prmIptalIpucu =>
      'İptal ve plan değişikliği mağazanın abonelik sayfasında yapılır.';

  @override
  String get prmIptalIpucuYeniden =>
      'Aboneliği yeniden başlatmak için de mağazanın abonelik sayfasını kullan.';

  @override
  String get prmYonetAcilamadiIos =>
      'Mağazanın abonelik sayfası açılamadı. Ayarlar › Apple Kimliği › Abonelikler\'den yönetebilirsin.';

  @override
  String get prmYonetAcilamadiAndroid =>
      'Mağazanın abonelik sayfası açılamadı. Play Store › Ödemeler ve abonelikler\'den yönetebilirsin.';

  @override
  String get anzNotUpper => 'Haftalık not · yapay zekâ';

  @override
  String anzMeta(String sayi, String aralik) {
    return '$sayi madde · $aralik';
  }

  @override
  String get anzNotuOku => 'Notu oku';

  @override
  String anzDetayBaslik(String kod) {
    return '$kod · haftalık not';
  }

  @override
  String anzAylikDetayBaslik(String kod) {
    return '$kod · aylık not';
  }

  @override
  String anzAltSatir(String kaynak, String tarih) {
    return 'Yapay zekâ ile oluşturuldu · girdi $kaynak, $tarih · yatırım tavsiyesi değildir';
  }

  @override
  String get anzIseYaradi => 'İşine yaradı mı?';

  @override
  String get anzYanlisSayi => 'Yanlış bir sayı gördüm';

  @override
  String get anzYanlisIpucu => 'Hangi sayı yanlış? (isteğe bağlı)';

  @override
  String get anzGonder => 'Gönder';

  @override
  String get anzTesekkur => 'Teşekkürler, not incelenecek.';

  @override
  String get anzAylikUpper => 'Aylık rapor';

  @override
  String anzAylikBaslik(String ay) {
    return '$ay raporu';
  }

  @override
  String anzAylikOzetVar(String toplam, String sayi) {
    return 'Notu çıkan $toplam varlığından $sayi tanesinde ay boyunca belirgin hareket oldu.';
  }

  @override
  String anzAylikEksik(String kodlar) {
    return '$kodlar için bu ay yapay zekâ notu çıkmadı.';
  }

  @override
  String get anzAylikPdfPaylas => 'Raporu PDF olarak paylaş';

  @override
  String get anzAylikOzetYok =>
      'Bu ay varlıklarında belirgin bir hareket olmadı.';

  @override
  String get anzAylikBos => 'Bu ayın raporu henüz hazır değil.';

  @override
  String raporKapsam(String aralik) {
    return 'Kapsam: $aralik';
  }

  @override
  String raporKapsamSuren(String aralik) {
    return 'Kapsam: $aralik, bugüne kadar';
  }

  @override
  String raporFiyatTarihi(String tarih) {
    return 'Fiyatlar $tarih itibarıyla.';
  }

  @override
  String get anzAylikVarliklarBaslik => 'Ayın varlıkları';

  @override
  String get anzAylikVarliklarDipnot =>
      'Ay başına göre değişim; ay içindeki alım ve satımın etkisi ayıklandı.';

  @override
  String anzAylikOlculemeyen(String adlar) {
    return '$adlar için fiyat serisi yok, değişimi yazılmadı.';
  }

  @override
  String anzAylikSemVarlik(String ad, String yuzde, String tutar) {
    return '$ad: ayın değişimi $yuzde, piyasa etkisi $tutar';
  }

  @override
  String get anzAylikAkisBaslik => 'Para girişi ve çıkışı';

  @override
  String get anzAylikAkisAlim => 'Alımlar';

  @override
  String get anzAylikAkisSatis => 'Satışlar';

  @override
  String get anzAylikAkisTemettu => 'Temettü';

  @override
  String get anzAylikAkisNet => 'Net katkın';

  @override
  String anzAylikAkisAdet(int sayi) {
    return '$sayi işlem';
  }

  @override
  String get anzAylikAkisDipnot =>
      'Performans\'taki köprüyle aynı hesap: alımda ödediğin, satışta eline geçen tutar; temettü portföyden cebine çıkan para.';

  @override
  String get anzAylikGelismeBaslik => 'Ay içindeki olaylar';

  @override
  String anzAylikGelismeFonGiris(String tutar, String oran) {
    return 'Büyük para girişi $tutar, fon büyüklüğünün $oran kadarı';
  }

  @override
  String anzAylikGelismeFonCikis(String tutar, String oran) {
    return 'Büyük para çıkışı $tutar, fon büyüklüğünün $oran kadarı';
  }

  @override
  String anzAylikGelismeHacim(String tutar, String kat, String degisim) {
    return 'Olağandışı hacim $tutar, ortalamanın $kat katı; fiyat $degisim';
  }

  @override
  String anzAylikGelismeTemettu(String tutar) {
    return 'Temettü $tutar';
  }

  @override
  String get anzAylikGelismeDipnot =>
      'Fon akışı TEFAS, hacim Yahoo Finance ve Binance verisinden; temettüler kendi kayıtlarından.';

  @override
  String anzAylikNotlarAralik(String aralik) {
    return 'Notlar $aralik verisinden yazıldı.';
  }

  @override
  String get anzAylikHaberYok =>
      'Haberler ve KAP duyuruları bu raporda yok: sandık\'ın lisanslı bir haber kaynağı henüz yok, haber metni yazılmaz.';

  @override
  String get anzAylikHaberDipnot =>
      'Haberler kamuya açık kaynaklardan yapay zekâyla, kendi cümleleriyle ve rakamsız özetlendi; ayrıntı için kaynağa bak.';

  @override
  String anzAylikHaberEtiket(String tarih) {
    return 'Haber · $tarih';
  }

  @override
  String anzAylikHaberKaynak(String kaynak) {
    return 'Kaynak: $kaynak';
  }

  @override
  String anzAylikHaberSemKaynak(String kaynak) {
    return '$kaynak sayfasını tarayıcıda aç';
  }

  @override
  String get anzAylikHaberAcilamadi =>
      'Haber sayfası açılamadı. İnternet bağlantını kontrol et.';

  @override
  String get anzAylikOnemliBaslik => 'Önemli gelişmeler';

  @override
  String get anzAylikTumBaslik => 'Varlıklarının ayı';

  @override
  String anzAylikNeOldu(String yuzde, String tutar) {
    return 'Ayın değişimi $yuzde, piyasa etkisi $tutar';
  }

  @override
  String anzAylikNotVerisi(String aralik) {
    return 'Not $aralik verisinden';
  }

  @override
  String get anzAylikTumDipnot =>
      'Yüzde ay başına göre değişim, tutar piyasanın senin pozisyonuna etkisi. Alttaki cümle yapay zekâ notunun başlığı; dokunursan notun tamamı açılır.';

  @override
  String get anzAylikKaynak =>
      'Kaynaklar: fon akışı TEFAS · hisse, altın, döviz ve emtia fiyatı Yahoo Finance · kripto Binance · eurobond Börse Frankfurt · tavsiye değildir';

  @override
  String get hkyDevam => 'Devam';

  @override
  String get hkyAtla => 'Atla';

  @override
  String get hkyAylikAcilis => 'Ayın hikâyesi';

  @override
  String get hkyAylikAcilisAlt => 'Varlıklarının bu ayı, kart kart.';

  @override
  String get hkyAylikSayiUst => 'Bu ay notu çıkan varlığın';

  @override
  String hkyAylikHareketli(String sayi) {
    return '$sayi tanesinde belirgin hareket oldu.';
  }

  @override
  String get hkyAylikSakin => 'Hiçbirinde belirgin hareket yok; sakin bir ay.';

  @override
  String get hkyAylikOneCikan => 'Ayın öne çıkanı';

  @override
  String get hkyAylikRaporuAc => 'Raporu aç';

  @override
  String get hkyAylikTekrar => 'Hikâye olarak izle';

  @override
  String get anzOkunamadi => 'Not şu an açılamadı.';

  @override
  String get sgnPremiumAktif => 'Premium sinyaller açık';

  @override
  String get sgnPremiumAktifGovde =>
      'Sekiz göstergenin tamamı, periyot ayarları ve bildirimler açık.';

  @override
  String get cmpSinirPremium => 'Premium ile 5 seriye kadar';

  @override
  String get cmpSinirDolu => 'En fazla 5 varlık';

  @override
  String cmpKilitliOnizleme(String ad, String yuzde) {
    return '$ad bu dönemde $yuzde. Çizgisini ve sıralamayı Premium\'da görürsün.';
  }

  @override
  String cmpSiraLider(String ad, String yuzde) {
    return 'Önde $ad: $yuzde.';
  }

  @override
  String cmpSiraLiderPortfoy(String yuzde) {
    return 'Önde portföyün: $yuzde.';
  }

  @override
  String cmpSiraListe(String liste) {
    return 'Sıra: $liste.';
  }

  @override
  String cmpSiraPortfoy(int sira) {
    return 'Portföyün $sira. sırada';
  }

  @override
  String cmpSiraOnde(String ad, String puan) {
    return '$ad karşısında $puan puan önde';
  }

  @override
  String cmpSiraGeride(String ad, String puan) {
    return '$ad karşısında $puan puan geride';
  }

  @override
  String cmpSiraBasabas(String ad) {
    return '$ad ile başa baş';
  }

  @override
  String get cmpSiraTufeUstunde => 'Portföyün TÜFE\'nin üstünde.';

  @override
  String get cmpSiraTufeAltinda => 'Portföyün TÜFE\'nin altında.';

  @override
  String cmpCipKilitliSemantics(String ad) {
    return '$ad kıyasa ekle, Premium';
  }

  @override
  String pwFiyatAylik(String fiyat) {
    return '$fiyat/ay';
  }

  @override
  String pwFiyatYillik(String fiyat) {
    return '$fiyat/yıl';
  }

  @override
  String pwDenemeDugme(int gun) {
    return '$gun gün ücretsiz dene';
  }

  @override
  String get pwKosulAndroid =>
      'Ödeme Google Play hesabından alınır. Abonelik, dönem bitmeden iptal edilmezse aynı süre ve fiyatla otomatik yenilenir. Google Play › Ödemeler ve abonelikler › Abonelikler\'den yönetebilir ya da iptal edebilirsin.';

  @override
  String pwDenemeKosul(int gun) {
    return '$gun günlük ücretsiz deneme bitmeden iptal etmezsen deneme sonunda ücret alınır.';
  }

  @override
  String get pwKullanilamaz =>
      'Satın alma şu an kullanılamıyor. Biraz sonra yeniden dene.';

  @override
  String get pwBeklemede =>
      'Ödemen onay bekliyor. Onaylanınca Premium kendiliğinden açılır.';

  @override
  String get pwHata =>
      'Satın alma tamamlanamadı. Ücret alınmadıysa yeniden deneyebilirsin.';

  @override
  String get pwGeriYuklendi => 'Aboneliğin geri yüklendi.';

  @override
  String get pwGeriYukBulunamadi =>
      'Bu hesapta etkin bir abonelik bulunamadı. Aynı mağaza hesabıyla giriş yaptığından emin ol.';

  @override
  String get pwGeriYukHata =>
      'Geri yükleme şu an yapılamadı. Biraz sonra yeniden dene.';

  @override
  String get assetTypeEurobond => 'Eurobond';

  @override
  String get tickerHintEurobond =>
      'Listeden seç ya da ISIN yaz, örn. US900123DF45';

  @override
  String get stockMarketBist => 'BIST';

  @override
  String get stockMarketUs => 'ABD';

  @override
  String get portfolioGroupBistStock => 'BIST hisse';

  @override
  String get portfolioGroupUsStock => 'ABD hisse';

  @override
  String stockMarketSemantics(String market) {
    return 'Hisse pazarı: $market';
  }

  @override
  String get usStocks => 'ABD hisseleri';

  @override
  String get pickUsStock => 'ABD hissesi seç';

  @override
  String get pickUsStockTap => 'ABD hissesi seçmek için dokun...';

  @override
  String get usSymbolHint => 'Sembol yaz (örn: AAPL, BRK-B)';

  @override
  String selectedUsStockSemantics(String name) {
    return 'Seçili ABD hissesi: $name. Değiştirmek için çift dokun.';
  }

  @override
  String get usStockCurrencyLocked => 'ABD hissesi dolarla kaydedilir';

  @override
  String get costsUpper => 'Masraflar';

  @override
  String get costsPaid => 'Ödenen';

  @override
  String get costsEstimatedOnSale => 'Satarken tahmini';

  @override
  String get costTagPaid => 'Ödendi';

  @override
  String get costTagEstimated => 'Tahmini';

  @override
  String get costTagInfo => 'Bilgi';

  @override
  String costsShowAll(int count) {
    return 'Tümünü gör ($count)';
  }

  @override
  String get costsShowLess => 'Daha az göster';

  @override
  String get identityEurobond => 'Tahvil';

  @override
  String get pickEurobondTap => 'Tahvil seçmek için dokun';

  @override
  String get pickEurobondPrompt => 'Bir eurobond seç';

  @override
  String eurobondSelectedSemantics(String name) {
    return 'Seçili tahvil: $name. Değiştirmek için çift dokun.';
  }

  @override
  String get eurobondPickerTitle => 'Eurobondlar';

  @override
  String get eurobondLoading => 'Tahvil listesi yükleniyor';

  @override
  String get eurobondLoadFailed => 'Tahvil listesi yüklenemedi';

  @override
  String get eurobondSourceNote =>
      'Şimdilik yalnız USD tahviller. Fiyat temiz fiyattır, nominalin yüzdesi. Yatırım tavsiyesi değildir.';

  @override
  String eurobondMaturityShort(String date) {
    return 'Vade $date';
  }

  @override
  String eurobondYieldShort(String pct) {
    return 'Getiri $pct';
  }

  @override
  String bozdurAlSatiri(String alis, String satis, String fark) {
    return 'Bozdurursan $alis · Alırsan $satis · fark $fark';
  }

  @override
  String bozdurAlSatiriSemantik(String alis, String satis, String fark) {
    return 'Bozdurursan eline $alis geçer, alırsan $satis ödersin. Aradaki fark $fark.';
  }

  @override
  String get eurobondIsinInvalid =>
      'Bu ISIN geçersiz: kontrol hanesi tutmuyor. Bir haneyi yanlış yazmış olabilirsin.';

  @override
  String get eurobondIsinNotListed =>
      'Bu ISIN listede yok. Şimdilik yalnız listedeki USD tahvilleri ekleyebilirsin.';

  @override
  String get eurobondCleanPrice => 'Temiz fiyat (%)';

  @override
  String get eurobondCleanPriceRequired => 'Temiz fiyatı yaz';

  @override
  String get eurobondCurrencyLocked => 'Tahvilin para birimi';

  @override
  String eurobondAccruedLine(String accrued, String paid) {
    return 'İşlemiş faiz: $accrued · Ödenen: $paid';
  }

  @override
  String eurobondAccruedOnly(String accrued) {
    return 'İşlemiş faiz: $accrued';
  }

  @override
  String eurobondTotalBreakdown(String nominal, String dirty) {
    return '$nominal nominal × kirli $dirty';
  }

  @override
  String get bondInfoUpper => 'Tahvil bilgileri';

  @override
  String get bondCleanPrice => 'Temiz fiyat';

  @override
  String get bondAccrued => 'İşlemiş faiz';

  @override
  String get bondDirtyPrice => 'Kirli fiyat';

  @override
  String get bondPerNominalNote => 'Fiyatlar 100 nominal başına.';

  @override
  String get bondYtm => 'Vadeye getiri';

  @override
  String get bondCoupon => 'Kupon';

  @override
  String bondCouponValue(String rate, String count) {
    return '$rate · yılda $count kez';
  }

  @override
  String get bondNextCoupon => 'Sonraki kupon';

  @override
  String bondNextCouponValue(String date, String amount) {
    return '$date · $amount';
  }

  @override
  String bondWithholding(String rate) {
    return 'Stopaj $rate';
  }

  @override
  String get bondMaturity => 'Vade';

  @override
  String bondMaturityValue(String date, String days) {
    return '$date · $days gün kaldı';
  }

  @override
  String get bondIssuer => 'İhraççı';

  @override
  String get bondIssuerTreasury => 'Hazine';

  @override
  String get bondIssuerCorporate => 'Özel sektör';

  @override
  String get bondBankSellUpper => 'Bankaya satarsan';

  @override
  String get bondBankZiraat => 'Ziraat Bankası';

  @override
  String bondBankUpdated(String bank, String time) {
    return '$bank · $time';
  }

  @override
  String get bondBankBid => 'Banka alış';

  @override
  String get bondBankAsk => 'Banka satış';

  @override
  String get bondBankSpread => 'Makas';

  @override
  String get bondBankProceeds => 'Bugün satarsan eline geçen';

  @override
  String get bondBankNote =>
      'Banka fiyatları kirli fiyattır (işlemiş faiz dahil).';

  @override
  String typePickerSearchHint(String examples) {
    return 'Ara: $examples…';
  }

  @override
  String get typePickerGroupMarkets => 'Borsa ve fon';

  @override
  String get typePickerGroupFxPrecious => 'Döviz ve değerli';

  @override
  String get typePickerGroupSavings => 'Birikim';

  @override
  String get typePickerUsStock => 'ABD hisse';

  @override
  String get typePickerChange => 'Değiştir';

  @override
  String get typePickerChangeSemantics => 'Varlık türünü değiştir';

  @override
  String get typePickerHintBistOpen => 'BIST açık';

  @override
  String get typePickerHintBistClosed => 'BIST kapalı';

  @override
  String get typePickerHint247 => '7/24';

  @override
  String get s7VarliklarimUpper => 'Varlıklarım';

  @override
  String get s7PiyasaUpper => 'Piyasa';

  @override
  String get s7EylemlerUpper => 'Eylemler';

  @override
  String get s7EylemFiyatAlarmlari => 'Fiyat alarmları';

  @override
  String get s7EylemSinyalAyarlari => 'Sinyal ayarları';

  @override
  String get s7EylemEkstreAktar => 'Ekstreden ekle';

  @override
  String get s7EylemTopluEkle => 'Toplu ekle';

  @override
  String get s7EylemTumHareketler => 'Tüm hareketler';

  @override
  String get s7EylemKarsilastir => 'Karşılaştır';

  @override
  String get s7EylemTakipListesi => 'Takibe al';

  @override
  String get s7EylemBildirimler => 'Bildirimler';

  @override
  String get s7EylemAyarlar => 'Ayarlar';

  @override
  String get s4AnalysisUpper => 'Analiz';

  @override
  String get s4HistoryDocsUpper => 'Geçmiş ve belgeler';

  @override
  String get s4Details => 'Ayrıntı';

  @override
  String get s4RowSignals => 'Teknik sinyaller';

  @override
  String get s4RowFundReport => 'Fon karnesi';

  @override
  String get s4RowFlow => 'Para akışı';

  @override
  String get s4RowVolume => 'Hacim radarı';

  @override
  String get s4RowCrypto => 'Alıcı baskısı';

  @override
  String get s4RowNote => 'Analiz notu';

  @override
  String get s3DagilimBaslik => 'Dağılım';

  @override
  String get s3HalkayiAc => 'Dağılımı büyük halkada aç';

  @override
  String s3DigerKatlanan(int n) {
    return 'Diğer ($n)';
  }

  @override
  String get s5OnAyarSoru => 'Ne sıklıkta haber verelim?';

  @override
  String get s5OnAyarAz => 'Az';

  @override
  String get s5OnAyarDengeli => 'Dengeli';

  @override
  String get s5OnAyarCok => 'Çok';

  @override
  String get s5OnAyarOzel => 'Özel';

  @override
  String get s5OnAyarAzAciklama =>
      'Yalnız güçlü sinyaller (%85 güven), günde 1 kez, RSI ve MACD ile.';

  @override
  String get s5OnAyarDengeliAciklama =>
      'Önerilen: %70 güven, günde 2 kez (11:00 ve 15:00), temel göstergelerin tümü.';

  @override
  String get s5OnAyarCokAciklama =>
      '%50 güvenden itibaren, 2 saatte bir, temel göstergelerin tümü.';

  @override
  String get s5OnAyarOzelAciklama =>
      'Kategorilerde kendi ayarların var. Bir seçenek seçersen tüm kategorilere uygulanır.';

  @override
  String get bildirimOnAyarSoru => 'Bildirimler ne sıklıkta gelsin?';

  @override
  String get bildirimOnAyarAzAciklama =>
      'Yalnız kurduğun fiyat alarmları ve günlük brifing. Sinyaller, dönem özeti ve ortak hareketi susar.';

  @override
  String get bildirimOnAyarDengeliAciklama =>
      'Önerilen: alarmların, günlük brifing, haftalık ve aylık özet, günde 2 kez güçlü sinyaller.';

  @override
  String get bildirimOnAyarCokAciklama =>
      'Hepsi açık; sinyaller 2 saatte bir, %50 güvenden itibaren.';

  @override
  String get bildirimOnAyarPremiumlaAcilir => 'Premium\'la açılır.';

  @override
  String get bildirimOnAyarPremiumlaAc => 'Premium\'la aç';

  @override
  String get bildirimOnAyarOzelAciklama =>
      'Bildirimleri tek tek ayarlamışsın. Bir seçenek seçersen hepsine uygulanır.';

  @override
  String get bildirimAyrintiliUpper => 'Ayrıntılı';

  @override
  String get bildirimAyrintiliSemantik => 'Bildirimleri tek tek ayarla';

  @override
  String get s5KategoriyeGoreOzellestir => 'Kategoriye göre özelleştir';

  @override
  String get s2Filtre => 'Filtre';

  @override
  String s2FiltreSayili(int n) {
    return 'Filtre · $n';
  }

  @override
  String s2FiltreEtkin(int n) {
    return 'Filtre, $n etkin';
  }

  @override
  String get s2FiltreKisi => 'Kişi';

  @override
  String get s2FiltreKategori => 'Kategori';

  @override
  String get s2FiltreSifirla => 'Sıfırla';

  @override
  String get s2FiltreUygula => 'Uygula';

  @override
  String get s2FiltreYok => 'Yok';

  @override
  String get s2AkisYok => 'Bu dönemde alım ya da satış yok.';

  @override
  String s2BakiyeArttiAlim(String tutar, String alim) {
    return 'Bakiye $tutar arttı; bunun $alim kadarı yeni alım.';
  }

  @override
  String s2BakiyeAzaldiAlim(String tutar, String alim) {
    return 'Bakiye $tutar azaldı; dönemde $alim yeni alım yaptın.';
  }

  @override
  String s2BakiyeArttiSatis(String tutar, String satis) {
    return 'Bakiye $tutar arttı; dönemde $satis satış yaptın.';
  }

  @override
  String s2BakiyeAzaldiSatis(String tutar, String satis) {
    return 'Bakiye $tutar azaldı; bunun $satis kadarı satış.';
  }

  @override
  String get s6Raporlar => 'Raporlar';

  @override
  String get s6HaftaOzetiAlt => 'Fonlarında ve hisselerinde bu hafta olanlar';

  @override
  String get s6AylikRapor => 'Aylık rapor';

  @override
  String get s6YilOzeti => 'Yıl özeti';

  @override
  String get s6Siralama => 'Sıralama';

  @override
  String get s6SiralamaAlt => 'Zirvedeki portföyler ve ortaklarınla yarış';

  @override
  String get pwdSlogan => 'Sandığının içini aç.';

  @override
  String get pwdOnceki => 'Önceki özellik';

  @override
  String get pwdSonraki => 'Sonraki özellik';

  @override
  String get pwdIpucu =>
      'Sağa ya da sola kaydırarak diğer Premium özelliklerine geç';

  @override
  String pwdUcretsiz(String deger) {
    return 'Ücretsiz: $deger';
  }

  @override
  String pwdPremium(String deger) {
    return 'Premium: $deger';
  }

  @override
  String get pwdVarlikEtiket => 'Varlık sınırı';

  @override
  String get pwdTakipEtiket => 'Takip sınırı';

  @override
  String pwdTakipBaslik(int sayi) {
    return '$sayi takip ücretsiz. Gerisi Premium\'da.';
  }

  @override
  String get pwdAlarmEtiket => 'Alarm sınırı';

  @override
  String pwdAlarmBaslik(int sayi) {
    return '$sayi etkin alarm ücretsiz. Gerisi Premium\'da.';
  }

  @override
  String pwdAlarmUcretsiz(int sayi) {
    return '$sayi etkin alarm';
  }

  @override
  String pwdVarlikBaslik(int sayi) {
    return '$sayi varlık ücretsiz. Gerisi Premium\'da.';
  }

  @override
  String get pwdVarlikCubuk => 'Ücretsiz sınır';

  @override
  String pwdVarlikUcretsiz(int varlik, int takip) {
    return '$varlik varlık, $takip takip';
  }

  @override
  String get pwdSinyalEtiket => 'Sinyal';

  @override
  String get pwdSinyalBaslik =>
      'Sekiz gösterge, kendi periyotların ve portföyündeki her varlıkta bildirim.';

  @override
  String get pwdSinyalPremium => '8 gösterge, saatlik bildirim';

  @override
  String get pwdKarsEtiket => 'Karşılaştır';

  @override
  String pwdKarsRozet(int ucretsiz, int premium) {
    return '$ucretsiz → $premium seri';
  }

  @override
  String get pwdKarsBaslik =>
      'Portföyünü altın, dolar ve endeksle aynı grafikte gör.';

  @override
  String pwdSeri(int sayi) {
    return '$sayi seri';
  }

  @override
  String get pwdOrtakEtiket => 'Ortak';

  @override
  String get pwdOrtakBaslik =>
      'Eşinle, ailenle, ortağınla; birden fazla ortak.';

  @override
  String pwdOrtakSayi(int sayi) {
    return '$sayi ortak';
  }

  @override
  String get pwdAkisEtiket => 'Para akışı';

  @override
  String get pwdAkisBaslik => 'Fonuna para giriyor mu, 8 haftada gör.';

  @override
  String get pwdHacimEtiket => 'Hacim radarı';

  @override
  String get pwdHacimBaslik => 'Bugünkü hacim olağandışı mı, 20 günle kıyasla.';

  @override
  String get pwdNotEtiket => 'Haftalık not';

  @override
  String get pwdNotBaslik => 'Haftalık notun devamı Premium\'da.';

  @override
  String get pwdNotIlk => 'Bu hafta portföyündeki fonlara para girişi sürdü.';

  @override
  String get pwdNotDevam =>
      ' Hangisinin öne çıktığı ve bunun ne anlattığı notun devamında okunur hâle gelir…';

  @override
  String get pwdEkstreEtiket => 'Ekstre';

  @override
  String get pwdEkstreBaslik => 'Ekstreni yükle, satırları yapay zekâ eşlesin.';

  @override
  String get pwdEkstrePremium => 'yapay zekâyla eşleme';

  @override
  String get pwdEkstreGorselBaslik =>
      'Portföy ekranının görüntüsünden maliyetleri topluca doldur.';

  @override
  String get pwdEkstreGorselPremium => 'ekran görüntüsünden toplu maliyet';

  @override
  String pwdYillikAlt(String aylik) {
    return 'Yılda bir kez ödenir · ayda $aylik';
  }

  @override
  String get pwdYillikAltSade => 'Yılda bir kez ödenir';

  @override
  String pwdYillikDenemeAlt(int gun, String fiyat) {
    return '$gun gün ücretsiz, sonra yılda bir kez $fiyat';
  }

  @override
  String get pwdAylikAlt => 'Her ay yenilenir, istediğin ay bırakırsın';

  @override
  String pwdAylikDenemeAlt(int gun, String fiyat) {
    return '$gun gün ücretsiz, sonra ayda $fiyat';
  }

  @override
  String get pwdBugun => 'Bugün';

  @override
  String get pwdHerSeyAcik => 'Her şey açık';

  @override
  String pwdGun(int gun) {
    return '$gun. gün';
  }

  @override
  String get pwdHatirlatiriz => 'Hatırlatırız';

  @override
  String get pwdIlkOdeme => 'İlk ödeme';

  @override
  String pwdGuvenTakip(int sayi) {
    return '$sayi varlığın her zaman ücretsiz takipte; verilerin hiç silinmez';
  }

  @override
  String get pwdGuvenIptal => 'İstediğin an iptal, dönem sonuna kadar açık';

  @override
  String get pwdYillikAboneOl => 'Yıllık abone ol';

  @override
  String get pwdAylikAboneOl => 'Aylık abone ol';

  @override
  String pwdYillikaGec(String oran) {
    return 'Yıllıkta %$oran daha az ödersin';
  }

  @override
  String get depositBankPick => 'Bankanı seç';

  @override
  String get depositBankSearchHint => 'Banka ara';

  @override
  String depositBankUseTyped(String ad) {
    return '\"$ad\" olarak kullan';
  }

  @override
  String get depositBankSectionDeposit => 'Bankalar';

  @override
  String get depositBankSectionParticipation => 'Katılım bankaları';

  @override
  String get depositBankListUnavailable =>
      'Liste şu an yüklenemedi. Bankanın adını yazıp kullanabilirsin.';

  @override
  String get depositRateAnnualGross => 'Yıllık brüt (%)';

  @override
  String get depositRateMonthlyGross => 'Aylık brüt (%)';

  @override
  String depositRateMarketAverage(String date) {
    return 'Piyasa ortalaması (TCMB, $date haftası), bankaya özel değil. Sana farklı bir oran verildiyse değiştir.';
  }

  @override
  String get depositRateOwn =>
      'Bu oranı sen girdin; banka ya da vade değişince ortalama üstüne yazılmaz.';

  @override
  String get depositRateParticipation =>
      'Katılım bankasında kâr payı önceden belli değil; bankanın bildirdiği oranı yaz.';

  @override
  String get depositNote => 'Not';

  @override
  String get depositNoteHint => 'Örn. kampanya faizi, hedef, şube';

  @override
  String get prmAylikKilitBaslik => 'Aylık rapor';

  @override
  String get prmAylikKilitGovde =>
      'Tuttuğun her varlığın o ayki notu tek raporda: hangi varlıkta belirgin hareket oldu, ayın hikâyesi ve notların tamamı. Haftanın özeti ücretsiz kalır.';

  @override
  String get prmAylikKilitSatir => 'Aylık rapor Premium\'da';

  @override
  String costsBreakdownLocked(int count) {
    return '$count kalemlik döküm Premium\'da';
  }

  @override
  String get yrBaslik => 'Yıllık rapor';

  @override
  String get yrSatirAlt => 'Kâr, temettü, stopaj ve masraf; PDF ya da Excel';

  @override
  String get yrKilitBaslik => 'Yıllık kâr, temettü ve masraf raporu';

  @override
  String get yrKilitGovde =>
      'Seçtiğin yılın satışlarından gerçekleşen kâr/zarar, temettülerin net ve brüt tutarı, stopaj ve komisyonlar tek raporda. Mali müşavirine PDF ya da Excel olarak gönderebilirsin.';

  @override
  String get yrKilitSatir => 'Yıllık rapor Premium\'da';

  @override
  String yrKilitSayim(String yil, String kayitlar) {
    return '$yil yılında $kayitlar kayıtlı · raporun Premium\'da hazır';
  }

  @override
  String yrKilitSatisParca(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count satışın',
      one: '1 satışın',
    );
    return '$_temp0';
  }

  @override
  String yrKilitTemettuParca(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count temettün',
      one: '1 temettün',
    );
    return '$_temp0';
  }

  @override
  String yrKilitVe(String a, String b) {
    return '$a ve $b';
  }

  @override
  String get yrBos => 'Raporlanacak kayıt yok';

  @override
  String get yrBosAlt =>
      'Satış, temettü ya da komisyonlu alım girdiğinde o yılın raporu burada çıkar.';

  @override
  String get yrGerceklesen => 'Gerçekleşen kâr/zarar';

  @override
  String get yrYurtDisi => 'Yurt dışı (ABD) hisse kısmı';

  @override
  String get yrYurtDisiEtiket => 'Yurt dışı';

  @override
  String get yrTemettuNet => 'Temettü (net)';

  @override
  String get yrStopaj => 'Temettü stopajı';

  @override
  String get yrStopajBilinmiyor => 'oran bilinmiyor';

  @override
  String yrStopajSatir(String tutar) {
    return 'stopaj $tutar';
  }

  @override
  String get yrMasraf => 'İşlem masrafları';

  @override
  String get yrMusavireGonder => 'Mali müşavirime gönder';

  @override
  String get yrYurtDisiNot =>
      'Yurt dışı (ABD) hisse satışın var. Beyan gerekip gerekmediğini mali müşavirine sor; bu rapor vergi hesabı yapmaz.';

  @override
  String get yrYalnizPdf => 'Yalnız PDF';

  @override
  String get yrYalnizExcel => 'Yalnız Excel';

  @override
  String get yrSatislarUpper => 'Satışlar';

  @override
  String get yrTemettulerUpper => 'Temettüler';

  @override
  String yrFiyatsiz(int count) {
    return 'Satış fiyatı kayıtlı olmayan $count eski satış rapora alınmadı.';
  }

  @override
  String get yrDipnot =>
      'Kayıtlarından hazırlanır; vergi beyannamesi ya da vergi tavsiyesi değildir. Beyan için mali müşavirine danış. Ortağının işlemleri dahil değildir.';

  @override
  String get dsBicimBaslik => 'Hangi biçimde?';

  @override
  String get dsPdf => 'PDF';

  @override
  String get dsPdfAlt => 'Okumak ve göndermek için';

  @override
  String get dsExcel => 'Excel';

  @override
  String get dsExcelAlt => 'Tutarlar sayı olarak; toplanabilir, süzülebilir';

  @override
  String get dsPortfoyBaslik => 'Portföyü dışa aktar';

  @override
  String get dsPortfoyAlt => 'Varlıkların ve işlem geçmişin; PDF ya da Excel';

  @override
  String dsPortfoyAltKilitli(int varlik, int islem) {
    return '$varlik varlık, $islem işlem; PDF ya da Excel';
  }

  @override
  String get ttBaslik => 'Temettü tahmini';

  @override
  String get ttRaporAlt => 'Önümüzdeki 12 ayda beklenen temettü, ay ay';

  @override
  String get ttKilitGovde =>
      'BIST hisselerinin son 12 ayda dağıttığı temettü, bugünkü lotunla tekrarlansa önümüzdeki yıl ne kadar eder: ay ay çubuklar, varlık varlık liste, stopaj sonrası net.';

  @override
  String get ttKilitSatir => 'Temettü tahmini Premium\'da';

  @override
  String get ttBos => 'Tahmin edilecek temettü yok';

  @override
  String get ttBosAlt =>
      'Son 12 ayda temettü dağıtmış bir BIST hissen olduğunda tahmin burada çıkar.';

  @override
  String get ttToplamEtiket => 'Önümüzdeki 12 ay, tahmini';

  @override
  String get ttBrutNot =>
      'Brüt; stopaj oranı bilinmediği için net hesaplanmadı.';

  @override
  String ttAyEtiket(String ay) {
    return '$ay, tahmini';
  }

  @override
  String get ttAyNot =>
      'Brüt; bu ayda ödemesi beklenen varlıklar aşağıda. Tümü için çubuğa yeniden dokun.';

  @override
  String ttAySemantik(String ay, String tutar) {
    return '$ay, $tutar';
  }

  @override
  String ttNetNot(String brut) {
    return 'Stopaj sonrası net · brüt $brut';
  }

  @override
  String ttOzet(String aylik, String verim) {
    return 'Ayda ortalama $aylik · maliyetine göre $verim';
  }

  @override
  String ttOzetAylik(String aylik) {
    return 'Ayda ortalama $aylik';
  }

  @override
  String ttOzetSemantik(String aylik, String verim) {
    return 'Tahmin ayda ortalama $aylik ediyor. Bu, temettü dağıtan hisselerinin maliyetinin yılda $verim kadarı.';
  }

  @override
  String ttOzetAylikSemantik(String aylik) {
    return 'Tahmin ayda ortalama $aylik ediyor.';
  }

  @override
  String ttKiyas(String tutar, String fark) {
    return 'Geçen 12 ayda $tutar aldın · tahmin $fark';
  }

  @override
  String ttKiyasTutar(String tutar) {
    return 'Geçen 12 ayda $tutar aldın';
  }

  @override
  String ttKiyasSemantik(String tutar, String fark) {
    return 'Geçen 12 ayda deftere kaydettiğin net temettü $tutar. Önümüzdeki 12 ayın tahmini buna göre $fark.';
  }

  @override
  String ttKiyasTutarSemantik(String tutar) {
    return 'Geçen 12 ayda deftere kaydettiğin net temettü $tutar.';
  }

  @override
  String get ttVarliklarUpper => 'Varlıklar';

  @override
  String ttSatirAlt(String pay, String aylar) {
    return 'pay başına $pay · $aylar';
  }

  @override
  String get ttKural =>
      'Yalnız BIST hisseleri. Son 12 ayın temettüsü bugünkü lotunla aynı aylarda tekrarlanırsa. Bölünme ve bedelsiz hesaba katılmaz; yatırım tavsiyesi değildir.';

  @override
  String get pwdRaporEtiket => 'Yıllık rapor';

  @override
  String get pwdRaporBaslik =>
      'Aylık ve yıllık rapor: kâr, temettü ve stopaj tek belgede; müşavirine gönder.';

  @override
  String get pwdRaporPremium => 'aylık, yıllık, PDF, Excel';

  @override
  String get pwdTemettuEtiket => 'Temettü tahmini';

  @override
  String get pwdTemettuBaslik =>
      'Önümüzdeki 12 ayda ne kadar temettü gelir, ay ay gör.';

  @override
  String get pwdTemettuPremium => '12 aylık tahmin';

  @override
  String get pwdSinyalRozet => '8 gösterge';

  @override
  String get xrKartBaslikUpper => 'Fonun içinde ne var';

  @override
  String get xrSatirFonunIci => 'Fonun içi';

  @override
  String xrKaynakTefas(String tarih) {
    return 'TEFAS · $tarih';
  }

  @override
  String xrToplamSapiyor(String toplam) {
    return 'Kaynaktaki sınıfların toplamı $toplam; fark hiçbir sınıfa eklenmedi.';
  }

  @override
  String get xrKilitBaslik => 'Fon X-Ray';

  @override
  String get xrKilitGovde =>
      'Fonun parası nerede duruyor: hisse, devlet tahvili, mevduat, altın, döviz… TEFAS\'ın günlük dağılımından, tarih ve kaynakla.';

  @override
  String get xrKilitSatir => 'Fonun içinde ne var Premium\'da';

  @override
  String xrKalemlerBaslik(int n) {
    return 'En büyük $n kalem';
  }

  @override
  String xrKaynakKap(String donem) {
    return 'KAP Portföy Dağılım Raporu · $donem sonu';
  }

  @override
  String get xrKapAc => 'Raporu KAP\'ta aç';

  @override
  String get xrKovaBistHisse => 'BIST hisse';

  @override
  String get xrKovaYabanciHisse => 'Yabancı hisse';

  @override
  String get xrKovaDevlet => 'Devlet borçlanması (TL)';

  @override
  String get xrKovaOzel => 'Özel sektör borçlanması';

  @override
  String get xrKovaDovizBorc => 'Döviz / dış borçlanma';

  @override
  String get xrKovaParaPiyasasi => 'Para piyasası / repo';

  @override
  String get xrKovaMevduat => 'Mevduat / katılma hesabı';

  @override
  String get xrKovaMaden => 'Kıymetli maden';

  @override
  String get xrKovaFon => 'Fon / BYF payı';

  @override
  String get xrKovaGayrimenkul => 'Gayrimenkul / girişim';

  @override
  String get xrKovaDiger => 'Diğer';

  @override
  String get xrKovaEtiketsiz => 'Etiketsiz sınıf';

  @override
  String get xrKovaDoviz => 'Döviz';

  @override
  String get xrKovaKripto => 'Kripto';

  @override
  String get xrKovaEmtia => 'Emtia';

  @override
  String get xrEkranBaslik => 'Portföy X-Ray';

  @override
  String get xrRaporAlt => 'Fonlarının içi dahil, paran gerçekte nerede';

  @override
  String get xrToplamEtiket => 'Bugünkü portföyün';

  @override
  String get xrDagilimUpper => 'Gerçek dağılım';

  @override
  String get xrDisi => 'X-Ray dışı';

  @override
  String get xrDisiAciklama =>
      'Dağılımı bulunamayan fonlar ve kaynak toplamının %100\'ü tutmadığı fonlardaki fark. Başka sınıflara dağıtılmadı.';

  @override
  String xrDisiFonlar(String fonlar) {
    return 'Dağılımı bulunamayan: $fonlar';
  }

  @override
  String xrKaynakFonlar(String tarih) {
    return 'Fonlar: TEFAS günlük dağılımı · $tarih';
  }

  @override
  String get xrKaynakDogrudan =>
      'Doğrudan tuttukların bugünkü fiyatla; ortaklarının varlıkları dahil değil.';

  @override
  String get xrBos => 'X-Ray\'lenecek bir varlığın yok';

  @override
  String get xrBosAlt =>
      'Varlık ekleyince fonlarının içi dahil gerçek dağılımın burada görünür.';

  @override
  String get xrEkranKilitGovde =>
      'Fonlarının içindeki hisse, tahvil, mevduat ve altın, doğrudan tuttuklarınla birlikte: paran gerçekte nerede. TEFAS\'ın günlük dağılımından, tarih ve kaynakla.';

  @override
  String get xrEkranKilitSatir => 'Portföy X-Ray Premium\'da';

  @override
  String get xrOrtusmeUpper => 'Birden çok yerden tuttukların';

  @override
  String get xrOrtusmeAciklama =>
      'Aynı hisseyi birden çok fonunda (ya da hem fonunda hem doğrudan) tutuyorsan toplam payın.';

  @override
  String xrOrtusmeKaynak(int n) {
    return '$n yerden';
  }

  @override
  String get xrDogrudan => 'doğrudan';

  @override
  String xrKaynakKalemler(String donem) {
    return 'Kalemler: KAP Portföy Dağılım Raporları · $donem sonu';
  }

  @override
  String get pwdXrayEtiket => 'Fon X-Ray';

  @override
  String get pwdXrayBaslik =>
      'Fonlarının içinde ne var, paran gerçekte nerede gör.';

  @override
  String get pwdXrayPremium => 'X-Ray ve masraf dökümü';

  @override
  String get pwdAnalizEtiket => 'Getiri analizi';

  @override
  String get pwdAnalizBaslik =>
      'Başa baş noktası, ay ay getiri, kurun payı: kârının nereden geldiğini gör.';

  @override
  String get pwdAnalizPremium => 'başa baş, aylık getiri, kur payı';

  @override
  String get pwdYorumEtiket => 'AI yorumu';

  @override
  String get pwdYorumBaslik =>
      'Geçen hafta ve geçen ay portföyünde ne olduğunu yapay zekâ sade dille anlatır.';

  @override
  String get pwdYorumPremium => 'portföy ve varlık yorumu';

  @override
  String get portfoyTumu => 'Tümü';

  @override
  String get portfoyAna => 'Ana';

  @override
  String get portfoyAnaUzun => 'Ana portföy';

  @override
  String get portfoyYeni => 'Yeni portföy';

  @override
  String get portfoyHedefKayitliPremium =>
      'Hedefin kayıtlı, Premium\'la görünür.';

  @override
  String get portfoyTekUcretsizNot =>
      'Ücretsiz planda tek portföy (Ana) var. Premium\'da istediğin kadar.';

  @override
  String get portfoyYonet => 'Portföyleri yönet';

  @override
  String get portfoySeciciEtiketi => 'Portföy';

  @override
  String get portfoyAdi => 'Portföy adı';

  @override
  String get portfoyAdiIpucu => 'ör. Emeklilik, Çocuğum için';

  @override
  String get portfoyAdiGecersiz => 'Ad 1 ile 40 karakter arasında olmalı.';

  @override
  String get portfoyAdiKullaniliyor => 'Bu adda bir portföyün zaten var.';

  @override
  String get portfoyOlustur => 'Oluştur';

  @override
  String get portfoyYenidenAdlandir => 'Yeniden adlandır';

  @override
  String get portfoySil => 'Portföyü sil';

  @override
  String portfoySilBaslik(String ad) {
    return '$ad silinsin mi?';
  }

  @override
  String get portfoySilAciklama =>
      'Aşağıdaki varlıklar portföyle birlikte silinir ve toplamından düşer. Geri alınamaz.';

  @override
  String portfoySilindi(String ad) {
    return '$ad içindeki varlıklarla silindi.';
  }

  @override
  String get portfoyVarliklarlaSil => 'Portföyü ve varlıkları sil';

  @override
  String get portfoyAktarVeSil => 'Varlıkları aktarıp sil';

  @override
  String get portfoyAktarHedefBaslik => 'Varlıklar nereye aktarılsın?';

  @override
  String portfoyAktarHedefAciklama(String ad) {
    return '$ad silinmeden önce bütün varlıkları ve geçmişi seçtiğin portföye geçer.';
  }

  @override
  String portfoyAktarilipSilindi(String ad, String hedef) {
    return '$ad silindi. Varlıkları şurada: $hedef.';
  }

  @override
  String get portfoySilBosAciklama => 'Bu portföyde varlık yok.';

  @override
  String portfoySilGecmisAciklama(int sayi) {
    return 'Kapanmış pozisyonlara ait $sayi geçmiş kayıt da silinir.';
  }

  @override
  String portfoySilVarliklar(int sayi) {
    return 'İçindeki varlıklar · $sayi';
  }

  @override
  String portfoySilindiBos(String ad) {
    return '$ad silindi.';
  }

  @override
  String get portfoySilinemedi => 'Portföy silinemedi';

  @override
  String get portfoyKaydedilemedi => 'Portföy kaydedilemedi';

  @override
  String get portfoyYonetimiBaslik => 'Portföyler';

  @override
  String get portfoyYonetimiAciklama =>
      'Varlıklarını amacına göre ayır: emeklilik, çocuğun için, deneme. Tümü görünümü ve ana sayfa toplamı değişmez; widget ve kilit ekranı da toplamı gösterir.';

  @override
  String get portfoyAnaAciklama =>
      'Portföy seçmeden eklediklerin burada. Silinemez, adını değiştirebilirsin.';

  @override
  String get portfoySiralaIpucu =>
      'Sırayı değiştirmek için basılı tutup sürükle.';

  @override
  String get portfoyIslemSec => 'Hangi portföydeki pozisyon?';

  @override
  String get portfoyIslemSecAciklama =>
      'Bu varlık birden çok portföyde. İşlem seçtiğin portföyün pozisyonuna, onun maliyetiyle yazılır.';

  @override
  String get portfoyTasi => 'Taşı';

  @override
  String get portfoyTasiBaslik => 'Hangi portföye taşınsın?';

  @override
  String get portfoyTasiAciklama =>
      'Geçmişiyle birlikte taşınır: alımlar, satışlar ve temettüler. Toplamın değişmez.';

  @override
  String portfoyTasindi(String ad) {
    return '$ad portföyüne taşındı.';
  }

  @override
  String get portfoyTasinamadi => 'Taşınamadı';

  @override
  String get portfoyKaynakSec => 'Hangi portföydeki pozisyon taşınsın?';

  @override
  String get pwdPortfoyPremium => 'sınırsız, kısmi aktarım';

  @override
  String get pwdPortfoyEtiket => 'Portföy';

  @override
  String get pwdPortfoyBaslik =>
      'Her amaca ayrı portföy; toplamın hep yerinde.';

  @override
  String pwdPortfoySayi(int sayi) {
    return '$sayi portföy';
  }

  @override
  String pwdPortfoyVeri(int varlik, int tur) {
    return '$varlik varlığın tek listede · $tur türde';
  }

  @override
  String portfoyPay(String pay) {
    return 'Tümünde $pay';
  }

  @override
  String portfoyPayKar(String pay, String fark, String yuzde) {
    return 'Tümünde $pay · $fark ($yuzde)';
  }

  @override
  String ortakGorurBaslik(String ad) {
    return '$ad neyi görsün?';
  }

  @override
  String ortakGorurAciklama(String ad) {
    return '$ad seçtiklerini tek liste olarak görür, portföy adlarını görmez. Seçmediklerin onun telefonuna hiç gitmez.';
  }

  @override
  String get ortakGorurHepsi => 'Hepsi';

  @override
  String get ortakGorurYeniAciklama =>
      'Hepsi açıkken sonradan açacağın portföyler de görünür. Birini kapatırsan yeni portföyler sen açana kadar gizli kalır.';

  @override
  String ortakGorurHicbiri(String ad) {
    return 'Hiçbirini seçmezsen $ad varlıklarını göremez; ortaklık sürer.';
  }

  @override
  String get ortakGorurKaydedilemedi => 'Seçim kaydedilemedi';

  @override
  String get ortakGorurSatir => 'Görebildiği portföyler';

  @override
  String ortakGorurSayi(int n, int toplam) {
    return '$n / $toplam portföy';
  }

  @override
  String portfoyOrtakGoruyor(String ad) {
    return '$ad görüyor';
  }

  @override
  String portfoyOrtakGizli(String ad) {
    return '$ad görmüyor';
  }

  @override
  String get portfoyOrtakBolum => 'Ortağın ne görür';

  @override
  String get portfoyAktarBaslik => 'Ne kadarı aktarılsın?';

  @override
  String portfoyAktarAciklama(String varlik, String hedef, String miktar) {
    return '$varlik · $hedef portföyüne. Bu portföyde $miktar var.';
  }

  @override
  String get portfoyAktarTamami => 'Tamamı';

  @override
  String get portfoyAktarBirKismi => 'Bir kısmı';

  @override
  String get portfoyAktarMiktar => 'Aktarılacak miktar';

  @override
  String get portfoyAktarNot =>
      'Alımlar, satışlar ve temettüler aynı oranla bölünür. Ortalama maliyet ve getiri iki portföyde de aynı kalır, toplamın değişmez.';

  @override
  String portfoyAktarGecersiz(String miktar) {
    return '0 ile $miktar arasında bir miktar yaz.';
  }

  @override
  String get portfoyAktarDugme => 'Aktar';

  @override
  String get portfoyAktarTamaminiDugme => 'Tamamını aktar';

  @override
  String portfoyAktarMiktarDugme(String miktar) {
    return '$miktar aktar';
  }

  @override
  String get portfoyAktarPremium => 'Premium ile.';

  @override
  String portfoyAktarildi(String miktar, String hedef) {
    return '$miktar, $hedef portföyüne aktarıldı.';
  }

  @override
  String ortakGorurOnizleme(String ad) {
    return '$ad görecek';
  }

  @override
  String get ortakGorurHicbiriKisa => 'Hiçbiri';

  @override
  String compareRemoveSemantics(String name) {
    return '$name karşılaştırmasını kaldır';
  }

  @override
  String get chartPriceSemantics => 'Fiyat grafiği';

  @override
  String get chartPortfolioSemantics => 'Portföy değeri grafiği';

  @override
  String chartAssetSemantics(String name) {
    return '$name fiyat grafiği';
  }

  @override
  String chartComparisonSemantics(int count, int days) {
    return '$count seri, $days günlük yüzde karşılaştırması';
  }

  @override
  String chartSummaryUp(String yuzde) {
    return 'Görünen aralıkta yüzde $yuzde arttı';
  }

  @override
  String chartSummaryDown(String yuzde) {
    return 'Görünen aralıkta yüzde $yuzde azaldı';
  }

  @override
  String get chartSummaryFlat => 'Görünen aralıkta değişmedi';

  @override
  String chartSummaryRange(String enDusuk, String enYuksek) {
    return 'en düşük $enDusuk, en yüksek $enYuksek';
  }

  @override
  String chartSummarySeries(String seri, String ozet) {
    return '$seri: $ozet';
  }

  @override
  String cihazHesapAcikKalir(String ad) {
    return '$ad açık kalır. Yeni hesaba giriş yap ya da kayıt ol; sonra Profil\'den hesaplar arasında geçebilirsin.';
  }

  @override
  String get cihazHesaplari => 'Bu cihazdaki hesaplar';

  @override
  String get cihazHesapGeriDon => 'Geri dön';

  @override
  String get cihazHesapDevamEt => 'Devam et';

  @override
  String cihazHesapTekrarGiris(String eposta) {
    return 'Tekrar giriş gerekli · $eposta';
  }

  @override
  String get cihazHesapBaskaHesapla => 'ya da başka bir hesapla giriş yap';

  @override
  String get ozgCipSemantik => 'Kendi göstergelerin';

  @override
  String get ozgBaslik => 'Göstergelerim';

  @override
  String get ozgAciklama =>
      'TradingView\'deki Pine Script kodunu olduğu gibi yapıştır ya da kendin yaz. Grafikte seçili aralığın çubuklarında çalışır.';

  @override
  String get ozgBos => 'Henüz gösterge yazmadın. Bir şablonla başlayabilirsin.';

  @override
  String get ozgYeni => 'Yeni gösterge';

  @override
  String get ozgSablondan => 'Şablondan başla';

  @override
  String get ozgFiyatUstunde => 'Fiyatın üstünde';

  @override
  String get ozgAyriPanel => 'Ayrı panel';

  @override
  String get ozgHatali => 'Hatalı, düzenle';

  @override
  String get ozgEditorYeni => 'Gösterge yaz';

  @override
  String get ozgEditorDuzenle => 'Göstergeyi düzenle';

  @override
  String get ozgAdEtiket => 'Adı';

  @override
  String get ozgAdIpucu => 'Ör. Hızlı EMA kesişimi';

  @override
  String get ozgKodEtiket => 'Pine Script kodu';

  @override
  String ozgGecerli(int sayi, String yer) {
    return 'Geçerli · $sayi çizgi · $yer';
  }

  @override
  String ozgHataSatir(int satir, String mesaj) {
    return 'Satır $satir: $mesaj';
  }

  @override
  String get ozgEksikVeri =>
      'Bu grafikte henüz yüksek, düşük ve hacim verisi yok. Bunları kullanan çizgiler boş kalır.';

  @override
  String ozgOnizleme(String varlik, int sayi) {
    return 'Önizleme · $varlik · son $sayi çubuk';
  }

  @override
  String get ozgOnizlemeYok =>
      'Bu aralıkta önizleme için yeterli çubuk yok. Grafikte daha uzun bir aralık seç.';

  @override
  String get ozgKilitliAciklama =>
      'Yaz, şablonları dene, kendi grafiğinde önizle. Kaydedip grafikte tutmak Premium.';

  @override
  String get ozgFonksiyonlar => 'Fonksiyonlar';

  @override
  String get ozgGuvenlik =>
      'Kod yalnız telefonunda, kapalı bir yorumlayıcıda çalışır. İnternete, dosyalara ya da hesabına erişemez.';

  @override
  String get ozgSil => 'Göstergeyi sil';

  @override
  String get ozgSilBaslik => 'Gösterge silinsin mi?';

  @override
  String ozgSilMesaj(String ad) {
    return '$ad kalıcı olarak silinir.';
  }

  @override
  String get ozgVazgecBaslik => 'Değişiklikler kaydedilmedi';

  @override
  String get ozgVazgecMesaj => 'Çıkarsan yazdıkların kaybolur.';

  @override
  String get ozgVazgecOnay => 'Çık';

  @override
  String get ozgVazgecIptal => 'Düzenlemeye dön';

  @override
  String ozgSinir(int sayi) {
    return 'En fazla $sayi gösterge kaydedebilirsin.';
  }

  @override
  String get ozgAdGerekli => 'Bir ad yaz (en fazla 40 karakter).';

  @override
  String ozgGrafikteGoster(String ad) {
    return '$ad, grafikte göster';
  }

  @override
  String ozgPanelSemantik(String ad) {
    return '$ad göstergesi, ayrı panel';
  }

  @override
  String get ozgNotCizimNesnesi =>
      'label, line, box ve table çizimleri gösterilmez; kodun geri kalanı çalışır.';

  @override
  String get ozgNotBoyama => 'bgcolor ve barcolor boyamaları gösterilmez.';

  @override
  String get ozgNotStrateji =>
      'Strateji emirleri (strategy.entry …) yürütülmez; yalnız çizimler gösterilir.';

  @override
  String ozgNotFazlaCizgi(int sayi) {
    return 'İlk $sayi çizgi gösterilir.';
  }

  @override
  String get ozgNotPaneldeIsaret =>
      'Ayrı paneldeki işaretler (plotshape) gösterilmez.';

  @override
  String ozgNotOzet(int sayi) {
    return '$sayi öğe gösterilmez · Ayrıntı';
  }

  @override
  String get ozgCizilemedi => 'Bu grafikte çizilemedi';

  @override
  String get ozgCizilemediHacim => 'Bu grafikte çizilemedi: hacim verisi yok';

  @override
  String get ozgCizilemediOhlc =>
      'Bu grafikte çizilemedi: yüksek ve düşük verisi yok';

  @override
  String get ozgCizilemediAgir =>
      'Bu grafikte çizilemedi: hesap çok ağır, aralığı kısalt';

  @override
  String get ozgKaydetKilitli => 'Kaydet ve grafikte tut';

  @override
  String get varlikGuncelleBaslik => 'Varlığı güncelle';

  @override
  String get varlikGuncelleIpucu => 'Varlığı güncelle';

  @override
  String get varlikGuncelleUyariBaslik => 'Tek kayıt olarak yeniden yazılır';

  @override
  String varlikGuncelleUyariGovde(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n hareketi silinir, yerine tek kayıt kalır. Varlığı silip yeniden eklemekle aynıdır.',
      one:
          '1 hareketi silinir, yerine tek kayıt kalır. Varlığı silip yeniden eklemekle aynıdır.',
    );
    return '$_temp0';
  }

  @override
  String varlikGuncelleOnayBaslik(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hareket silinsin mi?',
      one: 'Kayıt yeniden yazılsın mı?',
    );
    return '$_temp0';
  }

  @override
  String get varlikGuncelleOnayGovde => 'Bu işlem geri alınamaz.';

  @override
  String get sgnPremiumGostergeSatiri =>
      'EMA, Stokastik, Trend Gücü, Williams %R, CCI ve saatlik bildirim Premium\'da';

  @override
  String get sgnAyarAciklamaUcretsiz =>
      'Her varlık türü için hangi göstergelerin sinyal üretmesini istediğini seç. RSI, MACD ve Bollinger ücretsiz; bildirimi günde 1 kez gelir.';

  @override
  String get sgnOrnekBildirim => 'Örnek bildirimi gönder';

  @override
  String get sgnIzinKapaliAyarlar => 'Bildirim izni kapalı · Ayarlar\'da aç';

  @override
  String get sgnIzinSorulmadi => 'Bildirim izni kapalı · İzin ver';

  @override
  String sgnParametreAciklama(String tur) {
    return '$tur için. Değiştirdiğin değer ekranda ve bildirimlerde kullanılır.';
  }

  @override
  String get sgnParametreSiraHatasi =>
      'Kısa/hızlı değer, uzun/yavaş değerden küçük olmalı.';

  @override
  String get sgnParametreVarsayilan => 'Varsayılana dön';

  @override
  String sgnParametreVarsayilanDeger(int deger) {
    return 'Varsayılan $deger';
  }

  @override
  String get sgnParametreAzalt => 'Azalt';

  @override
  String get sgnParametreArtir => 'Artır';

  @override
  String get sgnParametreKilitli => 'Periyot ayarı Premium\'da';

  @override
  String sgnParametreAyarla(String ad) {
    return '$ad ayarları';
  }

  @override
  String get pwdOzelEtiket => 'Kendi göstergen';

  @override
  String get pwdOzelBaslik =>
      'Pine Script ile kendi göstergeni yaz, her varlıkta seçtiğin mum aralığında çalıştır.';

  @override
  String get pwdOzelPremium => '20 gösterge, her aralıkta';

  @override
  String alarmLimitReached(int n) {
    return 'En fazla $n aktif alarm kurabilirsin. Yeni kurmak için birini kapat.';
  }

  @override
  String alarmLimitFree(int n) {
    return 'Ücretsiz planda en fazla $n aktif alarm kurabilirsin. Yeni kurmak için birini kapat.';
  }

  @override
  String partnerLimitFree(int n) {
    return 'Ücretsiz planda en fazla $n ortak ekleyebilirsin. Yeni ortak için mevcut ortaklığını bitirebilirsin.';
  }

  @override
  String get watchlistLimitPremiumIpucu => 'Premium\'u açar';

  @override
  String varlikKotasiKalan(int kalan, int sinir) {
    return 'Ücretsiz planda $kalan yeni varlık hakkın kaldı ($sinir varlık).';
  }

  @override
  String get varlikKotasiPremiumuGor => 'Premium\'u gör';

  @override
  String varlikKotasiDolu(int sinir) {
    return 'Ücretsiz plandaki $sinir varlık doldu. Var olan varlığına alım ekleyebilirsin; yeni varlık Premium\'da.';
  }

  @override
  String get sgnSlotNotu =>
      'Ücretsiz sürümde RSI, MACD ve Bollinger sinyalleri her tür için günde 1 kez bildirilir. Premium\'da sekiz göstergenin tamamı, seçtiğin sıklıkta gelir.';

  @override
  String sgnSlotKilitli(String secenek) {
    return '$secenek, Premium';
  }

  @override
  String get chartIntervalM5 => '5 dk';

  @override
  String get chartIntervalM15 => '15 dk';

  @override
  String get chartIntervalM5Long => '5 dakikalık';

  @override
  String get chartIntervalM15Long => '15 dakikalık';

  @override
  String cmpKatmanHedefi(String ad) {
    return 'Mum ve ortalamalar: $ad. Başka seriye dokunarak değiştir.';
  }

  @override
  String get pwdOzelUcretsiz => 'mum, 1 dk ile 1 ay arası aralık, EMA';

  @override
  String get chartIntervalM30 => '30 dk';

  @override
  String get chartIntervalM30Long => '30 dakikalık';

  @override
  String get feedbackTypeComplaint => 'Şikayet';

  @override
  String get feedbackTypeSuggestion => 'Tavsiye';

  @override
  String get feedbackTypeOther => 'Diğer';

  @override
  String get searchTabAssets => 'Varlıklar';

  @override
  String get xrTuttuklarin => 'Tuttukların';

  @override
  String xrTurSayisi(int n) {
    return '$n tür';
  }

  @override
  String get xrIcAcilinca => 'Fonların içi açılınca';

  @override
  String xrSinifSayisi(int n) {
    return '$n sınıf';
  }

  @override
  String xrIcgoru(String ad, String gorunen, String gercek) {
    return '$ad payın $gorunen görünüyor, fonlarınla birlikte $gercek.';
  }

  @override
  String get xrIcgoruHisse => 'Hisse';

  @override
  String get xrIcgoruAltin => 'Altın';

  @override
  String get xrIcgoruDoviz => 'Döviz';

  @override
  String get xrIcgoruFaiz => 'Faiz getiren';

  @override
  String get xrKaynakBaslik => 'Bu paranın nereden geldiği';

  @override
  String get xrKaynakNot =>
      'Fon payları TEFAS dağılımından. Toplam, yukarıdaki tutarın aynısı.';

  @override
  String xrSinifEtiket(String ad, String pay, String tutar) {
    return '$ad, $pay, $tutar. Kaynakları göster.';
  }

  @override
  String xrKilitKisisel(int n, String pay, String ek) {
    return '$n fonun var, portföyünün $pay\'$ek. İçlerinde ne olduğu Premium\'da.';
  }

  @override
  String xrRaporAltKilitli(int n, String pay, String ek) {
    return '$n fonun · portföyünün $pay\'$ek';
  }

  @override
  String xrTlDisi(String fonlarla, String fonsuz) {
    return 'TL dışı payın $fonlarla · fonların olmadan $fonsuz';
  }

  @override
  String xrTlDisiTek(String pay) {
    return 'TL dışı payın $pay';
  }

  @override
  String xrKaynakAcEtiket(String ad, String tutar) {
    return '$ad, $tutar. Varlık sayfasını aç.';
  }

  @override
  String get xrFonsuzNot =>
      'Fonun olmadığı için gerçek dağılımın tuttuklarınla aynı. Fon eklersen içi burada açılır.';

  @override
  String get xrRaporAltFonsuz => 'Varlık sınıflarına göre dağılımın';

  @override
  String get pyzBaslik => 'Yapay zekâ yorumu';

  @override
  String get pyzGecenHafta => 'Geçen hafta';

  @override
  String get pyzGecenAy => 'Geçen ay';

  @override
  String get pyzTamaminiOku => 'Tamamını oku';

  @override
  String get pyzNotPortfoy => 'Portföy yorumu';

  @override
  String get pyzNotVarlik => 'Varlık yorumu';

  @override
  String get pyzNotDegerlendirme => 'Değerlendirme';

  @override
  String get pyzPdfPaylas => 'PDF olarak paylaş';

  @override
  String get pyzNotAlt => 'AI ile yazıldı · Yatırım tavsiyesi değildir';

  @override
  String pyzAciklama(String donem) {
    return '$donem portföyünde ne olduğunu, kendi verinle birkaç maddede anlatır.';
  }

  @override
  String get pyzYorumla => 'Bu dönemi yorumla';

  @override
  String get pyzYeniden => 'Yeniden yorumla';

  @override
  String get pyzEskidi =>
      'Bu dönemin portföyü yorum yazıldıktan sonra değişti.';

  @override
  String get pyzVeriYok => 'Bu dönem için yorum yazacak kadar veri yok.';

  @override
  String pyzMeta(String yazildi, String siradaki) {
    return '$yazildi tarihinde yazıldı · sıradaki yorum $siradaki';
  }

  @override
  String get pyzUyari =>
      'Yatırım tavsiyesi değildir. Bu yorum yapay zekâ tarafından, yalnız geçmiş verine bakılarak otomatik yazılır. Sayılar uygulamanın hesabından gelir; yine de hata olabilir.';

  @override
  String get pyzRizaBaslik => 'Yapay zekâ yorumunu aç';

  @override
  String get pyzRizaMetin =>
      'Yorum için portföyünün ve varlıklarının yüzdeleri (varlık payları, getiriler, düşüşler, oynaklık, enflasyon ve piyasa kıyasları) sunucumuz üzerinden Anthropic\'e (ABD) gönderilir. Tutar, adet, adın ve e-postan gönderilmez. İstediğin zaman bu karttan kapatabilirsin; kapatınca yazılmış yorumlar silinir.';

  @override
  String get pyzRizaUyari =>
      'Yorum geçmişi anlatır; al, sat ya da tut önerisi içermez.';

  @override
  String get pyzKatiliyorum => 'Katılıyorum';

  @override
  String get pyzSimdiDegil => 'Şimdi değil';

  @override
  String get pyzKapat => 'Yapay zekâ yorumunu kapat';

  @override
  String get pyzKapatOnay =>
      'Yazılmış yorumların silinir ve portföy yüzdelerin artık gönderilmez.';

  @override
  String get pyzHataKota =>
      'Günlük yorum hakkın doldu, birkaç saat sonra yeniden dene.';

  @override
  String pyzHataKotaSaat(String saat) {
    return 'Günlük yorum hakkın doldu, $saat itibarıyla yeniden deneyebilirsin.';
  }

  @override
  String get pyzHataKotaAy =>
      'Bu ayki yorum hakkın doldu, gelecek ay yeniden dene.';

  @override
  String pyzHataTavan(String tarih) {
    return 'Yorumlar bu ay için geçici olarak durdu, $tarih itibarıyla yeniden açılır.';
  }

  @override
  String get pyzHataRed =>
      'Yorum şu an hazırlanamadı. Biraz sonra yeniden dene.';

  @override
  String get pyzHataKapali => 'Yapay zekâ yorumu şu an kullanılamıyor.';

  @override
  String get pyzHataGenel =>
      'Yorum alınamadı. Bağlantını kontrol edip yeniden dene.';

  @override
  String get pyzKilit => 'Portföyünü yapay zekâyla yorumlamak Premium\'da.';

  @override
  String pyzKilitVarlik(String varlik) {
    return '$varlik için bu dönemin yorumu Premium\'da.';
  }

  @override
  String pyzKilitOzet(String donem, String yuzde, String yon) {
    String _temp0 = intl.Intl.selectLogic(
      donem,
      {
        'hafta': 'Geçen hafta',
        'other': 'Geçen ay',
      },
    );
    String _temp1 = intl.Intl.selectLogic(
      yon,
      {
        'artti': 'arttı',
        'other': 'azaldı',
      },
    );
    return '$_temp0 portföyün $yuzde $_temp1 · nedenini yapay zekâ Premium\'da anlatır.';
  }

  @override
  String pyzKilitOzetEtkili(
      String donem, String yuzde, String yon, String varlik) {
    String _temp0 = intl.Intl.selectLogic(
      donem,
      {
        'hafta': 'Geçen hafta',
        'other': 'Geçen ay',
      },
    );
    String _temp1 = intl.Intl.selectLogic(
      yon,
      {
        'artti': 'arttı',
        'other': 'azaldı',
      },
    );
    return '$_temp0 portföyün $yuzde $_temp1, en çok $varlik etkiledi · nedenini yapay zekâ Premium\'da anlatır.';
  }

  @override
  String get pyzDonemSecici => 'Yorum dönemi';

  @override
  String pyzSecili(String donem) {
    return 'Seçili ($donem)';
  }

  @override
  String pyzSeciliAciklama(String aralik) {
    return 'Seçili dönemde ($aralik) portföyünde ne olduğunu; enflasyon, dolar, altın ve BIST 100 ile kıyaslayarak bir ekonomist gözüyle anlatır.';
  }

  @override
  String get seviyeDestek => 'Destek';

  @override
  String get seviyeDirenc => 'Direnç';

  @override
  String get seviyeIcinde => 'Fiyatın bulunduğu bölge';

  @override
  String seviyeTemas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'dönemde $n kez dönülmüş',
    );
    return '$_temp0';
  }

  @override
  String seviyeSatiri(String ad, String aralik, int n) {
    return '$ad: $aralik, dönemde $n kez dönülmüş';
  }

  @override
  String pyzVarlikAciklama(String aralik) {
    return 'Seçili dönemde ($aralik) bu varlıkta ne olduğunu; portföyündeki yeri, enflasyon, dolar, altın ve BIST 100 ile kıyaslayarak anlatır.';
  }

  @override
  String get pyzGunIci =>
      'Gün içi dönem yorumlanmaz. Yukarıdaki seçiciden 1H ya da daha uzun bir dönem seç.';

  @override
  String get pyzYilBasiErken =>
      'Yılın ilk haftasında yıl başı yorumu yazılmaz. Geçen yılı okumak için yukarıdan 1Y\'yi seç.';

  @override
  String pyzSeciliMeta(String saat) {
    return 'Bugün saat $saat itibarıyla yazıldı · yarın yeni pencereyle yeniden yazılabilir';
  }

  @override
  String get pyzVarlikEskidi =>
      'Bu varlıktaki miktarın yorum yazıldıktan sonra değişti.';

  @override
  String get pwdZirveEtiket => 'Zirve';

  @override
  String get pwdZirveBaslik =>
      'Zirvedeki portföyler neye yatırıyor, varlık varlık gör.';

  @override
  String get prmZirveUcretsiz => 'Kendi sıran';

  @override
  String get prmZirvePremium => '1. portföyün dağılımı + örtüşme';

  @override
  String vkSeritSayi(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count varlıkta bilgi eksik',
      one: '1 varlıkta bilgi eksik',
    );
    return '$_temp0';
  }

  @override
  String get vkSeritAlt => 'Dokun, sırayla tamamlayalım';

  @override
  String get vkSeritKapat => 'Bilgi eksik satırını kapat';

  @override
  String get vkAlisFiyatiEksik => 'Alış fiyatı eksik';

  @override
  String vkFiyatGunOnce(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fiyat $count gün önce girildi',
      one: 'Fiyat 1 gün önce girildi',
    );
    return '$_temp0';
  }

  @override
  String vkFiyatAyOnce(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fiyat $count ay önce girildi',
      one: 'Fiyat 1 ay önce girildi',
    );
    return '$_temp0';
  }

  @override
  String get vkFiyatYildanEski => 'Fiyat 1 yıldan eski';

  @override
  String fundPriceDate(String tarih) {
    return 'Fiyat $tarih';
  }

  @override
  String get fundPriceYesterday => 'Dünkü fiyat';

  @override
  String fundPriceOfDay(String gun) {
    return '$gun fiyatı';
  }

  @override
  String get fonFiyatYarinKesinlesir => 'Fiyat yarın kesinleşir';

  @override
  String fonAlimOneri(String adet) {
    return 'Yeni fiyatla adet $adet olur';
  }

  @override
  String fonAlimOneriSemantik(String adet) {
    return 'Yeni fiyatla adet $adet olur. Güncellemek için dokun.';
  }

  @override
  String get fonAlimYokSay => 'Yok say';

  @override
  String vkFiyatBaslik(String name) {
    return '$name güncel fiyatı';
  }

  @override
  String vkFiyatAciklama(String date) {
    return 'Bu varlığın fiyatını sen giriyorsun; toplamın bu sayıyla hesaplanır. Son girdiğin fiyat $date tarihli.';
  }

  @override
  String get vkHepsiTamam => 'Bilgiler tamam, toplamın güncel.';

  @override
  String vkFiyatGelmiyor(int gun) {
    return 'Fiyatı $gun gündür gelmiyor';
  }

  @override
  String vkFiyatGelmiyorBaslik(String name) {
    return '$name fiyatı gelmiyor';
  }

  @override
  String get vkFiyatGelmiyorAciklama =>
      'Fon kapanmış ya da başka fonla birleşmiş olabilir. Elle fiyat girebilir ya da satış kaydedebilirsin.';

  @override
  String get onerAlarmBaslik => 'Fiyat alarmı kur';

  @override
  String get onerAlarmAlt =>
      'Bir varlığın belirlediğin fiyata gelince haber verelim';

  @override
  String get onerTakipBaslik => 'Almadan önce takibe al';

  @override
  String get onerTakipAlt =>
      'Merak ettiğin hisse ve fonları portföye eklemeden izle';

  @override
  String get onerOrtakBaslik => 'Ortak ekle, birlikte izleyin';

  @override
  String get onerOrtakAlt =>
      'Eşinin ya da ailenin portföyünü seninkiyle tek ekranda gör';

  @override
  String get onerZirveBaslik => 'Zirvedeki portföylerde ne var?';

  @override
  String get onerZirveAlt =>
      'En iyi getiren portföylerin varlık dağılımına göz at';

  @override
  String get onerKapat => 'Bu öneriyi gizle';

  @override
  String get sigBugun => 'Bugün';

  @override
  String get sigYarin => 'Yarın';

  @override
  String sigTcmb(String gun) {
    return '$gun: TCMB faiz kararı';
  }

  @override
  String sigFomc(String gun) {
    return '$gun: Fed faiz kararı';
  }

  @override
  String sigTemettu(String gun, String kod) {
    return '$gun: $kod temettü günü';
  }

  @override
  String get sigTcmbAlt => 'Para Politikası Kurulu, karar 14:00\'te';

  @override
  String get sigFomcAlt => 'ABD Merkez Bankası, karar Türkiye saatiyle akşam';

  @override
  String get sigTemettuAlt =>
      'Geçen yıl bu gün dağıttı; bu yılın günü farklı olabilir';

  @override
  String get sigSayfaBaslik => 'Yaklaşan günler';

  @override
  String sigSayfaNot(int gun) {
    return 'Önümüzdeki $gun gün. Faiz kararı günleri resmî takvimlerden, temettü günleri geçen yılın hak günlerinden. Sonuç tahmini yapılmaz.';
  }

  @override
  String get sigKapat => 'Bu günü gizle';

  @override
  String get sigBos => 'Önümüzdeki iki haftada gösterilecek gün kalmadı.';

  @override
  String get ziBaslikUpper => 'Fonların içinde ne var';

  @override
  String ziOzetHisse(String gorunen, String gercek) {
    return 'Hisse payı listede $gorunen, fonların içindekilerle birlikte $gercek.';
  }

  @override
  String get ziDogrudan => 'Kendi aldığı';

  @override
  String get ziBilinmeyen => 'İçi bilinmeyen fonlar';

  @override
  String get ziBilinmeyenAlt =>
      'Bu fonlar içeriğini yayımlamıyor ya da payı %1\'in altında';

  @override
  String ziKaynak(String tarih) {
    return 'Fonların içi TEFAS\'ın günlük raporundan, $tarih. Fonun tek tek hangi hisseleri aldığı değil, ne tür varlıklara yatırım yaptığı gösterilir.';
  }

  @override
  String get ziKilitBaslik => 'Fonların içi';

  @override
  String get ziKilitGovde =>
      'Zirvedeki portföyün fonları ve BES\'i açılınca parası gerçekte nerede duruyor: hisse, tahvil, altın, döviz, kripto… TEFAS\'ın günlük dağılımından.';

  @override
  String get ziKilitSatir => 'Fonların içi Premium\'da';

  @override
  String ziSatirEtiket(String ad, String pay, String kaynaklar) {
    return '$ad $pay. $kaynaklar';
  }

  @override
  String get ziAciklama =>
      'Fonlar ve BES kendi içinde neye yatırım yapıyorsa o paya eklendi. Satırın altında payın nereden geldiği yazar.';

  @override
  String get ziGrupBistHisse => 'Türkiye hisseleri';

  @override
  String get ziGrupYabanciHisse => 'Yurt dışı hisseleri';

  @override
  String get ziGrupTahvil => 'Tahvil ve bono (TL)';

  @override
  String get ziGrupDovizTahvil => 'Döviz cinsi tahvil';

  @override
  String get ziGrupNakit => 'Mevduat ve nakit';

  @override
  String get ziGrupAltin => 'Altın ve gümüş';

  @override
  String get ziGrupFon => 'Başka fonlar';

  @override
  String get ziGrupGayrimenkul => 'Gayrimenkul';

  @override
  String get ziGrupDiger => 'Diğer';

  @override
  String get ziGrupDoviz => 'Döviz';

  @override
  String get ziGrupKripto => 'Kripto';

  @override
  String get ziGrupEmtia => 'Emtia';

  @override
  String get biKapaliBaslik => 'Bildirimler kapalı';

  @override
  String get biKapaliAlt => 'Alarm ya da sinyal çalınca sana haber veremeyiz.';

  @override
  String get biAyarlariAc => 'Ayarları aç';

  @override
  String get biAyarlariAcSemantics =>
      'Telefon ayarlarında Sandık bildirimlerini aç';

  @override
  String get pwnBaslik => 'Premium\'u şimdilik neden almadın?';

  @override
  String get pwnAlt => 'Tek dokunuş yeter, kararını değiştirmez.';

  @override
  String get pwnFiyat => 'Fiyat yüksek geldi';

  @override
  String get pwnGerekYok => 'Şimdilik gerek duymuyorum';

  @override
  String get pwnSonra => 'Sonra bakacağım';

  @override
  String get hsnSoru => 'İstersen neden ayrıldığını söyle';

  @override
  String get hsnKullanmiyorum => 'Artık kullanmıyorum';

  @override
  String get hsnEksikOzellik => 'Aradığım özellik yok';

  @override
  String get hsnFiyatSorunu => 'Fiyatlar yanlış ya da geç';

  @override
  String get hsnBaskaUygulama => 'Başka uygulamaya geçtim';

  @override
  String get tegKapat => 'Tam ekrandan çık';

  @override
  String get tegAracImlec => 'İmleç';

  @override
  String get tegAracTrend => 'Trend çizgisi';

  @override
  String get tegAracIsin => 'Işın';

  @override
  String get tegAracYatay => 'Yatay çizgi';

  @override
  String get tegAracYatayIsin => 'Yatay ışın';

  @override
  String get tegAracKutu => 'Dikdörtgen';

  @override
  String get tegMiknatis =>
      'Mıknatıs: çizimi mumun açılış, yüksek, düşük ya da kapanışına yapıştır';

  @override
  String get tegMiknatisAcik => 'Mıknatıs açık';

  @override
  String get tegMiknatisKapali => 'Mıknatıs kapalı';

  @override
  String get tegGeriAl => 'Geri al';

  @override
  String get tegHepsiniSil => 'Bu grafikteki tüm çizimleri sil';

  @override
  String get tegCizimiSil => 'Çizimi sil';

  @override
  String get tegIpucuTek => 'Grafiğe dokun';

  @override
  String get tegIpucuIki => 'İki noktaya dokun ya da sürükle';

  @override
  String get tegIpucuIkinci => 'İkinci noktaya dokun';

  @override
  String get tegCizildi => 'Çizildi. Seçip taşıyabilir ya da silebilirsin';

  @override
  String get tegSilindi => 'Çizim silindi';

  @override
  String get tegHepsiSilindi =>
      'Çizimler silindi. Geri al ile geri getirebilirsin';

  @override
  String get tegGeriYok => 'Geri alınacak bir şey yok';

  @override
  String get tegSilinecekYok => 'Silinecek çizim yok';

  @override
  String get tegGorunumSifir => 'Görünüm sıfırlandı';

  @override
  String get tegYuklenemedi => 'Mumlar yüklenemedi. Tekrar denemek için dokun.';

  @override
  String get tegMumaGec => 'Mum grafiğe geç';

  @override
  String get tegCizgiyeGec => 'Çizgi grafiğe geç';

  @override
  String tegGrafikSemantik(String ad, String aralik, String fiyat, int sayi) {
    return '$ad, $aralik grafik. Son $fiyat. $sayi çizim.';
  }

  @override
  String get periodNotEnoughData => 'Bu dönem için yeterli veri yok';

  @override
  String periodCoverage(String sure) {
    return 'son $sure (veri bu kadar)';
  }

  @override
  String durationDaysN(int n) {
    return '$n gün';
  }

  @override
  String durationMonthsN(int n) {
    return '$n ay';
  }

  @override
  String get softUpdateTitle => 'Yeni sürüm hazır';

  @override
  String get softUpdateBody =>
      'Son düzeltmeler ve yenilikler için mağazadan güncelle.';

  @override
  String get softUpdateDismiss => 'Şimdilik kapat';

  @override
  String get alertCostBreakEven => 'Maliyetim';

  @override
  String alertCostPct(String pct) {
    return 'Maliyet $pct';
  }

  @override
  String get alertCostBreakEvenSemantics => 'Hedefi maliyetine ayarla';

  @override
  String alertCostPctSemantics(String sign, int pct) {
    return 'Hedef maliyetin $sign yüzde $pct';
  }

  @override
  String alertYil52Zirve(String fiyat) {
    return '52 hafta zirvesi $fiyat';
  }

  @override
  String alertYil52Dip(String fiyat) {
    return '52 hafta dibi $fiyat';
  }

  @override
  String alertYil52ZirveSemantics(String fiyat) {
    return 'Hedefi 52 hafta zirvesine ayarla: $fiyat';
  }

  @override
  String alertYil52DipSemantics(String fiyat) {
    return 'Hedefi 52 hafta dibine ayarla: $fiyat';
  }

  @override
  String get alarmModFiyat => 'Fiyat';

  @override
  String get alarmModYuzde => 'Günlük yüzde';

  @override
  String get alarmYuzdeEsikBaslik => 'Bugün ne kadar oynarsa?';

  @override
  String alarmYuzdeEsikSemantik(int n) {
    return 'Günlük yüzde $n eşiği';
  }

  @override
  String get alarmYuzdeYonBaslik => 'Hangi yöne?';

  @override
  String get alarmYonDusus => 'Düşerse';

  @override
  String get alarmYonYukselis => 'Yükselirse';

  @override
  String get alarmYonIkisi => 'İkisi de';

  @override
  String alarmYuzdeOzetDusus(String name, int pct) {
    return '$name bugün %$pct düşerse haber vereceğiz.';
  }

  @override
  String alarmYuzdeOzetYukselis(String name, int pct) {
    return '$name bugün %$pct yükselirse haber vereceğiz.';
  }

  @override
  String alarmYuzdeOzetIkisi(String name, int pct) {
    return '$name bugün %$pct düşer ya da yükselirse haber vereceğiz.';
  }

  @override
  String get alarmYuzdeGundeBir =>
      'Günde en çok bir kez çalar; ertesi gün kendiliğinden yeniden kurulur.';

  @override
  String yuzdeAlarmEtiketDusus(String pct) {
    return 'Günlük %$pct düşüş';
  }

  @override
  String yuzdeAlarmEtiketYukselis(String pct) {
    return 'Günlük %$pct yükseliş';
  }

  @override
  String yuzdeAlarmEtiketIkisi(String pct) {
    return 'Günlük %$pct hareket';
  }

  @override
  String yuzdeAlarmKuruldu(String name, String etiket) {
    return '$name için alarm kuruldu: $etiket';
  }

  @override
  String yuzdeAlarmSilSoru(String etiket) {
    return '$etiket alarmı silinsin mi? Her gün yeniden kurulmayı bırakır.';
  }

  @override
  String yuzdeCipBugunCaldi(String etiket) {
    return '$etiket · bugün çaldı';
  }

  @override
  String yuzdeAlarmHerGun(String etiket) {
    return '$etiket · her gün';
  }

  @override
  String yuzdeAlarmBugunCaldi(String pct) {
    return 'Bugün çaldı · $pct · yarın yeniden kurulur';
  }

  @override
  String get notifTypeAlarm => 'Alarm';

  @override
  String get ortakPortfoySatirAlt =>
      'Bir yakınınla portföyünü tek ekranda birleştir';

  @override
  String get ortakPortfoyKartBaslik => 'Ortak portföy';

  @override
  String get notifOpenAction => 'Aç';

  @override
  String get notifExpandHint => 'Tamamını göster';

  @override
  String get notifCollapseHint => 'Daralt';

  @override
  String alarmTileBody(String price, String target) {
    return '$price · hedef $target';
  }

  @override
  String get alarmTileOneShot =>
      'Tek seferlik alarmdı, kapatıldı. Yeniden kurmak için varlığı aç.';

  @override
  String get alarmModGosterge => 'Gösterge';

  @override
  String get alarmDuzenlemekIcinPremium => 'Düzenlemek için Premium';

  @override
  String get alarmPremiumGerekli => 'Premium gerekir';

  @override
  String get gostergeBbUst => 'Bollinger üst';

  @override
  String get gostergeBbAlt => 'Bollinger alt';

  @override
  String get gostergeBaslik => 'Hangi gösterge?';

  @override
  String get gostergeYonYukari => 'Yukarı keserse';

  @override
  String get gostergeYonAsagi => 'Aşağı keserse';

  @override
  String gostergeOzetYukari(String name, String gosterge) {
    return '$name fiyatı $gosterge çizgisini yukarı keserse haber vereceğiz.';
  }

  @override
  String gostergeOzetAsagi(String name, String gosterge) {
    return '$name fiyatı $gosterge çizgisini aşağı keserse haber vereceğiz.';
  }

  @override
  String gostergeOzetIkisi(String name, String gosterge) {
    return '$name fiyatı $gosterge çizgisini hangi yöne keserse haber vereceğiz.';
  }

  @override
  String get gostergeNot =>
      'Günlük kapanışlarla hesaplanır, bugün için canlı fiyat kullanılır (Bollinger 20 gün, 2σ). Tek seferliktir: çalınca kapanır.';

  @override
  String gostergeAlarmEtiketYukari(String gosterge) {
    return '$gosterge · yukarı keserse';
  }

  @override
  String gostergeAlarmEtiketAsagi(String gosterge) {
    return '$gosterge · aşağı keserse';
  }

  @override
  String gostergeAlarmEtiketIkisi(String gosterge) {
    return '$gosterge · keserse';
  }

  @override
  String gostergeAlarmKuruldu(String name, String etiket) {
    return '$name için alarm kuruldu: $etiket';
  }

  @override
  String get cizimAlarmEtiketUst => 'Çizgi alarmı · üstüne çıkınca';

  @override
  String get cizimAlarmEtiketAlt => 'Çizgi alarmı · altına inince';

  @override
  String get cizimAlarmEtiketIkisi => 'Çizgi alarmı · kesince';

  @override
  String get tegAlarmKur => 'Bu çizgiye alarm kur';

  @override
  String get tegAlarmKurPremium => 'Çizgi alarmı kur (Premium)';

  @override
  String get tegAlarmKaldir => 'Çizgi alarmını kaldır';

  @override
  String get tegAlarmKaldirildi => 'Çizgi alarmı kaldırıldı';

  @override
  String get tegAlarmKurulduUst =>
      'Alarm kuruldu: fiyat çizginin üstüne çıkınca haber vereceğiz';

  @override
  String get tegAlarmKurulduAlt =>
      'Alarm kuruldu: fiyat çizginin altına inince haber vereceğiz';

  @override
  String get tegAlarmKurulduIkisi =>
      'Alarm kuruldu: fiyat çizgiyi kesince haber vereceğiz';

  @override
  String get tegAlarmBitti =>
      'Bu çizgi geçmişte bitiyor. Alarm için bugünü geçen bir çizgi ya da ışın çiz';

  @override
  String get tegAlarmYonsuz => 'Bu ışın ileriye uzanmıyor; alarm kurulamadı';

  @override
  String get tegAlarmGecersiz =>
      'Çizgi sıfırın altına iniyor; alarm kurulamadı';

  @override
  String get tegAlarmSilindi => 'Çizim silindi, çizgi alarmı da kaldırıldı';

  @override
  String get tegAlarmGeriGeldi => 'Çizginin alarmı da geri geldi';

  @override
  String get tegAlarmEskiYerde =>
      'Çizgi taşındı; alarmı eski seviyede bekliyor. Taşımak için Premium';

  @override
  String get tegCizgiGeriAlEtiket => 'Çizgi alarmını geri al';

  @override
  String nActiveAlarmsAll(int n) {
    return '$n aktif alarm';
  }

  @override
  String seviyeAlarmOzetCipi(int n) {
    return '$n gösterge/çizgi alarmı';
  }

  @override
  String seviyeAlarmOzetCipiEtiket(int n) {
    return '$n gösterge ve çizgi alarmı. Alarmlarım\'da gör';
  }

  @override
  String cizimAlarmSeviyesi(String fiyat) {
    return 'Çizgi şu an $fiyat';
  }

  @override
  String cizimAlarmSeviyesiBitisli(String fiyat, String tarih) {
    return 'Çizgi şu an $fiyat · $tarih tarihine kadar';
  }

  @override
  String get bolumAcik => 'açık';

  @override
  String get bolumKapali => 'kapalı';

  @override
  String alarmCalanlar(int n) {
    return 'Çalanlar ($n)';
  }

  @override
  String get alarmCalanlariTemizle => 'Çalanları temizle';

  @override
  String alarmCalanlariTemizleSoru(int n) {
    return 'Çalmış $n alarm silinsin mi? Bekleyen alarmların yerinde kalır.';
  }

  @override
  String get cizgiAdiEtiket => 'Çizginin adı (isteğe bağlı)';

  @override
  String get cizgiAdiIpucu => 'ör. Destek 245, Kırılım';

  @override
  String get cizgiAdiAciklama =>
      'Bildirimde ve Alarmlarım\'da bu adla görünür.';

  @override
  String get cizgiAlarmiBaslik => 'Çizgi alarmı';

  @override
  String get cizgiAlarmiAdlandir => 'Adlandır';

  @override
  String get cizgiAlarmiAdlandirBaslik => 'Çizgi alarmının adı';

  @override
  String get cizgiyiGrafikteAc => 'Grafikte aç';

  @override
  String tegAdliAlarmKurulduUst(String ad) {
    return '«$ad» alarmı kuruldu: fiyat çizginin üstüne çıkınca haber vereceğiz';
  }

  @override
  String tegAdliAlarmKurulduAlt(String ad) {
    return '«$ad» alarmı kuruldu: fiyat çizginin altına inince haber vereceğiz';
  }

  @override
  String tegAdliAlarmKurulduIkisi(String ad) {
    return '«$ad» alarmı kuruldu: fiyat çizgiyi kesince haber vereceğiz';
  }

  @override
  String tekDokunusYuzdeOneri(String name) {
    return '$name eklendi. Bugün %2 oynarsa haber verelim mi?';
  }

  @override
  String get tekDokunusYuzdeKur => 'Kur';

  @override
  String tekDokunusYuzdeKuruldu(String name, String etiket) {
    return '$name: $etiket alarmı kuruldu. Alarmlarım\'dan değiştirebilirsin.';
  }

  @override
  String get alarmlarGuncellenemedi =>
      'Güncellenemedi; son bilinen durum gösteriliyor. Yenilemek için aşağı çek.';

  @override
  String get alarmHerGeciste => 'her geçişte';

  @override
  String get alarmTekrarAnahtar => 'Her geçişte haber ver';

  @override
  String get alarmTekrarAciklama => 'Günde en çok 3 kez.';

  @override
  String alarmFiyatOzetYukselis(String name, String price) {
    return '$name $price seviyesine çıkarsa haber vereceğiz.';
  }

  @override
  String alarmFiyatOzetDusus(String name, String price) {
    return '$name $price seviyesine inerse haber vereceğiz.';
  }

  @override
  String alarmMaliyetin(String price) {
    return 'Maliyetin $price';
  }

  @override
  String alarmSonCaldi(String zaman) {
    return 'Son çaldı: $zaman';
  }

  @override
  String get alarmTileTekrar =>
      'Her geçişte alarmı: açık kalır, fiyat geri dönüp yeniden geçerse yine haber verir.';

  @override
  String get todayShareTooltip => 'Bugünü paylaş';

  @override
  String get todayShareLabel => 'Portföyüm bugün';

  @override
  String todayShareText(String pct, String tarih) {
    return 'Portföyüm bugün $pct · $tarih';
  }

  @override
  String get notInvestmentAdvice => 'Yatırım tavsiyesi değildir.';

  @override
  String get tekrarAlBaslik => 'Tekrar al';

  @override
  String tekrarAlSemantik(String ad, String miktar) {
    return '$ad tekrar al, son alım $miktar';
  }

  @override
  String get baskaYoldanEkle => 'Başka yoldan ekle';

  @override
  String get yazarakEkleAlt => '\"10 gram altın 4500 lira\" yaz ya da söyle';

  @override
  String get ekstredenAktarAlt => 'Aracı kurum ekstresi: PDF, Excel ya da CSV';

  @override
  String get ekranGoruntusuAlt => 'Kurum uygulamandaki portföy ekranı';

  @override
  String varlikEklendiBirDaha(String ad) {
    return '$ad eklendi';
  }

  @override
  String get birTaneDahaEkle => 'Bir tane daha ekle';

  @override
  String get altinTumTurler => 'Tümü';

  @override
  String get altinTumTurlerSemantik => 'Tüm altın türleri';

  @override
  String get varlikEklendiGenel => 'Eklendi';

  @override
  String get veriBekleniyor => 'Veri bekleniyor';

  @override
  String intradayMissingShort(String names) {
    return '$names: son bilinen fiyatla gösteriliyor';
  }

  @override
  String get alarmSilindi => 'Alarm silindi';

  @override
  String get alarmiDuzenle => 'Alarmı düzenle';

  @override
  String get alarmiSil => 'Alarmı sil';

  @override
  String alarmKaldi(String pct) {
    return '$pct kaldı';
  }

  @override
  String alarmKaldiSemantik(String pct) {
    return 'Hedefe $pct kaldı';
  }

  @override
  String alarmKosulUst(String fiyat) {
    return 'Üstüne çıkınca · $fiyat';
  }

  @override
  String alarmKosulAlt(String fiyat) {
    return 'Altına inince · $fiyat';
  }

  @override
  String alarmCaldiCikti(String fiyat, String ek) {
    return '$fiyat\'$ek çıktı';
  }

  @override
  String alarmCaldiIndi(String fiyat, String ek) {
    return '$fiyat\'$ek indi';
  }

  @override
  String seviyeAlarmCaldiYukari(String gosterge) {
    return '$gosterge yukarı kesildi';
  }

  @override
  String seviyeAlarmCaldiAsagi(String gosterge) {
    return '$gosterge aşağı kesildi';
  }

  @override
  String seviyeAlarmCaldiIkisi(String gosterge) {
    return '$gosterge kesildi';
  }

  @override
  String get cizimAlarmCaldiUst => 'çizginin üstüne çıktı';

  @override
  String get cizimAlarmCaldiAlt => 'çizginin altına indi';

  @override
  String get cizimAlarmCaldiIkisi => 'çizgiyi kesti';

  @override
  String alarmSinyalSatiri(int n) {
    return 'Sinyal bildirimleri · $n varlık';
  }

  @override
  String alarmGrupSimdi(String fiyat) {
    return 'Şu an $fiyat';
  }

  @override
  String get alarmOneriBaslik => 'Hızlı başla';

  @override
  String get alarmOneriAciklama => 'Gün içinde %2 oynarsa haber verelim';

  @override
  String get kilometreTaslariUpper => 'Kilometre taşların';

  @override
  String get kilometreTaslariTumuEtiket => 'Tüm kilometre taşlarını göster';

  @override
  String get kilometreTasiSiradaki => 'Sıradaki';

  @override
  String kilometreTasiSiradakiEtiket(String baslik) {
    return 'Sıradaki kilometre taşı: $baslik';
  }

  @override
  String kilometreTasiKalan(String tutar) {
    return '$tutar kaldı';
  }

  @override
  String get kilometreTasiPaylasAlt => 'sandık ile birikimimi takip ediyorum';

  @override
  String get kilometreTasiPaylasNot =>
      'Kartta portföy tutarın yok; yalnız geçtiğin taş.';

  @override
  String get kilometreTasiPaylasBaslik => 'Kilometre taşını paylaş';

  @override
  String kilometreTasiPaylasMetni(String baslik, String link) {
    return '$baslik. sandık ile birikimimi takip ediyorum: $link';
  }

  @override
  String kilometreTasiSiradakiIlerlemeEtiket(
      String baslik, int yuzde, String kalan) {
    return 'Sıradaki kilometre taşı: $baslik, yüzde $yuzde, $kalan kaldı';
  }

  @override
  String kilometreTasiSiradakiYuzdeEtiket(String baslik, int yuzde) {
    return 'Sıradaki kilometre taşı: $baslik, yüzde $yuzde';
  }

  @override
  String get kilometreTaslariBaslik => 'Kilometre taşların';

  @override
  String get kilometreTaslariNot =>
      'Geçtiğin eşik kalıcıdır; piyasa düşse de taş yerinde kalır.';

  @override
  String kilometreKarZirvesiBaslik(String tutar) {
    return 'Toplam kârın en yüksek seviyesinde: $tutar';
  }

  @override
  String get kilometreKarZirvesiGovde =>
      'Kâr, portföy değerinden yatırdığın net tutar çıkarılarak bulunur.';

  @override
  String get kilometreKarZirvesiPaylas => 'Toplam kârım en yüksek seviyesinde';

  @override
  String get bosCanAciklama =>
      'Fiyat alarmı kurduğunda, hedefe gelince burada ve bildirimde haber veririz.';

  @override
  String goalPreview(String deger, String yuzde, String kalan) {
    return 'Şu an $deger · $yuzde tamam · $kalan kaldı';
  }

  @override
  String goalPreviewHidden(String yuzde) {
    return '$yuzde tamam';
  }

  @override
  String goalPreviewDone(String deger) {
    return 'Şu an $deger · bu hedefi zaten geçtin';
  }

  @override
  String get goalPreviewDoneHidden => 'Bu hedefi zaten geçtin';

  @override
  String get pricePreviewToday =>
      'Bugünkü piyasa fiyatı. Kayıtta bu fiyat kullanılacak';

  @override
  String fiyatBirimiyle(String fiyat, String birim) {
    return '$fiyat / $birim';
  }

  @override
  String get notInListAddBySymbol => 'Listede yok mu? Sembolle ekle';

  @override
  String get tlCurrencyLocked => 'Fon ve BIST hissesi TL ile kaydedilir';

  @override
  String get unitFundShare => 'pay';

  @override
  String get fonGunlukTekFiyatNotu =>
      'Fon fiyatı günde bir kez açıklanır; gün içi hareket gösterilmez.';

  @override
  String get allChangeFromPrice =>
      'Bu dönemde para yatırmadın ya da çekmedin; değişimin tamamı fiyattan.';

  @override
  String alarmCaldiBandiUst(String fiyat) {
    return 'Alarmın çaldı: $fiyat üstü';
  }

  @override
  String alarmCaldiBandiAlt(String fiyat) {
    return 'Alarmın çaldı: $fiyat altı';
  }

  @override
  String alarmSayaci(int sayi, int limit) {
    return 'Kurulu alarm: $sayi/$limit';
  }

  @override
  String get alarmSayaciSinirsiz => 'Sınırsız ›';

  @override
  String get todayPeriodNoData => 'Bu dönemin verisi yok';

  @override
  String todayPeriodSemantics(String name, int i, int n) {
    return 'Dönem: $name, $n seçenekten $i';
  }

  @override
  String get todayOpenInPerformance => 'Performans\'ta aç';

  @override
  String get todayGoalHideSuggestion => 'Hedef önerisini gizle';

  @override
  String get goalProfileRowTitle => 'Portföy hedefi';

  @override
  String get goalProfileRowSubtitle => 'Bir tutar seç, kalanı Ana sayfada gör';

  @override
  String get goalDateTitle => 'Ne zamana kadar?';

  @override
  String get goalDateNone => 'Tarihsiz';

  @override
  String get goalDateOneYear => '1 yıl';

  @override
  String get goalDateYearEnd => 'Yıl sonu';

  @override
  String get goalDatePick => 'Tarih seç';

  @override
  String get goalDateLocked => 'Hedefine tarih koy, Premium ile';

  @override
  String get goalDateLockedLabel => 'Kilitli';

  @override
  String get goalDateLockedSaved => 'Hedef günün kayıtlı · Premium\'la görünür';

  @override
  String goalDateLockedRemaining(String kalan) {
    return 'Kalan $kalan için ayda ne kadar gerektiğini gör';
  }

  @override
  String get goalDateLockedHidden => 'Hedefine ayda ne kadar gerektiğini gör';

  @override
  String get goalRemovedSnack => 'Hedef kaldırıldı';

  @override
  String goalDateMonthly(String tutar) {
    return 'Ayda yaklaşık $tutar eklersen yetişirsin (getiri hariç)';
  }

  @override
  String goalDateBy(String tarih, String ek) {
    return '$tarih\'$ek kadar';
  }

  @override
  String goalDatePassed(String tarih, String pct, String ek) {
    return '$tarih geçti · $pct\'$ek ulaştın · yeni gün seç';
  }

  @override
  String goalDatePassedShort(String tarih) {
    return '$tarih geçti · yeni gün seç';
  }

  @override
  String goalPaceOnTrack(String tutar) {
    return 'Son 3 ayda ayda $tutar ekledin · plandasın';
  }

  @override
  String goalPaceBehind(String tutar, String eksik) {
    return 'Son 3 ayda ayda $tutar ekledin · ayda $eksik daha gerek';
  }

  @override
  String goalPaceNone(String eksik) {
    return 'Son 3 ayda net ekleme olmadı · ayda $eksik gerek';
  }

  @override
  String get goalPaceOnTrackShort => 'plandasın';

  @override
  String goalPaceBehindShort(String eksik) {
    return 'ayda $eksik daha gerek';
  }

  @override
  String goalPaceNoneShort(String eksik) {
    return 'ayda $eksik gerek';
  }

  @override
  String get goalPaceOnTrackAlone => 'Plandasın';

  @override
  String goalPaceBehindAlone(String eksik) {
    return 'Ayda $eksik daha gerek';
  }

  @override
  String goalPaceNoneAlone(String eksik) {
    return 'Ayda $eksik gerek';
  }

  @override
  String get kiyasPaylasTooltip => 'Kıyası paylaş';

  @override
  String kiyasPaylasKartBaslik(String donem) {
    return '$donem kıyası';
  }

  @override
  String get kiyasPaylasAlt => 'sandık ile kıyasladım';

  @override
  String get kiyasPaylasNot => 'Kartta tutar yok; yalnız dönem yüzdeleri.';

  @override
  String kiyasPaylasMetni(String donem, String ozet, String link) {
    return '$donem kıyası: $ozet. sandık ile kıyasladım: $link';
  }

  @override
  String get takipPaylasTooltip => 'Takip listesini paylaş';

  @override
  String get takipPaylasKartBaslik => 'Takip listem';

  @override
  String get takipPaylasAlt => 'sandık ile takip ediyorum';

  @override
  String get takipPaylasNot =>
      'Kartta tutar ve adet yok; yalnız eklediğimden beri yüzdeler.';

  @override
  String takipPaylasMetni(String ozet, String link) {
    return 'Takip listem, eklediğimden beri: $ozet. sandık ile takip ediyorum: $link Yatırım tavsiyesi değildir.';
  }

  @override
  String get yardimVeDestek => 'Yardım ve destek';

  @override
  String kilometreTasiSiradakiSatir(String baslik) {
    return 'Sıradaki: $baslik';
  }

  @override
  String get kilometreTasiHepsiGecildi => 'Bütün portföy eşiklerini geçtin';

  @override
  String kilometreTasiSayac(int gecilen, int toplam) {
    return '$gecilen / $toplam';
  }

  @override
  String kilometreTasiSayacEtiket(int gecilen, int toplam) {
    return '$toplam portföy eşiğinden $gecilen tanesi geçildi';
  }

  @override
  String get premiumDurum => 'Premium';

  @override
  String premiumDurumDetay(String plan, String detay) {
    return '$plan, $detay';
  }

  @override
  String premiumDurumYenilenir(String tarih) {
    return '$tarih tarihinde yenilenir';
  }

  @override
  String premiumDurumDenemeIlkOdeme(String tarih) {
    return 'deneme, ilk ödeme $tarih';
  }

  @override
  String premiumDurumBiter(String tarih) {
    return '$tarih tarihinde biter';
  }

  @override
  String premiumDurumHediyeKalan(String tarih, int gun) {
    return '$tarih tarihinde biter, $gun gün kaldı';
  }

  @override
  String get premiumDurumGec => 'Premium\'a geç';

  @override
  String premiumDurumAyrintiEtiket(String durum) {
    return '$durum. Aboneliği yönetmek için dokun';
  }

  @override
  String premiumDurumGecSayac(String durum, String sayac) {
    return '$durum · $sayac';
  }

  @override
  String premiumSayacVarlik(int sayi, int sinir) {
    return '$sayi/$sinir varlık';
  }

  @override
  String premiumSayacTakip(int sayi, int sinir) {
    return '$sayi/$sinir takip';
  }

  @override
  String premiumSayacAlarm(int sayi, int sinir) {
    return '$sayi/$sinir alarm';
  }

  @override
  String get premiumDurumYeniden => 'Premium\'u yeniden başlat';

  @override
  String get prmPlanYillik => 'Yıllık plan';

  @override
  String get prmPlanAylik => 'Aylık plan';

  @override
  String get prmPlanHediye => 'Hediye';

  @override
  String get hesapEkleSatiri => 'Hesap ekle';

  @override
  String get hesapEkleSatiriAlt =>
      'Bu telefona ikinci bir hesap ekle; mevcut hesabın açık kalır';

  @override
  String get aralikBaslik => 'Aralık';

  @override
  String get aralikGun => 'Gün';

  @override
  String get aralikDonem => 'Seçili dönem';

  @override
  String get ya52Hafta => '52 hafta';

  @override
  String get yaBaslikYil => 'Yıllık aralık';

  @override
  String yaBaslikAy(int ay) {
    String _temp0 = intl.Intl.pluralLogic(
      ay,
      locale: localeName,
      other: 'Son $ay ay',
    );
    return '$_temp0';
  }

  @override
  String get yaDonemYil => 'Yılın';

  @override
  String yaDonemAy(int ay) {
    String _temp0 = intl.Intl.pluralLogic(
      ay,
      locale: localeName,
      other: 'Son $ay ayın',
    );
    return '$_temp0';
  }

  @override
  String yaYuksekAlti(String donem, String pct) {
    return '$donem en yükseğinin $pct altında';
  }

  @override
  String yaDusukUstu(String donem, String pct) {
    return '$donem en düşüğünün $pct üstünde';
  }

  @override
  String yaYuksekte(String donem) {
    return '$donem en yükseğinde';
  }

  @override
  String yaDusukte(String donem) {
    return '$donem en düşüğünde';
  }

  @override
  String yaSemantik(
      String baslik, String dusuk, String yuksek, String bugun, String cumle) {
    return '$baslik: en düşük $dusuk, en yüksek $yuksek, bugün $bugun. $cumle';
  }

  @override
  String get noChangeBridgeToday =>
      'Bugün para yatırmadın ya da çekmedin, fiyatlar da değişmedi.';

  @override
  String get noChangeBridgePeriod =>
      'Bu dönemde para yatırmadın ya da çekmedin, fiyatlar da değişmedi.';

  @override
  String get disclaimerShort =>
      'Yatırım tavsiyesi değildir. Geçmiş getiri geleceği göstermez.';

  @override
  String get disclaimerDetails => 'Ayrıntı';

  @override
  String get disclaimerDetailsHint => 'Yasal uyarının tamamını açar';

  @override
  String get disclaimerSheetTitle => 'Yasal uyarı';

  @override
  String get digerIslemler => 'Diğer işlemler';

  @override
  String get bedelliBaslik => 'Bedelli artırım';

  @override
  String get bedelliSatirAlt => 'Rüçhan hakkını kullandıysan yeni lotları ekle';

  @override
  String bedelliAciklama(String birim) {
    return 'Yeni lotlar lot başı $birim alış olarak eklenir';
  }

  @override
  String get bedelliOran => 'Artırım oranı';

  @override
  String get bedelliOranIpucu => 'Ör. 100';

  @override
  String get bedelliTarih => 'Hakkı kullandığın tarih';

  @override
  String bedelliOnizleme(
      String elde, String yeni, String birim, String toplam) {
    return 'Elindeki $elde lota $yeni yeni lot, lot başı $birim, toplam $toplam';
  }

  @override
  String bedelliYeniOrtalama(String tutar) {
    return 'Yeni ortalama maliyetin $tutar olur.';
  }

  @override
  String bedelliYuvarlama(String hak, String yeni) {
    return '$hak hakkın $yeni tanesi lot olur, kesir aşağı yuvarlanır';
  }

  @override
  String get bedelliLotYok => 'Bu tarihte elinde lot yok';

  @override
  String get bedelliKaydet => 'Lotları ekle';

  @override
  String bedelliKaydedildi(String yeni) {
    return '$yeni yeni lot eklendi';
  }

  @override
  String get kapanisBaslik => 'Pozisyon kapandı';

  @override
  String kapanisTuttun(String ad, String adBelirtme, String sure) {
    return '$adBelirtme $sure tuttun';
  }

  @override
  String kapanisSureAy(int ay) {
    return '$ay ay';
  }

  @override
  String kapanisSureGun(int gun) {
    return '$gun gün';
  }

  @override
  String get kapanisSureBirGundenKisa => 'bir günden kısa';

  @override
  String get kapanisGerceklesenKar => 'Gerçekleşen kâr';

  @override
  String get kapanisGerceklesenZarar => 'Gerçekleşen zarar';

  @override
  String kapanisYillik(String pct) {
    return 'Yıllık ortalama $pct';
  }

  @override
  String get kapanisZarar => 'Bu pozisyon zararla kapandı.';

  @override
  String get kapanisMaliyetBilinmiyor =>
      'Maliyeti bilinmediği için kâr ve zarar hesaplanmadı.';

  @override
  String get kapanisYillikRapor => 'Yıllık raporda gör';

  @override
  String get kapanisYillikRaporKilitli =>
      'Bu satışın yıllık raporu Premium\'da';

  @override
  String sattiklarinSatir(int count) {
    return 'Sattıkların ($count)';
  }

  @override
  String get sattiklarinBaslik => 'Sattıkların';

  @override
  String get sattiklarinAltMetin =>
      'Tamamını sattığın pozisyonlar, son kapanan önde';

  @override
  String sattiklarinKilitli(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pozisyonu kapattın · gerçekleşen kârın Premium\'da',
      one: '1 pozisyonu kapattın · gerçekleşen kârın Premium\'da',
    );
    return '$_temp0';
  }

  @override
  String sattiklarinToplam(String tutar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pozisyon',
      one: '1 pozisyon',
    );
    return 'Gerçekleşen toplam $tutar · $_temp0';
  }

  @override
  String sattiklarinToplamA11y(String tutar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Maliyeti bilinen $count kapanmış pozisyonun gerçekleşen toplam kâr ya da zararı $tutar.',
      one:
          'Maliyeti bilinen 1 kapanmış pozisyonun gerçekleşen kâr ya da zararı $tutar.',
    );
    return '$_temp0';
  }

  @override
  String sattiklarinToplamGizliA11y(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Maliyeti bilinen $count kapanmış pozisyonun gerçekleşen toplamı, bakiye gizli olduğu için okunmuyor.',
      one:
          'Maliyeti bilinen 1 kapanmış pozisyonun gerçekleşen kâr ya da zararı, bakiye gizli olduğu için okunmuyor.',
    );
    return '$_temp0';
  }

  @override
  String sattiklarinDipnot(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pozisyonun maliyeti bilinmiyor, toplama girmedi',
      one: '1 pozisyonun maliyeti bilinmiyor, toplama girmedi',
    );
    return '$_temp0';
  }

  @override
  String sattiklarinTuttun(String sure) {
    return '$sure tuttun';
  }

  @override
  String get sattiklarinMaliyetYok => 'Maliyet bilinmiyor';

  @override
  String get kapanisTamam => 'Tamam';

  @override
  String get kapanisPaylasEtiketi => 'Gerçekleşen getiri';

  @override
  String kapanisPaylasMetni(String ad, String pct) {
    return '$ad pozisyonumu $pct getiriyle kapattım';
  }

  @override
  String get aramaOneriBaslik => 'Bunu mu demek istedin?';

  @override
  String aramaOneriSemantik(String kod, String ad) {
    return 'Öneri: $kod, $ad';
  }

  @override
  String get zirveGuvenKuresel =>
      'Sıralamalar ve dağılımlar anonimdir; kimlik, miktar ve TL bilgisi asla paylaşılmaz.';

  @override
  String get zirveGuvenOrtaklar => 'Kimsenin varlık listesi görünmez.';

  @override
  String get zirveNasilOlculur => 'Nasıl ölçülür?';

  @override
  String get bestToughestDayTitle => 'Dönemin en iyi ve en zor günü';

  @override
  String get bestDayTitle => 'Dönemin en iyi günü';

  @override
  String get leastDownDayTitle => 'Dönemin en az düşen günü';

  @override
  String get extremeDaysTitle => 'Dönemin uç günleri';

  @override
  String get bestDayLockedHint => 'Ne kadar olduğu Premium\'da';

  @override
  String get bestDayMoverLocked =>
      'Ne kadar olduğu ve o gün seni en çok etkileyen varlık Premium\'da';

  @override
  String bestDayRow(String tarih) {
    return 'En iyi gün · $tarih';
  }

  @override
  String leastDownDayRow(String tarih) {
    return 'En az düşen gün · $tarih';
  }

  @override
  String toughestDayRow(String tarih) {
    return 'En zor gün · $tarih';
  }

  @override
  String leastUpDayRow(String tarih) {
    return 'En az yükselen gün · $tarih';
  }

  @override
  String get bestDayFootnote =>
      'Yalnız piyasa hareketi; eklediğin ve çektiğin para hariç.';

  @override
  String toughestDaySince(String pct) {
    return 'O günden beri $pct';
  }

  @override
  String toughestDaySinceA11y(String satir, String pct, String degisim) {
    return '$satir, $pct. O günden beri değişim $degisim.';
  }

  @override
  String bestDayMover(String ad, String tutar) {
    return 'O gün en çok taşıyan: $ad $tutar';
  }

  @override
  String toughestDayMover(String ad, String tutar) {
    return 'O gün en çok düşüren: $ad $tutar';
  }

  @override
  String dayRowA11y(String satir, String pct) {
    return '$satir, $pct.';
  }

  @override
  String get tarihCipiBugun => 'Bugün';

  @override
  String get tarihCipiDun => 'Dün';

  @override
  String get tarihCipiBaskaTarih => 'Başka tarih';

  @override
  String tarihCipiSonIsGunuSemantik(String gun) {
    return '$gun, son işlem günü';
  }

  @override
  String tarihCipiSeciliTarihSemantik(String tarih) {
    return 'İşlem tarihi $tarih, değiştir';
  }

  @override
  String get klavyeSonraki => 'Sonraki';

  @override
  String get klavyeBitti => 'Bitti';

  @override
  String get aylikGetiriBaslik => 'Aylık getiri';

  @override
  String get aylikGetiriKilitli =>
      'Hangi ay kazandığını, hangi ay kaybettiğini Premium\'la gör';

  @override
  String aylikGetiriKilitliKisisel(int ay) {
    String _temp0 = intl.Intl.pluralLogic(
      ay,
      locale: localeName,
      other:
          '$ay aylık geçmişin var. Hangi ayları artıda kapattığını Premium\'la gör.',
      one:
          '1 aylık geçmişin var. Hangi ayları artıda kapattığını Premium\'la gör.',
    );
    return '$_temp0';
  }

  @override
  String get aylikGetiriYil => 'Yıl';

  @override
  String get aylikGetiriBuAy => 'bu ay';

  @override
  String aylikGetiriKazanc(String deger) {
    return 'yüzde $deger kazanç';
  }

  @override
  String aylikGetiriKayip(String deger) {
    return 'yüzde $deger kayıp';
  }

  @override
  String get aylikGetiriVeriYok => 'veri yok';

  @override
  String aylikGetiriHucre(String ay, String deger) {
    return '$ay: $deger';
  }

  @override
  String get aylikGetiriDipnot =>
      'Her ay, Özet\'teki getiriyle aynı yöntemle ölçülür: ay içinde para eklemen ya da çekmen yüzdeyi değiştirmez. Yıl, ayların bileşiğidir.';

  @override
  String aylikGetiriIlerleme(int asgari, int olculen, String hazir) {
    return 'Tablo $asgari ay dolunca burada açılır. Şu an $olculen ay ölçüldü, $hazir hazır.';
  }

  @override
  String aylikGetiriIlerlemeOkunan(int asgari, String olculenEkli) {
    return '$asgari aydan $olculenEkli ölçüldü';
  }

  @override
  String get aylikGetiriHata => 'Tablo hesaplanamadı.';

  @override
  String aylikGetiriYuzde(String deger) {
    return 'yüzde $deger';
  }

  @override
  String aylikGetiriHucreEnIyi(String ay, String deger) {
    return '$ay: $deger, tablonun en iyi ayı';
  }

  @override
  String aylikGetiriHucreEnZor(String ay, String deger) {
    return '$ay: $deger, tablonun en zor ayı';
  }

  @override
  String aylikGetiriOzetArti(int n, String artiEkli) {
    return '$n ayın $artiEkli artıda kapattın.';
  }

  @override
  String aylikGetiriOzetArtiYok(int n) {
    return '$n ayda artıda kapanan ay olmadı.';
  }

  @override
  String aylikGetiriOzetUclar(
      String iyiAy, String iyiDeger, String zorAy, String zorDeger) {
    return 'En iyi ay $iyiAy $iyiDeger, en zor $zorAy $zorDeger.';
  }

  @override
  String aylikGetiriOzetEnIyi(String iyiAy, String iyiDeger) {
    return 'En iyi ay $iyiAy $iyiDeger.';
  }

  @override
  String get aylikGetiriDipnotKisa =>
      'Para ekleyip çekmen yüzdeyi değiştirmez.';

  @override
  String get aylikGetiriTufe => 'TÜFE';

  @override
  String get aylikGetiriReel => 'reel';

  @override
  String aylikGetiriYilReelOkunan(
      String yil, String getiri, String tufe, String reel) {
    return '$yil: $getiri. TÜFE yüzde $tufe, reel getiri $reel.';
  }

  @override
  String get aylikGetiriKaynak =>
      'Enflasyon: TÜİK TÜFE. Yılın TÜFE\'si tablodaki aynı aylardan zincirlenir; aylardan birinin TÜFE\'si açıklanmadıysa reel yazılmaz.';

  @override
  String get zkSatirBaslik => 'Zekât hesabı';

  @override
  String get zkSatirAlt => 'Portföyünden Diyanet ölçüsüyle tahmini hesap';

  @override
  String get zkAciklama =>
      'Elinde bir kameri yıldır (354 gün) nisap kadar varlık varsa, yıl içinde eklenenler dahil tüm varlıklarının bugünkü değerinden hesaplanır.';

  @override
  String get zkTabi => 'Bir yılı dolan varlıklar';

  @override
  String get zkYeni => 'Yıl içinde eklenenler';

  @override
  String get zkYeniAlt => 'Hesaba dahil';

  @override
  String get zkBorcEtiket => 'Düşülecek borç (isteğe bağlı)';

  @override
  String get zkBorcIpucu => 'Kaydedilmez';

  @override
  String get zkBorcSatir => 'Düşülen borç';

  @override
  String get zkMatrah => 'Hesaba giren tutar';

  @override
  String get zkNisap => 'Nisap';

  @override
  String zkNisapAyrinti(String gram, String fiyat) {
    return '$gram g altın × $fiyat (24 ayar gram)';
  }

  @override
  String get zkSonuc => 'Verilecek zekât (%2,5)';

  @override
  String get zkNisapAlti =>
      'Hesaba giren tutar nisabın altında; bu hesaba göre zekât düşmüyor.';

  @override
  String zkFiyatsiz(int sayi) {
    return '$sayi varlığın fiyatı alınamadı, hesaba girmedi.';
  }

  @override
  String zkHaric(String turler) {
    return 'Hesaba girmeyen türler: $turler';
  }

  @override
  String get zkKurYok => 'Altın fiyatı şu an alınamadı';

  @override
  String get zkKurYokAlt =>
      'Nisap gram altın fiyatıyla hesaplanır. Fiyat gelince hesap burada görünür.';

  @override
  String get zkDipnot =>
      'Diyanet\'in yayımladığı ölçüyle tahmini hesaptır; dini hüküm için müftülüğe danış.';

  @override
  String get zkHavlBekliyor => 'Bir yıl dolunca hesaplanır.';

  @override
  String zkHavlTarihi(String tarih) {
    return 'Portföyün böyle kalırsa yıl $tarih günü dolar.';
  }

  @override
  String secimSayisi(int n) {
    return '$n seçili';
  }

  @override
  String hareketlerSilindi(int n) {
    return '$n işlem silindi';
  }

  @override
  String get hareketSecimIpucu => 'Seçmek için uzun bas';

  @override
  String ttKancaVar(int n, String adlar) {
    return 'Portföyündeki $n hisse son 12 ayda temettü dağıttı: $adlar';
  }

  @override
  String get ttKancaYok => 'Portföyünde şu an temettü dağıtan BIST hissesi yok';

  @override
  String ttKancaFazla(String adlar, int n) {
    return '$adlar +$n';
  }

  @override
  String prmAylikKancaAlim(int n) {
    return '$n alımın';
  }

  @override
  String prmAylikKancaSatis(int n) {
    return '$n satışın';
  }

  @override
  String prmAylikKancaTemettu(int n) {
    return '$n temettün';
  }

  @override
  String prmAylikKancaVe(String bas, String son) {
    return '$bas ve $son';
  }

  @override
  String prmAylikKancaHareket(String ay, String liste) {
    return '$ay ayında $liste var.';
  }

  @override
  String prmAylikKancaNot(String ay, int n) {
    return '$ay ayı için $n varlığının notu hazır.';
  }

  @override
  String prmAylikKancaIkisi(String ay, String liste, int n) {
    return '$ay ayında $liste var; $n varlığının ay notu hazır.';
  }

  @override
  String prmKiyasEnIyi(int arti, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      arti,
      locale: localeName,
      other: 'Bu ay son $n ayın en iyisi; $n ayda $arti ay artıdaydın.',
      zero: 'Bu ay son $n ayın en iyisi.',
    );
    return '$_temp0';
  }

  @override
  String prmKiyasEnZayif(int arti, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      arti,
      locale: localeName,
      other: 'Bu ay son $n ayın en zayıfı; $n ayda $arti ay artıdaydın.',
      zero: 'Bu ay son $n ayın en zayıfı.',
    );
    return '$_temp0';
  }

  @override
  String prmKiyasOrta(int arti, int n, int sira) {
    String _temp0 = intl.Intl.pluralLogic(
      arti,
      locale: localeName,
      other:
          'Son $n ayda $arti ay artıdaydın; bu ay $n ay içinde $sira. sırada.',
      zero:
          'Son $n ayda artıda kapanan ay olmadı; bu ay $n ay içinde $sira. sırada.',
    );
    return '$_temp0';
  }

  @override
  String get kilitli => 'Kilitli';

  @override
  String kilitDenemeSatiri(int gun) {
    return '$gun gün ücretsiz dene';
  }

  @override
  String xrKilitFonKisisel(String pay, String ek) {
    return 'Bu fon portföyünün $pay\'$ek.';
  }

  @override
  String ziKilitKisisel(String pay, String ek) {
    return 'Bu portföyün $pay\'$ek fon ve BES\'te.';
  }

  @override
  String get todayGoalDateSaved => 'Hedef günün kayıtlı';

  @override
  String get portfolioLimitFree =>
      'Ücretsiz planda tek portföy var. Varlıklarını Ana portföyde tutmaya devam edebilirsin.';

  @override
  String get zirveKatilimPremiumNotu =>
      'Zirve\'ye katılım Premium ile. Metni okuyup onayladığında Premium sayfası açılır.';

  @override
  String get ziOkunamadi => 'Fonların içi şu an okunamadı';

  @override
  String get ziYayimlanmadi => 'Bu fonların dağılımı henüz yayımlanmadı';

  @override
  String get saatliBaslik => 'Saatli bildirimler';

  @override
  String get saatliTekil => 'Saatli bildirim';

  @override
  String get saatliEkle => 'Saatli bildirim ekle';

  @override
  String get saatliAciklama =>
      'Seçtiğin saatlerde varlığın o anki fiyatını bildirim olarak gönderiyoruz.';

  @override
  String get saatliKilitSatiri => 'Seçtiğin saatte fiyat bildirimi Premium\'da';

  @override
  String get saatliYenidenGonderilir => 'Premium\'la yeniden gönderilir';

  @override
  String get saatliSaatEkle => 'Saat ekle';

  @override
  String get saatliSaatlerEtiket => 'Saatler';

  @override
  String saatliEnFazlaSaat(int n) {
    return 'Varlık başına en fazla $n saat';
  }

  @override
  String saatliSessizUyari(String saat) {
    return '$saat sessiz saatlerine denk geliyor; seçtiğin için yine de gönderilir.';
  }

  @override
  String saatliSinir(int varlik, int saat) {
    return 'En fazla $varlik varlık, varlık başına $saat saat seçebilirsin.';
  }

  @override
  String get saatliVarlikSec => 'Varlık seç';

  @override
  String get saatliAra => 'Varlık ara';

  @override
  String get saatliSonucYok => 'Eşleşen varlık yok';

  @override
  String saatliSaatSayisi(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n saat',
      one: '1 saat',
    );
    return '$_temp0';
  }

  @override
  String saatliKuruluEtiket(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n saatte bildirim kurulu',
      one: '1 saatte bildirim kurulu',
    );
    return '$_temp0';
  }

  @override
  String get saatliAyarAlt => 'Seçtiğin saatte fiyat';

  @override
  String saatliAktifSayi(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n varlık',
      one: '1 varlık',
    );
    return '$_temp0';
  }

  @override
  String saatliSaatSil(String saat) {
    return '$saat saatini kaldır';
  }

  @override
  String saatliSayac(int n, int enFazla) {
    return '$n/$enFazla';
  }

  @override
  String saatliZatenEkli(String saat) {
    return '$saat listede';
  }

  @override
  String get saatliDolu => 'Yeni saat için birini kaldır.';

  @override
  String get saatliSaatYok => 'Henüz saat seçmedin.';

  @override
  String saatliEkleVeKaydet(String saat) {
    return '$saat\'i ekle ve kaydet';
  }

  @override
  String get saatliSilindi => 'Saatli bildirim silindi';

  @override
  String get pwdSaatliEtiket => 'Saatli bildirim';

  @override
  String get pwdSaatliBaslik =>
      'Seçtiğin varlığın fiyatı, seçtiğin saatte telefonuna gelsin.';

  @override
  String get pwdSaatliUcretsiz => 'Sabah ve akşam özeti';

  @override
  String pwdSaatliPremium(int varlik, int saat) {
    return '$varlik varlık, günde $saat saat';
  }

  @override
  String get yenilemeBaslik => 'Yenileme sıklığı';

  @override
  String get canliEtkinlikYenilemeBaslik => 'Uygulama kapalıyken yenileme';

  @override
  String get yenilemeHerDakika => 'Her dakika';

  @override
  String yenilemeDakika(int dk) {
    return '$dk dk';
  }

  @override
  String get yenilemeBirSaat => '1 saat';

  @override
  String yenilemeSemantik(String secenek) {
    return 'Yenileme sıklığı: $secenek';
  }

  @override
  String get widgetYenilemeDipnot =>
      'Uygulama kapalıyken altın, döviz ve kripto widget\'ı fiyatını bu sıklıkla tazeler. Portföy widget\'ı uygulamayı açtığında güncellenir. Sık yenileme pili daha çok tüketebilir. Telefon, pil durumuna göre yenilemeyi geciktirebilir.';

  @override
  String get canliEtkinlikYenilemeDipnot =>
      'Uygulama açıkken rakamlar anında güncellenir. Sık yenileme pili daha çok tüketebilir. iOS, pil ve bağlantı durumuna göre güncellemeyi geciktirebilir.';

  @override
  String kosulBaslik(String ad) {
    return '$ad için gösterge alarmı';
  }

  @override
  String get kosulGosterge => 'Gösterge';

  @override
  String get kosulKendi => 'Kendi göstergen';

  @override
  String get kosulKosul => 'Koşul';

  @override
  String get kosulEsik => 'Kendi eşiğin';

  @override
  String get kosulEsikIpucu => 'Boş bırakırsan seçili değer';

  @override
  String kosulAltinaIner(String deger) {
    return '$deger altına inerse';
  }

  @override
  String kosulUstuneCikar(String deger) {
    return '$deger üstüne çıkarsa';
  }

  @override
  String get kosulYukariKeser => 'Sinyali yukarı keserse';

  @override
  String get kosulAsagiKeser => 'Sinyali aşağı keserse';

  @override
  String get kosulEmaKesisim => 'EMA kesişimi';

  @override
  String kosulBetikKosulu(String ad) {
    return 'Koşul: $ad';
  }

  @override
  String kosulFiyatYukari(String ad) {
    return 'Fiyat $ad üstüne çıkarsa';
  }

  @override
  String kosulFiyatAsagi(String ad) {
    return 'Fiyat $ad altına inerse';
  }

  @override
  String kosulSimdi(String ad, String deger) {
    return 'Şu an $ad: $deger';
  }

  @override
  String kosulOAn(String ad, String deger) {
    return 'O an $ad: $deger';
  }

  @override
  String get kosulGrafigiAc => 'Grafiği aç';

  @override
  String gostergeAlarmKur(String ad) {
    return '$ad için alarm kur';
  }

  @override
  String get bszTumu => 'Tümü';

  @override
  String get bszAlarmlar => 'Alarmlar';

  @override
  String get bszSinyaller => 'Sinyaller';

  @override
  String get bszOzetler => 'Özetler';

  @override
  String kosulGecis(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Son bir yılda bu koşul $n kez oluştu.',
      zero: 'Son bir yılda bu koşul hiç oluşmadı.',
    );
    return '$_temp0';
  }

  @override
  String get kosulNot =>
      'Günlük kapanışlar ve anlık fiyatla değerlendirilir. Bildirim yalnız senin kurduğun koşulu söyler; yatırım tavsiyesi değildir.';

  @override
  String get kosulUcretsizTekAlarm =>
      'Ücretsizde bir koşul alarmı kurulu. İkincisi Premium\'da.';

  @override
  String get kosulPineYok =>
      'Henüz kendi göstergen yok. Grafikteki ƒx düğmesiyle ekleyebilirsin.';

  @override
  String get kosulPineSecenekYok =>
      'Bu göstergede alarm kurulacak çizgi ya da koşul bulunamadı.';

  @override
  String get kosulPineSinir =>
      'En fazla 20 kendi gösterge alarmı kurabilirsin.';

  @override
  String get kosulTekrarAciklama =>
      'Koşul her oluştuğunda, günde en fazla bir kez';

  @override
  String get kosulGir => 'Göstergeyle kur';

  @override
  String get kosulGirAlt => 'RSI, MACD ya da kendi Pine kodun';

  @override
  String kosulCumleEsikAlti(String ad, String esik) {
    return '$ad $esik altına inerse';
  }

  @override
  String kosulCumleEsikUstu(String ad, String esik) {
    return '$ad $esik üstüne çıkarsa';
  }

  @override
  String kosulCumleCizgiYukari(String ad, String karsi) {
    return '$ad, $karsi çizgisini yukarı keserse';
  }

  @override
  String kosulCumleCizgiAsagi(String ad, String karsi) {
    return '$ad, $karsi çizgisini aşağı keserse';
  }

  @override
  String kosulCumleFiyatYukari(String ad) {
    return 'Fiyat $ad üstüne çıkarsa';
  }

  @override
  String kosulCumleFiyatAsagi(String ad) {
    return 'Fiyat $ad altına inerse';
  }

  @override
  String kosulCumleBetik(String ad) {
    return '$ad koşulu oluşursa';
  }

  @override
  String get kosulBildirimKur => 'Bildirim kur';

  @override
  String get kosulCaldi => 'Koşul oluştu';

  @override
  String get pwdAlarmKartEtiket => 'Alarm';

  @override
  String get pwdAlarmKartBaslik => 'Kendi kuralın, her varlığında.';

  @override
  String get pwdAlarmKartUcretsiz => 'Fiyat ve yüzde alarmı, 1 gösterge alarmı';

  @override
  String get pwdAlarmKartPremium =>
      'Her gösterge, çizgi alarmı ve kendi Pine kodun';
}
