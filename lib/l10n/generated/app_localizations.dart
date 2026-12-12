import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr')
  ];

  /// No description provided for @appName.
  ///
  /// In tr, this message translates to:
  /// **'sandık'**
  String get appName;

  /// No description provided for @loginTagline.
  ///
  /// In tr, this message translates to:
  /// **'Hazineni birlikte büyüt.'**
  String get loginTagline;

  /// No description provided for @email.
  ///
  /// In tr, this message translates to:
  /// **'E-posta'**
  String get email;

  /// No description provided for @emailInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir e-posta gir'**
  String get emailInvalid;

  /// No description provided for @password.
  ///
  /// In tr, this message translates to:
  /// **'Şifre'**
  String get password;

  /// No description provided for @passwordShow.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi göster'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi gizle'**
  String get passwordHide;

  /// No description provided for @passwordMin6.
  ///
  /// In tr, this message translates to:
  /// **'En az 6 karakter'**
  String get passwordMin6;

  /// No description provided for @passwordRequired.
  ///
  /// In tr, this message translates to:
  /// **'Şifre gerekli'**
  String get passwordRequired;

  /// No description provided for @rememberMe.
  ///
  /// In tr, this message translates to:
  /// **'Beni hatırla'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifremi unuttum'**
  String get forgotPassword;

  /// No description provided for @signIn.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yap'**
  String get signIn;

  /// No description provided for @noAccountRegister.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın yok mu? Kayıt ol'**
  String get noAccountRegister;

  /// No description provided for @register.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt ol'**
  String get register;

  /// No description provided for @registerWelcome.
  ///
  /// In tr, this message translates to:
  /// **'Sandığına hoş geldin.'**
  String get registerWelcome;

  /// No description provided for @registerSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Birkaç adımda hesabını oluştur.'**
  String get registerSubtitle;

  /// No description provided for @fullName.
  ///
  /// In tr, this message translates to:
  /// **'Ad soyad'**
  String get fullName;

  /// No description provided for @passwordsMismatch.
  ///
  /// In tr, this message translates to:
  /// **'Şifreler eşleşmiyor'**
  String get passwordsMismatch;

  /// No description provided for @sifreKuralUzunluk.
  ///
  /// In tr, this message translates to:
  /// **'En az 8 karakter'**
  String get sifreKuralUzunluk;

  /// No description provided for @sifreKuralHarf.
  ///
  /// In tr, this message translates to:
  /// **'En az bir harf'**
  String get sifreKuralHarf;

  /// No description provided for @sifreKuralRakam.
  ///
  /// In tr, this message translates to:
  /// **'En az bir rakam'**
  String get sifreKuralRakam;

  /// No description provided for @haveAccountSignIn.
  ///
  /// In tr, this message translates to:
  /// **'Zaten hesabın var mı? Giriş yap'**
  String get haveAccountSignIn;

  /// No description provided for @exit.
  ///
  /// In tr, this message translates to:
  /// **'Çık'**
  String get exit;

  /// No description provided for @tabHome.
  ///
  /// In tr, this message translates to:
  /// **'Ana'**
  String get tabHome;

  /// No description provided for @tabPortfolio.
  ///
  /// In tr, this message translates to:
  /// **'Portföy'**
  String get tabPortfolio;

  /// No description provided for @tabPerformance.
  ///
  /// In tr, this message translates to:
  /// **'Performans'**
  String get tabPerformance;

  /// No description provided for @tabProfile.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get tabProfile;

  /// No description provided for @addAsset.
  ///
  /// In tr, this message translates to:
  /// **'Varlık ekle'**
  String get addAsset;

  /// No description provided for @lockTitle.
  ///
  /// In tr, this message translates to:
  /// **'sandık kilitli'**
  String get lockTitle;

  /// No description provided for @lockFailed.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulama yapılamadı. Tekrar dene.'**
  String get lockFailed;

  /// No description provided for @lockPrompt.
  ///
  /// In tr, this message translates to:
  /// **'Portföyünü görmek için kimliğini doğrula.'**
  String get lockPrompt;

  /// No description provided for @lockVerifying.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulanıyor…'**
  String get lockVerifying;

  /// No description provided for @lockNoDeviceCredential.
  ///
  /// In tr, this message translates to:
  /// **'Cihazında ekran kilidi (Face ID, parmak izi ya da şifre) tanımlı değil. Doğrulama yapılamıyor.'**
  String get lockNoDeviceCredential;

  /// No description provided for @lockDisableAndContinue.
  ///
  /// In tr, this message translates to:
  /// **'Kilidi kapat ve devam et'**
  String get lockDisableAndContinue;

  /// No description provided for @lockSwitchAccount.
  ///
  /// In tr, this message translates to:
  /// **'Farklı hesapla giriş yap'**
  String get lockSwitchAccount;

  /// No description provided for @lockSwitchAccountTitle.
  ///
  /// In tr, this message translates to:
  /// **'Oturumu kapat'**
  String get lockSwitchAccountTitle;

  /// No description provided for @lockSwitchAccountBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu hesaptan çıkılacak ve giriş ekranına döneceksin. Verilerin silinmez; tekrar giriş yaptığında yerinde olur.'**
  String get lockSwitchAccountBody;

  /// No description provided for @unlock.
  ///
  /// In tr, this message translates to:
  /// **'Kilidi aç'**
  String get unlock;

  /// No description provided for @disclaimerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yasal Uyarı'**
  String get disclaimerTitle;

  /// No description provided for @disclaimerIntro.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamayı kullanmaya devam etmek için aşağıdaki yasal uyarıyı oku ve onayla.'**
  String get disclaimerIntro;

  /// No description provided for @disclaimerAcceptRow.
  ///
  /// In tr, this message translates to:
  /// **'Yukarıdaki yasal uyarıyı okudum ve kabul ediyorum.'**
  String get disclaimerAcceptRow;

  /// No description provided for @disclaimerMustAccept.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek için yasal uyarıyı kabul etmelisin.'**
  String get disclaimerMustAccept;

  /// No description provided for @accept.
  ///
  /// In tr, this message translates to:
  /// **'Kabul ediyorum'**
  String get accept;

  /// No description provided for @forgotTitle.
  ///
  /// In tr, this message translates to:
  /// **'Şifremi unuttum'**
  String get forgotTitle;

  /// No description provided for @forgotIntro.
  ///
  /// In tr, this message translates to:
  /// **'Kod göndereceğimiz e-posta adresini gir.'**
  String get forgotIntro;

  /// No description provided for @sendCode.
  ///
  /// In tr, this message translates to:
  /// **'Kod gönder'**
  String get sendCode;

  /// No description provided for @codeSentTo.
  ///
  /// In tr, this message translates to:
  /// **'{email} adresine kod gönderdik. Kodu ve yeni şifreni gir.'**
  String codeSentTo(String email);

  /// No description provided for @code.
  ///
  /// In tr, this message translates to:
  /// **'Kod'**
  String get code;

  /// No description provided for @codeInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Kod eksik veya geçersiz'**
  String get codeInvalid;

  /// No description provided for @newPassword.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şifre'**
  String get newPassword;

  /// No description provided for @newPasswordRepeat.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şifre tekrar'**
  String get newPasswordRepeat;

  /// No description provided for @updatePassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi güncelle'**
  String get updatePassword;

  /// No description provided for @tryAnotherEmail.
  ///
  /// In tr, this message translates to:
  /// **'Farklı bir e-posta ile tekrar dene'**
  String get tryAnotherEmail;

  /// No description provided for @passwordUpdatedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Şifre güncellendi'**
  String get passwordUpdatedTitle;

  /// No description provided for @passwordUpdatedMessage.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şifrenle giriş yapabilirsin. Şimdi ana ekrana yönlendirileceksin.'**
  String get passwordUpdatedMessage;

  /// No description provided for @otpTitle.
  ///
  /// In tr, this message translates to:
  /// **'E-postanı doğrula'**
  String get otpTitle;

  /// No description provided for @otpExpired.
  ///
  /// In tr, this message translates to:
  /// **'Kodun süresi doldu. Yeni kod iste.'**
  String get otpExpired;

  /// No description provided for @otpEnterFull.
  ///
  /// In tr, this message translates to:
  /// **'6 haneli kodun tamamını gir.'**
  String get otpEnterFull;

  /// No description provided for @otpSentTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kod gönderildi'**
  String get otpSentTitle;

  /// No description provided for @otpSentMessage.
  ///
  /// In tr, this message translates to:
  /// **'Yeni 6 haneli kod e-postana gönderildi.'**
  String get otpSentMessage;

  /// No description provided for @otpExpiredShort.
  ///
  /// In tr, this message translates to:
  /// **'Kodun süresi doldu'**
  String get otpExpiredShort;

  /// No description provided for @otpExpiresIn.
  ///
  /// In tr, this message translates to:
  /// **'Kod {time} sonra geçersiz olur'**
  String otpExpiresIn(String time);

  /// No description provided for @sending.
  ///
  /// In tr, this message translates to:
  /// **'Gönderiliyor…'**
  String get sending;

  /// No description provided for @requestNewCode.
  ///
  /// In tr, this message translates to:
  /// **'Yeni kod iste'**
  String get requestNewCode;

  /// No description provided for @verify.
  ///
  /// In tr, this message translates to:
  /// **'Doğrula'**
  String get verify;

  /// No description provided for @otpNotReceived.
  ///
  /// In tr, this message translates to:
  /// **'Kodu almadın mı? '**
  String get otpNotReceived;

  /// No description provided for @resend.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden gönder'**
  String get resend;

  /// No description provided for @resendIn.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden gönder ({seconds}s)'**
  String resendIn(int seconds);

  /// No description provided for @settings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settings;

  /// No description provided for @settingsAppearance.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm'**
  String get settingsAppearance;

  /// No description provided for @settingsNotifications.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get settingsNotifications;

  /// No description provided for @settingsAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesap & güvenlik'**
  String get settingsAccount;

  /// No description provided for @settingsHelp.
  ///
  /// In tr, this message translates to:
  /// **'Yardım & yasal'**
  String get settingsHelp;

  /// No description provided for @settingsAppearanceSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Tema, baz para birimi, dil, yatırımcı seviyesi'**
  String get settingsAppearanceSubtitle;

  /// No description provided for @settingsAccountSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Kilit, cihazlar, veri indirme, hesap silme'**
  String get settingsAccountSubtitle;

  /// No description provided for @settingsHelpSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Sık sorulanlar, bize ulaş, yenilikler ve yasal belgeler'**
  String get settingsHelpSubtitle;

  /// No description provided for @themeSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get languageSystem;

  /// No description provided for @languageTurkish.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe'**
  String get languageTurkish;

  /// No description provided for @languageEnglish.
  ///
  /// In tr, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageNote.
  ///
  /// In tr, this message translates to:
  /// **'İngilizce beta: yasal metinler, tanıtım turu ve altın/fon alt kategori adları Türkçe kalır.'**
  String get languageNote;

  /// No description provided for @textSize.
  ///
  /// In tr, this message translates to:
  /// **'Yazı boyutu'**
  String get textSize;

  /// No description provided for @textSizeSmall.
  ///
  /// In tr, this message translates to:
  /// **'Küçük'**
  String get textSizeSmall;

  /// No description provided for @textSizeNormal.
  ///
  /// In tr, this message translates to:
  /// **'Normal'**
  String get textSizeNormal;

  /// No description provided for @textSizeLarge.
  ///
  /// In tr, this message translates to:
  /// **'Büyük'**
  String get textSizeLarge;

  /// No description provided for @textSizeXLarge.
  ///
  /// In tr, this message translates to:
  /// **'Çok büyük'**
  String get textSizeXLarge;

  /// No description provided for @textSizeNote.
  ///
  /// In tr, this message translates to:
  /// **'Telefonunun yazı boyutu ayarının üstüne uygulanır. Ekranlar bozulmasın diye büyütmenin bir sınırı var.'**
  String get textSizeNote;

  /// No description provided for @textSizeSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{name} yazı boyutu'**
  String textSizeSemantics(String name);

  /// No description provided for @investorLevel.
  ///
  /// In tr, this message translates to:
  /// **'Yatırımcı seviyesi'**
  String get investorLevel;

  /// No description provided for @investorLevelNote.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca hangi metriklerin gösterileceğini değiştirir; hesaplar ve verilerin aynı kalır.'**
  String get investorLevelNote;

  /// No description provided for @levelBeginner.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç'**
  String get levelBeginner;

  /// No description provided for @levelIntermediate.
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get levelIntermediate;

  /// No description provided for @levelAdvanced.
  ///
  /// In tr, this message translates to:
  /// **'İleri'**
  String get levelAdvanced;

  /// No description provided for @levelIntermediateDesc.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü görünüm: teknik sinyaller, yüzdelik dilim, sağlık kartı ve başlangıçtan beri yıllık getiri.'**
  String get levelIntermediateDesc;

  /// No description provided for @levelAdvancedDesc.
  ///
  /// In tr, this message translates to:
  /// **'Orta + riske göre getiri, alım zamanlamanın etkisi ve düşüşten toparlanma (Özet › 1 yıl).'**
  String get levelAdvancedDesc;

  /// No description provided for @noAssetsYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz varlık eklenmemiş'**
  String get noAssetsYet;

  /// No description provided for @addAssetVazgecBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Girdiklerin silinsin mi?'**
  String get addAssetVazgecBaslik;

  /// No description provided for @addAssetVazgecMetin.
  ///
  /// In tr, this message translates to:
  /// **'Miktar, komisyon ya da not kaydedilmedi. Çıkarsan kaybolur.'**
  String get addAssetVazgecMetin;

  /// No description provided for @addAssetVazgecSil.
  ///
  /// In tr, this message translates to:
  /// **'Sil ve çık'**
  String get addAssetVazgecSil;

  /// No description provided for @addAssetVazgecKal.
  ///
  /// In tr, this message translates to:
  /// **'Düzenlemeye dön'**
  String get addAssetVazgecKal;

  /// No description provided for @addAssetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Varlık ekle'**
  String get addAssetTitle;

  /// No description provided for @editAsset.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get editAsset;

  /// No description provided for @add.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get add;

  /// No description provided for @update.
  ///
  /// In tr, this message translates to:
  /// **'Güncelle'**
  String get update;

  /// No description provided for @save.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get save;

  /// No description provided for @assetType.
  ///
  /// In tr, this message translates to:
  /// **'Varlık türü'**
  String get assetType;

  /// No description provided for @assetName.
  ///
  /// In tr, this message translates to:
  /// **'Varlık adı'**
  String get assetName;

  /// No description provided for @nameRequired.
  ///
  /// In tr, this message translates to:
  /// **'Ad zorunlu'**
  String get nameRequired;

  /// No description provided for @quantity.
  ///
  /// In tr, this message translates to:
  /// **'Miktar'**
  String get quantity;

  /// No description provided for @quantityInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli miktar'**
  String get quantityInvalid;

  /// No description provided for @purchasePrice.
  ///
  /// In tr, this message translates to:
  /// **'Alış fiyatı'**
  String get purchasePrice;

  /// No description provided for @optional.
  ///
  /// In tr, this message translates to:
  /// **'· opsiyonel'**
  String get optional;

  /// No description provided for @auto.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik'**
  String get auto;

  /// No description provided for @invalid.
  ///
  /// In tr, this message translates to:
  /// **'Geçersiz'**
  String get invalid;

  /// No description provided for @commission.
  ///
  /// In tr, this message translates to:
  /// **'Komisyon / masraf'**
  String get commission;

  /// No description provided for @cannotBeNegative.
  ///
  /// In tr, this message translates to:
  /// **'Negatif olamaz'**
  String get cannotBeNegative;

  /// No description provided for @allTypes.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get allTypes;

  /// No description provided for @scopeCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategori: {label}'**
  String scopeCategory(String label);

  /// No description provided for @retry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get cancel;

  /// Hızlı Al/Sat diyaloğu: eldeki miktarın tamamını seçen çip.
  ///
  /// In tr, this message translates to:
  /// **'Hepsi ({qty})'**
  String quickAllChip(String qty);

  /// Hızlı Al: bu varlıktaki son alımın miktarını seçen çip (ör. Son alımın · 12 pay).
  ///
  /// In tr, this message translates to:
  /// **'Son alımın · {miktar}'**
  String quickLastBuyChip(String miktar);

  /// Son alım çipinin ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Son alımın, {miktar}'**
  String quickLastBuyChipSemantics(String miktar);

  /// Hızlı Sat: kârdaki pozisyonda maliyetin kadarını geri alacak miktarı seçen çip (ör. Anaparam · 37 pay). Premium.
  ///
  /// In tr, this message translates to:
  /// **'Anaparam · {miktar}'**
  String quickPrincipalChip(String miktar);

  /// Anaparam çipinin ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Anaparam, {miktar}'**
  String quickPrincipalChipSemantics(String miktar);

  /// Anaparam çipi, ücretsiz kullanıcıda kilitli (sayı yazılmaz, dokununca Premium).
  ///
  /// In tr, this message translates to:
  /// **'Anaparam'**
  String get quickPrincipalChipLocked;

  /// Kilitli Anaparam çipinin ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Anaparam, kilitli, Premium'**
  String get quickPrincipalChipLockedSemantics;

  /// Anaparam çipi seçiliyken tek satır nötr açıklama; tavsiye değil aritmetik.
  ///
  /// In tr, this message translates to:
  /// **'Bu kadar satarsan maliyetin kadar {tutar} eline geçer'**
  String quickPrincipalNote(String tutar);

  /// Hızlı Al Tutar kipi: tutardan hesaplanan miktar, birimiyle (≈ 2.500 pay).
  ///
  /// In tr, this message translates to:
  /// **'≈ {miktar}'**
  String quickAmountQtyApprox(String miktar);

  /// Hızlı Al: fiyat bilinmezken Tutar seçeneğinin neden kapalı olduğu.
  ///
  /// In tr, this message translates to:
  /// **'Tutarla girmek için birim fiyat gerekli'**
  String get quickAmountNeedsPrice;

  /// No description provided for @quickHolding.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut'**
  String get quickHolding;

  /// Hızlı Al/Sat: ortalama birim maliyet kısaltması.
  ///
  /// In tr, this message translates to:
  /// **'ort. {price}'**
  String quickAvgShort(String price);

  /// Hızlı Sat: satılan miktarın ortalama maliyete göre kârı (işaretli tutar ve yüzde).
  ///
  /// In tr, this message translates to:
  /// **'Bu satıştan kâr {tutar} · {yuzde}'**
  String quickSaleGain(String tutar, String yuzde);

  /// Hızlı Sat: satılan miktarın ortalama maliyete göre zararı (işaretli tutar ve yüzde).
  ///
  /// In tr, this message translates to:
  /// **'Bu satıştan zarar {tutar} · {yuzde}'**
  String quickSaleLoss(String tutar, String yuzde);

  /// Hızlı Al: bu alımla oluşacak ağırlıklı ortalama maliyet ve bugünkü ortalama.
  ///
  /// In tr, this message translates to:
  /// **'Yeni ortalama maliyetin {yeni} (şimdi {simdi})'**
  String quickBuyAvgCost(String yeni, String simdi);

  /// Varlık Ekle: alış fiyatı alanının altındaki tek satır ipucu; alan boşken kayıtta seçili günün fiyatı atanır.
  ///
  /// In tr, this message translates to:
  /// **'Boş bırakırsan o günün fiyatı yazılır'**
  String get fiyatBosIpucu;

  /// Varlık Ekle alt çubuğu: toplam maliyet satırında komisyon/masraf yazılıysa döküme eklenen küçük ek.
  ///
  /// In tr, this message translates to:
  /// **'komisyon dahil'**
  String get toplamKomisyonDahil;

  /// No description provided for @quickTargetAvg.
  ///
  /// In tr, this message translates to:
  /// **'Hedef ortalama'**
  String get quickTargetAvg;

  /// No description provided for @quickTargetAvgField.
  ///
  /// In tr, this message translates to:
  /// **'Hedef ortalama maliyet'**
  String get quickTargetAvgField;

  /// Hızlı Al ters hesabı: hedef ortalamaya bu fiyattan ulaşmak için gereken miktar. Ek (-e/-a) sayının okunuşuna bağlı olduğu için 'seviyesine' denir.
  ///
  /// In tr, this message translates to:
  /// **'Ortalamayı {hedef} seviyesine indirmek için ~{adet} {birim}'**
  String quickTargetAvgResult(String hedef, String adet, String birim);

  /// No description provided for @quickTargetAvgUnreachable.
  ///
  /// In tr, this message translates to:
  /// **'Bu fiyattan bu ortalamaya inilemez.'**
  String get quickTargetAvgUnreachable;

  /// No description provided for @quickTargetAvgFillHint.
  ///
  /// In tr, this message translates to:
  /// **'Dokununca miktar alanına yazılır'**
  String get quickTargetAvgFillHint;

  /// Hızlı Sat, yalnız TEFAS fonu: kâr satırı brüttür, oran yazılmaz.
  ///
  /// In tr, this message translates to:
  /// **'Brüt tutar; fon stopajı kârdan kesilebilir.'**
  String get quickSaleFundTaxNote;

  /// No description provided for @quickUnitPrice.
  ///
  /// In tr, this message translates to:
  /// **'Birim fiyat'**
  String get quickUnitPrice;

  /// No description provided for @quickTotalCost.
  ///
  /// In tr, this message translates to:
  /// **'Toplam maliyet'**
  String get quickTotalCost;

  /// No description provided for @delete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get delete;

  /// No description provided for @sell.
  ///
  /// In tr, this message translates to:
  /// **'Sat'**
  String get sell;

  /// No description provided for @dividend.
  ///
  /// In tr, this message translates to:
  /// **'Temettü'**
  String get dividend;

  /// No description provided for @profile.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get profile;

  /// No description provided for @portfolio.
  ///
  /// In tr, this message translates to:
  /// **'Portföy'**
  String get portfolio;

  /// No description provided for @myAssets.
  ///
  /// In tr, this message translates to:
  /// **'Varlıklarım'**
  String get myAssets;

  /// No description provided for @watchlist.
  ///
  /// In tr, this message translates to:
  /// **'Takip listesi'**
  String get watchlist;

  /// No description provided for @priceUpdateFailed.
  ///
  /// In tr, this message translates to:
  /// **'Fiyatlar güncellenemedi, eski veriler gösteriliyor.'**
  String get priceUpdateFailed;

  /// No description provided for @offlinePricesAt.
  ///
  /// In tr, this message translates to:
  /// **'İnternet yok · fiyatlar {saat}\'{ek} hâli'**
  String offlinePricesAt(String saat, String ek);

  /// No description provided for @offlinePricesUnknown.
  ///
  /// In tr, this message translates to:
  /// **'İnternet yok · son fiyatlar gösteriliyor'**
  String get offlinePricesUnknown;

  /// No description provided for @otpSentPrefix.
  ///
  /// In tr, this message translates to:
  /// **'6 haneli kodu\n'**
  String get otpSentPrefix;

  /// No description provided for @otpSentSuffix.
  ///
  /// In tr, this message translates to:
  /// **'\nadresine gönderdik.'**
  String get otpSentSuffix;

  /// No description provided for @registerEmailInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir e-posta gir.'**
  String get registerEmailInvalid;

  /// No description provided for @refreshPrices.
  ///
  /// In tr, this message translates to:
  /// **'Fiyatları yenile'**
  String get refreshPrices;

  /// No description provided for @portfolioActivity.
  ///
  /// In tr, this message translates to:
  /// **'Portföy hareketleri'**
  String get portfolioActivity;

  /// No description provided for @seeAllTransactions.
  ///
  /// In tr, this message translates to:
  /// **'Tüm hareketleri gör'**
  String get seeAllTransactions;

  /// No description provided for @signalDeleteFailed.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim silinemedi. Bağlantını kontrol et.'**
  String get signalDeleteFailed;

  /// No description provided for @clearAllSignals.
  ///
  /// In tr, this message translates to:
  /// **'Tüm sinyalleri temizle'**
  String get clearAllSignals;

  /// No description provided for @clearAllLower.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü temizle'**
  String get clearAllLower;

  /// No description provided for @clearAllSignalsBody.
  ///
  /// In tr, this message translates to:
  /// **'{count} bildirim geçmişe taşınacak. Kalıcı silmek için geçmişteki \"Geçmişi Sil\" düğmesini kullan.'**
  String clearAllSignalsBody(int count);

  /// No description provided for @clearVerb.
  ///
  /// In tr, this message translates to:
  /// **'Temizle'**
  String get clearVerb;

  /// No description provided for @clearAllUpper.
  ///
  /// In tr, this message translates to:
  /// **'Temizle'**
  String get clearAllUpper;

  /// No description provided for @noActiveSignals.
  ///
  /// In tr, this message translates to:
  /// **'Yeni bildirim yok'**
  String get noActiveSignals;

  /// No description provided for @historyUpper.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş'**
  String get historyUpper;

  /// No description provided for @deleteHistoryCount.
  ///
  /// In tr, this message translates to:
  /// **'Geçmişteki {count} bildirimi kalıcı olarak sil'**
  String deleteHistoryCount(int count);

  /// No description provided for @deleteHistoryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Geçmişi sil'**
  String get deleteHistoryTitle;

  /// No description provided for @deleteHistoryBody.
  ///
  /// In tr, this message translates to:
  /// **'{count} bildirim kalıcı olarak silinecek. Bu işlem geri alınamaz.'**
  String deleteHistoryBody(int count);

  /// No description provided for @permanentDeleteUpper.
  ///
  /// In tr, this message translates to:
  /// **'Kalıcı sil'**
  String get permanentDeleteUpper;

  /// No description provided for @deleteHistoryButton.
  ///
  /// In tr, this message translates to:
  /// **'Geçmişi sil'**
  String get deleteHistoryButton;

  /// No description provided for @signalNeutral.
  ///
  /// In tr, this message translates to:
  /// **'Nötr'**
  String get signalNeutral;

  /// No description provided for @signalDeletedAt.
  ///
  /// In tr, this message translates to:
  /// **'{date} · silindi'**
  String signalDeletedAt(String date);

  /// No description provided for @signalConfidence.
  ///
  /// In tr, this message translates to:
  /// **'{count} gösterge aynı yönde'**
  String signalConfidence(int count);

  /// No description provided for @showBalance.
  ///
  /// In tr, this message translates to:
  /// **'Bakiyeyi göster'**
  String get showBalance;

  /// No description provided for @hideBalance.
  ///
  /// In tr, this message translates to:
  /// **'Bakiyeyi gizle'**
  String get hideBalance;

  /// No description provided for @sortCriterion.
  ///
  /// In tr, this message translates to:
  /// **'Sıralama kriteri'**
  String get sortCriterion;

  /// No description provided for @tabSemanticsCount.
  ///
  /// In tr, this message translates to:
  /// **'{label}, {count} varlık'**
  String tabSemanticsCount(String label, int count);

  /// No description provided for @noChange.
  ///
  /// In tr, this message translates to:
  /// **'Değişim yok'**
  String get noChange;

  /// No description provided for @buyAction.
  ///
  /// In tr, this message translates to:
  /// **'Al'**
  String get buyAction;

  /// No description provided for @sellAction.
  ///
  /// In tr, this message translates to:
  /// **'Sat'**
  String get sellAction;

  /// No description provided for @deleteAction.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get deleteAction;

  /// No description provided for @activeAlertsCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} aktif fiyat alarmı'**
  String activeAlertsCount(int count);

  /// No description provided for @lastMonth.
  ///
  /// In tr, this message translates to:
  /// **'Son 1 ay'**
  String get lastMonth;

  /// No description provided for @firstPurchase.
  ///
  /// In tr, this message translates to:
  /// **'İlk alış'**
  String get firstPurchase;

  /// No description provided for @avgCost.
  ///
  /// In tr, this message translates to:
  /// **'Ort. maliyet'**
  String get avgCost;

  /// No description provided for @totalCost.
  ///
  /// In tr, this message translates to:
  /// **'Toplam maliyet'**
  String get totalCost;

  /// No description provided for @currentValue.
  ///
  /// In tr, this message translates to:
  /// **'Güncel tutar'**
  String get currentValue;

  /// No description provided for @dividendReceived.
  ///
  /// In tr, this message translates to:
  /// **'Tahsil edilen temettü'**
  String get dividendReceived;

  /// No description provided for @lotSummary.
  ///
  /// In tr, this message translates to:
  /// **'{sells, plural, =0{{buys} alım} other{{buys} alım · {sells} çıkarma}}'**
  String lotSummary(int buys, int sells);

  /// No description provided for @sortMarketValue.
  ///
  /// In tr, this message translates to:
  /// **'Piyasa değeri'**
  String get sortMarketValue;

  /// No description provided for @sortHighToLow.
  ///
  /// In tr, this message translates to:
  /// **'Büyükten küçüğe'**
  String get sortHighToLow;

  /// No description provided for @sortLowToHigh.
  ///
  /// In tr, this message translates to:
  /// **'Küçükten büyüğe'**
  String get sortLowToHigh;

  /// No description provided for @sortGainTry.
  ///
  /// In tr, this message translates to:
  /// **'Kazanç (TL)'**
  String get sortGainTry;

  /// No description provided for @sortGainPct.
  ///
  /// In tr, this message translates to:
  /// **'Kazanç (%)'**
  String get sortGainPct;

  /// No description provided for @sortHighestFirst.
  ///
  /// In tr, this message translates to:
  /// **'En yüksek önce'**
  String get sortHighestFirst;

  /// No description provided for @sortLowestFirst.
  ///
  /// In tr, this message translates to:
  /// **'En düşük önce'**
  String get sortLowestFirst;

  /// No description provided for @assetFullName.
  ///
  /// In tr, this message translates to:
  /// **'Tam adı'**
  String get assetFullName;

  /// No description provided for @fundReportTitleUpper.
  ///
  /// In tr, this message translates to:
  /// **'Fon karnesi'**
  String get fundReportTitleUpper;

  /// No description provided for @fundReportCategory.
  ///
  /// In tr, this message translates to:
  /// **'{category} · {count} fon'**
  String fundReportCategory(String category, String count);

  /// No description provided for @fundReportPeriod1m.
  ///
  /// In tr, this message translates to:
  /// **'1 ay'**
  String get fundReportPeriod1m;

  /// No description provided for @fundReportPeriodYtd.
  ///
  /// In tr, this message translates to:
  /// **'Yılbaşından beri'**
  String get fundReportPeriodYtd;

  /// No description provided for @fundReportPeriod1y.
  ///
  /// In tr, this message translates to:
  /// **'1 yıl'**
  String get fundReportPeriod1y;

  /// No description provided for @fundReportRank.
  ///
  /// In tr, this message translates to:
  /// **'{count} fondan {rank}.'**
  String fundReportRank(String count, String rank);

  /// No description provided for @fundReportReturnVsMedian.
  ///
  /// In tr, this message translates to:
  /// **'Getirisi {ret} · kategori ortancası {median}'**
  String fundReportReturnVsMedian(String ret, String median);

  /// No description provided for @fundReportAboveMedian.
  ///
  /// In tr, this message translates to:
  /// **'Ortancanın {pts} puan üstünde'**
  String fundReportAboveMedian(String pts);

  /// No description provided for @fundReportBelowMedian.
  ///
  /// In tr, this message translates to:
  /// **'Ortancanın {pts} puan altında'**
  String fundReportBelowMedian(String pts);

  /// No description provided for @fundReportAtMedian.
  ///
  /// In tr, this message translates to:
  /// **'Ortancayla aynı'**
  String get fundReportAtMedian;

  /// No description provided for @fundReportFootnote.
  ///
  /// In tr, this message translates to:
  /// **'Kaynak: TEFAS. Geçmiş getiri geleceği göstermez.'**
  String get fundReportFootnote;

  /// No description provided for @fundReportRisk.
  ///
  /// In tr, this message translates to:
  /// **'Risk değeri {value}/7 · {level}'**
  String fundReportRisk(String value, String level);

  /// No description provided for @fundReportRiskSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Risk değeri 7 üzerinden {value}, {level}'**
  String fundReportRiskSemantics(String value, String level);

  /// No description provided for @fundReportRiskLow.
  ///
  /// In tr, this message translates to:
  /// **'düşük'**
  String get fundReportRiskLow;

  /// No description provided for @fundReportRiskMedium.
  ///
  /// In tr, this message translates to:
  /// **'orta'**
  String get fundReportRiskMedium;

  /// No description provided for @fundReportRiskHigh.
  ///
  /// In tr, this message translates to:
  /// **'yüksek'**
  String get fundReportRiskHigh;

  /// No description provided for @fundReportPanelLine.
  ///
  /// In tr, this message translates to:
  /// **'Kategorisinde {count} fondan {rank}. ({period})'**
  String fundReportPanelLine(String count, String rank, String period);

  /// No description provided for @assetTypeStock.
  ///
  /// In tr, this message translates to:
  /// **'Hisse'**
  String get assetTypeStock;

  /// No description provided for @assetTypeFund.
  ///
  /// In tr, this message translates to:
  /// **'Fon'**
  String get assetTypeFund;

  /// No description provided for @assetTypeFx.
  ///
  /// In tr, this message translates to:
  /// **'Döviz'**
  String get assetTypeFx;

  /// No description provided for @assetTypeGold.
  ///
  /// In tr, this message translates to:
  /// **'Altın'**
  String get assetTypeGold;

  /// No description provided for @assetTypeCrypto.
  ///
  /// In tr, this message translates to:
  /// **'Kripto'**
  String get assetTypeCrypto;

  /// No description provided for @assetTypeCommodity.
  ///
  /// In tr, this message translates to:
  /// **'Emtia'**
  String get assetTypeCommodity;

  /// No description provided for @assetTypeOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get assetTypeOther;

  /// No description provided for @tickerHintStock.
  ///
  /// In tr, this message translates to:
  /// **'Örn: THYAO.IS, GARAN.IS  (Borsa İstanbul için .IS ekle)'**
  String get tickerHintStock;

  /// No description provided for @tickerHintFund.
  ///
  /// In tr, this message translates to:
  /// **'Yahoo Finance kodu yoksa boş bırak, fiyatı elle gir'**
  String get tickerHintFund;

  /// No description provided for @tickerHintFx.
  ///
  /// In tr, this message translates to:
  /// **'Örn: USDTRY=X, EURTRY=X, GBPTRY=X'**
  String get tickerHintFx;

  /// No description provided for @tickerHintGold.
  ///
  /// In tr, this message translates to:
  /// **'Örn: XAUTRY=X (gram altın TL) veya GC=F (ons, USD)'**
  String get tickerHintGold;

  /// No description provided for @tickerHintCrypto.
  ///
  /// In tr, this message translates to:
  /// **'Listeden seç, örn. BTC, ETH'**
  String get tickerHintCrypto;

  /// No description provided for @tickerHintCommodity.
  ///
  /// In tr, this message translates to:
  /// **'Örn: CL=F (petrol), NG=F (doğalgaz), GC=F (altın ons)'**
  String get tickerHintCommodity;

  /// No description provided for @tickerHintOther.
  ///
  /// In tr, this message translates to:
  /// **'Yahoo Finance sembolü ya da boş bırak'**
  String get tickerHintOther;

  /// No description provided for @assetTypeSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{type} türü'**
  String assetTypeSemantics(String type);

  /// No description provided for @miktarModuAdet.
  ///
  /// In tr, this message translates to:
  /// **'Adet'**
  String get miktarModuAdet;

  /// No description provided for @miktarModuTutar.
  ///
  /// In tr, this message translates to:
  /// **'Tutar ({sembol})'**
  String miktarModuTutar(String sembol);

  /// No description provided for @miktarModuSemantik.
  ///
  /// In tr, this message translates to:
  /// **'Miktarı {mod} olarak gir'**
  String miktarModuSemantik(String mod);

  /// No description provided for @tutarAlani.
  ///
  /// In tr, this message translates to:
  /// **'Tutar'**
  String get tutarAlani;

  /// No description provided for @tutarGecersiz.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli tutar'**
  String get tutarGecersiz;

  /// No description provided for @tutarFiyatGerekli.
  ///
  /// In tr, this message translates to:
  /// **'Adet için fiyat gerekli'**
  String get tutarFiyatGerekli;

  /// No description provided for @tutardanAdetSatiri.
  ///
  /// In tr, this message translates to:
  /// **'Hesaplanan miktar: {miktar}'**
  String tutardanAdetSatiri(String miktar);

  /// No description provided for @tutardanAdetFiyatYok.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat gelince miktar hesaplanır. Fiyatı elle de girebilirsin.'**
  String get tutardanAdetFiyatYok;

  /// No description provided for @fonAdetIpucu.
  ///
  /// In tr, this message translates to:
  /// **'Bankadaki adet farklıysa adedi düzelt. Fon ertesi gün fiyatıyla alındıysa tarihi o gün seç.'**
  String get fonAdetIpucu;

  /// No description provided for @fiyatBirimBasina.
  ///
  /// In tr, this message translates to:
  /// **'{fiyat} / birim'**
  String fiyatBirimBasina(String fiyat);

  /// No description provided for @kuyumcuFarkiAltin.
  ///
  /// In tr, this message translates to:
  /// **'Kuyumcu farkı {fark}. Bugün bozdursan {tutar}.'**
  String kuyumcuFarkiAltin(String fark, String tutar);

  /// No description provided for @kuyumcuFarkiDoviz.
  ///
  /// In tr, this message translates to:
  /// **'Alış-satış farkı {fark}. Bugün bozdursan {tutar}.'**
  String kuyumcuFarkiDoviz(String fark, String tutar);

  /// No description provided for @tegPaylas.
  ///
  /// In tr, this message translates to:
  /// **'Grafiği paylaş'**
  String get tegPaylas;

  /// Grafik paylaşım metni ve görseldeki başlık. Tavsiye dili yok (sinyal/hedef/al/sat geçmez).
  ///
  /// In tr, this message translates to:
  /// **'{ad} · {donem} · sandık ile çizildi'**
  String tegPaylasimMetni(String ad, String donem);

  /// Paylaşılan grafik görselinde verinin alındığı tarih ve saat.
  ///
  /// In tr, this message translates to:
  /// **'{zaman} itibarıyla'**
  String tegPaylasimZamani(String zaman);

  /// Paylaşılan grafiğin dönemi: mum aralığı (günlük, 1 saatlik…) ve görünen tarih aralığı.
  ///
  /// In tr, this message translates to:
  /// **'{aralik} mumlar, {tarihler}'**
  String tegPaylasimDonem(String aralik, String tarihler);

  /// Dik grafiğin altında tek seferlik ipucu; yatay tam ekran bir kez açılınca kaybolur. Düğme değil.
  ///
  /// In tr, this message translates to:
  /// **'Detaylı grafik için telefonu yan çevir'**
  String get tegYanCevirIpucu;

  /// Yatay grafikte ayrı panelli (RSI gibi) kendi göstergesi çizilmez; lejant bunu söyler.
  ///
  /// In tr, this message translates to:
  /// **'{ad} · ayrı panel dik ekranda'**
  String tegOzelPanelDikte(String ad);

  /// No description provided for @total.
  ///
  /// In tr, this message translates to:
  /// **'toplam'**
  String get total;

  /// No description provided for @bulkAdd.
  ///
  /// In tr, this message translates to:
  /// **'Toplu ekle'**
  String get bulkAdd;

  /// No description provided for @symbolHint.
  ///
  /// In tr, this message translates to:
  /// **'Sembol yaz (örn: AAPL, THYAO.IS)'**
  String get symbolHint;

  /// No description provided for @companyNameHint.
  ///
  /// In tr, this message translates to:
  /// **'Şirket adı (opsiyonel, sembolden otomatik çekilir)'**
  String get companyNameHint;

  /// No description provided for @goldSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{kind} altın'**
  String goldSemantics(String kind);

  /// No description provided for @commissionNote.
  ///
  /// In tr, this message translates to:
  /// **'Alım-satım komisyonu maliyete eklenir; kâr/zarar gerçek rakamı gösterir.'**
  String get commissionNote;

  /// No description provided for @commissionGold.
  ///
  /// In tr, this message translates to:
  /// **'İşçilik / masraf'**
  String get commissionGold;

  /// No description provided for @commissionNoteGold.
  ///
  /// In tr, this message translates to:
  /// **'Kuyumcuya ödediğin işçiliği buraya yaz; gram fiyatı piyasa fiyatıyla kalır, kâr/zarar doğru başlar.'**
  String get commissionNoteGold;

  /// Dövizli alımın toplam maliyet kartında TL karşılığı ve kullanılan kur
  ///
  /// In tr, this message translates to:
  /// **'≈ {amount} · 1 {currency} = {rate}'**
  String totalCostTlEquivalent(String amount, String currency, String rate);

  /// No description provided for @totalCostUpper.
  ///
  /// In tr, this message translates to:
  /// **'Toplam maliyet'**
  String get totalCostUpper;

  /// No description provided for @transactionDate.
  ///
  /// In tr, this message translates to:
  /// **'İşlem tarihi'**
  String get transactionDate;

  /// No description provided for @addNote.
  ///
  /// In tr, this message translates to:
  /// **'Not ekle'**
  String get addNote;

  /// No description provided for @notesHint.
  ///
  /// In tr, this message translates to:
  /// **'Notların...'**
  String get notesHint;

  /// No description provided for @txBalanceChange.
  ///
  /// In tr, this message translates to:
  /// **'{once} → {sonra}'**
  String txBalanceChange(String once, String sonra);

  /// No description provided for @txBalanceSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Bakiye {once} iken {sonra} oldu'**
  String txBalanceSemantics(String once, String sonra);

  /// Hareket satırı: işlemden önce ve sonra kapsamın toplam portföy değeri (Performans grafiğiyle aynı sayı).
  ///
  /// In tr, this message translates to:
  /// **'Portföy {once} → {sonra}'**
  String txPortfolioValueChange(String once, String sonra);

  /// No description provided for @txPortfolioValueSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Portföy {once} iken {sonra} oldu'**
  String txPortfolioValueSemantics(String once, String sonra);

  /// No description provided for @txHasNote.
  ///
  /// In tr, this message translates to:
  /// **'Not var'**
  String get txHasNote;

  /// No description provided for @txOpenNote.
  ///
  /// In tr, this message translates to:
  /// **'{name} işlemi, not ekle'**
  String txOpenNote(String name);

  /// No description provided for @txOpenNoteWithNote.
  ///
  /// In tr, this message translates to:
  /// **'{name} işlemi, notu var, notu aç'**
  String txOpenNoteWithNote(String name);

  /// Aramada notu yüzünden çıkan satırın ekran okuyucu etiketi; notun tamamı okunur.
  ///
  /// In tr, this message translates to:
  /// **'Notta geçiyor: {note}'**
  String txNoteMatchSemantics(String note);

  /// No description provided for @noteSaved.
  ///
  /// In tr, this message translates to:
  /// **'Not kaydedildi'**
  String get noteSaved;

  /// No description provided for @noteRemoved.
  ///
  /// In tr, this message translates to:
  /// **'Not silindi'**
  String get noteRemoved;

  /// No description provided for @noteSaveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Not kaydedilemedi'**
  String get noteSaveFailed;

  /// No description provided for @noteRemove.
  ///
  /// In tr, this message translates to:
  /// **'Notu sil'**
  String get noteRemove;

  /// Hareket notu sayfası: kendi alış hareketinde Hızlı Al'ı aynı miktarla, bugünün fiyatıyla açar.
  ///
  /// In tr, this message translates to:
  /// **'Bunu tekrar al'**
  String get txBuyAgain;

  /// No description provided for @noteNone.
  ///
  /// In tr, this message translates to:
  /// **'Bu işleme not yazılmamış.'**
  String get noteNone;

  /// No description provided for @noteAddHint.
  ///
  /// In tr, this message translates to:
  /// **'Neden aldın, hedefin ne? Kısa bir not yaz.'**
  String get noteAddHint;

  /// No description provided for @alertTargetAtCurrent.
  ///
  /// In tr, this message translates to:
  /// **'Hedef güncel fiyata eşit, alarm hemen çalışır. Biraz üstünü ya da altını yaz.'**
  String get alertTargetAtCurrent;

  /// No description provided for @notifTypeDividend.
  ///
  /// In tr, this message translates to:
  /// **'Temettü'**
  String get notifTypeDividend;

  /// No description provided for @dividendHistoryUpper.
  ///
  /// In tr, this message translates to:
  /// **'Son 12 ay temettü'**
  String get dividendHistoryUpper;

  /// No description provided for @dividendRecordedTotal.
  ///
  /// In tr, this message translates to:
  /// **'Kaydettiğin (net): {amount}'**
  String dividendRecordedTotal(String amount);

  /// No description provided for @dividendYieldOnCost.
  ///
  /// In tr, this message translates to:
  /// **'Maliyetine göre yıllık verim {pct}'**
  String dividendYieldOnCost(String pct);

  /// No description provided for @dividendYieldOnCostA11y.
  ///
  /// In tr, this message translates to:
  /// **'Son 12 ayda kaydettiğin net temettü, bugünkü maliyetinin {pct} kadarı. Maliyetine göre yıllık verim.'**
  String dividendYieldOnCostA11y(String pct);

  /// No description provided for @dividendYieldOnCostLocked.
  ///
  /// In tr, this message translates to:
  /// **'Maliyetine göre yıllık verimin Premium\'da'**
  String get dividendYieldOnCostLocked;

  /// No description provided for @eldeTutmaSureYilAy.
  ///
  /// In tr, this message translates to:
  /// **'{yil} yıl {ay} ay'**
  String eldeTutmaSureYilAy(String yil, String ay);

  /// No description provided for @eldeTutmaSureYil.
  ///
  /// In tr, this message translates to:
  /// **'{yil} yıl'**
  String eldeTutmaSureYil(String yil);

  /// No description provided for @eldeTutmaSatiri.
  ///
  /// In tr, this message translates to:
  /// **'{sure}dır tutuyorsun · yıllık ortalama {pct}'**
  String eldeTutmaSatiri(String sure, String pct);

  /// No description provided for @eldeTutmaA11y.
  ///
  /// In tr, this message translates to:
  /// **'{sure}dır tutuyorsun. Alış, satış ve temettüler hesaba katılınca yıllık ortalama getirin {pct}.'**
  String eldeTutmaA11y(String sure, String pct);

  /// Para piyasası fonunun varlık ekranında pozisyon satırının altı. Tutar bugünkü payların son 30 günde günlük ortalama kazancı.
  ///
  /// In tr, this message translates to:
  /// **'Son 30 günde günde ortalama ~{tutar}'**
  String gunlukGetiriSatiri(String tutar);

  /// No description provided for @gunlukGetiriA11y.
  ///
  /// In tr, this message translates to:
  /// **'Son 30 günde günde ortalama yaklaşık {tutar}.'**
  String gunlukGetiriA11y(String tutar);

  /// Ücretsiz kullanıcıda elde tutma satırı: süre kullanıcının kendi defterinden açık, yıllık oran kilitli.
  ///
  /// In tr, this message translates to:
  /// **'{sure}dır tutuyorsun · yıllık ortalaman Premium\'da'**
  String eldeTutmaKilitli(String sure);

  /// Elde tutma satırının altı (Premium): aynı pencerenin yıllık TÜFE'si ve yıllık reel getiri (işaretli yüzde).
  ///
  /// In tr, this message translates to:
  /// **'Aynı sürede TÜFE yıllık {tufe} · reel {reel}'**
  String eldeTutmaTufeSatiri(String tufe, String reel);

  /// Ekran okuyucu: reel getiri artıda. Sayılar işaretsiz, yön kelimeyle.
  ///
  /// In tr, this message translates to:
  /// **'Aynı sürede enflasyon yıllık yüzde {tufe}, reel getiri yüzde {reel} kazanç.'**
  String eldeTutmaTufeA11yKazanc(String tufe, String reel);

  /// Ekran okuyucu: reel getiri ekside. Sayılar işaretsiz, yön kelimeyle.
  ///
  /// In tr, this message translates to:
  /// **'Aynı sürede enflasyon yıllık yüzde {tufe}, reel getiri yüzde {reel} kayıp.'**
  String eldeTutmaTufeA11yKayip(String tufe, String reel);

  /// Ekran okuyucu: reel getiri sıfıra yuvarlanıyor.
  ///
  /// In tr, this message translates to:
  /// **'Aynı sürede enflasyon yıllık yüzde {tufe}, reel getiri başa baş.'**
  String eldeTutmaTufeA11yBasaBas(String tufe);

  /// No description provided for @fxSplitPrice.
  ///
  /// In tr, this message translates to:
  /// **'Fiyattan'**
  String get fxSplitPrice;

  /// No description provided for @fxSplitFx.
  ///
  /// In tr, this message translates to:
  /// **'Kurdan'**
  String get fxSplitFx;

  /// No description provided for @fxSplitA11y.
  ///
  /// In tr, this message translates to:
  /// **'Kârının fiyattan gelen kısmı {price}, kurdan gelen kısmı {fx}.'**
  String fxSplitA11y(String price, String fx);

  /// No description provided for @fxSplitLocked.
  ///
  /// In tr, this message translates to:
  /// **'Kârının ne kadarı fiyattan, ne kadarı kurdan: Premium\'da'**
  String get fxSplitLocked;

  /// No description provided for @fxSplitMissingRate.
  ///
  /// In tr, this message translates to:
  /// **'Alış günündeki kur henüz bulunamadı; her gün yeniden denenir'**
  String get fxSplitMissingRate;

  /// No description provided for @fxSplitSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kâr nereden geldi'**
  String get fxSplitSheetTitle;

  /// No description provided for @fxSplitSheetRate.
  ///
  /// In tr, this message translates to:
  /// **'Alış kuru → bugünkü kur'**
  String get fxSplitSheetRate;

  /// No description provided for @fxSplitSheetRateValue.
  ///
  /// In tr, this message translates to:
  /// **'{from} → {to}'**
  String fxSplitSheetRateValue(String from, String to);

  /// No description provided for @fxSplitSheetPriceBody.
  ///
  /// In tr, this message translates to:
  /// **'Döviz bazında kâr {gain} × alış kuru {rate}'**
  String fxSplitSheetPriceBody(String gain, String rate);

  /// No description provided for @fxSplitSheetFxBody.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü döviz değeri {value} × kur farkı {diff}'**
  String fxSplitSheetFxBody(String value, String diff);

  /// Kâr nereden geldi sayfasının ilk satırı: lot ağırlıklı alış fiyatı ile bugünkü fiyat, varlığın kendi para biriminde.
  ///
  /// In tr, this message translates to:
  /// **'Döviz bazında alış ortalaman → bugün'**
  String get fxSplitSheetAvg;

  /// No description provided for @fxSplitSheetAvgChange.
  ///
  /// In tr, this message translates to:
  /// **'Alıştan beri döviz bazında {pct}'**
  String fxSplitSheetAvgChange(String pct);

  /// No description provided for @fxSplitSheetTotal.
  ///
  /// In tr, this message translates to:
  /// **'İkisinin toplamı: TL kâr'**
  String get fxSplitSheetTotal;

  /// Kur ayrışması kilidi, pozisyon zarardayken (fiyat + kur etkisi < 0)
  ///
  /// In tr, this message translates to:
  /// **'Zararının ne kadarı fiyattan, ne kadarı kurdan: Premium\'da'**
  String get fxSplitLockedLoss;

  /// No description provided for @fxSplitA11yLoss.
  ///
  /// In tr, this message translates to:
  /// **'Zararının fiyattan gelen kısmı {price}, kurdan gelen kısmı {fx}.'**
  String fxSplitA11yLoss(String price, String fx);

  /// No description provided for @fxSplitSheetTitleLoss.
  ///
  /// In tr, this message translates to:
  /// **'Zarar nereden geldi'**
  String get fxSplitSheetTitleLoss;

  /// No description provided for @fxSplitSheetTotalLoss.
  ///
  /// In tr, this message translates to:
  /// **'İkisinin toplamı: TL zarar'**
  String get fxSplitSheetTotalLoss;

  /// Varlık detayı: kur ayrışması ve başa baş ikisi birden kilitliyken tek kilit satırı
  ///
  /// In tr, this message translates to:
  /// **'Kurun payı ve başa baş için gereken yükseliş Premium\'da'**
  String get kurVeBasaBasKilitli;

  /// No description provided for @fxSplitOpenHint.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın ayrıntısını açar'**
  String get fxSplitOpenHint;

  /// Varlık grafiğinin altındaki satır; seçili dönemin gün sonu fiyatlarını tablo olarak açar.
  ///
  /// In tr, this message translates to:
  /// **'Tablo olarak gör'**
  String get gecmisFiyatlarSatiri;

  /// No description provided for @gecmisFiyatlarKilitli.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş fiyat tablosu Premium\'da'**
  String get gecmisFiyatlarKilitli;

  /// Ücretsiz kilit satırı: seriden gerçek kapanış sayısı ve en yüksek kapanışın günü; fiyatlar kilitli.
  ///
  /// In tr, this message translates to:
  /// **'{donem} · {sayi} kapanış · en yüksek {tarih} · tablo Premium\'da'**
  String gecmisFiyatlarKilitliOzet(String donem, String sayi, String tarih);

  /// Geçmiş fiyatlar sayfasının başı: son alış günü ve o günün kapanışından bugüne fiyat değişimi.
  ///
  /// In tr, this message translates to:
  /// **'Son alışın {tarih} · o günden beri {pct}'**
  String gecmisFiyatlarSonAlis(String tarih, String pct);

  /// No description provided for @gecmisFiyatlarAlis.
  ///
  /// In tr, this message translates to:
  /// **'Alış · {miktar}'**
  String gecmisFiyatlarAlis(String miktar);

  /// No description provided for @gecmisFiyatlarSatis.
  ///
  /// In tr, this message translates to:
  /// **'Satış · {miktar}'**
  String gecmisFiyatlarSatis(String miktar);

  /// No description provided for @gecmisFiyatlarAlisSatis.
  ///
  /// In tr, this message translates to:
  /// **'Alış ve satış'**
  String get gecmisFiyatlarAlisSatis;

  /// No description provided for @gecmisFiyatlarIslemA11y.
  ///
  /// In tr, this message translates to:
  /// **'{satir}. Senin işlem günün: {islem}'**
  String gecmisFiyatlarIslemA11y(String satir, String islem);

  /// No description provided for @gecmisFiyatlarBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş fiyatlar'**
  String get gecmisFiyatlarBaslik;

  /// No description provided for @gecmisFiyatlarAltMetin.
  ///
  /// In tr, this message translates to:
  /// **'{donem} · {sayi} kapanış, en yeni üstte'**
  String gecmisFiyatlarAltMetin(String donem, String sayi);

  /// No description provided for @gecmisFiyatlarTarih.
  ///
  /// In tr, this message translates to:
  /// **'Tarih'**
  String get gecmisFiyatlarTarih;

  /// No description provided for @gecmisFiyatlarKapanis.
  ///
  /// In tr, this message translates to:
  /// **'Kapanış'**
  String get gecmisFiyatlarKapanis;

  /// No description provided for @gecmisFiyatlarDegisim.
  ///
  /// In tr, this message translates to:
  /// **'Değişim'**
  String get gecmisFiyatlarDegisim;

  /// No description provided for @gecmisFiyatlarDipnot.
  ///
  /// In tr, this message translates to:
  /// **'Kapanış o günün son fiyatı; bugünün satırı son fiyattır. Değişim bir önceki kapanışa (alttaki satır) göre.'**
  String get gecmisFiyatlarDipnot;

  /// No description provided for @gecmisFiyatlarSatirA11y.
  ///
  /// In tr, this message translates to:
  /// **'{tarih}, kapanış {fiyat}, {degisim}'**
  String gecmisFiyatlarSatirA11y(String tarih, String fiyat, String degisim);

  /// No description provided for @gecmisFiyatlarArtis.
  ///
  /// In tr, this message translates to:
  /// **'önceki kapanışa göre {yuzde} artış'**
  String gecmisFiyatlarArtis(String yuzde);

  /// No description provided for @gecmisFiyatlarDusus.
  ///
  /// In tr, this message translates to:
  /// **'önceki kapanışa göre {yuzde} düşüş'**
  String gecmisFiyatlarDusus(String yuzde);

  /// No description provided for @gecmisFiyatlarDegismedi.
  ///
  /// In tr, this message translates to:
  /// **'önceki kapanışla aynı'**
  String get gecmisFiyatlarDegismedi;

  /// No description provided for @gecmisFiyatlarOncekiYok.
  ///
  /// In tr, this message translates to:
  /// **'önceki kapanış yok'**
  String get gecmisFiyatlarOncekiYok;

  /// Tablo 60 satıra kesildiyse alt metin: dönemin tamamı değil, en yeni satırlar.
  ///
  /// In tr, this message translates to:
  /// **'{donem} · son {sayi} kapanış, en yeni üstte'**
  String gecmisFiyatlarAltMetinSon(String donem, String sayi);

  /// Seri haftalık geldiğinde (6A, 1Y, 5Y) alt metin.
  ///
  /// In tr, this message translates to:
  /// **'{donem} · {sayi} haftalık kapanış'**
  String gecmisFiyatlarAltMetinHaftalik(String donem, String sayi);

  /// Haftalık seri 60 satıra kesildiyse alt metin.
  ///
  /// In tr, this message translates to:
  /// **'{donem} · son {sayi} haftalık kapanış, en yeni üstte'**
  String gecmisFiyatlarAltMetinSonHaftalik(String donem, String sayi);

  /// No description provided for @gecmisFiyatlarDipnotHaftalik.
  ///
  /// In tr, this message translates to:
  /// **'Her satır o haftanın son fiyatı; değişim bir önceki haftaya göre.'**
  String get gecmisFiyatlarDipnotHaftalik;

  /// No description provided for @gecmisFiyatlarArtisHaftalik.
  ///
  /// In tr, this message translates to:
  /// **'önceki haftaya göre {yuzde} artış'**
  String gecmisFiyatlarArtisHaftalik(String yuzde);

  /// No description provided for @gecmisFiyatlarDususHaftalik.
  ///
  /// In tr, this message translates to:
  /// **'önceki haftaya göre {yuzde} düşüş'**
  String gecmisFiyatlarDususHaftalik(String yuzde);

  /// No description provided for @gecmisFiyatlarDegismediHaftalik.
  ///
  /// In tr, this message translates to:
  /// **'önceki haftayla aynı'**
  String get gecmisFiyatlarDegismediHaftalik;

  /// No description provided for @gecmisFiyatlarOncekiYokHaftalik.
  ///
  /// In tr, this message translates to:
  /// **'önceki hafta yok'**
  String get gecmisFiyatlarOncekiYokHaftalik;

  /// Portföy kart panelinde zarardaki pozisyonun satır etiketi; değer satırı basaBasYukselmeli.
  ///
  /// In tr, this message translates to:
  /// **'Başa baş için'**
  String get basaBasIcin;

  /// No description provided for @basaBasYukselmeli.
  ///
  /// In tr, this message translates to:
  /// **'{oran} yükselmeli'**
  String basaBasYukselmeli(String oran);

  /// No description provided for @basaBasCumle.
  ///
  /// In tr, this message translates to:
  /// **'Başa baş için {oran} yükselmeli'**
  String basaBasCumle(String oran);

  /// No description provided for @basaBasIcinTemettuDahil.
  ///
  /// In tr, this message translates to:
  /// **'Başa baş için (temettü dahil)'**
  String get basaBasIcinTemettuDahil;

  /// No description provided for @basaBasYakin.
  ///
  /// In tr, this message translates to:
  /// **'Başa başa {oran} kaldı'**
  String basaBasYakin(String oran);

  /// No description provided for @basaBasKilitli.
  ///
  /// In tr, this message translates to:
  /// **'Başa baş için gereken yükseliş Premium\'da'**
  String get basaBasKilitli;

  /// Portföy sekmesi boş durumu, ama kullanıcının kapanmış pozisyonu var (hepsini sattı): 'Henüz varlık eklenmemiş' yanlış olurdu.
  ///
  /// In tr, this message translates to:
  /// **'Şu an açık pozisyonun yok'**
  String get portfoyAcikPozisyonYok;

  /// Premium bitince portföy hedef satırının yerine kilit: kayıtlı hedef silinmez, ilerleme kilitli. Tutar ya da yüzde içermez.
  ///
  /// In tr, this message translates to:
  /// **'{portfoy} hedefin kayıtlı · ilerlemesi Premium\'da'**
  String portfoyHedefKayitliKilit(String portfoy);

  /// No description provided for @kopyalaKod.
  ///
  /// In tr, this message translates to:
  /// **'Kodu kopyala'**
  String get kopyalaKod;

  /// No description provided for @kopyalaFiyat.
  ///
  /// In tr, this message translates to:
  /// **'Fiyatı kopyala'**
  String get kopyalaFiyat;

  /// No description provided for @kopyalandi.
  ///
  /// In tr, this message translates to:
  /// **'Kopyalandı'**
  String get kopyalandi;

  /// Ekran okuyucunun uzun basma ipucu: varlık kodu ve fiyatı kopyalanabilir.
  ///
  /// In tr, this message translates to:
  /// **'kopyalama seçenekleri'**
  String get kopyalaIpucu;

  /// No description provided for @dividendEventLine.
  ///
  /// In tr, this message translates to:
  /// **'{lot} lot × {perShare}'**
  String dividendEventLine(String lot, String perShare);

  /// No description provided for @dividendGrossAmount.
  ///
  /// In tr, this message translates to:
  /// **'{amount} brüt'**
  String dividendGrossAmount(String amount);

  /// No description provided for @dividendRecorded.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedildi'**
  String get dividendRecorded;

  /// No description provided for @dividendRecordAction.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get dividendRecordAction;

  /// No description provided for @dugmeBasarili.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedildi'**
  String get dugmeBasarili;

  /// No description provided for @dividendSourceNote.
  ///
  /// In tr, this message translates to:
  /// **'Kaynak: Yahoo Finance · olay tutarları brüt'**
  String get dividendSourceNote;

  /// No description provided for @dividendRecordActionA11y.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} temettüsünü kaydet'**
  String dividendRecordActionA11y(String tarih);

  /// No description provided for @dividendSuggestionLine.
  ///
  /// In tr, this message translates to:
  /// **'{ticker} · hak tarihi {date}'**
  String dividendSuggestionLine(String ticker, String date);

  /// No description provided for @dividendSuggestionGross.
  ///
  /// In tr, this message translates to:
  /// **'{lot} lot × {perShare} = {gross} brüt'**
  String dividendSuggestionGross(String lot, String perShare, String gross);

  /// No description provided for @dividendWithholdingAssumed.
  ///
  /// In tr, this message translates to:
  /// **'Stopaj {rate} (−{cut}) düşüldü: net {net}. Farklıysa düzelt.'**
  String dividendWithholdingAssumed(String rate, String cut, String net);

  /// No description provided for @dividendEnterNet.
  ///
  /// In tr, this message translates to:
  /// **'Brüt {gross}. Stopaj sonrası eline geçeni yaz.'**
  String dividendEnterNet(String gross);

  /// No description provided for @noteReadOnlyPartner.
  ///
  /// In tr, this message translates to:
  /// **'Bu kayıt ortağına ait; notunu yalnızca o düzenleyebilir.'**
  String get noteReadOnlyPartner;

  /// No description provided for @noteReadOnlyDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Silinmiş kaydın notu düzenlenemez.'**
  String get noteReadOnlyDeleted;

  /// No description provided for @notesSection.
  ///
  /// In tr, this message translates to:
  /// **'Notlar'**
  String get notesSection;

  /// No description provided for @moreNotesCount.
  ///
  /// In tr, this message translates to:
  /// **'+{count} not daha · Tüm hareketler\'de'**
  String moreNotesCount(int count);

  /// No description provided for @searchAssetSymbolOrNote.
  ///
  /// In tr, this message translates to:
  /// **'Varlık, sembol veya not ara'**
  String get searchAssetSymbolOrNote;

  /// No description provided for @quantitySemantics.
  ///
  /// In tr, this message translates to:
  /// **'Miktar {value}'**
  String quantitySemantics(String value);

  /// No description provided for @quickEntryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı giriş'**
  String get quickEntryTitle;

  /// No description provided for @quickEntryHelp.
  ///
  /// In tr, this message translates to:
  /// **'Her satıra bir varlık yaz. Fiyat opsiyonel; boş bırakırsan güncel fiyat otomatik çekilir.\nÖrn:  100 dolar  /  10 gram altın 4500 lira  /  GARAN 500 adet'**
  String get quickEntryHelp;

  /// No description provided for @quickEntryPlaceholder.
  ///
  /// In tr, this message translates to:
  /// **'100 dolar\n10 gram altın 4500 lira\nGARAN 500 adet 105 lira'**
  String get quickEntryPlaceholder;

  /// No description provided for @saveNAssets.
  ///
  /// In tr, this message translates to:
  /// **'{count} varlığı kaydet'**
  String saveNAssets(int count);

  /// No description provided for @fillTheForm.
  ///
  /// In tr, this message translates to:
  /// **'Formu doldur'**
  String get fillTheForm;

  /// No description provided for @bistStocks.
  ///
  /// In tr, this message translates to:
  /// **'BIST hisseleri'**
  String get bistStocks;

  /// No description provided for @pickerInPortfolio.
  ///
  /// In tr, this message translates to:
  /// **'Portföyündekiler'**
  String get pickerInPortfolio;

  /// No description provided for @pickerFundReturn1y.
  ///
  /// In tr, this message translates to:
  /// **'1 yıl {pct}'**
  String pickerFundReturn1y(String pct);

  /// No description provided for @tefasFunds.
  ///
  /// In tr, this message translates to:
  /// **'TEFAS fonları'**
  String get tefasFunds;

  /// No description provided for @fundsLoading.
  ///
  /// In tr, this message translates to:
  /// **'Fonlar yükleniyor...'**
  String get fundsLoading;

  /// No description provided for @nominalReturnInWindow.
  ///
  /// In tr, this message translates to:
  /// **'Bu aralıkta senin getirin'**
  String get nominalReturnInWindow;

  /// No description provided for @rangeChip.
  ///
  /// In tr, this message translates to:
  /// **'{start} - {end}'**
  String rangeChip(String start, String end);

  /// No description provided for @rangeToday.
  ///
  /// In tr, this message translates to:
  /// **'bugün'**
  String get rangeToday;

  /// No description provided for @rangeSinceFirstBuy.
  ///
  /// In tr, this message translates to:
  /// **'İlk alımdan bugüne'**
  String get rangeSinceFirstBuy;

  /// No description provided for @sinceCpiWindowEnd.
  ///
  /// In tr, this message translates to:
  /// **'{month} sonundan bugüne'**
  String sinceCpiWindowEnd(String month);

  /// No description provided for @demoBannerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Örnek portföy'**
  String get demoBannerTitle;

  /// No description provided for @demoBannerSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Varlıklar örnek, fiyatlar canlı'**
  String get demoBannerSubtitle;

  /// No description provided for @demoCreateAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesap oluştur'**
  String get demoCreateAccount;

  /// No description provided for @demoExit.
  ///
  /// In tr, this message translates to:
  /// **'Örnekten çık'**
  String get demoExit;

  /// No description provided for @demoAccountCardTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kendi portföyünü kur'**
  String get demoAccountCardTitle;

  /// No description provided for @demoAccountCardBody.
  ///
  /// In tr, this message translates to:
  /// **'Burada gördüğün her şey kendi varlıklarınla da çalışır. Varlık eklemek, not ve alarm kaydetmek için hesap oluştur.'**
  String get demoAccountCardBody;

  /// No description provided for @demoAccountCardSignIn.
  ///
  /// In tr, this message translates to:
  /// **'Zaten hesabım var'**
  String get demoAccountCardSignIn;

  /// No description provided for @demoSaveSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kaydetmek için hesap oluştur'**
  String get demoSaveSheetTitle;

  /// No description provided for @demoSaveSheetBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu bir örnek portföy; burada yaptığın değişiklik kaydedilmez. Kendi portföyünü kurmak için hesap oluştur.'**
  String get demoSaveSheetBody;

  /// No description provided for @demoSaveSheetContinue.
  ///
  /// In tr, this message translates to:
  /// **'Örneğe devam et'**
  String get demoSaveSheetContinue;

  /// No description provided for @demoPremiumSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Premium için önce hesap oluştur'**
  String get demoPremiumSheetTitle;

  /// No description provided for @demoPremiumSheetBody.
  ///
  /// In tr, this message translates to:
  /// **'Premium hesabına bağlanır, telefonunu değiştirsen de seninle gelir. Örnek portföyde satın alınmaz.'**
  String get demoPremiumSheetBody;

  /// No description provided for @fundsEmptyRetry.
  ///
  /// In tr, this message translates to:
  /// **'Fon listesi şu an alınamadı. Birazdan yeniden dene.'**
  String get fundsEmptyRetry;

  /// No description provided for @fundsLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Fonlar yüklenemedi'**
  String get fundsLoadFailed;

  /// No description provided for @searchEllipsis.
  ///
  /// In tr, this message translates to:
  /// **'Ara'**
  String get searchEllipsis;

  /// No description provided for @clearSearch.
  ///
  /// In tr, this message translates to:
  /// **'Aramayı temizle'**
  String get clearSearch;

  /// No description provided for @pickStockPrompt.
  ///
  /// In tr, this message translates to:
  /// **'Listeden bir hisse seç ya da sembolünü yaz'**
  String get pickStockPrompt;

  /// No description provided for @pickStock.
  ///
  /// In tr, this message translates to:
  /// **'Hisse seç'**
  String get pickStock;

  /// No description provided for @pickStockTap.
  ///
  /// In tr, this message translates to:
  /// **'Hisse seçmek için dokun...'**
  String get pickStockTap;

  /// No description provided for @pickFundPrompt.
  ///
  /// In tr, this message translates to:
  /// **'Bir fon seç'**
  String get pickFundPrompt;

  /// No description provided for @pickFund.
  ///
  /// In tr, this message translates to:
  /// **'Fon seç'**
  String get pickFund;

  /// No description provided for @pickFundTap.
  ///
  /// In tr, this message translates to:
  /// **'Fon seç'**
  String get pickFundTap;

  /// No description provided for @noResults.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç bulunamadı'**
  String get noResults;

  /// No description provided for @priceNotAvailable.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat bilgisi yok'**
  String get priceNotAvailable;

  /// No description provided for @assetFallbackName.
  ///
  /// In tr, this message translates to:
  /// **'Varlık'**
  String get assetFallbackName;

  /// No description provided for @commodityHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn: Petrol (Brent)'**
  String get commodityHint;

  /// No description provided for @identityStock.
  ///
  /// In tr, this message translates to:
  /// **'Hisse'**
  String get identityStock;

  /// No description provided for @identityFund.
  ///
  /// In tr, this message translates to:
  /// **'Fon'**
  String get identityFund;

  /// No description provided for @identityGoldKind.
  ///
  /// In tr, this message translates to:
  /// **'Altın türü'**
  String get identityGoldKind;

  /// No description provided for @goldSearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Ara: çeyrek, 22 ayar, reşat…'**
  String get goldSearchHint;

  /// No description provided for @goldTypes.
  ///
  /// In tr, this message translates to:
  /// **'Altın türleri'**
  String get goldTypes;

  /// No description provided for @goldGroupGram.
  ///
  /// In tr, this message translates to:
  /// **'Gram'**
  String get goldGroupGram;

  /// No description provided for @goldGroupZiynet.
  ///
  /// In tr, this message translates to:
  /// **'Ziynet'**
  String get goldGroupZiynet;

  /// No description provided for @goldGroupSikke.
  ///
  /// In tr, this message translates to:
  /// **'Sikke'**
  String get goldGroupSikke;

  /// No description provided for @goldGroupOns.
  ///
  /// In tr, this message translates to:
  /// **'Ons'**
  String get goldGroupOns;

  /// No description provided for @goldUnitGram.
  ///
  /// In tr, this message translates to:
  /// **'gr'**
  String get goldUnitGram;

  /// No description provided for @commodityUnitPound.
  ///
  /// In tr, this message translates to:
  /// **'libre'**
  String get commodityUnitPound;

  /// No description provided for @commodityUnitBarrel.
  ///
  /// In tr, this message translates to:
  /// **'varil'**
  String get commodityUnitBarrel;

  /// No description provided for @commodityUnitMmbtu.
  ///
  /// In tr, this message translates to:
  /// **'MMBtu'**
  String get commodityUnitMmbtu;

  /// No description provided for @commodityOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer (sembol yaz)'**
  String get commodityOther;

  /// No description provided for @pickCommodityPrompt.
  ///
  /// In tr, this message translates to:
  /// **'Bir emtia seç ya da Diğer ile sembol yaz'**
  String get pickCommodityPrompt;

  /// No description provided for @pickCommodityTap.
  ///
  /// In tr, this message translates to:
  /// **'Emtia seç'**
  String get pickCommodityTap;

  /// No description provided for @commodityOtherSelected.
  ///
  /// In tr, this message translates to:
  /// **'Diğer (sembolü aşağıya yaz)'**
  String get commodityOtherSelected;

  /// No description provided for @commoditySelectedSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Seçili emtia: {name}. Değiştirmek için çift dokun.'**
  String commoditySelectedSemantics(String name);

  /// No description provided for @goldUnitOunce.
  ///
  /// In tr, this message translates to:
  /// **'ons'**
  String get goldUnitOunce;

  /// No description provided for @identityCurrency.
  ///
  /// In tr, this message translates to:
  /// **'Para birimi'**
  String get identityCurrency;

  /// No description provided for @identityCommodity.
  ///
  /// In tr, this message translates to:
  /// **'Emtia'**
  String get identityCommodity;

  /// No description provided for @noResultsFor.
  ///
  /// In tr, this message translates to:
  /// **'\"{q}\" bulunamadı'**
  String noResultsFor(String q);

  /// No description provided for @periodDaily.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get periodDaily;

  /// No description provided for @period1W.
  ///
  /// In tr, this message translates to:
  /// **'1 hf'**
  String get period1W;

  /// No description provided for @period1M.
  ///
  /// In tr, this message translates to:
  /// **'1 ay'**
  String get period1M;

  /// No description provided for @period3M.
  ///
  /// In tr, this message translates to:
  /// **'3 ay'**
  String get period3M;

  /// No description provided for @period6M.
  ///
  /// In tr, this message translates to:
  /// **'6 ay'**
  String get period6M;

  /// No description provided for @periodYtd.
  ///
  /// In tr, this message translates to:
  /// **'YB'**
  String get periodYtd;

  /// No description provided for @periodYtdLong.
  ///
  /// In tr, this message translates to:
  /// **'Yıl başından beri'**
  String get periodYtdLong;

  /// No description provided for @period1Y.
  ///
  /// In tr, this message translates to:
  /// **'1 yıl'**
  String get period1Y;

  /// No description provided for @assetPerformanceSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Performans: {name}'**
  String assetPerformanceSemantics(String name);

  /// No description provided for @setPriceAlert.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat alarmı kur'**
  String get setPriceAlert;

  /// No description provided for @priceHistoryFailed.
  ///
  /// In tr, this message translates to:
  /// **'Bu varlığın fiyat geçmişi şu an çekilemedi. Bağlantını kontrol edip tekrar dene.'**
  String get priceHistoryFailed;

  /// No description provided for @otherTab.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get otherTab;

  /// No description provided for @noResultsShort.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç yok.'**
  String get noResultsShort;

  /// No description provided for @compare.
  ///
  /// In tr, this message translates to:
  /// **'Karşılaştır'**
  String get compare;

  /// No description provided for @clearShort.
  ///
  /// In tr, this message translates to:
  /// **'Temizle'**
  String get clearShort;

  /// No description provided for @searchTickerOrName.
  ///
  /// In tr, this message translates to:
  /// **'Ticker veya isim ara…'**
  String get searchTickerOrName;

  /// No description provided for @myPortfolioTab.
  ///
  /// In tr, this message translates to:
  /// **'Portföyüm'**
  String get myPortfolioTab;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesabını silmek üzeresin'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem geri alınamaz.\n\nTüm portföy kayıtların, performans geçmişin ve ortaklık bağlantıların hemen ve kalıcı olarak silinecek.\n\nDevam etmek istiyor musun?'**
  String get deleteAccountBody;

  /// No description provided for @continueAction.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get continueAction;

  /// No description provided for @verifyIdentityTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kimliğini doğrula'**
  String get verifyIdentityTitle;

  /// No description provided for @verifyIdentityBody.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın Apple/Google ile açılmış. Silmeden önce aynı hesapla bir kez daha giriş yapman istenecek.'**
  String get verifyIdentityBody;

  /// No description provided for @confirmWithPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifrenle onayla'**
  String get confirmWithPassword;

  /// No description provided for @confirmWithPasswordBody.
  ///
  /// In tr, this message translates to:
  /// **'Güvenliğin için şifrenle onay vermen gerekiyor.'**
  String get confirmWithPasswordBody;

  /// No description provided for @deleteAccountSubscriptionNote.
  ///
  /// In tr, this message translates to:
  /// **'Not: App Store / Google Play aboneliğin hesap silinince kendiliğinden iptal olmaz. Yenilemeyi mağazanın abonelikler sayfasından kapat.'**
  String get deleteAccountSubscriptionNote;

  /// No description provided for @deleteAccountUpper.
  ///
  /// In tr, this message translates to:
  /// **'Hesabı sil'**
  String get deleteAccountUpper;

  /// No description provided for @accountDeletedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın silindi'**
  String get accountDeletedTitle;

  /// No description provided for @accountDeletedBody.
  ///
  /// In tr, this message translates to:
  /// **'Görüşmek üzere.'**
  String get accountDeletedBody;

  /// No description provided for @investmentDisclaimer.
  ///
  /// In tr, this message translates to:
  /// **'Yatırım Tavsiyesi Reddi'**
  String get investmentDisclaimer;

  /// No description provided for @close.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get close;

  /// No description provided for @feedbackTitle.
  ///
  /// In tr, this message translates to:
  /// **'Şikayet & tavsiye'**
  String get feedbackTitle;

  /// No description provided for @feedbackHint.
  ///
  /// In tr, this message translates to:
  /// **'Mesajını yaz…'**
  String get feedbackHint;

  /// No description provided for @send.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get send;

  /// No description provided for @deletingAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın siliniyor…'**
  String get deletingAccount;

  /// No description provided for @deletingAccountBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem birkaç saniye sürebilir. Uygulamayı kapatma.'**
  String get deletingAccountBody;

  /// No description provided for @diagnosticsUpper.
  ///
  /// In tr, this message translates to:
  /// **'Tanılama'**
  String get diagnosticsUpper;

  /// No description provided for @pushDiagnostics.
  ///
  /// In tr, this message translates to:
  /// **'Push teşhisi'**
  String get pushDiagnostics;

  /// No description provided for @pushDiagnosticsSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim zincirinin neresi kopuk; cihaz APNs/FCM token durumu'**
  String get pushDiagnosticsSubtitle;

  /// No description provided for @signalNotifications.
  ///
  /// In tr, this message translates to:
  /// **'Teknik sinyal bildirimleri'**
  String get signalNotifications;

  /// No description provided for @signalNotificationsSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'AL/SAT göstergesi tetiklendiğinde bildirim al'**
  String get signalNotificationsSubtitle;

  /// No description provided for @signalSettings.
  ///
  /// In tr, this message translates to:
  /// **'Sinyal ayarları'**
  String get signalSettings;

  /// No description provided for @priceAlerts.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat alarmları'**
  String get priceAlerts;

  /// No description provided for @partnerInviteNotifications.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklık daveti bildirimleri'**
  String get partnerInviteNotifications;

  /// No description provided for @partnerInviteNotificationsSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni ortaklık isteği geldiğinde bildirim al'**
  String get partnerInviteNotificationsSubtitle;

  /// No description provided for @canliEtkinlikAltBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Canlı etkinlikler'**
  String get canliEtkinlikAltBaslik;

  /// No description provided for @biometricLock.
  ///
  /// In tr, this message translates to:
  /// **'Biyometrik kilit'**
  String get biometricLock;

  /// No description provided for @biometricLockYontem.
  ///
  /// In tr, this message translates to:
  /// **'{yontem, select, faceId{Face ID ile kilitle} touchId{Touch ID ile kilitle} biyometrik{Biyometrik kilit} other{Ekran kilidiyle kilitle}}'**
  String biometricLockYontem(String yontem);

  /// No description provided for @downloadMyData.
  ///
  /// In tr, this message translates to:
  /// **'Verilerimi indir'**
  String get downloadMyData;

  /// No description provided for @downloadMyDataSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Hareketlerini Excel, tüm verilerini JSON olarak al'**
  String get downloadMyDataSubtitle;

  /// No description provided for @downloadMyDataExcel.
  ///
  /// In tr, this message translates to:
  /// **'Excel (tüm hareketler)'**
  String get downloadMyDataExcel;

  /// No description provided for @downloadMyDataExcelSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Her alış, satış ve temettü; tablo olarak açılır'**
  String get downloadMyDataExcelSubtitle;

  /// No description provided for @downloadMyDataJson.
  ///
  /// In tr, this message translates to:
  /// **'JSON (tüm veriler)'**
  String get downloadMyDataJson;

  /// No description provided for @downloadMyDataJsonSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Tüm kayıtlarının makine okunur tam kopyası'**
  String get downloadMyDataJsonSubtitle;

  /// No description provided for @deleteMyAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabımı sil'**
  String get deleteMyAccount;

  /// No description provided for @deleteMyAccountSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Tüm verilerin kalıcı olarak silinir'**
  String get deleteMyAccountSubtitle;

  /// No description provided for @contactUs.
  ///
  /// In tr, this message translates to:
  /// **'Bize ulaş'**
  String get contactUs;

  /// No description provided for @sssFonSoru.
  ///
  /// In tr, this message translates to:
  /// **'Fon fiyatım neden gün içinde değişmiyor?'**
  String get sssFonSoru;

  /// No description provided for @sssFonCevap.
  ///
  /// In tr, this message translates to:
  /// **'TEFAS fon fiyatını günde bir kez, iş günü akşamı açıklar. sandık o gün açıklanan fiyatı gösterir; fiyat gün içinde değişmez.'**
  String get sssFonCevap;

  /// No description provided for @sssSiklikSoru.
  ///
  /// In tr, this message translates to:
  /// **'Fiyatlar ne sıklıkta güncellenir?'**
  String get sssSiklikSoru;

  /// No description provided for @sssSiklikCevap.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama açıkken fiyatlar yaklaşık 30 saniyede bir yenilenir. Listeyi aşağı çekerek hemen yenileyebilirsin. Borsa kapalıyken son kapanış fiyatı görünür.'**
  String get sssSiklikCevap;

  /// No description provided for @sssKriptoSoru.
  ///
  /// In tr, this message translates to:
  /// **'Kripto fiyatları nereden geliyor?'**
  String get sssKriptoSoru;

  /// No description provided for @sssKriptoCevap.
  ///
  /// In tr, this message translates to:
  /// **'Kripto fiyatları Binance\'ten gelir ve hafta sonu dahil her gün güncellenir.'**
  String get sssKriptoCevap;

  /// No description provided for @sssVeriSoru.
  ///
  /// In tr, this message translates to:
  /// **'Verilerim nerede saklanıyor, nasıl silerim?'**
  String get sssVeriSoru;

  /// No description provided for @sssVeriCevap.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın ve portföyün sandık\'ın bulut sunucularında saklanır; hangi ülkede tutulduğu Yasal belgeler\'deki Aydınlatma Metni\'nde yazar. Profil › Hesap & Güvenlik\'ten verilerini indirebilir ya da hesabını tüm verileriyle silebilirsin.'**
  String get sssVeriCevap;

  /// No description provided for @sssOrtakSoru.
  ///
  /// In tr, this message translates to:
  /// **'Ortak portföy nasıl çalışır?'**
  String get sssOrtakSoru;

  /// No description provided for @sssOrtakCevap.
  ///
  /// In tr, this message translates to:
  /// **'Profil\'de Ortak portföy\'e dokun, kodunu yakınına gönder ya da onun kodunu gir. Onaydan sonra ikinizin portföyü tek ekranda birleşik görünür. İstediğin an ayrılabilirsin.'**
  String get sssOrtakCevap;

  /// No description provided for @sssPremiumSoru.
  ///
  /// In tr, this message translates to:
  /// **'Premium\'da neler var, nasıl iptal ederim?'**
  String get sssPremiumSoru;

  /// No description provided for @sssPremiumCevap.
  ///
  /// In tr, this message translates to:
  /// **'Premium\'un içeriği ve güncel fiyatı Profil\'deki Sandık Premium sayfasında yazar. Abonelik mağaza üzerinden yürür; iptal için App Store ya da Google Play\'deki abonelik ayarlarını kullan.'**
  String get sssPremiumCevap;

  /// No description provided for @sssBizeYaz.
  ///
  /// In tr, this message translates to:
  /// **'Çözülmedi mi? Bize yaz'**
  String get sssBizeYaz;

  /// No description provided for @replayTour.
  ///
  /// In tr, this message translates to:
  /// **'Tanıtım turunu yeniden izle'**
  String get replayTour;

  /// No description provided for @yasalBelgelerBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Yasal belgeler'**
  String get yasalBelgelerBaslik;

  /// No description provided for @yasalBelgelerAlt.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik, kullanım koşulları, KVKK, açık rıza, yatırım uyarısı'**
  String get yasalBelgelerAlt;

  /// No description provided for @feedbackDogrudanEposta.
  ///
  /// In tr, this message translates to:
  /// **'E-postayla yaz'**
  String get feedbackDogrudanEposta;

  /// No description provided for @legalUpper.
  ///
  /// In tr, this message translates to:
  /// **'Yasal'**
  String get legalUpper;

  /// No description provided for @privacyPolicy.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik Politikası'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicySubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Verilerin nasıl işleniyor'**
  String get privacyPolicySubtitle;

  /// No description provided for @termsOfUse.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım Koşulları'**
  String get termsOfUse;

  /// No description provided for @termsOfUseSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet sözleşmesi'**
  String get termsOfUseSubtitle;

  /// No description provided for @kvkkNotice.
  ///
  /// In tr, this message translates to:
  /// **'KVKK Aydınlatma Metni'**
  String get kvkkNotice;

  /// No description provided for @kvkkNoticeSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Kişisel veri işleme aydınlatması'**
  String get kvkkNoticeSubtitle;

  /// No description provided for @disclaimerSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Onayladığın yasal uyarı metnini görüntüle'**
  String get disclaimerSubtitle;

  /// No description provided for @themeSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{name} tema'**
  String themeSemantics(String name);

  /// No description provided for @baseCurrencySemantics.
  ///
  /// In tr, this message translates to:
  /// **'Baz para birimi {name}'**
  String baseCurrencySemantics(String name);

  /// No description provided for @levelSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{name} seviye'**
  String levelSemantics(String name);

  /// No description provided for @showAllDay.
  ///
  /// In tr, this message translates to:
  /// **'Gün boyu göster'**
  String get showAllDay;

  /// No description provided for @showAllDaySubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Kapalıyken yalnızca seçtiğin saat aralığında görünür.'**
  String get showAllDaySubtitle;

  /// No description provided for @displayWindow.
  ///
  /// In tr, this message translates to:
  /// **'Gösterim aralığı'**
  String get displayWindow;

  /// No description provided for @startTime.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş'**
  String get endTime;

  /// No description provided for @showOnWeekend.
  ///
  /// In tr, this message translates to:
  /// **'Hafta sonu da göster'**
  String get showOnWeekend;

  /// No description provided for @showOnWeekendSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Hafta sonu BIST kapalı. Yalnız hisse ve fon varsa son kapanış görünür; altın, döviz ya da kripto varsa canlı kalır.'**
  String get showOnWeekendSubtitle;

  /// No description provided for @showAmounts.
  ///
  /// In tr, this message translates to:
  /// **'Tutarları göster'**
  String get showAmounts;

  /// No description provided for @showAmountsSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Kilit ekranında ve Canlı Etkinlik\'te tutarlar görünür. Kilit ekranı herkese açık olduğu için varsayılan kapalı.'**
  String get showAmountsSubtitle;

  /// No description provided for @lockWidgetHowTo.
  ///
  /// In tr, this message translates to:
  /// **'Kilit ekranına da ekleyebilirsin: kilit ekranına basılı tut → Özelleştir → Kilit Ekranı → widget alanına dokun → sandık.'**
  String get lockWidgetHowTo;

  /// No description provided for @anaEkranWidgetBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Ana ekran widget\'ı'**
  String get anaEkranWidgetBaslik;

  /// No description provided for @anaEkranaWidgetEkle.
  ///
  /// In tr, this message translates to:
  /// **'Ana ekrana widget ekle'**
  String get anaEkranaWidgetEkle;

  /// No description provided for @anaEkranWidgetHowTo.
  ///
  /// In tr, this message translates to:
  /// **'Ana ekrana eklemek için: ana ekranda boş bir yere basılı tut → + simgesine dokun → sandık\'ı seç.'**
  String get anaEkranWidgetHowTo;

  /// No description provided for @partnerActivityNotifications.
  ///
  /// In tr, this message translates to:
  /// **'Ortak hareketi bildirimleri'**
  String get partnerActivityNotifications;

  /// No description provided for @partnerActivityNotificationsSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Ortağın portföyüne ekleme yaptığında günlük özette an'**
  String get partnerActivityNotificationsSubtitle;

  /// No description provided for @summaryPushTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dönem özeti bildirimleri'**
  String get summaryPushTitle;

  /// No description provided for @watchlistSortMine.
  ///
  /// In tr, this message translates to:
  /// **'Benim sıram'**
  String get watchlistSortMine;

  /// No description provided for @watchlistSortGainers.
  ///
  /// In tr, this message translates to:
  /// **'En çok yükselen'**
  String get watchlistSortGainers;

  /// No description provided for @watchlistSortLosers.
  ///
  /// In tr, this message translates to:
  /// **'En çok düşen'**
  String get watchlistSortLosers;

  /// No description provided for @watchlistSortMineHint.
  ///
  /// In tr, this message translates to:
  /// **'Uzun basıp sürükleyerek sırala'**
  String get watchlistSortMineHint;

  /// No description provided for @watchlistSortChangeHint.
  ///
  /// In tr, this message translates to:
  /// **'Seçili dönemin değişimine göre'**
  String get watchlistSortChangeHint;

  /// No description provided for @watchlistSortSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Sıralama: {secim}'**
  String watchlistSortSemantics(String secim);

  /// No description provided for @watchlistMoveUp.
  ///
  /// In tr, this message translates to:
  /// **'Yukarı taşı'**
  String get watchlistMoveUp;

  /// No description provided for @watchlistMoveDown.
  ///
  /// In tr, this message translates to:
  /// **'Aşağı taşı'**
  String get watchlistMoveDown;

  /// No description provided for @summaryPushSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık ve aylık portföy özetin. Ayın enflasyon duyurusu bundan ayrı gelir'**
  String get summaryPushSubtitle;

  /// No description provided for @quietHours.
  ///
  /// In tr, this message translates to:
  /// **'Sessiz saatler'**
  String get quietHours;

  /// No description provided for @biometricLockSubtitleIos.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamayı açarken Face ID ya da şifre iste'**
  String get biometricLockSubtitleIos;

  /// No description provided for @biometricLockSubtitleAndroid.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamayı açarken parmak izi ya da ekran kilidi iste'**
  String get biometricLockSubtitleAndroid;

  /// No description provided for @doneTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı'**
  String get doneTitle;

  /// No description provided for @alreadyPartners.
  ///
  /// In tr, this message translates to:
  /// **'Zaten ortaksınız'**
  String get alreadyPartners;

  /// No description provided for @ownCode.
  ///
  /// In tr, this message translates to:
  /// **'Kendi kodun'**
  String get ownCode;

  /// No description provided for @expiredTitle.
  ///
  /// In tr, this message translates to:
  /// **'Süresi doldu'**
  String get expiredTitle;

  /// No description provided for @waitABit.
  ///
  /// In tr, this message translates to:
  /// **'Biraz bekle'**
  String get waitABit;

  /// No description provided for @somethingWentWrong.
  ///
  /// In tr, this message translates to:
  /// **'Bir sorun oluştu'**
  String get somethingWentWrong;

  /// No description provided for @cancelInviteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklık isteğini iptal et'**
  String get cancelInviteTitle;

  /// No description provided for @cancelInviteBody.
  ///
  /// In tr, this message translates to:
  /// **'Gönderdiğin ortaklık isteğini iptal etmek istediğine emin misin?'**
  String get cancelInviteBody;

  /// No description provided for @yesCancel.
  ///
  /// In tr, this message translates to:
  /// **'Evet, iptal et'**
  String get yesCancel;

  /// No description provided for @settingsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settingsTitle;

  /// No description provided for @partnerActionsUpper.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklık işlemleri'**
  String get partnerActionsUpper;

  /// No description provided for @myPartnersUpper.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklarım'**
  String get myPartnersUpper;

  /// No description provided for @generateInviteCode.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodu üret'**
  String get generateInviteCode;

  /// No description provided for @shareInviteCode.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodunu paylaş'**
  String get shareInviteCode;

  /// No description provided for @generateInviteCodeBody.
  ///
  /// In tr, this message translates to:
  /// **'Kodu ortağına gönder. Ortağın kodu girince sana onay isteği gelir.'**
  String get generateInviteCodeBody;

  /// No description provided for @enterPartnerCode.
  ///
  /// In tr, this message translates to:
  /// **'Ortak kodunu gir'**
  String get enterPartnerCode;

  /// No description provided for @enterPartnerCodeBody.
  ///
  /// In tr, this message translates to:
  /// **'Ortağının sana gönderdiği kodu gir (örn: KRHNJ-8P2SW). Onay vermesi beklenir.'**
  String get enterPartnerCodeBody;

  /// No description provided for @tooManyAttempts.
  ///
  /// In tr, this message translates to:
  /// **'Çok fazla deneme. {wait} sonra tekrar deneyebilirsin.'**
  String tooManyAttempts(String wait);

  /// No description provided for @awaitingApproval.
  ///
  /// In tr, this message translates to:
  /// **'{name} onayı bekleniyor...'**
  String awaitingApproval(String name);

  /// No description provided for @removePartnerSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Ortağı sil'**
  String get removePartnerSemantics;

  /// No description provided for @removePartnerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklığı kaldır'**
  String get removePartnerTitle;

  /// No description provided for @removePartnerBody.
  ///
  /// In tr, this message translates to:
  /// **'{name} ile ortaklığı kaldırmak istediğine emin misin?'**
  String removePartnerBody(String name);

  /// No description provided for @removeWord.
  ///
  /// In tr, this message translates to:
  /// **'Kaldır'**
  String get removeWord;

  /// No description provided for @pendingRequestsUpper.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyen ortaklık istekleri'**
  String get pendingRequestsUpper;

  /// No description provided for @wantsToPartner.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklık istiyor'**
  String get wantsToPartner;

  /// No description provided for @rejectRequest.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklık isteğini reddet'**
  String get rejectRequest;

  /// No description provided for @acceptRequest.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklık isteğini kabul et'**
  String get acceptRequest;

  /// No description provided for @sandikPremium.
  ///
  /// In tr, this message translates to:
  /// **'Sandık Premium'**
  String get sandikPremium;

  /// No description provided for @codeCopied.
  ///
  /// In tr, this message translates to:
  /// **'Kod üretildi ve panoya kopyalandı'**
  String get codeCopied;

  /// No description provided for @tooManyFailedAttempts.
  ///
  /// In tr, this message translates to:
  /// **'Çok fazla başarısız deneme.\n{wait} sonra tekrar deneyebilirsin.'**
  String tooManyFailedAttempts(String wait);

  /// No description provided for @partnershipCreated.
  ///
  /// In tr, this message translates to:
  /// **'{name} ile ortaklık kuruldu.'**
  String partnershipCreated(String name);

  /// No description provided for @requestRejected.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklık isteği reddedildi.'**
  String get requestRejected;

  /// No description provided for @requestCancelled.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklık isteği iptal edildi.'**
  String get requestCancelled;

  /// No description provided for @partnershipAccepted.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklık kabul edildi.'**
  String get partnershipAccepted;

  /// No description provided for @sendingEllipsis.
  ///
  /// In tr, this message translates to:
  /// **'Gönderiliyor...'**
  String get sendingEllipsis;

  /// No description provided for @waitFor.
  ///
  /// In tr, this message translates to:
  /// **'Bekle: {wait}'**
  String waitFor(String wait);

  /// No description provided for @requestPartnership.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklık iste'**
  String get requestPartnership;

  /// No description provided for @generateCode.
  ///
  /// In tr, this message translates to:
  /// **'Kod üret'**
  String get generateCode;

  /// No description provided for @tabChart.
  ///
  /// In tr, this message translates to:
  /// **'Grafik'**
  String get tabChart;

  /// No description provided for @tabSummary.
  ///
  /// In tr, this message translates to:
  /// **'Özet'**
  String get tabSummary;

  /// No description provided for @modeInfoSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{mode} modu hakkında bilgi'**
  String modeInfoSemantics(String mode);

  /// No description provided for @noChartData.
  ///
  /// In tr, this message translates to:
  /// **'Grafik verisi yok'**
  String get noChartData;

  /// No description provided for @noAssetsYetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz varlığın yok'**
  String get noAssetsYetTitle;

  /// No description provided for @noAssetsOfTypeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Portföyünde {type} yok'**
  String noAssetsOfTypeTitle(String type);

  /// No description provided for @noAssetsChartBody.
  ///
  /// In tr, this message translates to:
  /// **'Varlık ekledikçe portföyünün performansı burada grafiğe dönüşecek.'**
  String get noAssetsChartBody;

  /// No description provided for @noAssetsOfTypeChartBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu türden bir varlık eklediğinde performansı burada görünecek. Başka bir tür seçebilirsin.'**
  String get noAssetsOfTypeChartBody;

  /// No description provided for @noHistoryAllBody.
  ///
  /// In tr, this message translates to:
  /// **'Portföyündeki varlıkların fiyat geçmişi izlenmiyor; değerleri toplamda görünür ama zaman grafiği çizilemiyor.'**
  String get noHistoryAllBody;

  /// No description provided for @youngPortfolioTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönem için henüz geçmiş yok'**
  String get youngPortfolioTitle;

  /// No description provided for @youngPortfolioBody.
  ///
  /// In tr, this message translates to:
  /// **'Portföyün seçtiğin dönemden daha yeni. Grafik işlem günleri geçtikçe dolacak. Bugünkü hareketi “Bugün” görünümünde görebilirsin.'**
  String get youngPortfolioBody;

  /// No description provided for @forceUpdateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Güncelleme gerekli'**
  String get forceUpdateTitle;

  /// No description provided for @forceUpdateBody.
  ///
  /// In tr, this message translates to:
  /// **'Sandık\'ın bu sürümü artık desteklenmiyor. Devam etmek için uygulamayı güncelle; verilerin yerinde.'**
  String get forceUpdateBody;

  /// No description provided for @forceUpdateButton.
  ///
  /// In tr, this message translates to:
  /// **'Güncelle'**
  String get forceUpdateButton;

  /// No description provided for @serverMovedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sandık yenilendi'**
  String get serverMovedTitle;

  /// No description provided for @serverMovedBodyAndroid.
  ///
  /// In tr, this message translates to:
  /// **'Daha hızlı sunucumuza geçtik. Devam etmek için uygulamayı kapatıp yeniden aç. Bir kez giriş yapman istenecek; şifren ve verilerin aynı.'**
  String get serverMovedBodyAndroid;

  /// No description provided for @serverMovedBodyIos.
  ///
  /// In tr, this message translates to:
  /// **'Daha hızlı sunucumuza geçtik. Devam etmek için uygulamayı kapatıp (yukarı kaydırarak) yeniden aç. Bir kez giriş yapman istenecek; şifren ve verilerin aynı.'**
  String get serverMovedBodyIos;

  /// No description provided for @serverMovedCloseButton.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamayı kapat'**
  String get serverMovedCloseButton;

  /// No description provided for @noHistoryTypeBody.
  ///
  /// In tr, this message translates to:
  /// **'{type} için fiyat geçmişi izlenmiyor. Değeri portföy toplamına dahil, ama zaman grafiği çizilemiyor.'**
  String noHistoryTypeBody(String type);

  /// No description provided for @simModeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü portföyle'**
  String get simModeTitle;

  /// No description provided for @simModeBody.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü portföyünü dönem boyunca hiç değiştirmeden tutsaydın grafik böyle olurdu. Geçmiş alım ve satışlar yok sayılır.'**
  String get simModeBody;

  /// No description provided for @chartDataFailed.
  ///
  /// In tr, this message translates to:
  /// **'Grafik verisi alınamadı'**
  String get chartDataFailed;

  /// No description provided for @chartDataFailedBody.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat geçmişi şu an getirilemedi. Bağlantını kontrol edip tekrar deneyebilirsin.'**
  String get chartDataFailedBody;

  /// No description provided for @changeByTypeUpper.
  ///
  /// In tr, this message translates to:
  /// **'Türe göre · fiyat etkisi'**
  String get changeByTypeUpper;

  /// No description provided for @noData.
  ///
  /// In tr, this message translates to:
  /// **'Veri yok'**
  String get noData;

  /// No description provided for @tooltipReturn.
  ///
  /// In tr, this message translates to:
  /// **'\nGetiri '**
  String get tooltipReturn;

  /// No description provided for @tooltipBuy.
  ///
  /// In tr, this message translates to:
  /// **'\nAlım  +'**
  String get tooltipBuy;

  /// No description provided for @tooltipSell.
  ///
  /// In tr, this message translates to:
  /// **'\nSatış −'**
  String get tooltipSell;

  /// No description provided for @tooltipNet.
  ///
  /// In tr, this message translates to:
  /// **'\nNet '**
  String get tooltipNet;

  /// No description provided for @tooltipInvested.
  ///
  /// In tr, this message translates to:
  /// **'\nToplam yatırım '**
  String get tooltipInvested;

  /// Grafik crosshair: çubuğa düşen alım işlemi — zaman ve birim fiyat.
  ///
  /// In tr, this message translates to:
  /// **'Alım {when} · {price}'**
  String chartTxBuy(String when, String price);

  /// No description provided for @chartTxSell.
  ///
  /// In tr, this message translates to:
  /// **'Satış {when} · {price}'**
  String chartTxSell(String when, String price);

  /// No description provided for @crosshairNetBuy.
  ///
  /// In tr, this message translates to:
  /// **'Net alım +{amount}'**
  String crosshairNetBuy(String amount);

  /// No description provided for @crosshairNetSell.
  ///
  /// In tr, this message translates to:
  /// **'Net satış −{amount}'**
  String crosshairNetSell(String amount);

  /// No description provided for @crosshairNetFlat.
  ///
  /// In tr, this message translates to:
  /// **'Net değişim yok'**
  String get crosshairNetFlat;

  /// No description provided for @crosshairTxCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} işlem'**
  String crosshairTxCount(int count);

  /// No description provided for @crosshairBuySellDetail.
  ///
  /// In tr, this message translates to:
  /// **'Alım {buy} · Satış {sell}'**
  String crosshairBuySellDetail(String buy, String sell);

  /// No description provided for @performanceTitle.
  ///
  /// In tr, this message translates to:
  /// **'Performans'**
  String get performanceTitle;

  /// No description provided for @intervalWeekly.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık'**
  String get intervalWeekly;

  /// No description provided for @intervalMonthly.
  ///
  /// In tr, this message translates to:
  /// **'Aylık'**
  String get intervalMonthly;

  /// No description provided for @intervalYearly.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık'**
  String get intervalYearly;

  /// No description provided for @lastNWeeksNet.
  ///
  /// In tr, this message translates to:
  /// **'son {n} hafta · net'**
  String lastNWeeksNet(int n);

  /// No description provided for @lastNMonthsNet.
  ///
  /// In tr, this message translates to:
  /// **'son {n} ay · net'**
  String lastNMonthsNet(int n);

  /// No description provided for @lastNYearsNet.
  ///
  /// In tr, this message translates to:
  /// **'son {n} yıl · net'**
  String lastNYearsNet(int n);

  /// No description provided for @avgContributingWeek.
  ///
  /// In tr, this message translates to:
  /// **'Katkı yaptığın hafta ortalaması'**
  String get avgContributingWeek;

  /// No description provided for @avgContributingMonth.
  ///
  /// In tr, this message translates to:
  /// **'Katkı yaptığın ay ortalaması'**
  String get avgContributingMonth;

  /// No description provided for @avgContributingYear.
  ///
  /// In tr, this message translates to:
  /// **'Katkı yaptığın yıl ortalaması'**
  String get avgContributingYear;

  /// No description provided for @vsLastWeek.
  ///
  /// In tr, this message translates to:
  /// **'Geçen haftaya göre'**
  String get vsLastWeek;

  /// No description provided for @vsLastMonth.
  ///
  /// In tr, this message translates to:
  /// **'Geçen aya göre'**
  String get vsLastMonth;

  /// No description provided for @vsLastYear.
  ///
  /// In tr, this message translates to:
  /// **'Geçen yıla göre'**
  String get vsLastYear;

  /// No description provided for @ongoingWeek.
  ///
  /// In tr, this message translates to:
  /// **', devam eden hafta'**
  String get ongoingWeek;

  /// No description provided for @ongoingMonth.
  ///
  /// In tr, this message translates to:
  /// **', devam eden ay'**
  String get ongoingMonth;

  /// No description provided for @ongoingYear.
  ///
  /// In tr, this message translates to:
  /// **', devam eden yıl'**
  String get ongoingYear;

  /// No description provided for @trendUpWeek.
  ///
  /// In tr, this message translates to:
  /// **'Son hafta önceki katkılarının üzerinde.'**
  String get trendUpWeek;

  /// No description provided for @trendUpMonth.
  ///
  /// In tr, this message translates to:
  /// **'Son ay önceki katkılarının üzerinde.'**
  String get trendUpMonth;

  /// No description provided for @trendUpYear.
  ///
  /// In tr, this message translates to:
  /// **'Son yıl önceki katkılarının üzerinde.'**
  String get trendUpYear;

  /// No description provided for @trendDownWeek.
  ///
  /// In tr, this message translates to:
  /// **'Son hafta önceki katkılarının altında.'**
  String get trendDownWeek;

  /// No description provided for @trendDownMonth.
  ///
  /// In tr, this message translates to:
  /// **'Son ay önceki katkılarının altında.'**
  String get trendDownMonth;

  /// No description provided for @trendDownYear.
  ///
  /// In tr, this message translates to:
  /// **'Son yıl önceki katkılarının altında.'**
  String get trendDownYear;

  /// No description provided for @trendFlatWeek.
  ///
  /// In tr, this message translates to:
  /// **'Katkın haftadan haftaya istikrarlı.'**
  String get trendFlatWeek;

  /// No description provided for @trendFlatMonth.
  ///
  /// In tr, this message translates to:
  /// **'Katkın aydan aya istikrarlı.'**
  String get trendFlatMonth;

  /// No description provided for @trendFlatYear.
  ///
  /// In tr, this message translates to:
  /// **'Katkın yıldan yıla istikrarlı.'**
  String get trendFlatYear;

  /// No description provided for @biggestMoverToday.
  ///
  /// In tr, this message translates to:
  /// **'Günün en çok hareket edeni'**
  String get biggestMoverToday;

  /// No description provided for @weekExtremes.
  ///
  /// In tr, this message translates to:
  /// **'Haftanın uçları'**
  String get weekExtremes;

  /// No description provided for @lastMonthPeriod.
  ///
  /// In tr, this message translates to:
  /// **'son 1 ay'**
  String get lastMonthPeriod;

  /// No description provided for @last6MonthsPeriod.
  ///
  /// In tr, this message translates to:
  /// **'son 6 ay'**
  String get last6MonthsPeriod;

  /// No description provided for @ytdExtremes.
  ///
  /// In tr, this message translates to:
  /// **'Yılın uçları'**
  String get ytdExtremes;

  /// No description provided for @ytdPeriod.
  ///
  /// In tr, this message translates to:
  /// **'yıl başından beri'**
  String get ytdPeriod;

  /// No description provided for @sixMonthExtremes.
  ///
  /// In tr, this message translates to:
  /// **'Altı ayın uçları'**
  String get sixMonthExtremes;

  /// No description provided for @lastYearPeriod.
  ///
  /// In tr, this message translates to:
  /// **'son 1 yıl'**
  String get lastYearPeriod;

  /// No description provided for @yearCurve.
  ///
  /// In tr, this message translates to:
  /// **'Yıl eğrisi'**
  String get yearCurve;

  /// No description provided for @last3MonthsPeriod.
  ///
  /// In tr, this message translates to:
  /// **'son 3 ay'**
  String get last3MonthsPeriod;

  /// No description provided for @threeMonthExtremes.
  ///
  /// In tr, this message translates to:
  /// **'Üç ayın uçları'**
  String get threeMonthExtremes;

  /// No description provided for @last5YearsPeriod.
  ///
  /// In tr, this message translates to:
  /// **'son 5 yıl'**
  String get last5YearsPeriod;

  /// No description provided for @fiveYearExtremes.
  ///
  /// In tr, this message translates to:
  /// **'Beş yılın uçları'**
  String get fiveYearExtremes;

  /// No description provided for @fiveYearCurve.
  ///
  /// In tr, this message translates to:
  /// **'Beş yıl eğrisi'**
  String get fiveYearCurve;

  /// No description provided for @moneyReturnPeriod.
  ///
  /// In tr, this message translates to:
  /// **'Paranın getirisi · {period}'**
  String moneyReturnPeriod(String period);

  /// No description provided for @whereItCameFrom.
  ///
  /// In tr, this message translates to:
  /// **'Nereden geldi'**
  String get whereItCameFrom;

  /// No description provided for @periodStart.
  ///
  /// In tr, this message translates to:
  /// **'Dönem başı'**
  String get periodStart;

  /// No description provided for @commissionPaid.
  ///
  /// In tr, this message translates to:
  /// **'Ödenen komisyon'**
  String get commissionPaid;

  /// No description provided for @contributionNotReturn.
  ///
  /// In tr, this message translates to:
  /// **'Yüzde yalnızca fiyat etkisinden hesaplanır. Nakit temettü de getiriye dahildir; cebine girdiği için köprüde ayrı satırda, çıkış olarak durur.'**
  String get contributionNotReturn;

  /// No description provided for @annualRatePct.
  ///
  /// In tr, this message translates to:
  /// **'{pct} yıllık'**
  String annualRatePct(String pct);

  /// No description provided for @periodTotalPct.
  ///
  /// In tr, this message translates to:
  /// **'Dönem toplamı {pct}'**
  String periodTotalPct(String pct);

  /// No description provided for @periodCourse.
  ///
  /// In tr, this message translates to:
  /// **'Dönem içi seyir'**
  String get periodCourse;

  /// No description provided for @greenDaysOfTotal.
  ///
  /// In tr, this message translates to:
  /// **'{total} işlem gününün {up}\'ü artıda kapandı.'**
  String greenDaysOfTotal(int total, int up);

  /// No description provided for @againstInflation.
  ///
  /// In tr, this message translates to:
  /// **'Enflasyona karşı'**
  String get againstInflation;

  /// No description provided for @nominalReturn.
  ///
  /// In tr, this message translates to:
  /// **'Senin getirin'**
  String get nominalReturn;

  /// TÜFE karşılaştırmasının gerçek pencere uçları
  ///
  /// In tr, this message translates to:
  /// **'Ölçüm aralığı: {start} - {end}'**
  String cpiWindowRange(String start, String end);

  /// Tek aylık TÜFE karşılaştırmasının ölçtüğü ay
  ///
  /// In tr, this message translates to:
  /// **'Ölçülen ay: {month}'**
  String cpiWindowMonth(String month);

  /// No description provided for @periodCpi.
  ///
  /// In tr, this message translates to:
  /// **'Enflasyon (TÜFE)'**
  String get periodCpi;

  /// No description provided for @realReturn.
  ///
  /// In tr, this message translates to:
  /// **'Reel getiri'**
  String get realReturn;

  /// No description provided for @cpiNotLoaded.
  ///
  /// In tr, this message translates to:
  /// **'TÜFE verisi henüz yüklenmedi.'**
  String get cpiNotLoaded;

  /// No description provided for @cpiNotLoadedBody.
  ///
  /// In tr, this message translates to:
  /// **'Enflasyon endeksi geldiğinde portföyünün reel getirisi burada görünecek. Tahmini bir sayı gösterilmiyor.'**
  String get cpiNotLoadedBody;

  /// No description provided for @allocationChange.
  ///
  /// In tr, this message translates to:
  /// **'Dağılım değişimi'**
  String get allocationChange;

  /// No description provided for @sixMonthComparison.
  ///
  /// In tr, this message translates to:
  /// **'Altı aylık karşılaştırma'**
  String get sixMonthComparison;

  /// No description provided for @portfolioCharacter.
  ///
  /// In tr, this message translates to:
  /// **'Portföyünün karakteri'**
  String get portfolioCharacter;

  /// No description provided for @mostPatientAsset.
  ///
  /// In tr, this message translates to:
  /// **'En sabırlı varlığın'**
  String get mostPatientAsset;

  /// No description provided for @nDays.
  ///
  /// In tr, this message translates to:
  /// **'{n} gün'**
  String nDays(int n);

  /// No description provided for @shareSummary.
  ///
  /// In tr, this message translates to:
  /// **'Özetini paylaş'**
  String get shareSummary;

  /// No description provided for @savingDiscipline.
  ///
  /// In tr, this message translates to:
  /// **'Birikim disiplinin'**
  String get savingDiscipline;

  /// No description provided for @noNewMoney.
  ///
  /// In tr, this message translates to:
  /// **'Bu pencerede portföyüne yeni para girmemiş.'**
  String get noNewMoney;

  /// No description provided for @highestWord.
  ///
  /// In tr, this message translates to:
  /// **'En yüksek'**
  String get highestWord;

  /// No description provided for @contributingPeriods.
  ///
  /// In tr, this message translates to:
  /// **'Katkı yapılan dönem'**
  String get contributingPeriods;

  /// No description provided for @portfolioHealthPeriod.
  ///
  /// In tr, this message translates to:
  /// **'Portföy sağlığı · {period}'**
  String portfolioHealthPeriod(String period);

  /// No description provided for @maxDrawdown.
  ///
  /// In tr, this message translates to:
  /// **'En büyük düşüş'**
  String get maxDrawdown;

  /// No description provided for @volatility.
  ///
  /// In tr, this message translates to:
  /// **'Oynaklık'**
  String get volatility;

  /// No description provided for @volatilityBody.
  ///
  /// In tr, this message translates to:
  /// **'Portföyünün değeri yıl boyunca ortalama bu ölçüde dalgalandı. Yüksek olması iyi ya da kötü değil; daha çok inip çıktığı anlamına gelir.'**
  String get volatilityBody;

  /// No description provided for @concentration.
  ///
  /// In tr, this message translates to:
  /// **'Yoğunlaşma'**
  String get concentration;

  /// No description provided for @moneyReturnAnnual.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıçtan beri (yıllık)'**
  String get moneyReturnAnnual;

  /// No description provided for @xirrBody.
  ///
  /// In tr, this message translates to:
  /// **'Yatırdığın paranın yıllık bileşik getirisi. Hesap, parayı hangi tarihlerde yatırdığını dikkate alır.'**
  String get xirrBody;

  /// No description provided for @periodMarketReturnLabel.
  ///
  /// In tr, this message translates to:
  /// **'Seçili dönemin getirisi'**
  String get periodMarketReturnLabel;

  /// No description provided for @xirrVsMarketBody.
  ///
  /// In tr, this message translates to:
  /// **'İki sayı çelişmez: üstteki ilk alımından bugüne, alım zamanlarını da hesaba katarak ölçer; alttaki yalnızca seçili dönemde piyasanın hareketini ölçer.'**
  String get xirrVsMarketBody;

  /// No description provided for @advancedMetricsYear.
  ///
  /// In tr, this message translates to:
  /// **'İleri metrikler · son 1 yıl'**
  String get advancedMetricsYear;

  /// No description provided for @notEnoughHistory.
  ///
  /// In tr, this message translates to:
  /// **'{period} için yeterli geçmiş yok'**
  String notEnoughHistory(String period);

  /// No description provided for @notEnoughHistoryBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönem dolduğunda özet kendiliğinden görünür.'**
  String get notEnoughHistoryBody;

  /// No description provided for @nAssetsPeriod.
  ///
  /// In tr, this message translates to:
  /// **'{count} varlık · {period}'**
  String nAssetsPeriod(int count, String period);

  /// No description provided for @chartLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Grafik yüklenemedi.'**
  String get chartLoadFailed;

  /// No description provided for @notEnoughPriceHistory.
  ///
  /// In tr, this message translates to:
  /// **'Grafik için yeterli fiyat geçmişi yok.'**
  String get notEnoughPriceHistory;

  /// No description provided for @portfolioLineInfoDaily.
  ///
  /// In tr, this message translates to:
  /// **'Günlük görünümde {name} çizgisi gerçek değerini gösterir: Performans ekranındaki günlük grafiğin aynısı.'**
  String portfolioLineInfoDaily(String name);

  /// No description provided for @portfolioLineInfoSim.
  ///
  /// In tr, this message translates to:
  /// **'Bu çizgi bugünkü varlıklarını dönem başından tutsaydın ne olurdu, onu gösterir; gerçekleşmiş getirin değildir.'**
  String get portfolioLineInfoSim;

  /// No description provided for @addToPortfolioSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{name} portföyüme ekle'**
  String addToPortfolioSemantics(String name);

  /// No description provided for @noWatchlistYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz izlediğin varlık yok'**
  String get noWatchlistYet;

  /// No description provided for @noWatchlistBody.
  ///
  /// In tr, this message translates to:
  /// **'Almadan önce takibe al. Fiyatını portföyüne dokunmadan izle.'**
  String get noWatchlistBody;

  /// No description provided for @addToWatchlist.
  ///
  /// In tr, this message translates to:
  /// **'Takibe varlık ekle'**
  String get addToWatchlist;

  /// No description provided for @notInPortfolioNote.
  ///
  /// In tr, this message translates to:
  /// **'Bu varlıklar portföyüne dahil değildir.'**
  String get notInPortfolioNote;

  /// No description provided for @addAssetsToCompare.
  ///
  /// In tr, this message translates to:
  /// **'Karşılaştırmak için varlık ekle'**
  String get addAssetsToCompare;

  /// No description provided for @addAssetsToCompareBody.
  ///
  /// In tr, this message translates to:
  /// **'Portföyünde olmayan varlıkları da ekleyebilirsin.'**
  String get addAssetsToCompareBody;

  /// No description provided for @inMyPortfolio.
  ///
  /// In tr, this message translates to:
  /// **'Portföyümde'**
  String get inMyPortfolio;

  /// No description provided for @noDataShort.
  ///
  /// In tr, this message translates to:
  /// **'veri yok'**
  String get noDataShort;

  /// No description provided for @addToMyPortfolio.
  ///
  /// In tr, this message translates to:
  /// **'Portföyüme ekle'**
  String get addToMyPortfolio;

  /// No description provided for @comparisonDisclaimer.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş performans gelecek getiri için gösterge değildir. Grafikteki değerler dönem başına göre yüzde değişimi gösterir; komisyon, vergi ve temettü dahil değildir.'**
  String get comparisonDisclaimer;

  /// No description provided for @searchAssetsHint.
  ///
  /// In tr, this message translates to:
  /// **'Hisse, fon, altın veya endeks ara'**
  String get searchAssetsHint;

  /// No description provided for @noResultsFound.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç bulunamadı'**
  String get noResultsFound;

  /// No description provided for @portfolioSeriesNote.
  ///
  /// In tr, this message translates to:
  /// **'Portföyler hesaplanan serilerdir, piyasada kote değiller. Getirileri, tıpkı bir varlık gibi dönem başına göre yüzde olarak çizilir.'**
  String get portfolioSeriesNote;

  /// No description provided for @portfolioActivityTitle.
  ///
  /// In tr, this message translates to:
  /// **'Portföy hareketleri'**
  String get portfolioActivityTitle;

  /// No description provided for @clearFilters.
  ///
  /// In tr, this message translates to:
  /// **'Filtreleri temizle'**
  String get clearFilters;

  /// No description provided for @watchlistRowUp.
  ///
  /// In tr, this message translates to:
  /// **'artış {pct}'**
  String watchlistRowUp(String pct);

  /// No description provided for @watchlistRowDown.
  ///
  /// In tr, this message translates to:
  /// **'düşüş {pct}'**
  String watchlistRowDown(String pct);

  /// No description provided for @watchlistRowFollowing.
  ///
  /// In tr, this message translates to:
  /// **'takip ediliyor'**
  String get watchlistRowFollowing;

  /// Takip satırındaki mini çizginin penceresi; satırın yüzdesi seçili dönemi anlatır, çizgi hep son 1 ayı.
  ///
  /// In tr, this message translates to:
  /// **'1 ay'**
  String get watchlistSparklineWindow;

  /// No description provided for @watchlistPeriodSinceAdded.
  ///
  /// In tr, this message translates to:
  /// **'Eklediğimden beri'**
  String get watchlistPeriodSinceAdded;

  /// Takip satırında yüzdenin altı. tarih ekiyle gelir: 12 Eyl'den
  ///
  /// In tr, this message translates to:
  /// **'{tarih} beri'**
  String watchlistSinceDate(String tarih);

  /// No description provided for @watchlistRowSinceUp.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} beri {pct} arttı'**
  String watchlistRowSinceUp(String tarih, String pct);

  /// No description provided for @watchlistRowSinceDown.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} beri {pct} düştü'**
  String watchlistRowSinceDown(String tarih, String pct);

  /// No description provided for @watchlistRowSinceFlat.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} beri değişmedi'**
  String watchlistRowSinceFlat(String tarih);

  /// No description provided for @watchlistRowSinceUnknown.
  ///
  /// In tr, this message translates to:
  /// **'eklendiği günün kapanışı bulunamadı'**
  String get watchlistRowSinceUnknown;

  /// No description provided for @notificationsNewCount.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 yeni bildirim} other{{count} yeni bildirim}}'**
  String notificationsNewCount(int count);

  /// No description provided for @signOutAction.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yap'**
  String get signOutAction;

  /// No description provided for @baseCurrencyNameLira.
  ///
  /// In tr, this message translates to:
  /// **'Lira'**
  String get baseCurrencyNameLira;

  /// No description provided for @baseCurrencyNameDollar.
  ///
  /// In tr, this message translates to:
  /// **'Dolar'**
  String get baseCurrencyNameDollar;

  /// No description provided for @baseCurrencyNameEuro.
  ///
  /// In tr, this message translates to:
  /// **'Euro'**
  String get baseCurrencyNameEuro;

  /// No description provided for @baseCurrencyNameGold.
  ///
  /// In tr, this message translates to:
  /// **'Gram altın'**
  String get baseCurrencyNameGold;

  /// No description provided for @datePickerHelp.
  ///
  /// In tr, this message translates to:
  /// **'Tarih seç'**
  String get datePickerHelp;

  /// No description provided for @datePickerConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Seç'**
  String get datePickerConfirm;

  /// No description provided for @sortAssetsSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Varlıkları sırala'**
  String get sortAssetsSemantics;

  /// No description provided for @showDetailsSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıntıları göster'**
  String get showDetailsSemantics;

  /// No description provided for @hideDetailsSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıntıları gizle'**
  String get hideDetailsSemantics;

  /// No description provided for @pricePreviewClose.
  ///
  /// In tr, this message translates to:
  /// **'{date} kapanışı. Kayıtta bu fiyat kullanılacak'**
  String pricePreviewClose(String date);

  /// No description provided for @pricePreviewLastTradingClose.
  ///
  /// In tr, this message translates to:
  /// **'Son işlem günü kapanışı ({date}). Kayıtta bu fiyat kullanılacak'**
  String pricePreviewLastTradingClose(String date);

  /// No description provided for @priceAssignedClose.
  ///
  /// In tr, this message translates to:
  /// **'{date} kapanışı {price} olarak atandı'**
  String priceAssignedClose(String date, String price);

  /// No description provided for @priceAssignedLastTradingClose.
  ///
  /// In tr, this message translates to:
  /// **'Son işlem günü ({date}) kapanışı {price} olarak atandı'**
  String priceAssignedLastTradingClose(String date, String price);

  /// Bugün kartı, 'Enflasyona göre' satırının değeri; yön kelimeyle, işaret yok (F3)
  ///
  /// In tr, this message translates to:
  /// **'{pts} puan önde'**
  String todayRealAhead(String pts);

  /// No description provided for @todayRealBehind.
  ///
  /// In tr, this message translates to:
  /// **'{pts} puan geride'**
  String todayRealBehind(String pts);

  /// No description provided for @todayRealEven.
  ///
  /// In tr, this message translates to:
  /// **'başa baş'**
  String get todayRealEven;

  /// Yıl sonu özeti, enflasyon sayfası başlığı; eskiden işaretli çıplak '{n} puan' idi (F3)
  ///
  /// In tr, this message translates to:
  /// **'Enflasyonu {n} puan geçtin'**
  String recapPointsAhead(String n);

  /// No description provided for @recapPointsBehind.
  ///
  /// In tr, this message translates to:
  /// **'Enflasyonun {n} puan gerisinde kaldın'**
  String recapPointsBehind(String n);

  /// No description provided for @loadingEllipsis.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor…'**
  String get loadingEllipsis;

  /// No description provided for @widenDateRangeHint.
  ///
  /// In tr, this message translates to:
  /// **'Tarih aralığını genişletmeyi veya aramayı temizlemeyi dene.'**
  String get widenDateRangeHint;

  /// Ana ekran ikonuna uzun basınca çıkan arama kısayolu (HizliEylemler).
  ///
  /// In tr, this message translates to:
  /// **'Ara'**
  String get quickActionSearch;

  /// No description provided for @createAlert.
  ///
  /// In tr, this message translates to:
  /// **'Alarm kur'**
  String get createAlert;

  /// No description provided for @noAlertsYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz alarmın yok'**
  String get noAlertsYet;

  /// No description provided for @noAlertsBody.
  ///
  /// In tr, this message translates to:
  /// **'Bir varlığın ekranındaki zile dokun ya da buradan kur; uygulama kapalıyken bile haber verelim.'**
  String get noAlertsBody;

  /// No description provided for @recreateAlert.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden kur'**
  String get recreateAlert;

  /// No description provided for @raceTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yarış'**
  String get raceTitle;

  /// No description provided for @raceOptions.
  ///
  /// In tr, this message translates to:
  /// **'Yarış seçenekleri'**
  String get raceOptions;

  /// No description provided for @leaveRace.
  ///
  /// In tr, this message translates to:
  /// **'Yarıştan ayrıl'**
  String get leaveRace;

  /// No description provided for @leaveRaceBody.
  ///
  /// In tr, this message translates to:
  /// **'Sıralamadan çıkarsın; ortakların yüzdeni artık göremez. İstediğin zaman yeniden katılabilirsin.'**
  String get leaveRaceBody;

  /// No description provided for @leaveWord.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıl'**
  String get leaveWord;

  /// No description provided for @howReturnCalculated.
  ///
  /// In tr, this message translates to:
  /// **'Getiri nasıl hesaplanıyor?'**
  String get howReturnCalculated;

  /// No description provided for @selectedPeriodReturn.
  ///
  /// In tr, this message translates to:
  /// **'Seçimlerinin getirisi'**
  String get selectedPeriodReturn;

  /// No description provided for @depositsDontChangeRank.
  ///
  /// In tr, this message translates to:
  /// **'Para eklemek sıralamayı değiştirmez'**
  String get depositsDontChangeRank;

  /// No description provided for @everyoneMeasuredSame.
  ///
  /// In tr, this message translates to:
  /// **'Herkes aynı şekilde ölçülür'**
  String get everyoneMeasuredSame;

  /// No description provided for @rankVsPortfolioNote.
  ///
  /// In tr, this message translates to:
  /// **'Kendi satırının altındaki \"Paranın getirisi\" Performans ekranındaki sayıdır: ne zaman, ne kadar para eklediğini de hesaba katar. Sıralama ise yalnız seçimlerini ölçer; iki sayı farklı olabilir.'**
  String get rankVsPortfolioNote;

  /// No description provided for @rankSwapNote.
  ///
  /// In tr, this message translates to:
  /// **'Yeni katılan, yalnız portföyünü tuttuğu süre kadar ölçülür. Fiyat geçmişi bulunamayan portföyler sıralamada yer almaz.'**
  String get rankSwapNote;

  /// No description provided for @notInRace.
  ///
  /// In tr, this message translates to:
  /// **'Yarış\'a katılmadın'**
  String get notInRace;

  /// No description provided for @notInRaceBody.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklarınla getiri sıralamasında yer almak için katılmayı aç. Sadece kaydolan ortaklar birbirinin yüzdesini görebilir. Varlıkların ve toplam TRY değerin asla paylaşılmaz.'**
  String get notInRaceBody;

  /// No description provided for @joinRace.
  ///
  /// In tr, this message translates to:
  /// **'Yarış\'a katıl'**
  String get joinRace;

  /// No description provided for @addPartnerToRace.
  ///
  /// In tr, this message translates to:
  /// **'Ortak ekle, aranızda da yarış'**
  String get addPartnerToRace;

  /// No description provided for @raceNoListShared.
  ///
  /// In tr, this message translates to:
  /// **'Kimsenin varlık listesi paylaşılmaz, yalnız getiri yüzdeleri sıralanır.'**
  String get raceNoListShared;

  /// No description provided for @yourReturnUpper.
  ///
  /// In tr, this message translates to:
  /// **'Seçimlerinin getirisi'**
  String get yourReturnUpper;

  /// No description provided for @dataNotReady.
  ///
  /// In tr, this message translates to:
  /// **'Veri hazır değil.'**
  String get dataNotReady;

  /// No description provided for @leaderUpper.
  ///
  /// In tr, this message translates to:
  /// **'Lider'**
  String get leaderUpper;

  /// No description provided for @loadingUpper.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor'**
  String get loadingUpper;

  /// No description provided for @globalRanking.
  ///
  /// In tr, this message translates to:
  /// **'Genel sıralama'**
  String get globalRanking;

  /// No description provided for @checkingAnonPool.
  ///
  /// In tr, this message translates to:
  /// **'Anonim havuz kontrol ediliyor…'**
  String get checkingAnonPool;

  /// No description provided for @comingSoonUpper.
  ///
  /// In tr, this message translates to:
  /// **'Yakında'**
  String get comingSoonUpper;

  /// No description provided for @globalRankingSoon.
  ///
  /// In tr, this message translates to:
  /// **'Yeterli katılımcı olunca sıran açılacak. Anonim, KVKK uyumlu'**
  String get globalRankingSoon;

  /// No description provided for @topPercentile.
  ///
  /// In tr, this message translates to:
  /// **'{period} sıralamada ilk %{pct}\'desin'**
  String topPercentile(String period, int pct);

  /// No description provided for @topPortfolios.
  ///
  /// In tr, this message translates to:
  /// **'Zirvedeki Portföyler'**
  String get topPortfolios;

  /// No description provided for @selectedPeriodReturnBody.
  ///
  /// In tr, this message translates to:
  /// **'Dönem günlere bölünür; getiri, varlıkları elinde tuttuğun günlerden hesaplanır. Dönem seçimi sonucu değiştirir.'**
  String get selectedPeriodReturnBody;

  /// No description provided for @depositsDontChangeRankBody.
  ///
  /// In tr, this message translates to:
  /// **'Ölçülen, hangi varlığı hangi günler tuttuğun. Ne zaman ve ne kadar para eklediğin bu oranı etkilemez; her şey piyasa fiyatıyla değerlenir.'**
  String get depositsDontChangeRankBody;

  /// No description provided for @everyoneMeasuredSameBody.
  ///
  /// In tr, this message translates to:
  /// **'Herkes aynı formül ve aynı fiyatlarla ölçülür. Sıralamaya girmek için ilk varlığını edinmenin üzerinden en az {gun} gün geçmeli. Anonim sıralamalarda 3 günden fazla geriye tarihli girilen alım ya da satışın getirisi girildiği günden ölçülür.'**
  String everyoneMeasuredSameBody(int gun);

  /// No description provided for @planYearly.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık'**
  String get planYearly;

  /// No description provided for @planMonthly.
  ///
  /// In tr, this message translates to:
  /// **'Aylık'**
  String get planMonthly;

  /// No description provided for @subscriptionTerms.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme App Store hesabından alınır. Abonelik, dönem bitmeden en az 24 saat önce iptal edilmezse aynı süre ve fiyatla otomatik yenilenir. Ayarlar › Apple ID › Abonelikler\'den yönetebilir ya da iptal edebilirsin.'**
  String get subscriptionTerms;

  /// No description provided for @premiumUnlocked.
  ///
  /// In tr, this message translates to:
  /// **'Premium açıldı'**
  String get premiumUnlocked;

  /// No description provided for @pwAcildiDon.
  ///
  /// In tr, this message translates to:
  /// **'Kaldığın yere dön'**
  String get pwAcildiDon;

  /// No description provided for @pwAcildiRapor.
  ///
  /// In tr, this message translates to:
  /// **'{ay} raporun hazır'**
  String pwAcildiRapor(String ay);

  /// No description provided for @pwAcildiRaporSes.
  ///
  /// In tr, this message translates to:
  /// **'{ay} raporun hazır. Dokunursan rapor açılır.'**
  String pwAcildiRaporSes(String ay);

  /// No description provided for @pwAcildiTemettu.
  ///
  /// In tr, this message translates to:
  /// **'Temettü tahmini: {n} hisse'**
  String pwAcildiTemettu(int n);

  /// No description provided for @pwAcildiTemettuSes.
  ///
  /// In tr, this message translates to:
  /// **'Temettü tahmini {n} hissen için hazır. Dokunursan tahmin açılır.'**
  String pwAcildiTemettuSes(int n);

  /// No description provided for @pwAcildiSattiklarin.
  ///
  /// In tr, this message translates to:
  /// **'Sattıkların: {n} kapanmış pozisyon'**
  String pwAcildiSattiklarin(int n);

  /// No description provided for @pwAcildiSattiklarinSes.
  ///
  /// In tr, this message translates to:
  /// **'Sattıkların listesinde {n} kapanmış pozisyon var. Dokunursan liste açılır.'**
  String pwAcildiSattiklarinSes(int n);

  /// No description provided for @pwAcildiAylikGetiri.
  ///
  /// In tr, this message translates to:
  /// **'Aylık getiri tablon: {n} ay'**
  String pwAcildiAylikGetiri(int n);

  /// No description provided for @pwAcildiAylikGetiriSes.
  ///
  /// In tr, this message translates to:
  /// **'Aylık getiri tablon {n} ayı kapsıyor. Dokunursan Performans sekmesi açılır.'**
  String pwAcildiAylikGetiriSes(int n);

  /// No description provided for @pwAcildiSinir.
  ///
  /// In tr, this message translates to:
  /// **'Varlık sınırı kalktı: {n} varlık yerine sınırsız'**
  String pwAcildiSinir(int n);

  /// No description provided for @sandikPremiumUpper.
  ///
  /// In tr, this message translates to:
  /// **'Sandık Premium'**
  String get sandikPremiumUpper;

  /// No description provided for @restorePurchase.
  ///
  /// In tr, this message translates to:
  /// **'Satın alımı geri yükle'**
  String get restorePurchase;

  /// No description provided for @recapTitle.
  ///
  /// In tr, this message translates to:
  /// **'sandık özetin'**
  String get recapTitle;

  /// No description provided for @recapInYear.
  ///
  /// In tr, this message translates to:
  /// **'{year} yılında'**
  String recapInYear(int year);

  /// No description provided for @recapSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir yılın kısa hikâyesi.'**
  String get recapSubtitle;

  /// No description provided for @recapDays.
  ///
  /// In tr, this message translates to:
  /// **'{n} gün'**
  String recapDays(int n);

  /// No description provided for @myRecapYear.
  ///
  /// In tr, this message translates to:
  /// **'Özetim {year}'**
  String myRecapYear(int year);

  /// No description provided for @recapReady.
  ///
  /// In tr, this message translates to:
  /// **'{year} Özetin hazır'**
  String recapReady(int year);

  /// No description provided for @recapCardSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir yılın kısa hikâyesi: {character}'**
  String recapCardSubtitle(String character);

  /// No description provided for @medianAhead.
  ///
  /// In tr, this message translates to:
  /// **'medyandan {pts} puan önde'**
  String medianAhead(String pts);

  /// No description provided for @returnRanking.
  ///
  /// In tr, this message translates to:
  /// **'Getiri sıralaması'**
  String get returnRanking;

  /// No description provided for @returnRankingWith.
  ///
  /// In tr, this message translates to:
  /// **'Getiri sıralaması · {detail}'**
  String returnRankingWith(String detail);

  /// No description provided for @percentileSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Son 30 günde katılımcıların yüzde {pct} kadarının üstündesin. {detail}'**
  String percentileSemantics(int pct, String detail);

  /// No description provided for @last30DaysLike.
  ///
  /// In tr, this message translates to:
  /// **'Son 30 günde senin gibi '**
  String get last30DaysLike;

  /// No description provided for @nPeople.
  ///
  /// In tr, this message translates to:
  /// **'{n} kişi'**
  String nPeople(int n);

  /// No description provided for @medianBehind.
  ///
  /// In tr, this message translates to:
  /// **'medyandan {pts} puan geride'**
  String medianBehind(String pts);

  /// No description provided for @pointsAhead.
  ///
  /// In tr, this message translates to:
  /// **'{pts} puan önündesin'**
  String pointsAhead(String pts);

  /// No description provided for @pointsBehind.
  ///
  /// In tr, this message translates to:
  /// **'{pts} puan gerisindesin'**
  String pointsBehind(String pts);

  /// No description provided for @noChangeLower.
  ///
  /// In tr, this message translates to:
  /// **'değişim yok'**
  String get noChangeLower;

  /// No description provided for @totalNetHidden.
  ///
  /// In tr, this message translates to:
  /// **'Toplam net varlık gizli'**
  String get totalNetHidden;

  /// No description provided for @totalNetWorth.
  ///
  /// In tr, this message translates to:
  /// **'Toplam net varlık {amount}'**
  String totalNetWorth(String amount);

  /// No description provided for @realisedFromSales.
  ///
  /// In tr, this message translates to:
  /// **'Satışlardan gerçekleşen: '**
  String get realisedFromSales;

  /// Ust kartin kar/zarar satirinin altinda: toplam getiriye dahil edilen nakit temettu.
  ///
  /// In tr, this message translates to:
  /// **'Bunun temettüsü: '**
  String get includedDividend;

  /// No description provided for @deletedNRecords.
  ///
  /// In tr, this message translates to:
  /// **'Silindi · {n} kayıt'**
  String deletedNRecords(int n);

  /// No description provided for @txDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Silindi'**
  String get txDeleted;

  /// No description provided for @txVoided.
  ///
  /// In tr, this message translates to:
  /// **'silindi'**
  String get txVoided;

  /// No description provided for @seeAllShort.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü gör'**
  String get seeAllShort;

  /// No description provided for @nTransactions.
  ///
  /// In tr, this message translates to:
  /// **'{n} hareket'**
  String nTransactions(int n);

  /// Tüm hareketler ay başlığı: alış - satış, işaretli tutar (ör. +₺12.400)
  ///
  /// In tr, this message translates to:
  /// **'Net {tutar}'**
  String ayNetKatki(String tutar);

  /// No description provided for @txSell.
  ///
  /// In tr, this message translates to:
  /// **'Satım'**
  String get txSell;

  /// No description provided for @txDividend.
  ///
  /// In tr, this message translates to:
  /// **'Temettü'**
  String get txDividend;

  /// No description provided for @txBuy.
  ///
  /// In tr, this message translates to:
  /// **'Alım'**
  String get txBuy;

  /// No description provided for @gainWord.
  ///
  /// In tr, this message translates to:
  /// **'kazanç'**
  String get gainWord;

  /// No description provided for @costBasisGain.
  ///
  /// In tr, this message translates to:
  /// **'Maliyetine göre kâr'**
  String get costBasisGain;

  /// No description provided for @costBasisLoss.
  ///
  /// In tr, this message translates to:
  /// **'Maliyetine göre zarar'**
  String get costBasisLoss;

  /// No description provided for @lossWord.
  ///
  /// In tr, this message translates to:
  /// **'kayıp'**
  String get lossWord;

  /// No description provided for @realisedFromSalesSemantics.
  ///
  /// In tr, this message translates to:
  /// **'satışlardan gerçekleşen '**
  String get realisedFromSalesSemantics;

  /// No description provided for @raceNoPartnerBody.
  ///
  /// In tr, this message translates to:
  /// **'Henüz ortağın yok. Kendi dönem getirini ve küresel dilimini şimdiden görebilirsin.'**
  String get raceNoPartnerBody;

  /// No description provided for @viewWord.
  ///
  /// In tr, this message translates to:
  /// **'Gör'**
  String get viewWord;

  /// No description provided for @newUpper.
  ///
  /// In tr, this message translates to:
  /// **'Yeni'**
  String get newUpper;

  /// No description provided for @racePitch.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklarınla getiri sıralaması. Kim daha iyi kazanıyor?'**
  String get racePitch;

  /// No description provided for @joinWord.
  ///
  /// In tr, this message translates to:
  /// **'Katıl'**
  String get joinWord;

  /// No description provided for @raceCalculating.
  ///
  /// In tr, this message translates to:
  /// **'Yarış hesaplanıyor…'**
  String get raceCalculating;

  /// No description provided for @rankFirst.
  ///
  /// In tr, this message translates to:
  /// **'{period} sıralamada 1.\'sin'**
  String rankFirst(String period);

  /// No description provided for @rankNth.
  ///
  /// In tr, this message translates to:
  /// **'{period} sıralamada {rank} sıradasın'**
  String rankNth(String period, String rank);

  /// No description provided for @widenTheGap.
  ///
  /// In tr, this message translates to:
  /// **'Farkı büyüt, ikinci +{gap}% geride'**
  String widenTheGap(String gap);

  /// No description provided for @atTheTop.
  ///
  /// In tr, this message translates to:
  /// **'Zirvedesin, farkı koru'**
  String get atTheTop;

  /// No description provided for @toPassPerson.
  ///
  /// In tr, this message translates to:
  /// **'{name}\'i geçmen için +{diff}%'**
  String toPassPerson(String name, String diff);

  /// No description provided for @higherInOtherPeriods.
  ///
  /// In tr, this message translates to:
  /// **'Diğer periyotlarda daha üsttesin. Dokun, bak'**
  String get higherInOtherPeriods;

  /// No description provided for @deleteAssetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Varlığı sil'**
  String get deleteAssetTitle;

  /// No description provided for @deleteAssetMulti.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" için {n} işlem kaydı (alım/satım/temettü) kalıcı olarak silinsin mi?'**
  String deleteAssetMulti(String name, int n);

  /// No description provided for @deleteAssetSingle.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" kalıcı olarak silinsin mi?'**
  String deleteAssetSingle(String name);

  /// No description provided for @deleteAnyway.
  ///
  /// In tr, this message translates to:
  /// **'Yine de sil'**
  String get deleteAnyway;

  /// No description provided for @deleteAssetWarning.
  ///
  /// In tr, this message translates to:
  /// **'Bu satış değil: varlık toplamlardan ve geçmiş grafikten çıkar, hareketleri \"Silinenler\"de kalır. Sattıysan \"Sat\"ı kullan.'**
  String get deleteAssetWarning;

  /// No description provided for @alarmAlsoDeleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'{n, plural, =1{Alarm da silinsin mi?} other{{n} alarm da silinsin mi?}}'**
  String alarmAlsoDeleteTitle(int n);

  /// No description provided for @alarmAlsoDeleteBody.
  ///
  /// In tr, this message translates to:
  /// **'{n, plural, =1{{name} silindi. Alarmın duruyor ve fiyatı izlemeye devam eder.} other{{name} silindi. {n} alarmın duruyor ve fiyatı izlemeye devam eder.}}'**
  String alarmAlsoDeleteBody(int n, String name);

  /// No description provided for @alarmAlsoDeleteConfirm.
  ///
  /// In tr, this message translates to:
  /// **'{n, plural, =1{Alarmı sil} other{Alarmları sil}}'**
  String alarmAlsoDeleteConfirm(int n);

  /// No description provided for @alarmKeep.
  ///
  /// In tr, this message translates to:
  /// **'Alarm kalsın'**
  String get alarmKeep;

  /// No description provided for @alarmDeleteFailed.
  ///
  /// In tr, this message translates to:
  /// **'Alarmlar silinemedi'**
  String get alarmDeleteFailed;

  /// No description provided for @enterValidAmount.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir tutar gir'**
  String get enterValidAmount;

  /// No description provided for @dividendPayDate.
  ///
  /// In tr, this message translates to:
  /// **'Temettü ödeme tarihi'**
  String get dividendPayDate;

  /// No description provided for @addDividend.
  ///
  /// In tr, this message translates to:
  /// **'Temettü ekle'**
  String get addDividend;

  /// No description provided for @netAmountReceived.
  ///
  /// In tr, this message translates to:
  /// **'{name} · ele geçen net tutar'**
  String netAmountReceived(String name);

  /// No description provided for @paymentDate.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme tarihi: {date}'**
  String paymentDate(String date);

  /// No description provided for @dividendNote.
  ///
  /// In tr, this message translates to:
  /// **'Temettü miktarı değiştirmez; toplam getirine eklenir.'**
  String get dividendNote;

  /// No description provided for @enterValidQuantity.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir miktar gir'**
  String get enterValidQuantity;

  /// No description provided for @enterValidUnitPrice.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir birim fiyat gir'**
  String get enterValidUnitPrice;

  /// No description provided for @cannotExceedQuantity.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut miktarı ({qty}) aşamazsın'**
  String cannotExceedQuantity(String qty);

  /// No description provided for @depositAmountLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tutar'**
  String get depositAmountLabel;

  /// No description provided for @cannotExceedBalance.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut bakiyeyi ({amount}) aşamazsın'**
  String cannotExceedBalance(String amount);

  /// No description provided for @transactionFailed.
  ///
  /// In tr, this message translates to:
  /// **'İşlem başarısız. {error}'**
  String transactionFailed(String error);

  /// No description provided for @sellAllWarning.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü satıyorsun. Pozisyon listeden kalkar, satış ve kâr/zarar kaydı korunur.'**
  String get sellAllWarning;

  /// No description provided for @saleValue.
  ///
  /// In tr, this message translates to:
  /// **'Satış değeri'**
  String get saleValue;

  /// No description provided for @deleteAlertTitle.
  ///
  /// In tr, this message translates to:
  /// **'Alarmı sil'**
  String get deleteAlertTitle;

  /// No description provided for @deleteAlertAbove.
  ///
  /// In tr, this message translates to:
  /// **'{price} üstüne çıkınca alarmı silinsin mi?'**
  String deleteAlertAbove(String price);

  /// No description provided for @triggeredAlertSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Çalışmış alarm {price}, yeniden kurmak için dokun'**
  String triggeredAlertSemantics(String price);

  /// No description provided for @alertAboveSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Üstüne çıkınca {price}, silmek için dokun'**
  String alertAboveSemantics(String price);

  /// No description provided for @alertTriggered.
  ///
  /// In tr, this message translates to:
  /// **'{price} · çaldı'**
  String alertTriggered(String price);

  /// No description provided for @deleteAlertBelow.
  ///
  /// In tr, this message translates to:
  /// **'{price} altına inince alarmı silinsin mi?'**
  String deleteAlertBelow(String price);

  /// No description provided for @alertBelowSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Altına inince {price}, silmek için dokun'**
  String alertBelowSemantics(String price);

  /// No description provided for @addAssetFirst.
  ///
  /// In tr, this message translates to:
  /// **'Önce portföyüne ya da takip listene bir varlık ekle.'**
  String get addAssetFirst;

  /// No description provided for @alertSetAbove.
  ///
  /// In tr, this message translates to:
  /// **'{name} için alarm kuruldu: {price} üstüne çıkınca'**
  String alertSetAbove(String name, String price);

  /// No description provided for @alertSetFailed.
  ///
  /// In tr, this message translates to:
  /// **'Alarm kurulamadı'**
  String get alertSetFailed;

  /// No description provided for @enterValidPrice.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir fiyat gir'**
  String get enterValidPrice;

  /// No description provided for @alertForAsset.
  ///
  /// In tr, this message translates to:
  /// **'{name} için alarm'**
  String alertForAsset(String name);

  /// No description provided for @currentlyPrice.
  ///
  /// In tr, this message translates to:
  /// **'Şu an {price}'**
  String currentlyPrice(String price);

  /// No description provided for @currentPriceUnknown.
  ///
  /// In tr, this message translates to:
  /// **'Güncel fiyat bilinmiyor'**
  String get currentPriceUnknown;

  /// No description provided for @targetPctSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Hedef yüzde {sign} {pct}'**
  String targetPctSemantics(String sign, int pct);

  /// No description provided for @setAlert.
  ///
  /// In tr, this message translates to:
  /// **'Alarmı kur'**
  String get setAlert;

  /// No description provided for @alertSetBelow.
  ///
  /// In tr, this message translates to:
  /// **'{name} için alarm kuruldu: {price} altına inince'**
  String alertSetBelow(String name, String price);

  /// No description provided for @plusWord.
  ///
  /// In tr, this message translates to:
  /// **'artı'**
  String get plusWord;

  /// No description provided for @minusWord.
  ///
  /// In tr, this message translates to:
  /// **'eksi'**
  String get minusWord;

  /// No description provided for @widgetStepHold.
  ///
  /// In tr, this message translates to:
  /// **'Ana ekranda boş bir yere basılı tut'**
  String get widgetStepHold;

  /// No description provided for @widgetStepPlus.
  ///
  /// In tr, this message translates to:
  /// **'Sol üstteki + işaretine dokun'**
  String get widgetStepPlus;

  /// No description provided for @widgetStepPickIos.
  ///
  /// In tr, this message translates to:
  /// **'Listeden \"sandık\"ı seç ve ekle'**
  String get widgetStepPickIos;

  /// No description provided for @widgetStepPickAndroid.
  ///
  /// In tr, this message translates to:
  /// **'\"sandık\"ı bulup ana ekrana sürükle'**
  String get widgetStepPickAndroid;

  /// No description provided for @widgetInstallTitle.
  ///
  /// In tr, this message translates to:
  /// **'Portföyünü ana ekranda gör'**
  String get widgetInstallTitle;

  /// No description provided for @widgetInstallBody.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamayı açmadan toplamını ve günlük değişimini görürsün.'**
  String get widgetInstallBody;

  /// No description provided for @gotIt.
  ///
  /// In tr, this message translates to:
  /// **'Anladım'**
  String get gotIt;

  /// No description provided for @widgetStepWidgetsTab.
  ///
  /// In tr, this message translates to:
  /// **'\"Widget\'lar\"a dokun'**
  String get widgetStepWidgetsTab;

  /// No description provided for @disclaimerText.
  ///
  /// In tr, this message translates to:
  /// **'Bu uygulama yalnızca bilgilendirme amaçlıdır. Gösterilen veriler, analizler ve bildirimler kesinlikle yatırım tavsiyesi, alım-satım önerisi veya finansal danışmanlık niteliği taşımaz. Yatırım kararlarınızı yetkili bir mali danışmana danışarak veriniz. Geçmiş performans gelecekteki sonuçları garanti etmez.'**
  String get disclaimerText;

  /// No description provided for @justNow.
  ///
  /// In tr, this message translates to:
  /// **'az önce'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In tr, this message translates to:
  /// **'{n} dk önce'**
  String minutesAgo(int n);

  /// No description provided for @hoursAgo.
  ///
  /// In tr, this message translates to:
  /// **'{n} sa önce'**
  String hoursAgo(int n);

  /// No description provided for @daysAgo.
  ///
  /// In tr, this message translates to:
  /// **'{n} gün önce'**
  String daysAgo(int n);

  /// No description provided for @signalCalculating.
  ///
  /// In tr, this message translates to:
  /// **'Sinyal hesaplanıyor…'**
  String get signalCalculating;

  /// No description provided for @trendUp.
  ///
  /// In tr, this message translates to:
  /// **'Yukarı trend'**
  String get trendUp;

  /// No description provided for @trendDown.
  ///
  /// In tr, this message translates to:
  /// **'Aşağı trend'**
  String get trendDown;

  /// No description provided for @trendFlat.
  ///
  /// In tr, this message translates to:
  /// **'Yatay'**
  String get trendFlat;

  /// Teknik özet: oyların çoğu aşırılık göstergelerinden ve fiyat aşırı satım bölgesinde (trend yönü değil).
  ///
  /// In tr, this message translates to:
  /// **'Aşırı satım'**
  String get sinyalAsiriSatim;

  /// Teknik özet: oyların çoğu aşırılık göstergelerinden ve fiyat aşırı alım bölgesinde (trend yönü değil).
  ///
  /// In tr, this message translates to:
  /// **'Aşırı alım'**
  String get sinyalAsiriAlim;

  /// No description provided for @indicatorsConfidence.
  ///
  /// In tr, this message translates to:
  /// **'{lehte}/{total} gösterge aynı yönde'**
  String indicatorsConfidence(int lehte, int total);

  /// No description provided for @technicalPrefix.
  ///
  /// In tr, this message translates to:
  /// **'Teknik:'**
  String get technicalPrefix;

  /// No description provided for @arrowUp.
  ///
  /// In tr, this message translates to:
  /// **'▲ yukarı'**
  String get arrowUp;

  /// No description provided for @arrowDown.
  ///
  /// In tr, this message translates to:
  /// **'▼ aşağı'**
  String get arrowDown;

  /// No description provided for @arrowFlat.
  ///
  /// In tr, this message translates to:
  /// **'◆ yatay'**
  String get arrowFlat;

  /// No description provided for @indicatorsCalculating.
  ///
  /// In tr, this message translates to:
  /// **'Göstergeler hesaplanıyor…'**
  String get indicatorsCalculating;

  /// No description provided for @indicatorsNoHistory.
  ///
  /// In tr, this message translates to:
  /// **'Bu varlığın fiyat geçmişi şu an çekilemedi, göstergeler hesaplanamıyor.'**
  String get indicatorsNoHistory;

  /// No description provided for @noIndicatorsSelected.
  ///
  /// In tr, this message translates to:
  /// **'Bu varlık türü için hiçbir gösterge seçilmemiş. Profil → Sinyal Ayarları\'ndan aktifleştir.'**
  String get noIndicatorsSelected;

  /// No description provided for @technicalAnalysisUpper.
  ///
  /// In tr, this message translates to:
  /// **'Teknik analiz · günlük'**
  String get technicalAnalysisUpper;

  /// No description provided for @nOfMIndicators.
  ///
  /// In tr, this message translates to:
  /// **'{on}/{all} gösterge açık'**
  String nOfMIndicators(int on, int all);

  /// No description provided for @configureIndicators.
  ///
  /// In tr, this message translates to:
  /// **'Göstergeleri ayarla'**
  String get configureIndicators;

  /// No description provided for @buySellNeutralCounts.
  ///
  /// In tr, this message translates to:
  /// **'{buy} yukarı · {sell} aşağı · {neutral} nötr'**
  String buySellNeutralCounts(int buy, int sell, int neutral);

  /// No description provided for @csvImportTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ekstreden ekle'**
  String get csvImportTitle;

  /// No description provided for @csvImportBody.
  ///
  /// In tr, this message translates to:
  /// **'Ekstreni seç ya da tabloyu yapıştır. Sembol, adet, fiyat ve tarihi biz buluruz.'**
  String get csvImportBody;

  /// No description provided for @pasteHere.
  ///
  /// In tr, this message translates to:
  /// **'Buraya yapıştır'**
  String get pasteHere;

  /// No description provided for @importPickFile.
  ///
  /// In tr, this message translates to:
  /// **'Dosyadan seç (PDF, Excel, CSV)'**
  String get importPickFile;

  /// No description provided for @importReading.
  ///
  /// In tr, this message translates to:
  /// **'Dosya okunuyor…'**
  String get importReading;

  /// No description provided for @importMappingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sütunlar böyle eşlendi'**
  String get importMappingTitle;

  /// No description provided for @importLowConfidence.
  ///
  /// In tr, this message translates to:
  /// **'Bu dosyanın sütunlarından tam emin değiliz; eşlemeyi kontrol et, gerekirse düzelt.'**
  String get importLowConfidence;

  /// No description provided for @importFixColumns.
  ///
  /// In tr, this message translates to:
  /// **'Sütunları düzelt'**
  String get importFixColumns;

  /// No description provided for @importCopyDiagnostic.
  ///
  /// In tr, this message translates to:
  /// **'Tanılama metnini kopyala'**
  String get importCopyDiagnostic;

  /// No description provided for @importDiagnosticHint.
  ///
  /// In tr, this message translates to:
  /// **'Okunamayan ekstreyi düzeltebilmemiz için tablonun yapısını kopyalar. Ad, numara ve tutarlar maskelenir.'**
  String get importDiagnosticHint;

  /// No description provided for @importDiagnosticCopied.
  ///
  /// In tr, this message translates to:
  /// **'Tanılama metni kopyalandı.'**
  String get importDiagnosticCopied;

  /// No description provided for @importAiButton.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâyla eşle'**
  String get importAiButton;

  /// No description provided for @importAiHint.
  ///
  /// In tr, this message translates to:
  /// **'Tablonun yalnız yapısı gönderilir: ad, numara ve tutarlar gizlenir, belge telefonundan çıkmaz.'**
  String get importAiHint;

  /// No description provided for @importAiHintText.
  ///
  /// In tr, this message translates to:
  /// **'Tablodaki sütun ve varlık adları yapay zekâya gönderilir; tutar, adet ve hesap/kimlik numaraları gizlenir.'**
  String get importAiHintText;

  /// No description provided for @importAiRizaBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Ekstreni yapay zekâyla oku'**
  String get importAiRizaBaslik;

  /// No description provided for @importAiRizaMetin.
  ///
  /// In tr, this message translates to:
  /// **'Sütunları bulmak için tablodaki kelimeler (sütun ve varlık adları) sunucumuz üzerinden Anthropic\'e (ABD) gönderilir. Tutar, adet, hesap ve kimlik numaraları gönderilmez; ad ve adres gibi etiketli bilgiler gizlenir. Gönderilen metin saklanmaz. Onayını bu ekrandan istediğin zaman geri çekebilirsin.'**
  String get importAiRizaMetin;

  /// No description provided for @importAiRizaKabul.
  ///
  /// In tr, this message translates to:
  /// **'Onaylıyorum'**
  String get importAiRizaKabul;

  /// No description provided for @importAiRizaGeriCek.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ onayını geri çek'**
  String get importAiRizaGeriCek;

  /// No description provided for @importAiRizaGeriCekildi.
  ///
  /// In tr, this message translates to:
  /// **'Onayını geri çektin. Yapay zekâyla eşle\'ye yeniden basarsan tekrar sorarız.'**
  String get importAiRizaGeriCekildi;

  /// No description provided for @importAiRizaGerekli.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâyla eşleme için onayın gerekiyor; düğmeye yeniden bas.'**
  String get importAiRizaGerekli;

  /// No description provided for @importAiSuggested.
  ///
  /// In tr, this message translates to:
  /// **'Sütunları yapay zekâ önerdi; eşlemeyi kontrol et, gerekirse düzelt.'**
  String get importAiSuggested;

  /// No description provided for @importAiNoMatch.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ da bu dosyada varlık tablosu bulamadı.'**
  String get importAiNoMatch;

  /// No description provided for @importAiNoMatchDuzelt.
  ///
  /// In tr, this message translates to:
  /// **'Sütunları düzelt ile elle seçebilirsin.'**
  String get importAiNoMatchDuzelt;

  /// No description provided for @importAiNoMatchGorsel.
  ///
  /// In tr, this message translates to:
  /// **'Portföy ekranının görüntüsünden de ekleyebilirsin.'**
  String get importAiNoMatchGorsel;

  /// No description provided for @importAiLimit.
  ///
  /// In tr, this message translates to:
  /// **'Bugünlük yapay zekâ eşleme hakkın doldu; yarın yeniden dene.'**
  String get importAiLimit;

  /// No description provided for @importAiFailed.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ eşlemesi şu an yapılamadı. Biraz sonra yeniden dene.'**
  String get importAiFailed;

  /// No description provided for @importTradesApplied.
  ///
  /// In tr, this message translates to:
  /// **'{count} varlığın alım satımları gerçek tarih ve fiyatıyla hesap hareketlerinden alındı.'**
  String importTradesApplied(int count);

  /// No description provided for @importScreenshotAdd.
  ///
  /// In tr, this message translates to:
  /// **'Ekran görüntüsünden ekle'**
  String get importScreenshotAdd;

  /// No description provided for @importScreenshotFillCosts.
  ///
  /// In tr, this message translates to:
  /// **'Maliyetleri ekran görüntüsünden doldur'**
  String get importScreenshotFillCosts;

  /// No description provided for @importScreenshotHint.
  ///
  /// In tr, this message translates to:
  /// **'Portföy ekranının görüntüsünü seç; adet ve ortalama maliyet görünsün. Görüntüler telefonunda okunur.'**
  String get importScreenshotHint;

  /// No description provided for @importScreenshotNone.
  ///
  /// In tr, this message translates to:
  /// **'Görüntüde varlık bulunamadı. Varlığın kodunun ya da adının, adedinin ve maliyetinin göründüğü ekranı seç.'**
  String get importScreenshotNone;

  /// No description provided for @importScreenshotNoCost.
  ///
  /// In tr, this message translates to:
  /// **'Görüntüde ortalama maliyet bulunamadı; satırlar olduğu gibi kaldı.'**
  String get importScreenshotNoCost;

  /// No description provided for @importScreenshotCostsApplied.
  ///
  /// In tr, this message translates to:
  /// **'{count} varlığın ortalama maliyeti ekran görüntüsünden yazıldı.'**
  String importScreenshotCostsApplied(int count);

  /// No description provided for @importScreenshotRead.
  ///
  /// In tr, this message translates to:
  /// **'Ekran görüntüsünden {count} varlık okundu; aşağıdan kontrol et.'**
  String importScreenshotRead(int count);

  /// No description provided for @importScreenshotSkipped.
  ///
  /// In tr, this message translates to:
  /// **'Alım satımı ayrı satır olan varlıklara dokunulmadı: {codes}'**
  String importScreenshotSkipped(String codes);

  /// No description provided for @importScreenshotNotInStatement.
  ///
  /// In tr, this message translates to:
  /// **'Ekstrede olmadığı için eklenmedi: {codes}'**
  String importScreenshotNotInStatement(String codes);

  /// No description provided for @importDepositRow.
  ///
  /// In tr, this message translates to:
  /// **'{name} · {amount} · {rate} faiz · {days} gün vade'**
  String importDepositRow(String name, String amount, String rate, int days);

  /// No description provided for @importFundNotRecognized.
  ///
  /// In tr, this message translates to:
  /// **'Fon tanınmadı, eklenmedi: {name}'**
  String importFundNotRecognized(String name);

  /// No description provided for @importFundListFailed.
  ///
  /// In tr, this message translates to:
  /// **'TEFAS fon listesi alınamadı; adıyla yazılmış fonlar eklenemedi. Bağlantını kontrol edip dosyayı yeniden seç.'**
  String get importFundListFailed;

  /// No description provided for @importFundPriceMissing.
  ///
  /// In tr, this message translates to:
  /// **'{name}: ekstre günündeki fiyatı alınamadı, eklenmedi.'**
  String importFundPriceMissing(String name);

  /// No description provided for @importAmountOnly.
  ///
  /// In tr, this message translates to:
  /// **'Bu belge adet yazmıyor: adet, tutarın {date} günündeki birim fiyata bölünmesiyle bulundu. Maliyet o günün fiyatı sayıldı.'**
  String importAmountOnly(String date);

  /// No description provided for @importDepositsFound.
  ///
  /// In tr, this message translates to:
  /// **'{n} vadeli mevduat bulundu (vadesiz hesaplar alınmaz)'**
  String importDepositsFound(int n);

  /// No description provided for @importStatementDate.
  ///
  /// In tr, this message translates to:
  /// **'Ekstre tarihi {date}: fonların maliyeti o günkü birim fiyat sayıldı.'**
  String importStatementDate(String date);

  /// No description provided for @cartDepositSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Vadeli · {rate} · {days} gün'**
  String cartDepositSubtitle(String rate, int days);

  /// No description provided for @importColumnNone.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get importColumnNone;

  /// No description provided for @importApply.
  ///
  /// In tr, this message translates to:
  /// **'Uygula'**
  String get importApply;

  /// No description provided for @importOrPaste.
  ///
  /// In tr, this message translates to:
  /// **'ya da tabloyu yapıştır'**
  String get importOrPaste;

  /// No description provided for @preview.
  ///
  /// In tr, this message translates to:
  /// **'Önizle'**
  String get preview;

  /// No description provided for @csvRowsRead.
  ///
  /// In tr, this message translates to:
  /// **'{n} satır okundu'**
  String csvRowsRead(int n);

  /// No description provided for @csvRowsSkipped.
  ///
  /// In tr, this message translates to:
  /// **', {n} satır atlandı'**
  String csvRowsSkipped(int n);

  /// No description provided for @closePriceWillBeFetched.
  ///
  /// In tr, this message translates to:
  /// **'kapanış çekilecek'**
  String get closePriceWillBeFetched;

  /// No description provided for @unitPiece.
  ///
  /// In tr, this message translates to:
  /// **'adet'**
  String get unitPiece;

  /// No description provided for @assetLimitReachedFor.
  ///
  /// In tr, this message translates to:
  /// **'{name}: varlık limitine ulaşıldı'**
  String assetLimitReachedFor(String name);

  /// No description provided for @iktKotaBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz kota dolacak'**
  String get iktKotaBaslik;

  /// No description provided for @iktKotaGovde.
  ///
  /// In tr, this message translates to:
  /// **'Sepette {bulunan} kalem var, ücretsiz kotaya {sigan} tanesi sığıyor. Kalanı Premium\'la hemen ya da sonra ekleyebilirsin.'**
  String iktKotaGovde(int bulunan, int sigan);

  /// No description provided for @iktKotaGovdeDolu.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz plandaki {sinir} varlık dolu. Sepetteki {bulunan} kalem Premium\'la eklenir; sepet bekler.'**
  String iktKotaGovdeDolu(int sinir, int bulunan);

  /// No description provided for @iktSepetteBekliyor.
  ///
  /// In tr, this message translates to:
  /// **'{n} kalem sepette bekliyor'**
  String iktSepetteBekliyor(int n);

  /// No description provided for @iktKotaPremium.
  ///
  /// In tr, this message translates to:
  /// **'Premium\'a geç, hepsini ekle'**
  String get iktKotaPremium;

  /// No description provided for @iktKotaSiganlar.
  ///
  /// In tr, this message translates to:
  /// **'{sigan} kalemi kaydet, kalanı sepette bırak'**
  String iktKotaSiganlar(int sigan);

  /// No description provided for @someAssetsNotAdded.
  ///
  /// In tr, this message translates to:
  /// **'Bazı varlıklar eklenemedi'**
  String get someAssetsNotAdded;

  /// No description provided for @bulkAddSavingProgress.
  ///
  /// In tr, this message translates to:
  /// **'Kaydediliyor {saved} / {total}'**
  String bulkAddSavingProgress(int saved, int total);

  /// No description provided for @bulkAddPartialResult.
  ///
  /// In tr, this message translates to:
  /// **'{saved} varlık eklendi, {failed} varlık eklenemedi. Eklenemeyenler sepette duruyor; tekrar denersen yalnızca onlar eklenir.'**
  String bulkAddPartialResult(int saved, int failed);

  /// No description provided for @importSellExceedsHolding.
  ///
  /// In tr, this message translates to:
  /// **'{name}: satış miktarı o tarihte elindekinden fazla; kaydedilmedi.'**
  String importSellExceedsHolding(String name);

  /// No description provided for @importSellNoPrice.
  ///
  /// In tr, this message translates to:
  /// **'{name}: satış fiyatı bulunamadı; fiyatı yazıp tekrar dene.'**
  String importSellNoPrice(String name);

  /// No description provided for @cartSellTag.
  ///
  /// In tr, this message translates to:
  /// **'Satış'**
  String get cartSellTag;

  /// No description provided for @kapLinkLabel.
  ///
  /// In tr, this message translates to:
  /// **'KAP bildirimleri'**
  String get kapLinkLabel;

  /// No description provided for @kapLinkHint.
  ///
  /// In tr, this message translates to:
  /// **'Şirketin KAP sayfası tarayıcıda açılır'**
  String get kapLinkHint;

  /// No description provided for @kapLinkFailed.
  ///
  /// In tr, this message translates to:
  /// **'KAP sayfası açılamadı. İnternet bağlantını kontrol et.'**
  String get kapLinkFailed;

  /// No description provided for @clearCartConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Sepetteki tüm varlıklar silinecek. Emin misin?'**
  String get clearCartConfirm;

  /// No description provided for @pasteCsv.
  ///
  /// In tr, this message translates to:
  /// **'CSV yapıştır'**
  String get pasteCsv;

  /// No description provided for @cartEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Sepet boş'**
  String get cartEmpty;

  /// Toplu Ekle sepet satırı: ekran görüntüsünden maliyet okunamadı (fiyat boş, kayıtta günün kapanışı yazılır).
  ///
  /// In tr, this message translates to:
  /// **'Maliyet sonra girilecek'**
  String get cartCostLater;

  /// No description provided for @bulkScreenshotAdded.
  ///
  /// In tr, this message translates to:
  /// **'{count} varlık sepete eklendi.'**
  String bulkScreenshotAdded(int count);

  /// No description provided for @bulkScreenshotCostLater.
  ///
  /// In tr, this message translates to:
  /// **'{count} varlığın maliyeti okunamadı: bugünkü fiyatla kaydedilir, satıra dokunup maliyetini girebilirsin.'**
  String bulkScreenshotCostLater(int count);

  /// No description provided for @bulkScreenshotNoQuantity.
  ///
  /// In tr, this message translates to:
  /// **'Adedi okunamadı, eklenmedi: {codes}'**
  String bulkScreenshotNoQuantity(String codes);

  /// No description provided for @cartEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Aşağıdaki + Varlık Ekle butonuyla art arda varlık ekleyip hepsini tek seferde kaydedebilirsin.'**
  String get cartEmptyBody;

  /// No description provided for @pasteFromStatement.
  ///
  /// In tr, this message translates to:
  /// **'Ekstreden ekle'**
  String get pasteFromStatement;

  /// No description provided for @saveAllCount.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü kaydet ({n})'**
  String saveAllCount(int n);

  /// Takip listesine yeni eklenen satır göründüğünde ekran okuyucu duyurusu.
  ///
  /// In tr, this message translates to:
  /// **'{ad} listeye eklendi'**
  String watchlistRowAdded(String ad);

  /// No description provided for @removeFromWatchlist.
  ///
  /// In tr, this message translates to:
  /// **'Takipten çıkar'**
  String get removeFromWatchlist;

  /// No description provided for @removeFromWatchlistFailed.
  ///
  /// In tr, this message translates to:
  /// **'Takipten çıkarılamadı. Bağlantını kontrol et.'**
  String get removeFromWatchlistFailed;

  /// No description provided for @currentPriceUpper.
  ///
  /// In tr, this message translates to:
  /// **'Güncel fiyat'**
  String get currentPriceUpper;

  /// No description provided for @periodNoChange.
  ///
  /// In tr, this message translates to:
  /// **'{period} · değişim yok'**
  String periodNoChange(String period);

  /// No description provided for @unitPriceDiffNote.
  ///
  /// In tr, this message translates to:
  /// **'Değişim birim fiyat farkıdır; bu varlığa sahip değilsin.'**
  String get unitPriceDiffNote;

  /// No description provided for @notEnoughHistoryForAsset.
  ///
  /// In tr, this message translates to:
  /// **'Bu varlık için yeterli fiyat geçmişi yok.'**
  String get notEnoughHistoryForAsset;

  /// No description provided for @searchingEllipsis.
  ///
  /// In tr, this message translates to:
  /// **'Aranıyor…'**
  String get searchingEllipsis;

  /// No description provided for @noResultForQuery.
  ///
  /// In tr, this message translates to:
  /// **'\"{q}\" için sonuç yok.'**
  String noResultForQuery(String q);

  /// No description provided for @watchlistInListLabel.
  ///
  /// In tr, this message translates to:
  /// **'Takipte'**
  String get watchlistInListLabel;

  /// No description provided for @watchlistFullShort.
  ///
  /// In tr, this message translates to:
  /// **'Dolu'**
  String get watchlistFullShort;

  /// No description provided for @watchlistCountOfLimit.
  ///
  /// In tr, this message translates to:
  /// **'{n}/{limit} takipte'**
  String watchlistCountOfLimit(int n, int limit);

  /// No description provided for @watchlistAddShort.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get watchlistAddShort;

  /// No description provided for @watchlistLimitReached.
  ///
  /// In tr, this message translates to:
  /// **'En fazla {n} varlık takip edebilirsin. Yeni eklemek için birini çıkar.'**
  String watchlistLimitReached(int n);

  /// No description provided for @watchlistLimitFree.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz planda en fazla {n} varlık takip edebilirsin. Yer açmak için birini çıkar.'**
  String watchlistLimitFree(int n);

  /// No description provided for @partnershipAcceptedShort.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklık kabul edildi.'**
  String get partnershipAcceptedShort;

  /// No description provided for @partnershipRejectedShort.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklık isteği reddedildi.'**
  String get partnershipRejectedShort;

  /// No description provided for @partnershipApprovalTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklık onayı'**
  String get partnershipApprovalTitle;

  /// No description provided for @partnershipApprovalBody.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklık kodunu giren kişileri buradan görüp onaylayabilirsin.'**
  String get partnershipApprovalBody;

  /// No description provided for @noPendingRequests.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyen ortaklık isteği yok.'**
  String get noPendingRequests;

  /// No description provided for @userWord.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı'**
  String get userWord;

  /// No description provided for @enteredYourCode.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklık kodunuzu girdi ve onay bekliyor.'**
  String get enteredYourCode;

  /// No description provided for @portfolioChange.
  ///
  /// In tr, this message translates to:
  /// **'Portföy değişimi'**
  String get portfolioChange;

  /// No description provided for @aheadOfInflationPts.
  ///
  /// In tr, this message translates to:
  /// **'Enflasyonun {pts} puan önünde'**
  String aheadOfInflationPts(String pts);

  /// No description provided for @trackingWithSandik.
  ///
  /// In tr, this message translates to:
  /// **'sandık ile takip ediyorum'**
  String get trackingWithSandik;

  /// No description provided for @shareCardNoAmounts.
  ///
  /// In tr, this message translates to:
  /// **'Kartta tutar yok; yalnızca yüzde ve etiketler.'**
  String get shareCardNoAmounts;

  /// No description provided for @preparingEllipsis.
  ///
  /// In tr, this message translates to:
  /// **'Hazırlanıyor…'**
  String get preparingEllipsis;

  /// No description provided for @shareAsImage.
  ///
  /// In tr, this message translates to:
  /// **'Görsel olarak paylaş'**
  String get shareAsImage;

  /// No description provided for @shareAsText.
  ///
  /// In tr, this message translates to:
  /// **'Metin olarak paylaş'**
  String get shareAsText;

  /// No description provided for @behindInflationPts.
  ///
  /// In tr, this message translates to:
  /// **'Enflasyonun {pts} puan gerisinde'**
  String behindInflationPts(String pts);

  /// No description provided for @assetNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Varlık bulunamadı'**
  String get assetNotFound;

  /// No description provided for @myMarketReturn.
  ///
  /// In tr, this message translates to:
  /// **'Piyasa getirim'**
  String get myMarketReturn;

  /// No description provided for @mailAppFailed.
  ///
  /// In tr, this message translates to:
  /// **'Mail uygulaması açılamadı. Lütfen {email} adresine yaz.'**
  String mailAppFailed(String email);

  /// No description provided for @notifSubtitleIos.
  ///
  /// In tr, this message translates to:
  /// **'Sinyal, alarm, sessiz saat, Canlı Etkinlik'**
  String get notifSubtitleIos;

  /// No description provided for @notifSubtitleAndroid.
  ///
  /// In tr, this message translates to:
  /// **'Sinyaller, fiyat alarmları, sessiz saatler'**
  String get notifSubtitleAndroid;

  /// No description provided for @alertSetFromAssetScreen.
  ///
  /// In tr, this message translates to:
  /// **'Varlık ekranındaki zil ile kurulur'**
  String get alertSetFromAssetScreen;

  /// No description provided for @lockOfferTitle.
  ///
  /// In tr, this message translates to:
  /// **'{yontem, select, faceId{Face ID ile koru} touchId{Touch ID ile koru} biyometrik{Biyometrik kilitle koru} other{Ekran kilidiyle koru}}'**
  String lockOfferTitle(String yontem);

  /// No description provided for @lockOfferBody.
  ///
  /// In tr, this message translates to:
  /// **'Portföyün cebinde. Kilit açıkken uygulama araya girmeden seni tanır.'**
  String get lockOfferBody;

  /// No description provided for @lockOfferBenefitPrivacy.
  ///
  /// In tr, this message translates to:
  /// **'Portföyün görünmez'**
  String get lockOfferBenefitPrivacy;

  /// No description provided for @lockOfferBenefitPrivacyBody.
  ///
  /// In tr, this message translates to:
  /// **'Telefonun başkasının eline geçerse tutarların senin doğrulaman olmadan açılmaz.'**
  String get lockOfferBenefitPrivacyBody;

  /// No description provided for @lockOfferAccept.
  ///
  /// In tr, this message translates to:
  /// **'{yontem, select, faceId{Face ID\'yi aç} touchId{Touch ID\'yi aç} biyometrik{Biyometrik kilidi aç} other{Uygulama kilidini aç}}'**
  String lockOfferAccept(String yontem);

  /// No description provided for @lockOfferDecline.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi değil'**
  String get lockOfferDecline;

  /// No description provided for @lockOfferLater.
  ///
  /// In tr, this message translates to:
  /// **'Bunu sonra Ayarlar › Gizlilik\'ten açabilirsin.'**
  String get lockOfferLater;

  /// No description provided for @noBiometricOnDevice.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazda biyometrik doğrulama ya da PIN tanımlı değil.'**
  String get noBiometricOnDevice;

  /// No description provided for @biometricPrompt.
  ///
  /// In tr, this message translates to:
  /// **'Biyometrik kilidi açmak için kimliğini doğrula'**
  String get biometricPrompt;

  /// No description provided for @rateNotFetched.
  ///
  /// In tr, this message translates to:
  /// **'Kur henüz çekilmedi; tutarlar şimdilik ₺ görünür.'**
  String get rateNotFetched;

  /// No description provided for @baseCurrencyNote.
  ///
  /// In tr, this message translates to:
  /// **'Tutarlar bugünkü kurla {unit} cinsinden gösterilir; hesaplar ₺ üzerinden yapılır.'**
  String baseCurrencyNote(String unit);

  /// No description provided for @startHour.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç saati'**
  String get startHour;

  /// No description provided for @endHour.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş saati'**
  String get endHour;

  /// No description provided for @liveActivityIosNote.
  ///
  /// In tr, this message translates to:
  /// **'iOS, Live Activity oturumunu en fazla 8 saat açık tutar. Uygulamayı açtıkça süre yenilenir; hiç açmazsanız kilit ekranından düşebilir.'**
  String get liveActivityIosNote;

  /// No description provided for @marketClosedNote.
  ///
  /// In tr, this message translates to:
  /// **'Borsa kapalıyken hisse ve fonlar son kapanıştan, altın, döviz ve kripto canlı gösterilir.'**
  String get marketClosedNote;

  /// No description provided for @hiddenWeekend.
  ///
  /// In tr, this message translates to:
  /// **'Şu an görünmüyor: hafta sonu gösterimi kapalı. Açmak için yukarıdaki anahtarı kullan.'**
  String get hiddenWeekend;

  /// No description provided for @hiddenOutsideWindow.
  ///
  /// In tr, this message translates to:
  /// **'Şu an görünmüyor: saat {start}-{end} aralığının dışındasın. Banner {start}\'da görünecek. Hemen görmek için \"Gün boyu göster\"i aç.'**
  String hiddenOutsideWindow(String start, String end);

  /// No description provided for @quietStart.
  ///
  /// In tr, this message translates to:
  /// **'Sessizlik başlangıcı'**
  String get quietStart;

  /// No description provided for @quietEnd.
  ///
  /// In tr, this message translates to:
  /// **'Sessizlik bitişi'**
  String get quietEnd;

  /// No description provided for @quietHoursOn.
  ///
  /// In tr, this message translates to:
  /// **'{start}-{end} arası bildirim gelmez'**
  String quietHoursOn(String start, String end);

  /// No description provided for @quietHoursOff.
  ///
  /// In tr, this message translates to:
  /// **'Gece belirli saatlerde hiçbir proaktif bildirim gelmesin'**
  String get quietHoursOff;

  /// No description provided for @passwordLabel.
  ///
  /// In tr, this message translates to:
  /// **'Şifre'**
  String get passwordLabel;

  /// No description provided for @aheadOfInflationPeriod.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönem enflasyonun {pts} puan önünde.'**
  String aheadOfInflationPeriod(String pts);

  /// No description provided for @percentileSentence.
  ///
  /// In tr, this message translates to:
  /// **'Katılımcıların %{pct} kadarının üstündesin.'**
  String percentileSentence(int pct);

  /// No description provided for @noDrawdown.
  ///
  /// In tr, this message translates to:
  /// **'Bu pencerede portföyün zirvesinden gerilemedi.'**
  String get noDrawdown;

  /// No description provided for @concentrationBody.
  ///
  /// In tr, this message translates to:
  /// **'Portföyünün %{pct}\'i {label} içinde; toplam {n} pozisyonun var.{tail}'**
  String concentrationBody(String pct, String label, int n, String tail);

  /// No description provided for @riskAdjustedReturn.
  ///
  /// In tr, this message translates to:
  /// **'Risk-ayarlı getiri'**
  String get riskAdjustedReturn;

  /// No description provided for @riskAdjustedBody.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık getiri ÷ yıllık oynaklık. Sharpe oranının risksiz oransız hâli: aldığın her birim dalgalanma için kaç puan getiri.'**
  String get riskAdjustedBody;

  /// No description provided for @timingEffectBody.
  ///
  /// In tr, this message translates to:
  /// **'Paranın getirisi (XIRR) − piyasa getirisi. Pozitifse alım tarihlerin piyasayı yendi; negatifse pahalıya girmişsin.'**
  String get timingEffectBody;

  /// No description provided for @recoveryDays.
  ///
  /// In tr, this message translates to:
  /// **'{n} gün'**
  String recoveryDays(int n);

  /// No description provided for @recoveryBody.
  ///
  /// In tr, this message translates to:
  /// **'En büyük düşüşün dibinden eski zirveye dönüş süresi.'**
  String get recoveryBody;

  /// No description provided for @notYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz yok'**
  String get notYet;

  /// No description provided for @notRecoveredBody.
  ///
  /// In tr, this message translates to:
  /// **'En büyük düşüşün ardından eski zirveye henüz dönülmedi.'**
  String get notRecoveredBody;

  /// No description provided for @timingEffect.
  ///
  /// In tr, this message translates to:
  /// **'Zamanlama etkisi'**
  String get timingEffect;

  /// No description provided for @recoveryWord.
  ///
  /// In tr, this message translates to:
  /// **'Toparlanma'**
  String get recoveryWord;

  /// No description provided for @intradayWord.
  ///
  /// In tr, this message translates to:
  /// **'Gün içi'**
  String get intradayWord;

  /// No description provided for @todayWord.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get todayWord;

  /// No description provided for @nowWord.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi'**
  String get nowWord;

  /// No description provided for @behindInflationPeriod.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönem enflasyonun {pts} puan gerisinde.'**
  String behindInflationPeriod(String pts);

  /// No description provided for @nPeopleParen.
  ///
  /// In tr, this message translates to:
  /// **'({n} kişi)'**
  String nPeopleParen(int n);

  /// No description provided for @recoveredInDays.
  ///
  /// In tr, this message translates to:
  /// **' ve {n} günde toparladı'**
  String recoveredInDays(int n);

  /// No description provided for @notRecoveredYet.
  ///
  /// In tr, this message translates to:
  /// **' ve henüz o seviyeye dönmedi'**
  String get notRecoveredYet;

  /// No description provided for @singleAssetHeavy.
  ///
  /// In tr, this message translates to:
  /// **'Tek varlığın hareketi portföyünü belirgin etkiler.'**
  String get singleAssetHeavy;

  /// No description provided for @drawdownBody.
  ///
  /// In tr, this message translates to:
  /// **'Portföyün, gördüğü en yüksek seviyeden en fazla %{pct} geriledi{tail}.'**
  String drawdownBody(String pct, String tail);

  /// No description provided for @rangeAllTime.
  ///
  /// In tr, this message translates to:
  /// **'Tüm zamanlar'**
  String get rangeAllTime;

  /// No description provided for @rangeLast7.
  ///
  /// In tr, this message translates to:
  /// **'Son 7 gün'**
  String get rangeLast7;

  /// No description provided for @rangeLast30.
  ///
  /// In tr, this message translates to:
  /// **'Son 30 gün'**
  String get rangeLast30;

  /// No description provided for @rangeLast90.
  ///
  /// In tr, this message translates to:
  /// **'Son 90 gün'**
  String get rangeLast90;

  /// No description provided for @rangeThisYear.
  ///
  /// In tr, this message translates to:
  /// **'Bu yıl'**
  String get rangeThisYear;

  /// No description provided for @rangeCustom.
  ///
  /// In tr, this message translates to:
  /// **'Özel'**
  String get rangeCustom;

  /// No description provided for @noRecords.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt yok'**
  String get noRecords;

  /// No description provided for @nRecords.
  ///
  /// In tr, this message translates to:
  /// **'{n} kayıt'**
  String nRecords(int n);

  /// No description provided for @nShown.
  ///
  /// In tr, this message translates to:
  /// **' · {n} gösteriliyor'**
  String nShown(int n);

  /// No description provided for @hareketToplamAlim.
  ///
  /// In tr, this message translates to:
  /// **'Alım {tutar}'**
  String hareketToplamAlim(String tutar);

  /// No description provided for @hareketToplamSatis.
  ///
  /// In tr, this message translates to:
  /// **'Satış {tutar}'**
  String hareketToplamSatis(String tutar);

  /// No description provided for @hareketToplamTemettu.
  ///
  /// In tr, this message translates to:
  /// **'Temettü {tutar}'**
  String hareketToplamTemettu(String tutar);

  /// No description provided for @noMatchingRecords.
  ///
  /// In tr, this message translates to:
  /// **'Filtreye uyan kayıt yok'**
  String get noMatchingRecords;

  /// No description provided for @noTransactionsYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz işlem yok'**
  String get noTransactionsYet;

  /// No description provided for @sinceDateToToday.
  ///
  /// In tr, this message translates to:
  /// **'{date} → bugün'**
  String sinceDateToToday(String date);

  /// No description provided for @periodChangeSim.
  ///
  /// In tr, this message translates to:
  /// **'{period} değişim · bugünkü portföyle'**
  String periodChangeSim(String period);

  /// No description provided for @rowExpandedSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{label}, açık. Kapatmak için çift dokun.'**
  String rowExpandedSemantics(String label);

  /// No description provided for @gainAmount.
  ///
  /// In tr, this message translates to:
  /// **'kazanç {amount}'**
  String gainAmount(String amount);

  /// No description provided for @flowBuyLower.
  ///
  /// In tr, this message translates to:
  /// **'dönem içi alım {amount}'**
  String flowBuyLower(String amount);

  /// No description provided for @rowCollapsedSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{label}, kapalı. İçindeki ürünleri görmek için çift dokun.'**
  String rowCollapsedSemantics(String label);

  /// No description provided for @lossAmount.
  ///
  /// In tr, this message translates to:
  /// **'kayıp {amount}'**
  String lossAmount(String amount);

  /// No description provided for @flowSellLower.
  ///
  /// In tr, this message translates to:
  /// **'dönem içi satış {amount}'**
  String flowSellLower(String amount);

  /// No description provided for @raceWhatIsNeverShared.
  ///
  /// In tr, this message translates to:
  /// **'Neler paylaşılmaz?'**
  String get raceWhatIsNeverShared;

  /// No description provided for @calculatingEllipsis.
  ///
  /// In tr, this message translates to:
  /// **'Hesaplanıyor…'**
  String get calculatingEllipsis;

  /// No description provided for @nThousandPeople.
  ///
  /// In tr, this message translates to:
  /// **'{n}K kişi'**
  String nThousandPeople(String n);

  /// No description provided for @nPeopleUpper.
  ///
  /// In tr, this message translates to:
  /// **'{n} kişi'**
  String nPeopleUpper(int n);

  /// No description provided for @toneTop5.
  ///
  /// In tr, this message translates to:
  /// **'Zirvedeki azınlıktasın'**
  String get toneTop5;

  /// No description provided for @toneTop10.
  ///
  /// In tr, this message translates to:
  /// **'Sandık\'ın en iyi %10\'undasın'**
  String get toneTop10;

  /// No description provided for @toneTop25.
  ///
  /// In tr, this message translates to:
  /// **'Ortalamanın çok üstündesin'**
  String get toneTop25;

  /// No description provided for @toneTop50.
  ///
  /// In tr, this message translates to:
  /// **'Ortalamanın üstündesin'**
  String get toneTop50;

  /// No description provided for @toneTop75.
  ///
  /// In tr, this message translates to:
  /// **'Ortalamaya yakınsın'**
  String get toneTop75;

  /// No description provided for @toneRest.
  ///
  /// In tr, this message translates to:
  /// **'Daha iyisini yapabilirsin, 30G takip et'**
  String get toneRest;

  /// No description provided for @recapYourPortfolio.
  ///
  /// In tr, this message translates to:
  /// **'Portföyün'**
  String get recapYourPortfolio;

  /// No description provided for @recapGrewThisYear.
  ///
  /// In tr, this message translates to:
  /// **'Bu yıl böyle büyüdün.'**
  String get recapGrewThisYear;

  /// No description provided for @recapToughYear.
  ///
  /// In tr, this message translates to:
  /// **'Zor bir yıl oldu.'**
  String get recapToughYear;

  /// No description provided for @recapVsInflation.
  ///
  /// In tr, this message translates to:
  /// **'Enflasyona karşı · son 12 ay'**
  String get recapVsInflation;

  /// No description provided for @recapKeptPower.
  ///
  /// In tr, this message translates to:
  /// **'Alım gücünü korudun ve üstüne koydun.'**
  String get recapKeptPower;

  /// No description provided for @recapInflationWon.
  ///
  /// In tr, this message translates to:
  /// **'Son 12 ayda enflasyon öndeydi.'**
  String get recapInflationWon;

  /// Yil sonu ozetinde enflasyon karsilastirmasinin gercek pencere uclari
  ///
  /// In tr, this message translates to:
  /// **'Ölçüm: {start} - {end} (TÜFE aylık yayımlandığı için pencere son açıklanan ayda biter)'**
  String recapInflationWindow(String start, String end);

  /// No description provided for @recapBestAsset.
  ///
  /// In tr, this message translates to:
  /// **'En çok kazandıran'**
  String get recapBestAsset;

  /// No description provided for @recapReturnedPct.
  ///
  /// In tr, this message translates to:
  /// **'Bugüne kadar %{pct} getirdi.'**
  String recapReturnedPct(String pct);

  /// No description provided for @recapMostPatient.
  ///
  /// In tr, this message translates to:
  /// **'En sabırlı olduğun'**
  String get recapMostPatient;

  /// No description provided for @recapInPortfolioDays.
  ///
  /// In tr, this message translates to:
  /// **'{n} gündür portföyünde.'**
  String recapInPortfolioDays(int n);

  /// No description provided for @recapTypeCount.
  ///
  /// In tr, this message translates to:
  /// **'{n} türde varlık ile.'**
  String recapTypeCount(int n);

  /// No description provided for @recapForAYear.
  ///
  /// In tr, this message translates to:
  /// **'Bir yıl boyunca.'**
  String get recapForAYear;

  /// No description provided for @recapPremiumSatiri.
  ///
  /// In tr, this message translates to:
  /// **'Yeni yılı aylık raporla izle'**
  String get recapPremiumSatiri;

  /// No description provided for @recapShareTitle.
  ///
  /// In tr, this message translates to:
  /// **'sandık özetim {year}'**
  String recapShareTitle(int year);

  /// No description provided for @shareWord.
  ///
  /// In tr, this message translates to:
  /// **'Paylaş'**
  String get shareWord;

  /// No description provided for @scopeTogether.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte'**
  String get scopeTogether;

  /// No description provided for @scopeMe.
  ///
  /// In tr, this message translates to:
  /// **'Ben'**
  String get scopeMe;

  /// No description provided for @scopeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kapsam'**
  String get scopeLabel;

  /// No description provided for @scopeSearch.
  ///
  /// In tr, this message translates to:
  /// **'Ortak ara'**
  String get scopeSearch;

  /// No description provided for @scopePeopleCount.
  ///
  /// In tr, this message translates to:
  /// **'{n} kişi'**
  String scopePeopleCount(int n);

  /// No description provided for @scopeSwipeHint.
  ///
  /// In tr, this message translates to:
  /// **'Kartı sağa/sola kaydırarak da geçebilirsin'**
  String get scopeSwipeHint;

  /// No description provided for @scopeNoMatch.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşen ortak yok'**
  String get scopeNoMatch;

  /// No description provided for @scopeWho.
  ///
  /// In tr, this message translates to:
  /// **'Kimin portföyü'**
  String get scopeWho;

  /// No description provided for @scopePartners.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklar'**
  String get scopePartners;

  /// No description provided for @chartTypeTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Grafik tipi'**
  String get chartTypeTooltip;

  /// Grafik araç çubuğunda MUM/LOG/MA/EMA çiplerini açan tek düğme (UX raporu 30 Eki §2)
  ///
  /// In tr, this message translates to:
  /// **'Göstergeler'**
  String get chartIndicatorsButton;

  /// No description provided for @chartIndicatorsOn.
  ///
  /// In tr, this message translates to:
  /// **'{n} açık'**
  String chartIndicatorsOn(int n);

  /// No description provided for @chartIndicatorsSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Göstergeler, {n} açık'**
  String chartIndicatorsSemantics(int n);

  /// No description provided for @chartIndicatorsHint.
  ///
  /// In tr, this message translates to:
  /// **'Gösterge ve grafik katmanlarını açar ya da kapatır'**
  String get chartIndicatorsHint;

  /// No description provided for @chartCandleChip.
  ///
  /// In tr, this message translates to:
  /// **'Mum'**
  String get chartCandleChip;

  /// No description provided for @chartIntervalM1.
  ///
  /// In tr, this message translates to:
  /// **'1 dk'**
  String get chartIntervalM1;

  /// No description provided for @chartIntervalH1.
  ///
  /// In tr, this message translates to:
  /// **'1 sa'**
  String get chartIntervalH1;

  /// No description provided for @chartIntervalH4.
  ///
  /// In tr, this message translates to:
  /// **'4 sa'**
  String get chartIntervalH4;

  /// No description provided for @chartIntervalD1.
  ///
  /// In tr, this message translates to:
  /// **'Gün'**
  String get chartIntervalD1;

  /// No description provided for @chartIntervalW1.
  ///
  /// In tr, this message translates to:
  /// **'Hafta'**
  String get chartIntervalW1;

  /// No description provided for @chartIntervalMo1.
  ///
  /// In tr, this message translates to:
  /// **'Ay'**
  String get chartIntervalMo1;

  /// No description provided for @chartIntervalM1Long.
  ///
  /// In tr, this message translates to:
  /// **'1 dakikalık'**
  String get chartIntervalM1Long;

  /// No description provided for @chartIntervalH1Long.
  ///
  /// In tr, this message translates to:
  /// **'1 saatlik'**
  String get chartIntervalH1Long;

  /// No description provided for @chartIntervalH4Long.
  ///
  /// In tr, this message translates to:
  /// **'4 saatlik'**
  String get chartIntervalH4Long;

  /// No description provided for @chartIntervalD1Long.
  ///
  /// In tr, this message translates to:
  /// **'günlük'**
  String get chartIntervalD1Long;

  /// No description provided for @chartIntervalW1Long.
  ///
  /// In tr, this message translates to:
  /// **'haftalık'**
  String get chartIntervalW1Long;

  /// No description provided for @chartIntervalMo1Long.
  ///
  /// In tr, this message translates to:
  /// **'aylık'**
  String get chartIntervalMo1Long;

  /// Mum aralığı seçicisi, ekran okuyucu.
  ///
  /// In tr, this message translates to:
  /// **'Mum aralığı: {aralik} mumlar'**
  String chartIntervalSemantics(String aralik);

  /// No description provided for @chartCandleFromCloses.
  ///
  /// In tr, this message translates to:
  /// **'Bu varlık günde tek fiyat yayımlar; mumlar günlük fiyatlardan kurulur.'**
  String get chartCandleFromCloses;

  /// Crosshair: imlecin altındaki mumun açılış, en yüksek, en düşük, kapanış fiyatı.
  ///
  /// In tr, this message translates to:
  /// **'A {acilis} · Y {yuksek} · D {dusuk} · K {kapanis}'**
  String chartOhlcLine(
      String acilis, String yuksek, String dusuk, String kapanis);

  /// No description provided for @whatsNewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yenilikler'**
  String get whatsNewTitle;

  /// No description provided for @whatsNewEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bu sürüm için not yok.'**
  String get whatsNewEmpty;

  /// No description provided for @appVersionLabel.
  ///
  /// In tr, this message translates to:
  /// **'sandık · sürüm {surum}'**
  String appVersionLabel(String surum);

  /// No description provided for @shareCardBest.
  ///
  /// In tr, this message translates to:
  /// **'En iyi'**
  String get shareCardBest;

  /// No description provided for @shareCardWorst.
  ///
  /// In tr, this message translates to:
  /// **'En zayıf'**
  String get shareCardWorst;

  /// No description provided for @shareCardUpDays.
  ///
  /// In tr, this message translates to:
  /// **'Artıda gün'**
  String get shareCardUpDays;

  /// No description provided for @shareCardUpDaysValue.
  ///
  /// In tr, this message translates to:
  /// **'{up}/{total}'**
  String shareCardUpDaysValue(int up, int total);

  /// No description provided for @shareCardReal.
  ///
  /// In tr, this message translates to:
  /// **'reel {pct}'**
  String shareCardReal(String pct);

  /// No description provided for @shareCardXirr.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık getiri'**
  String get shareCardXirr;

  /// No description provided for @shareCardDrawdown.
  ///
  /// In tr, this message translates to:
  /// **'En derin düşüş'**
  String get shareCardDrawdown;

  /// No description provided for @shareCardPatient.
  ///
  /// In tr, this message translates to:
  /// **'En sabırlı'**
  String get shareCardPatient;

  /// No description provided for @shareCardAllocation.
  ///
  /// In tr, this message translates to:
  /// **'Dağılım'**
  String get shareCardAllocation;

  /// No description provided for @shareCardTracked.
  ///
  /// In tr, this message translates to:
  /// **'Takip'**
  String get shareCardTracked;

  /// No description provided for @shareCardInvestors.
  ///
  /// In tr, this message translates to:
  /// **'Yatırımcıların'**
  String get shareCardInvestors;

  /// ek = trSayiAyrilmaEki(pct): 30 → undan, 20 → sinden
  ///
  /// In tr, this message translates to:
  /// **'%{pct}\'{ek} iyi'**
  String shareCardBetterThanPct(int pct, String ek);

  /// No description provided for @shareCardRange.
  ///
  /// In tr, this message translates to:
  /// **'{start} - {end}'**
  String shareCardRange(String start, String end);

  /// No description provided for @notifTypePartner.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklık'**
  String get notifTypePartner;

  /// No description provided for @notifTypeDailyBrief.
  ///
  /// In tr, this message translates to:
  /// **'Günlük'**
  String get notifTypeDailyBrief;

  /// No description provided for @notifTypeWeekly.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık'**
  String get notifTypeWeekly;

  /// No description provided for @notifTypeReminder.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatma'**
  String get notifTypeReminder;

  /// No description provided for @notifToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün {time}'**
  String notifToday(String time);

  /// No description provided for @reviewPromptTitle.
  ///
  /// In tr, this message translates to:
  /// **'sandık\'ı seviyor musun?'**
  String get reviewPromptTitle;

  /// No description provided for @reviewPromptBody.
  ///
  /// In tr, this message translates to:
  /// **'Kısa bir puan, uygulamanın daha çok yatırımcıya ulaşmasını sağlar. İstersen sonra da verebilirsin.'**
  String get reviewPromptBody;

  /// No description provided for @reviewPromptYes.
  ///
  /// In tr, this message translates to:
  /// **'Evet, değerlendir'**
  String get reviewPromptYes;

  /// No description provided for @reviewPromptLater.
  ///
  /// In tr, this message translates to:
  /// **'Sonra'**
  String get reviewPromptLater;

  /// No description provided for @reviewPromptIssue.
  ///
  /// In tr, this message translates to:
  /// **'Bir sorun var'**
  String get reviewPromptIssue;

  /// No description provided for @rateAppTitle.
  ///
  /// In tr, this message translates to:
  /// **'sandık\'ı değerlendir'**
  String get rateAppTitle;

  /// No description provided for @todayMarketOnly.
  ///
  /// In tr, this message translates to:
  /// **'sadece fiyat etkisi'**
  String get todayMarketOnly;

  /// No description provided for @todayOpensAt.
  ///
  /// In tr, this message translates to:
  /// **'{when} açılır'**
  String todayOpensAt(String when);

  /// No description provided for @todayClosedWord.
  ///
  /// In tr, this message translates to:
  /// **'Piyasa kapalı'**
  String get todayClosedWord;

  /// Bugün kartı: arife (yarım gün) sabahı, seans kapanmadan
  ///
  /// In tr, this message translates to:
  /// **'Bugün borsa {time}\'da kapanır.'**
  String todayHalfDayClose(String time);

  /// Bugün kartı: resmî tatilden önceki iş günü; date = tatil sonrası ilk işlem günü
  ///
  /// In tr, this message translates to:
  /// **'Yarın borsa kapalı. Sonraki işlem günü: {date}.'**
  String todayHolidayTomorrow(String date);

  /// No description provided for @todayLiveWord.
  ///
  /// In tr, this message translates to:
  /// **'Canlı'**
  String get todayLiveWord;

  /// Gün içi seri hiç gelmediğinde düz çizgi yerine söylenen cümle (Bugün kartı, varlık başlığı)
  ///
  /// In tr, this message translates to:
  /// **'Bugünün verisi henüz gelmedi'**
  String get todayNoDataYet;

  /// No description provided for @todayLoading.
  ///
  /// In tr, this message translates to:
  /// **'Gün içi veri geliyor'**
  String get todayLoading;

  /// No description provided for @todayRealLabel.
  ///
  /// In tr, this message translates to:
  /// **'Enflasyona göre'**
  String get todayRealLabel;

  /// No description provided for @todayGoalLabel.
  ///
  /// In tr, this message translates to:
  /// **'Hedef'**
  String get todayGoalLabel;

  /// No description provided for @todayGoalDone.
  ///
  /// In tr, this message translates to:
  /// **'Ulaşıldı'**
  String get todayGoalDone;

  /// No description provided for @todayGoalDoneHint.
  ///
  /// In tr, this message translates to:
  /// **'Hedefin {goal} · yenisini seç'**
  String todayGoalDoneHint(String goal);

  /// No description provided for @todayTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get todayTitle;

  /// Bugün kartının başındaki kapsam etiketi; Türkçede name ilgi ekiyle gelir (Ayşe'nin).
  ///
  /// In tr, this message translates to:
  /// **'{name} bugünü'**
  String todayScopeOf(String name);

  /// No description provided for @todayAt.
  ///
  /// In tr, this message translates to:
  /// **'bugün {time}'**
  String todayAt(String time);

  /// No description provided for @todayCloseAt.
  ///
  /// In tr, this message translates to:
  /// **'{close} kapanış'**
  String todayCloseAt(String close);

  /// No description provided for @todayClosedShort.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı'**
  String get todayClosedShort;

  /// No description provided for @todayGoalNewAction.
  ///
  /// In tr, this message translates to:
  /// **'Yenisini seç'**
  String get todayGoalNewAction;

  /// No description provided for @todayVerdictUp.
  ///
  /// In tr, this message translates to:
  /// **'Yükseldi'**
  String get todayVerdictUp;

  /// No description provided for @todayVerdictDown.
  ///
  /// In tr, this message translates to:
  /// **'Geriledi'**
  String get todayVerdictDown;

  /// No description provided for @todayVerdictFlat.
  ///
  /// In tr, this message translates to:
  /// **'Yerinde saydı'**
  String get todayVerdictFlat;

  /// No description provided for @todayChipWeek.
  ///
  /// In tr, this message translates to:
  /// **'Hafta'**
  String get todayChipWeek;

  /// No description provided for @todayChipMonth.
  ///
  /// In tr, this message translates to:
  /// **'Ay'**
  String get todayChipMonth;

  /// No description provided for @todayChipYear.
  ///
  /// In tr, this message translates to:
  /// **'Yıl'**
  String get todayChipYear;

  /// No description provided for @todayMoversTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugün en çok oynayanlar'**
  String get todayMoversTitle;

  /// No description provided for @todayMoversAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get todayMoversAll;

  /// No description provided for @todayPurchasingQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Paran fiyatlara yetişiyor mu?'**
  String get todayPurchasingQuestion;

  /// No description provided for @todayHundredBefore.
  ///
  /// In tr, this message translates to:
  /// **'Geçen yılki 100 liran bugün '**
  String get todayHundredBefore;

  /// No description provided for @todayHundredAmount.
  ///
  /// In tr, this message translates to:
  /// **'{amount} lira'**
  String todayHundredAmount(String amount);

  /// No description provided for @todayPricesAhead.
  ///
  /// In tr, this message translates to:
  /// **'Fiyatlar önde'**
  String get todayPricesAhead;

  /// No description provided for @todayYouAhead.
  ///
  /// In tr, this message translates to:
  /// **'Sen öndesin'**
  String get todayYouAhead;

  /// No description provided for @todayPurchasingDetail.
  ///
  /// In tr, this message translates to:
  /// **'Paran {you} büyüdü, fiyatlar {cpi} arttı'**
  String todayPurchasingDetail(String you, String cpi);

  /// No description provided for @todayLast12Months.
  ///
  /// In tr, this message translates to:
  /// **'son 12 ay'**
  String get todayLast12Months;

  /// No description provided for @todayGoalSetAction.
  ///
  /// In tr, this message translates to:
  /// **'Hedef belirle'**
  String get todayGoalSetAction;

  /// No description provided for @todayGoalProgressTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hedefe %{pct}'**
  String todayGoalProgressTitle(int pct);

  /// No description provided for @todayGoalLeftShort.
  ///
  /// In tr, this message translates to:
  /// **'{left} kaldı'**
  String todayGoalLeftShort(String left);

  /// No description provided for @goalTitle.
  ///
  /// In tr, this message translates to:
  /// **'Portföy hedefi'**
  String get goalTitle;

  /// No description provided for @goalHint.
  ///
  /// In tr, this message translates to:
  /// **'Ana sayfada ilerlemeni gösterir; hesapları değiştirmez.'**
  String get goalHint;

  /// No description provided for @goalInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir tutar gir'**
  String get goalInvalid;

  /// No description provided for @goalRemove.
  ///
  /// In tr, this message translates to:
  /// **'Hedefi kaldır'**
  String get goalRemove;

  /// No description provided for @partnerInviteMessage.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba! sandık portföy uygulamasında seninle ortak olmak istiyorum.\n\nOrtak kodun: {code}\n\nUygulamayı indir, Profil → \"Ortak Kodu Gir\" bölümünden bu kodu gir:\n{link}'**
  String partnerInviteMessage(String code, String link);

  /// No description provided for @partnerInviteSubject.
  ///
  /// In tr, this message translates to:
  /// **'sandık ortak daveti'**
  String get partnerInviteSubject;

  /// No description provided for @notifTypeMonthly.
  ///
  /// In tr, this message translates to:
  /// **'Aylık'**
  String get notifTypeMonthly;

  /// No description provided for @marketDollar.
  ///
  /// In tr, this message translates to:
  /// **'Dolar'**
  String get marketDollar;

  /// No description provided for @marketEuro.
  ///
  /// In tr, this message translates to:
  /// **'Euro'**
  String get marketEuro;

  /// No description provided for @marketGold.
  ///
  /// In tr, this message translates to:
  /// **'Gram altın'**
  String get marketGold;

  /// No description provided for @marketBist.
  ///
  /// In tr, this message translates to:
  /// **'BIST 100'**
  String get marketBist;

  /// No description provided for @marketBitcoin.
  ///
  /// In tr, this message translates to:
  /// **'Bitcoin'**
  String get marketBitcoin;

  /// No description provided for @notifTypeWatchlist.
  ///
  /// In tr, this message translates to:
  /// **'Takip'**
  String get notifTypeWatchlist;

  /// No description provided for @notifTypeInflation.
  ///
  /// In tr, this message translates to:
  /// **'TÜFE'**
  String get notifTypeInflation;

  /// No description provided for @alarmSuggest.
  ///
  /// In tr, this message translates to:
  /// **'{name} eklendi. Fiyatı izlemek için alarm kur?'**
  String alarmSuggest(String name);

  /// No description provided for @alarmSuggestAction.
  ///
  /// In tr, this message translates to:
  /// **'Alarm kur'**
  String get alarmSuggestAction;

  /// No description provided for @briefSlotTitle.
  ///
  /// In tr, this message translates to:
  /// **'Brifing saati'**
  String get briefSlotTitle;

  /// No description provided for @briefSlotMorning.
  ///
  /// In tr, this message translates to:
  /// **'Sabah 09:45'**
  String get briefSlotMorning;

  /// No description provided for @briefSlotEvening.
  ///
  /// In tr, this message translates to:
  /// **'Akşam 18:30 (kapanış)'**
  String get briefSlotEvening;

  /// No description provided for @sectionResult.
  ///
  /// In tr, this message translates to:
  /// **'Ne oldu?'**
  String get sectionResult;

  /// No description provided for @sectionWhy.
  ///
  /// In tr, this message translates to:
  /// **'Neden böyle?'**
  String get sectionWhy;

  /// No description provided for @sectionDetail.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıntılar'**
  String get sectionDetail;

  /// No description provided for @sectionDepth.
  ///
  /// In tr, this message translates to:
  /// **'Daha fazlası'**
  String get sectionDepth;

  /// No description provided for @sectionDepthHint.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık getiri, sağlık, karakter'**
  String get sectionDepthHint;

  /// No description provided for @myAlarms.
  ///
  /// In tr, this message translates to:
  /// **'Alarmlarım'**
  String get myAlarms;

  /// No description provided for @identityCrypto.
  ///
  /// In tr, this message translates to:
  /// **'Kripto para'**
  String get identityCrypto;

  /// No description provided for @pickCryptoTap.
  ///
  /// In tr, this message translates to:
  /// **'Kripto seçmek için dokun'**
  String get pickCryptoTap;

  /// No description provided for @pickCryptoPrompt.
  ///
  /// In tr, this message translates to:
  /// **'Bir kripto para seç'**
  String get pickCryptoPrompt;

  /// No description provided for @cryptoSelectedSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Seçili kripto: {name}. Değiştirmek için çift dokun.'**
  String cryptoSelectedSemantics(String name);

  /// No description provided for @cryptoPickerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kripto paralar'**
  String get cryptoPickerTitle;

  /// No description provided for @cryptoSearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Ad ya da kod ara (BTC, Ethereum…)'**
  String get cryptoSearchHint;

  /// No description provided for @cryptoLoading.
  ///
  /// In tr, this message translates to:
  /// **'Kripto listesi yükleniyor'**
  String get cryptoLoading;

  /// No description provided for @cryptoLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kripto listesi yüklenemedi'**
  String get cryptoLoadFailed;

  /// No description provided for @cryptoSourceNote.
  ///
  /// In tr, this message translates to:
  /// **'Fiyatlar Binance\'ten, dakikada bir güncellenir. Yatırım tavsiyesi değildir.'**
  String get cryptoSourceNote;

  /// No description provided for @priceDelayed.
  ///
  /// In tr, this message translates to:
  /// **'Gecikmeli'**
  String get priceDelayed;

  /// No description provided for @priceDelayedSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat gecikmeli, son güncelleme {time}'**
  String priceDelayedSemantics(String time);

  /// No description provided for @period5Y.
  ///
  /// In tr, this message translates to:
  /// **'5 yıl'**
  String get period5Y;

  /// No description provided for @vsPeriodReturnUpper.
  ///
  /// In tr, this message translates to:
  /// **'Dönem getirisi'**
  String get vsPeriodReturnUpper;

  /// No description provided for @vsTodayUpper.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get vsTodayUpper;

  /// No description provided for @vsMaxDrawdownUpper.
  ///
  /// In tr, this message translates to:
  /// **'En büyük düşüş'**
  String get vsMaxDrawdownUpper;

  /// No description provided for @vsVolatilityUpper.
  ///
  /// In tr, this message translates to:
  /// **'Oynaklık (yıllık)'**
  String get vsVolatilityUpper;

  /// No description provided for @vsRangePosition.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat dönem aralığının %{pct} noktasında'**
  String vsRangePosition(String pct);

  /// No description provided for @vsDayRangePosition.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat gün aralığının %{pct} noktasında'**
  String vsDayRangePosition(String pct);

  /// No description provided for @adPositionUpper.
  ///
  /// In tr, this message translates to:
  /// **'Pozisyonun'**
  String get adPositionUpper;

  /// No description provided for @adPositionLine.
  ///
  /// In tr, this message translates to:
  /// **'Pozisyonun: {amount} ({pct})'**
  String adPositionLine(String amount, String pct);

  /// No description provided for @adCrossedAboveCost.
  ///
  /// In tr, this message translates to:
  /// **'Maliyetinin üstüne çıktı'**
  String get adCrossedAboveCost;

  /// No description provided for @adCrossedBelowCost.
  ///
  /// In tr, this message translates to:
  /// **'Maliyetinin altına indi'**
  String get adCrossedBelowCost;

  /// Varlık ekranı, enflasyon satırının penceresi; month = son açıklanan TÜFE ayı (ör. Eylül)
  ///
  /// In tr, this message translates to:
  /// **'{month} TÜFE\'sine kadar'**
  String adInflationThrough(String month);

  /// Grafikte gün içi dönem başı çizgisinin etiketi: açılış saati ve değeri.
  ///
  /// In tr, this message translates to:
  /// **'Açılış · {time} · {value}'**
  String chartOpenLabel(String time, String value);

  /// No description provided for @posQuantity.
  ///
  /// In tr, this message translates to:
  /// **'Miktar'**
  String get posQuantity;

  /// No description provided for @posBuyPrice.
  ///
  /// In tr, this message translates to:
  /// **'Alış fiyatın (ortalama)'**
  String get posBuyPrice;

  /// No description provided for @posTodayPrice.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü fiyat'**
  String get posTodayPrice;

  /// No description provided for @posTotalCost.
  ///
  /// In tr, this message translates to:
  /// **'Ödediğin toplam'**
  String get posTotalCost;

  /// No description provided for @posCurrentValue.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü değer'**
  String get posCurrentValue;

  /// No description provided for @posPortfolioShare.
  ///
  /// In tr, this message translates to:
  /// **'Portföyündeki payı'**
  String get posPortfolioShare;

  /// No description provided for @posTotalPnl.
  ///
  /// In tr, this message translates to:
  /// **'Toplam kâr/zarar'**
  String get posTotalPnl;

  /// No description provided for @posPeriodPnl.
  ///
  /// In tr, this message translates to:
  /// **'{period} kâr/zarar'**
  String posPeriodPnl(String period);

  /// Gün içi grafikte gün başı çizgisinin etiketi, seanslı varlıkta (hisse): çizgi önceki kapanıştır.
  ///
  /// In tr, this message translates to:
  /// **'Önceki kapanış · {value}'**
  String chartPrevCloseLabel(String value);

  /// Gün içi grafikte gün başı (00:00) çizgisinin etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Gün başı · {value}'**
  String chartDayStartLabel(String value);

  /// Grafikte dönem başı çizgisinin etiketi: dönem başı tarihi ve değeri.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç · {date} · {value}'**
  String chartStartLabel(String date, String value);

  /// Varlık grafiğinin üstünde fiyat alarmı etiketi: hedef fiyat, yön işareti (▲/▼) ve koşul ya da konum metni.
  ///
  /// In tr, this message translates to:
  /// **'{price} {arrow} {detail}'**
  String chartAlarmLabel(String price, String arrow, String detail);

  /// Grafik üstü alarm etiketinde gösterilmeyen öteki alarmların sayısı.
  ///
  /// In tr, this message translates to:
  /// **'+{count}'**
  String chartAlarmMore(int count);

  /// Grafik üstü fiyat alarmı etiketinin ekran okuyucu metni.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat alarmı {price}, {detail}'**
  String chartAlarmA11y(String price, String detail);

  /// No description provided for @chartAlarmRises.
  ///
  /// In tr, this message translates to:
  /// **'üstüne çıkınca'**
  String get chartAlarmRises;

  /// No description provided for @chartAlarmFalls.
  ///
  /// In tr, this message translates to:
  /// **'altına inince'**
  String get chartAlarmFalls;

  /// No description provided for @chartAlarmAboveChart.
  ///
  /// In tr, this message translates to:
  /// **'grafiğin üstünde'**
  String get chartAlarmAboveChart;

  /// No description provided for @chartAlarmBelowChart.
  ///
  /// In tr, this message translates to:
  /// **'grafiğin altında'**
  String get chartAlarmBelowChart;

  /// Varlık grafiğinin üstünde ortalama maliyet çizgisinin etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Maliyetin {price}'**
  String chartCostLabel(String price);

  /// Maliyet görünen fiyat aralığının dışındayken etiket; detail ↑ (grafiğin üstünde) ya da ↓ (altında). Üst şerit dönem başı ve alarmla paylaşılır, kısa kalmalı.
  ///
  /// In tr, this message translates to:
  /// **'Maliyetin {price} {detail}'**
  String chartCostOutside(String price, String detail);

  /// Maliyet etiketinin ekran okuyucu metni (fiyat maliyetin üstünde).
  ///
  /// In tr, this message translates to:
  /// **'Maliyetin {price}. Fiyat maliyetinin {pct} üstünde.'**
  String chartCostA11yAbove(String price, String pct);

  /// Maliyet etiketinin ekran okuyucu metni (fiyat maliyetin altında).
  ///
  /// In tr, this message translates to:
  /// **'Maliyetin {price}. Fiyat maliyetinin {pct} altında.'**
  String chartCostA11yBelow(String price, String pct);

  /// Maliyet etiketinin ekran okuyucu metni (fiyat maliyete eşit).
  ///
  /// In tr, this message translates to:
  /// **'Maliyetin {price}. Fiyat maliyetinde.'**
  String chartCostA11yAt(String price);

  /// No description provided for @configureShort.
  ///
  /// In tr, this message translates to:
  /// **'Ayarla'**
  String get configureShort;

  /// No description provided for @posAvgCost.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama maliyet'**
  String get posAvgCost;

  /// No description provided for @costsEmptyRow.
  ///
  /// In tr, this message translates to:
  /// **'Masraflar · kaydedilmemiş'**
  String get costsEmptyRow;

  /// No description provided for @costsHowToAdd.
  ///
  /// In tr, this message translates to:
  /// **'Nasıl eklenir'**
  String get costsHowToAdd;

  /// No description provided for @costsEmptyA11y.
  ///
  /// In tr, this message translates to:
  /// **'Masraflar kaydedilmemiş. Nasıl ekleneceğini görmek için aç.'**
  String get costsEmptyA11y;

  /// No description provided for @costsNoAmountA11y.
  ///
  /// In tr, this message translates to:
  /// **'tutar kaydı yok'**
  String get costsNoAmountA11y;

  /// Ana sayfada aşağı çekip yenileme başarıyla bitince kısa bildirim.
  ///
  /// In tr, this message translates to:
  /// **'Fiyatlar güncellendi · {time}'**
  String pricesRefreshedAt(String time);

  /// No description provided for @todayGoalNone.
  ///
  /// In tr, this message translates to:
  /// **'Hedefin yok'**
  String get todayGoalNone;

  /// No description provided for @pfModeTotal.
  ///
  /// In tr, this message translates to:
  /// **'Toplam'**
  String get pfModeTotal;

  /// No description provided for @pfModeToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get pfModeToday;

  /// No description provided for @pfModeA11y.
  ///
  /// In tr, this message translates to:
  /// **'Kartlarda gösterilen: {mode}'**
  String pfModeA11y(String mode);

  /// No description provided for @pfAssetsHeader.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 varlık} other{{count} varlık}}'**
  String pfAssetsHeader(int count);

  /// No description provided for @pfAltinGramSatiri.
  ///
  /// In tr, this message translates to:
  /// **'Toplam {gram} gr · 24 ayar karşılığı {has} gr'**
  String pfAltinGramSatiri(String gram, String has);

  /// No description provided for @pfAltinGramSemantik.
  ///
  /// In tr, this message translates to:
  /// **'Altının toplamı {gram} gram, 24 ayar karşılığı {has} gram'**
  String pfAltinGramSemantik(String gram, String has);

  /// No description provided for @pfTodayTraded.
  ///
  /// In tr, this message translates to:
  /// **'Bugün işlem var'**
  String get pfTodayTraded;

  /// No description provided for @pfTodayNoData.
  ///
  /// In tr, this message translates to:
  /// **'Gün içi veri yok'**
  String get pfTodayNoData;

  /// No description provided for @pfTodayWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Veri bekleniyor'**
  String get pfTodayWaiting;

  /// No description provided for @sortTodayMove.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü hareket'**
  String get sortTodayMove;

  /// No description provided for @sortTodayMoveSub.
  ///
  /// In tr, this message translates to:
  /// **'En çok oynayan önce'**
  String get sortTodayMoveSub;

  /// No description provided for @sortName.
  ///
  /// In tr, this message translates to:
  /// **'Ada göre'**
  String get sortName;

  /// No description provided for @sortNameSub.
  ///
  /// In tr, this message translates to:
  /// **'A\'dan Z\'ye'**
  String get sortNameSub;

  /// No description provided for @chartNowLabel.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi'**
  String get chartNowLabel;

  /// No description provided for @vsWatch.
  ///
  /// In tr, this message translates to:
  /// **'Takip et'**
  String get vsWatch;

  /// No description provided for @vsSelect.
  ///
  /// In tr, this message translates to:
  /// **'Bunu seç'**
  String get vsSelect;

  /// No description provided for @vsGoToPosition.
  ///
  /// In tr, this message translates to:
  /// **'Pozisyonuma git'**
  String get vsGoToPosition;

  /// No description provided for @vsOwnedNote.
  ///
  /// In tr, this message translates to:
  /// **'Bu varlık portföyünde. Al ve sat pozisyon ekranından yapılır.'**
  String get vsOwnedNote;

  /// No description provided for @vsRemovedFromWatchlist.
  ///
  /// In tr, this message translates to:
  /// **'{name} takipten çıkarıldı'**
  String vsRemovedFromWatchlist(String name);

  /// No description provided for @vsChartSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{name} fiyat grafiği, {period}'**
  String vsChartSemantics(String name, String period);

  /// No description provided for @vsOpenDetailSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{name} grafiğini ve istatistiklerini gör'**
  String vsOpenDetailSemantics(String name);

  /// No description provided for @vsWatchSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{name} takibe al'**
  String vsWatchSemantics(String name);

  /// No description provided for @vsUnwatchSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{name} takipten çıkar'**
  String vsUnwatchSemantics(String name);

  /// No description provided for @vsLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat geçmişi alınamadı. Bağlantını kontrol edip dönemi yeniden seç.'**
  String get vsLoadFailed;

  /// No description provided for @vsSheetSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{name} varlık sayfası'**
  String vsSheetSemantics(String name);

  /// No description provided for @searchRecentUpper.
  ///
  /// In tr, this message translates to:
  /// **'Son baktıkların'**
  String get searchRecentUpper;

  /// No description provided for @searchMarketsUpper.
  ///
  /// In tr, this message translates to:
  /// **'Piyasalar'**
  String get searchMarketsUpper;

  /// No description provided for @searchShowAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü ({count})'**
  String searchShowAll(int count);

  /// No description provided for @searchInPortfolioTag.
  ///
  /// In tr, this message translates to:
  /// **'Portföyünde'**
  String get searchInPortfolioTag;

  /// No description provided for @searchAssetsSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Varlık ara'**
  String get searchAssetsSemantics;

  /// No description provided for @searchChip.
  ///
  /// In tr, this message translates to:
  /// **'Ara'**
  String get searchChip;

  /// No description provided for @aramaIpucuOrnekli.
  ///
  /// In tr, this message translates to:
  /// **'ör. THYAO ya da 5 çeyrek'**
  String get aramaIpucuOrnekli;

  /// No description provided for @aramaHizliHesap.
  ///
  /// In tr, this message translates to:
  /// **'{miktar} {ad} ≈ {tutar}'**
  String aramaHizliHesap(String miktar, String ad, String tutar);

  /// No description provided for @aramaHizliHesapEkle.
  ///
  /// In tr, this message translates to:
  /// **'Portföyüne ekle'**
  String get aramaHizliHesapEkle;

  /// Genel aramada ters hızlı hesap: o TL ile kaç birim alınır (₺10.000 ≈ 2,6 Çeyrek Altın).
  ///
  /// In tr, this message translates to:
  /// **'{tutar} ≈ {miktar} {ad}'**
  String aramaHizliHesapTers(String tutar, String miktar, String ad);

  /// No description provided for @aramaHizliHesapKuyumcuSatis.
  ///
  /// In tr, this message translates to:
  /// **'Kuyumcu satış fiyatından'**
  String get aramaHizliHesapKuyumcuSatis;

  /// No description provided for @aramaHizliHesapSatis.
  ///
  /// In tr, this message translates to:
  /// **'Satış fiyatından'**
  String get aramaHizliHesapSatis;

  /// No description provided for @hataBizeYaz.
  ///
  /// In tr, this message translates to:
  /// **'Sorun sürüyorsa bize yaz'**
  String get hataBizeYaz;

  /// No description provided for @hataBizeYazEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Sorun sürüyorsa bize e-posta yaz'**
  String get hataBizeYazEtiket;

  /// No description provided for @hataMailAcilamadi.
  ///
  /// In tr, this message translates to:
  /// **'E-posta uygulaması açılamadı. Bu adrese yazabilirsin:'**
  String get hataMailAcilamadi;

  /// No description provided for @hataAdresiKopyala.
  ///
  /// In tr, this message translates to:
  /// **'Adresi kopyala'**
  String get hataAdresiKopyala;

  /// No description provided for @hataAdresKopyalandi.
  ///
  /// In tr, this message translates to:
  /// **'Adres kopyalandı'**
  String get hataAdresKopyalandi;

  /// No description provided for @hataBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Hata'**
  String get hataBaslik;

  /// No description provided for @hataBaglanti.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı kurulamadı. İnternetini kontrol et; VPN kullanıyorsan kapatıp tekrar dene.'**
  String get hataBaglanti;

  /// No description provided for @hataBilinmeyen.
  ///
  /// In tr, this message translates to:
  /// **'Bilinmeyen bir hata oluştu.'**
  String get hataBilinmeyen;

  /// No description provided for @hataGenel.
  ///
  /// In tr, this message translates to:
  /// **'Bir şeyler ters gitti, tekrar dene.'**
  String get hataGenel;

  /// No description provided for @hataVeriOkunamadi.
  ///
  /// In tr, this message translates to:
  /// **'Sunucudan gelen veri okunamadı.'**
  String get hataVeriOkunamadi;

  /// No description provided for @hataKayitVar.
  ///
  /// In tr, this message translates to:
  /// **'Bu kayıt zaten var.'**
  String get hataKayitVar;

  /// No description provided for @hataYetkiYok.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem için yetkin yok.'**
  String get hataYetkiYok;

  /// No description provided for @hataVeriIslemi.
  ///
  /// In tr, this message translates to:
  /// **'Veri işlemi başarısız oldu.'**
  String get hataVeriIslemi;

  /// No description provided for @hataDosyaIslemi.
  ///
  /// In tr, this message translates to:
  /// **'Dosya işlemi başarısız oldu.'**
  String get hataDosyaIslemi;

  /// No description provided for @hataOturumDoldu.
  ///
  /// In tr, this message translates to:
  /// **'Oturumun süresi doldu. Tekrar giriş yap.'**
  String get hataOturumDoldu;

  /// No description provided for @hataCokDeneme.
  ///
  /// In tr, this message translates to:
  /// **'Çok fazla deneme. Lütfen birkaç dakika sonra tekrar dene.'**
  String get hataCokDeneme;

  /// No description provided for @hataIslemTamamlanamadi.
  ///
  /// In tr, this message translates to:
  /// **'İşlem tamamlanamadı. Biraz sonra tekrar dene.'**
  String get hataIslemTamamlanamadi;

  /// No description provided for @grafikYukleniyor.
  ///
  /// In tr, this message translates to:
  /// **'Grafik yükleniyor'**
  String get grafikYukleniyor;

  /// No description provided for @searchRecentRemove.
  ///
  /// In tr, this message translates to:
  /// **'Listeden kaldır'**
  String get searchRecentRemove;

  /// No description provided for @searchAllActions.
  ///
  /// In tr, this message translates to:
  /// **'Tüm eylemler'**
  String get searchAllActions;

  /// No description provided for @searchShortHint.
  ///
  /// In tr, this message translates to:
  /// **'Hisse, fon, altın, döviz, kripto'**
  String get searchShortHint;

  /// No description provided for @kullaniciAdiBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı adını seç'**
  String get kullaniciAdiBaslik;

  /// No description provided for @kullaniciAdiAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Ortağın seni bu adla görür, uygulamada da bu ad görünür. Sonra Ayarlar > Hesap\'tan değiştirebilirsin.'**
  String get kullaniciAdiAciklama;

  /// No description provided for @kullaniciAdiZorunluNot.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek için bir kullanıcı adı gerekiyor. Uygun bir ad seçtiğin an devam edebilirsin.'**
  String get kullaniciAdiZorunluNot;

  /// No description provided for @kullaniciAdiUygunDevam.
  ///
  /// In tr, this message translates to:
  /// **'Bu ad uygun. Devam edebilirsin.'**
  String get kullaniciAdiUygunDevam;

  /// No description provided for @kullaniciAdiEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı adı'**
  String get kullaniciAdiEtiket;

  /// No description provided for @kullaniciAdiKurallar.
  ///
  /// In tr, this message translates to:
  /// **'3-20 karakter: harf, rakam, nokta ve alt çizgi. Harfle başlar, boşluk olmaz.'**
  String get kullaniciAdiKurallar;

  /// No description provided for @kullaniciAdiHataBicim.
  ///
  /// In tr, this message translates to:
  /// **'3-20 karakter olmalı; harfle başlar, yalnız harf, rakam, . ve _ içerir.'**
  String get kullaniciAdiHataBicim;

  /// No description provided for @kullaniciAdiHataUygunsuz.
  ///
  /// In tr, this message translates to:
  /// **'Bu ad uygun değil. Başka bir ad dene.'**
  String get kullaniciAdiHataUygunsuz;

  /// No description provided for @kullaniciAdiHataAyrilmis.
  ///
  /// In tr, this message translates to:
  /// **'Bu ad ayrılmış. Başka bir ad dene.'**
  String get kullaniciAdiHataAyrilmis;

  /// No description provided for @kullaniciAdiHataAlinmis.
  ///
  /// In tr, this message translates to:
  /// **'Bu ad alınmış. Başka bir ad dene.'**
  String get kullaniciAdiHataAlinmis;

  /// No description provided for @kullaniciAdiHataBilinmiyor.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilemedi. Biraz sonra tekrar dene.'**
  String get kullaniciAdiHataBilinmiyor;

  /// No description provided for @kullaniciAdiUygun.
  ///
  /// In tr, this message translates to:
  /// **'Bu ad kullanılabilir.'**
  String get kullaniciAdiUygun;

  /// No description provided for @kullaniciAdiDevam.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get kullaniciAdiDevam;

  /// No description provided for @kullaniciAdiSecilmedi.
  ///
  /// In tr, this message translates to:
  /// **'Henüz seçilmedi'**
  String get kullaniciAdiSecilmedi;

  /// No description provided for @kullaniciAdiCikis.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yap'**
  String get kullaniciAdiCikis;

  /// No description provided for @deletedFilter.
  ///
  /// In tr, this message translates to:
  /// **'Silinenler'**
  String get deletedFilter;

  /// No description provided for @deletedEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Silinmiş kayıt yok'**
  String get deletedEmptyTitle;

  /// No description provided for @deletedEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Bir varlığı sildiğinde alım, satım ve silinme tarihleri burada durur; portföy toplamına girmez.'**
  String get deletedEmptyBody;

  /// No description provided for @ipoTitle.
  ///
  /// In tr, this message translates to:
  /// **'Halka arzlar'**
  String get ipoTitle;

  /// No description provided for @ipoProfileRowSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Takvim, fiyat ve katılım kaydı'**
  String get ipoProfileRowSubtitle;

  /// No description provided for @ipoGroupTalep.
  ///
  /// In tr, this message translates to:
  /// **'Talep toplanıyor'**
  String get ipoGroupTalep;

  /// No description provided for @ipoGroupYaklasan.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşan'**
  String get ipoGroupYaklasan;

  /// No description provided for @ipoGroupIslemBekliyor.
  ///
  /// In tr, this message translates to:
  /// **'İşlem görmeyi bekliyor'**
  String get ipoGroupIslemBekliyor;

  /// No description provided for @ipoGroupIslemGoruyor.
  ///
  /// In tr, this message translates to:
  /// **'İşlem görüyor'**
  String get ipoGroupIslemGoruyor;

  /// No description provided for @ipoGroupBilinmiyor.
  ///
  /// In tr, this message translates to:
  /// **'Tarihi belirsiz'**
  String get ipoGroupBilinmiyor;

  /// No description provided for @ipoOfflineNote.
  ///
  /// In tr, this message translates to:
  /// **'Çevrimdışı: {tarih} tarihli liste gösteriliyor.'**
  String ipoOfflineNote(String tarih);

  /// No description provided for @ipoOfflineNoDate.
  ///
  /// In tr, this message translates to:
  /// **'Çevrimdışı: kayıtlı liste gösteriliyor.'**
  String get ipoOfflineNoDate;

  /// No description provided for @ipoListDate.
  ///
  /// In tr, this message translates to:
  /// **'Liste tarihi: {tarih}'**
  String ipoListDate(String tarih);

  /// No description provided for @ipoEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Şu an listede halka arz yok.'**
  String get ipoEmpty;

  /// No description provided for @ipoDisclaimer.
  ///
  /// In tr, this message translates to:
  /// **'Bilgi amaçlıdır, yatırım tavsiyesi değildir. Tarih ve fiyatı aracı kurumundan doğrula.'**
  String get ipoDisclaimer;

  /// No description provided for @ipoRowTalep.
  ///
  /// In tr, this message translates to:
  /// **'Talep: {aralik}'**
  String ipoRowTalep(String aralik);

  /// No description provided for @ipoRowIslem.
  ///
  /// In tr, this message translates to:
  /// **'İşlem: {tarih}'**
  String ipoRowIslem(String tarih);

  /// No description provided for @ipoFieldTalep.
  ///
  /// In tr, this message translates to:
  /// **'Talep toplama'**
  String get ipoFieldTalep;

  /// No description provided for @ipoFieldFiyat.
  ///
  /// In tr, this message translates to:
  /// **'Halka arz fiyatı'**
  String get ipoFieldFiyat;

  /// No description provided for @ipoFieldDagitim.
  ///
  /// In tr, this message translates to:
  /// **'Dağıtım'**
  String get ipoFieldDagitim;

  /// No description provided for @ipoFieldIslem.
  ///
  /// In tr, this message translates to:
  /// **'İşlem başlangıcı'**
  String get ipoFieldIslem;

  /// No description provided for @ipoFieldPazar.
  ///
  /// In tr, this message translates to:
  /// **'Pazar'**
  String get ipoFieldPazar;

  /// No description provided for @ipoFieldGuncelleme.
  ///
  /// In tr, this message translates to:
  /// **'Bilgi tarihi'**
  String get ipoFieldGuncelleme;

  /// No description provided for @ipoDagitimEsit.
  ///
  /// In tr, this message translates to:
  /// **'Eşit'**
  String get ipoDagitimEsit;

  /// No description provided for @ipoDagitimOransal.
  ///
  /// In tr, this message translates to:
  /// **'Oransal'**
  String get ipoDagitimOransal;

  /// No description provided for @ipoOpenSource.
  ///
  /// In tr, this message translates to:
  /// **'Kaynağı aç'**
  String get ipoOpenSource;

  /// No description provided for @ipoSourceFailed.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı açılamadı.'**
  String get ipoSourceFailed;

  /// No description provided for @ipoAddToCalendar.
  ///
  /// In tr, this message translates to:
  /// **'Takvime ekle'**
  String get ipoAddToCalendar;

  /// No description provided for @ipoAddToCalendarA11y.
  ///
  /// In tr, this message translates to:
  /// **'Talep son günü ve işlem başlangıcını takvime ekle'**
  String get ipoAddToCalendarA11y;

  /// No description provided for @ipoCalendarDeadline.
  ///
  /// In tr, this message translates to:
  /// **'{kod} talep son günü'**
  String ipoCalendarDeadline(String kod);

  /// No description provided for @ipoCalendarFirstTrade.
  ///
  /// In tr, this message translates to:
  /// **'{kod} işlem başlangıcı'**
  String ipoCalendarFirstTrade(String kod);

  /// No description provided for @ipoCalendarSubject.
  ///
  /// In tr, this message translates to:
  /// **'{kod} halka arz tarihleri'**
  String ipoCalendarSubject(String kod);

  /// No description provided for @addToCalendar.
  ///
  /// In tr, this message translates to:
  /// **'Takvime ekle'**
  String get addToCalendar;

  /// No description provided for @calendarDepositMaturity.
  ///
  /// In tr, this message translates to:
  /// **'Vadeli mevduat vade günü'**
  String get calendarDepositMaturity;

  /// No description provided for @calendarCouponDay.
  ///
  /// In tr, this message translates to:
  /// **'{ad} kupon günü'**
  String calendarCouponDay(String ad);

  /// No description provided for @calendarDividendEstimated.
  ///
  /// In tr, this message translates to:
  /// **'{kod} temettü günü (tahmini)'**
  String calendarDividendEstimated(String kod);

  /// No description provided for @calendarDividendNote.
  ///
  /// In tr, this message translates to:
  /// **'Geçen yılın hak gününün yıl dönümü. Şirketin açıkladığı bir tarih değil.'**
  String get calendarDividendNote;

  /// No description provided for @ipoParticipate.
  ///
  /// In tr, this message translates to:
  /// **'Katıldım, portföye ekle'**
  String get ipoParticipate;

  /// No description provided for @ipoParticipateHint.
  ///
  /// In tr, this message translates to:
  /// **'Sana düşen lot sayısını yaz; alış fiyatı ve tarih hazır gelir. İşlem başlayana kadar hisse portföyünde halka arz fiyatıyla görünür.'**
  String get ipoParticipateHint;

  /// No description provided for @ipoParticipateHintTraded.
  ///
  /// In tr, this message translates to:
  /// **'Sana düşen lot sayısını yaz; alış fiyatı (halka arz fiyatı) ve ilk işlem günü hazır gelir. Hisse portföyünde canlı fiyatıyla görünür.'**
  String get ipoParticipateHintTraded;

  /// No description provided for @ipoParticipateNoPrice.
  ///
  /// In tr, this message translates to:
  /// **'Halka arz fiyatı listede yok: formda alış fiyatını kendin yaz. İşlem görmeyen hissenin fiyatı bulunamaz; boş bırakırsan maliyet 0 kaydedilir.'**
  String get ipoParticipateNoPrice;

  /// No description provided for @ipoParticipateLater.
  ///
  /// In tr, this message translates to:
  /// **'Dağıtım sonuçları talep toplama bitince açıklanır. Katıldıysan o zaman buradan portföyüne ekleyebilirsin.'**
  String get ipoParticipateLater;

  /// No description provided for @ipoParticipationSaved.
  ///
  /// In tr, this message translates to:
  /// **'Halka arz lotun portföyüne eklendi.'**
  String get ipoParticipationSaved;

  /// No description provided for @txDateLabeled.
  ///
  /// In tr, this message translates to:
  /// **'{tur}: {tarih}'**
  String txDateLabeled(String tur, String tarih);

  /// No description provided for @deletedOnDate.
  ///
  /// In tr, this message translates to:
  /// **'Silinme: {tarih}'**
  String deletedOnDate(String tarih);

  /// No description provided for @pickGoldPrompt.
  ///
  /// In tr, this message translates to:
  /// **'Bir altın türü seç'**
  String get pickGoldPrompt;

  /// No description provided for @pickCurrencyPrompt.
  ///
  /// In tr, this message translates to:
  /// **'Bir döviz seç'**
  String get pickCurrencyPrompt;

  /// No description provided for @raceLive.
  ///
  /// In tr, this message translates to:
  /// **'Canlı'**
  String get raceLive;

  /// No description provided for @raceLiveJustNow.
  ///
  /// In tr, this message translates to:
  /// **'Canlı · az önce güncellendi'**
  String get raceLiveJustNow;

  /// No description provided for @raceLiveSecondsAgo.
  ///
  /// In tr, this message translates to:
  /// **'Canlı · {n} sn önce güncellendi'**
  String raceLiveSecondsAgo(int n);

  /// No description provided for @raceLiveMinutesAgo.
  ///
  /// In tr, this message translates to:
  /// **'Canlı · {n} dk önce güncellendi'**
  String raceLiveMinutesAgo(int n);

  /// No description provided for @raceYou.
  ///
  /// In tr, this message translates to:
  /// **'Sen'**
  String get raceYou;

  /// No description provided for @raceYouTag.
  ///
  /// In tr, this message translates to:
  /// **'Sen'**
  String get raceYouTag;

  /// No description provided for @raceVs.
  ///
  /// In tr, this message translates to:
  /// **'VS'**
  String get raceVs;

  /// No description provided for @raceGapToLeader.
  ///
  /// In tr, this message translates to:
  /// **'Lidere {fark} puan'**
  String raceGapToLeader(String fark);

  /// No description provided for @duelTied.
  ///
  /// In tr, this message translates to:
  /// **'Başa baş gidiyorsunuz'**
  String get duelTied;

  /// No description provided for @duelAhead.
  ///
  /// In tr, this message translates to:
  /// **'{adIyelik} {fark} puan önündesin'**
  String duelAhead(String ad, String adIyelik, String fark);

  /// No description provided for @raceRankUp.
  ///
  /// In tr, this message translates to:
  /// **'{n} sıra yükseldi'**
  String raceRankUp(int n);

  /// No description provided for @raceRankDown.
  ///
  /// In tr, this message translates to:
  /// **'{n} sıra düştü'**
  String raceRankDown(int n);

  /// No description provided for @filterButton.
  ///
  /// In tr, this message translates to:
  /// **'Filtrele'**
  String get filterButton;

  /// No description provided for @filterButtonActive.
  ///
  /// In tr, this message translates to:
  /// **'Filtrele, {n} etkin'**
  String filterButtonActive(int n);

  /// No description provided for @filterReset.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırla'**
  String get filterReset;

  /// No description provided for @filterPeriodHeader.
  ///
  /// In tr, this message translates to:
  /// **'Dönem'**
  String get filterPeriodHeader;

  /// No description provided for @filterTypeHeader.
  ///
  /// In tr, this message translates to:
  /// **'Tür'**
  String get filterTypeHeader;

  /// No description provided for @filterShowN.
  ///
  /// In tr, this message translates to:
  /// **'{n} kaydı göster'**
  String filterShowN(int n);

  /// No description provided for @filterNoMatch.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşen kayıt yok'**
  String get filterNoMatch;

  /// No description provided for @filterRemove.
  ///
  /// In tr, this message translates to:
  /// **'{ad} filtresini kaldır'**
  String filterRemove(String ad);

  /// No description provided for @assetTypeDeposit.
  ///
  /// In tr, this message translates to:
  /// **'Mevduat'**
  String get assetTypeDeposit;

  /// No description provided for @assetTypePension.
  ///
  /// In tr, this message translates to:
  /// **'BES'**
  String get assetTypePension;

  /// No description provided for @tickerHintDeposit.
  ///
  /// In tr, this message translates to:
  /// **'Sözleşmeden hesaplanır'**
  String get tickerHintDeposit;

  /// No description provided for @tickerHintPension.
  ///
  /// In tr, this message translates to:
  /// **'TEFAS emeklilik fonu kodu'**
  String get tickerHintPension;

  /// No description provided for @depositBank.
  ///
  /// In tr, this message translates to:
  /// **'Banka'**
  String get depositBank;

  /// No description provided for @depositPrincipal.
  ///
  /// In tr, this message translates to:
  /// **'Yatırdığın tutar'**
  String get depositPrincipal;

  /// No description provided for @depositRate.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık faiz (brüt, %)'**
  String get depositRate;

  /// No description provided for @depositKindTerm.
  ///
  /// In tr, this message translates to:
  /// **'Vadeli'**
  String get depositKindTerm;

  /// No description provided for @depositKindDaily.
  ///
  /// In tr, this message translates to:
  /// **'Günlük faizli'**
  String get depositKindDaily;

  /// No description provided for @depositTerm.
  ///
  /// In tr, this message translates to:
  /// **'Vade'**
  String get depositTerm;

  /// No description provided for @depositDays.
  ///
  /// In tr, this message translates to:
  /// **'{n} gün'**
  String depositDays(int n);

  /// No description provided for @depositCustomDays.
  ///
  /// In tr, this message translates to:
  /// **'Özel'**
  String get depositCustomDays;

  /// No description provided for @depositCustomDaysHint.
  ///
  /// In tr, this message translates to:
  /// **'Gün sayısı'**
  String get depositCustomDaysHint;

  /// No description provided for @depositStart.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç'**
  String get depositStart;

  /// No description provided for @depositWithholding.
  ///
  /// In tr, this message translates to:
  /// **'Stopaj (%)'**
  String get depositWithholding;

  /// No description provided for @depositWithholdingHint.
  ///
  /// In tr, this message translates to:
  /// **'Vadeye göre önerildi. Bankan farklı uyguluyorsa düzelt.'**
  String get depositWithholdingHint;

  /// No description provided for @depositMaturity.
  ///
  /// In tr, this message translates to:
  /// **'Vade sonu'**
  String get depositMaturity;

  /// No description provided for @depositNetReturn.
  ///
  /// In tr, this message translates to:
  /// **'Net getiri'**
  String get depositNetReturn;

  /// No description provided for @depositAtMaturity.
  ///
  /// In tr, this message translates to:
  /// **'Vade sonunda'**
  String get depositAtMaturity;

  /// No description provided for @depositDailyNet.
  ///
  /// In tr, this message translates to:
  /// **'Günlük net'**
  String get depositDailyNet;

  /// No description provided for @depositErrorBank.
  ///
  /// In tr, this message translates to:
  /// **'Banka adını yaz.'**
  String get depositErrorBank;

  /// No description provided for @depositErrorPrincipal.
  ///
  /// In tr, this message translates to:
  /// **'Tutarı yaz.'**
  String get depositErrorPrincipal;

  /// No description provided for @depositErrorRate.
  ///
  /// In tr, this message translates to:
  /// **'Faiz oranını yaz.'**
  String get depositErrorRate;

  /// No description provided for @depositErrorDays.
  ///
  /// In tr, this message translates to:
  /// **'Vadeyi gün olarak yaz.'**
  String get depositErrorDays;

  /// No description provided for @depositErrorWithholding.
  ///
  /// In tr, this message translates to:
  /// **'Stopaj 0 ile 100 arasında olmalı.'**
  String get depositErrorWithholding;

  /// No description provided for @depositAccrualNote.
  ///
  /// In tr, this message translates to:
  /// **'Faiz vade sonunda anaparaya eklenir; o güne kadar değer anaparada kalır. Vadeyi erken bozarsan banka faizi ödemeyebilir.'**
  String get depositAccrualNote;

  /// No description provided for @depositPeriodN.
  ///
  /// In tr, this message translates to:
  /// **'{n}. dönem'**
  String depositPeriodN(int n);

  /// No description provided for @depositDaysLeft.
  ///
  /// In tr, this message translates to:
  /// **'Vadeye {n} gün'**
  String depositDaysLeft(int n);

  /// No description provided for @depositMatured.
  ///
  /// In tr, this message translates to:
  /// **'Vadesi doldu'**
  String get depositMatured;

  /// No description provided for @depositMaturedBody.
  ///
  /// In tr, this message translates to:
  /// **'Faiz eklendi. Yeni dönemi başlatmak için yeni faizi gir; girmezsen değer olduğu gibi kalır.'**
  String get depositMaturedBody;

  /// No description provided for @depositThisPeriod.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönem net'**
  String get depositThisPeriod;

  /// No description provided for @depositRenew.
  ///
  /// In tr, this message translates to:
  /// **'Yenile'**
  String get depositRenew;

  /// No description provided for @depositWithdraw.
  ///
  /// In tr, this message translates to:
  /// **'Çektim'**
  String get depositWithdraw;

  /// No description provided for @depositRenewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni dönem'**
  String get depositRenewTitle;

  /// No description provided for @depositRenewSaved.
  ///
  /// In tr, this message translates to:
  /// **'Yeni dönem başladı'**
  String get depositRenewSaved;

  /// No description provided for @depositRateUpdate.
  ///
  /// In tr, this message translates to:
  /// **'Oranı güncelle'**
  String get depositRateUpdate;

  /// No description provided for @depositWithdrawTitle.
  ///
  /// In tr, this message translates to:
  /// **'Parayı çektin mi?'**
  String get depositWithdrawTitle;

  /// No description provided for @depositWithdrawBody.
  ///
  /// In tr, this message translates to:
  /// **'Mevduat bugünkü değeriyle ({amount}) satılmış olarak kaydedilir.'**
  String depositWithdrawBody(String amount);

  /// No description provided for @depositWithdrawConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Çektim, kapat'**
  String get depositWithdrawConfirm;

  /// No description provided for @depositWithdrawn.
  ///
  /// In tr, this message translates to:
  /// **'Mevduat kapatıldı'**
  String get depositWithdrawn;

  /// No description provided for @pensionCompany.
  ///
  /// In tr, this message translates to:
  /// **'Emeklilik şirketi'**
  String get pensionCompany;

  /// No description provided for @pensionCompanyHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn. Anadolu Hayat'**
  String get pensionCompanyHint;

  /// No description provided for @pensionEntryDate.
  ///
  /// In tr, this message translates to:
  /// **'Sisteme giriş'**
  String get pensionEntryDate;

  /// No description provided for @pensionEntryDateHint.
  ///
  /// In tr, this message translates to:
  /// **'Devlet katkısının hak ediş oranı buna bağlı.'**
  String get pensionEntryDateHint;

  /// No description provided for @pensionFunds.
  ///
  /// In tr, this message translates to:
  /// **'Fon dağılımı'**
  String get pensionFunds;

  /// No description provided for @pensionAddFund.
  ///
  /// In tr, this message translates to:
  /// **'Fon ekle'**
  String get pensionAddFund;

  /// No description provided for @pensionShareTotal.
  ///
  /// In tr, this message translates to:
  /// **'Toplam {pct}'**
  String pensionShareTotal(String pct);

  /// No description provided for @pensionShareError.
  ///
  /// In tr, this message translates to:
  /// **'Fon payları toplamı %100 olmalı.'**
  String get pensionShareError;

  /// No description provided for @pensionFundError.
  ///
  /// In tr, this message translates to:
  /// **'En az bir emeklilik fonu seç.'**
  String get pensionFundError;

  /// No description provided for @pensionGov.
  ///
  /// In tr, this message translates to:
  /// **'Devlet katkısı'**
  String get pensionGov;

  /// No description provided for @pensionGovFund.
  ///
  /// In tr, this message translates to:
  /// **'Devlet katkısı fonu'**
  String get pensionGovFund;

  /// No description provided for @pensionGovFundHint.
  ///
  /// In tr, this message translates to:
  /// **'Bilmiyorsan boş bırak; devlet katkısı eklenmez.'**
  String get pensionGovFundHint;

  /// No description provided for @pensionMonthly.
  ///
  /// In tr, this message translates to:
  /// **'Aylık katkı'**
  String get pensionMonthly;

  /// No description provided for @pensionDay.
  ///
  /// In tr, this message translates to:
  /// **'Katkı günü'**
  String get pensionDay;

  /// No description provided for @pensionErrorCompany.
  ///
  /// In tr, this message translates to:
  /// **'Şirket adını yaz.'**
  String get pensionErrorCompany;

  /// No description provided for @pensionErrorBalance.
  ///
  /// In tr, this message translates to:
  /// **'Ana para ile getirinin toplamı sıfırdan büyük olmalı.'**
  String get pensionErrorBalance;

  /// No description provided for @pensionErrorGovFund.
  ///
  /// In tr, this message translates to:
  /// **'Devlet katkısı birikimi için fonu da seç.'**
  String get pensionErrorGovFund;

  /// No description provided for @pensionPriceMissing.
  ///
  /// In tr, this message translates to:
  /// **'{code} fonunun fiyatı alınamadı. Birazdan tekrar dene.'**
  String pensionPriceMissing(String code);

  /// No description provided for @pensionPickFund.
  ///
  /// In tr, this message translates to:
  /// **'Emeklilik fonu seç'**
  String get pensionPickFund;

  /// No description provided for @pensionPickGovFund.
  ///
  /// In tr, this message translates to:
  /// **'Devlet katkısı fonu seç'**
  String get pensionPickGovFund;

  /// No description provided for @pensionSearchFund.
  ///
  /// In tr, this message translates to:
  /// **'Fon kodu ya da adı'**
  String get pensionSearchFund;

  /// No description provided for @pensionNoFundFound.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşen emeklilik fonu yok'**
  String get pensionNoFundFound;

  /// No description provided for @pensionCardTitle.
  ///
  /// In tr, this message translates to:
  /// **'BES'**
  String get pensionCardTitle;

  /// No description provided for @pensionYear.
  ///
  /// In tr, this message translates to:
  /// **'{n}. yıl'**
  String pensionYear(int n);

  /// No description provided for @pensionTotal.
  ///
  /// In tr, this message translates to:
  /// **'Toplam birikim'**
  String get pensionTotal;

  /// No description provided for @pensionOwn.
  ///
  /// In tr, this message translates to:
  /// **'Senin katkın'**
  String get pensionOwn;

  /// No description provided for @pensionGovShort.
  ///
  /// In tr, this message translates to:
  /// **'Devlet'**
  String get pensionGovShort;

  /// No description provided for @pensionReturn.
  ///
  /// In tr, this message translates to:
  /// **'Getiri'**
  String get pensionReturn;

  /// No description provided for @pensionIfLeave.
  ///
  /// In tr, this message translates to:
  /// **'Bugün çıkarsan (vergi öncesi)'**
  String get pensionIfLeave;

  /// No description provided for @pensionVesting.
  ///
  /// In tr, this message translates to:
  /// **'Devlet katkısı hak ediş'**
  String get pensionVesting;

  /// No description provided for @currentValueUpper.
  ///
  /// In tr, this message translates to:
  /// **'Güncel değer'**
  String get currentValueUpper;

  /// No description provided for @depositCardRate.
  ///
  /// In tr, this message translates to:
  /// **'Faiz'**
  String get depositCardRate;

  /// No description provided for @depositCardRateValue.
  ///
  /// In tr, this message translates to:
  /// **'%{rate} brüt · stopaj %{wht}'**
  String depositCardRateValue(String rate, String wht);

  /// No description provided for @depositWithholdingManual.
  ///
  /// In tr, this message translates to:
  /// **'Bu oranı sen girdin; vade ya da tarih değişince öneri üstüne yazılmaz.'**
  String get depositWithholdingManual;

  /// No description provided for @depositAccrualNoteDaily.
  ///
  /// In tr, this message translates to:
  /// **'Faiz her gün sonunda net olarak eklenir; gün içinde değer değişmez.'**
  String get depositAccrualNoteDaily;

  /// No description provided for @depositAlreadyMatured.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönemin vadesi {date} tarihinde dolmuş. Kaydettikten sonra karttan yeni dönemi başlatabilirsin.'**
  String depositAlreadyMatured(String date);

  /// No description provided for @depositRenewStartHint.
  ///
  /// In tr, this message translates to:
  /// **'Banka vadeli hesabı vade gününde yeniler. Başka bir günde yenilediysen tarihi değiştir; aradaki günler faizsiz sayılır.'**
  String get depositRenewStartHint;

  /// No description provided for @pensionVestingNextIn.
  ///
  /// In tr, this message translates to:
  /// **'{now} · {duration} sonra {next}'**
  String pensionVestingNextIn(String now, String duration, String next);

  /// No description provided for @pensionVestingSoon.
  ///
  /// In tr, this message translates to:
  /// **'{now} · bir ay içinde {next}'**
  String pensionVestingSoon(String now, String next);

  /// No description provided for @pensionYears.
  ///
  /// In tr, this message translates to:
  /// **'{n} yıl'**
  String pensionYears(int n);

  /// No description provided for @pensionMonths.
  ///
  /// In tr, this message translates to:
  /// **'{n} ay'**
  String pensionMonths(int n);

  /// No description provided for @pensionYearsMonths.
  ///
  /// In tr, this message translates to:
  /// **'{years} yıl {months} ay'**
  String pensionYearsMonths(int years, int months);

  /// No description provided for @dividendAboveGross.
  ///
  /// In tr, this message translates to:
  /// **'Net tutar brütten ({gross}) büyük olamaz. Alanı kontrol et.'**
  String dividendAboveGross(String gross);

  /// No description provided for @pensionAddContribution.
  ///
  /// In tr, this message translates to:
  /// **'Bu ayın katkısını ekle'**
  String get pensionAddContribution;

  /// No description provided for @pensionContributionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Katkı ekle'**
  String get pensionContributionTitle;

  /// No description provided for @pensionContributionAmount.
  ///
  /// In tr, this message translates to:
  /// **'Katkı tutarı'**
  String get pensionContributionAmount;

  /// No description provided for @pensionContributionGovCapped.
  ///
  /// In tr, this message translates to:
  /// **'Bu yılın devlet katkısı sınırı doldu.'**
  String get pensionContributionGovCapped;

  /// No description provided for @pensionContributionSaved.
  ///
  /// In tr, this message translates to:
  /// **'Katkı eklendi'**
  String get pensionContributionSaved;

  /// No description provided for @pensionContributionDue.
  ///
  /// In tr, this message translates to:
  /// **'Bu ayın katkısı henüz eklenmedi.'**
  String get pensionContributionDue;

  /// No description provided for @pensionNoGovFund.
  ///
  /// In tr, this message translates to:
  /// **'Devlet katkısı fonu seçilmedi; devlet katkısı eklenmez.'**
  String get pensionNoGovFund;

  /// No description provided for @pensionPrincipal.
  ///
  /// In tr, this message translates to:
  /// **'Ana para (ödediğin katkı)'**
  String get pensionPrincipal;

  /// No description provided for @pensionPrincipalHint.
  ///
  /// In tr, this message translates to:
  /// **'Bugüne kadar cebinden yatırdığın toplam; ekstrende \"katkı payı\" diye geçer.'**
  String get pensionPrincipalHint;

  /// No description provided for @pensionGain.
  ///
  /// In tr, this message translates to:
  /// **'Getiri (kâr)'**
  String get pensionGain;

  /// No description provided for @pensionGainHint.
  ///
  /// In tr, this message translates to:
  /// **'Ekstrendeki getiri. Zarardaysan eksiyle yaz.'**
  String get pensionGainHint;

  /// No description provided for @pensionHistoryHint.
  ///
  /// In tr, this message translates to:
  /// **'Grafik, bugünkü fon paylarını fonlarının gerçek fiyat geçmişiyle değerler; geçmişte dağılımın farklıydıysa eski dönemler birebir tutmaz.'**
  String get pensionHistoryHint;

  /// No description provided for @pensionGovPrincipal.
  ///
  /// In tr, this message translates to:
  /// **'Devlet katkısı ana parası'**
  String get pensionGovPrincipal;

  /// No description provided for @pensionGovGain.
  ///
  /// In tr, this message translates to:
  /// **'Devlet katkısı getirisi'**
  String get pensionGovGain;

  /// No description provided for @pensionErrorPrincipal.
  ///
  /// In tr, this message translates to:
  /// **'Ana parayı yaz.'**
  String get pensionErrorPrincipal;

  /// No description provided for @pensionSwitchFunds.
  ///
  /// In tr, this message translates to:
  /// **'Fon değiştir'**
  String get pensionSwitchFunds;

  /// No description provided for @pensionSwitchTitle.
  ///
  /// In tr, this message translates to:
  /// **'Fon dağılımını değiştir'**
  String get pensionSwitchTitle;

  /// No description provided for @pensionSwitchHint.
  ///
  /// In tr, this message translates to:
  /// **'Birikimin bugünkü fiyatlarla yeni dağılıma taşınır. Ana para ve kâr değişmez; grafik bugünden sonra yeni fonlarla yürür.'**
  String get pensionSwitchHint;

  /// No description provided for @pensionSwitchContributions.
  ///
  /// In tr, this message translates to:
  /// **'Yeni katkılar da bu dağılımla gitsin'**
  String get pensionSwitchContributions;

  /// No description provided for @pensionSwitchCount.
  ///
  /// In tr, this message translates to:
  /// **'Bu yıl {n}/12 fon değişikliği'**
  String pensionSwitchCount(int n);

  /// No description provided for @pensionSwitchSaved.
  ///
  /// In tr, this message translates to:
  /// **'Fon dağılımı değişti'**
  String get pensionSwitchSaved;

  /// No description provided for @pensionSwitchSame.
  ///
  /// In tr, this message translates to:
  /// **'Dağılım zaten böyle.'**
  String get pensionSwitchSame;

  /// No description provided for @pensionSwitchNote.
  ///
  /// In tr, this message translates to:
  /// **'Fon değişikliği'**
  String get pensionSwitchNote;

  /// No description provided for @contractManagedNotice.
  ///
  /// In tr, this message translates to:
  /// **'Bu varlık sözleşmeden yönetilir. Değiştirmek için varlık sayfasındaki sözleşme kartını kullan.'**
  String get contractManagedNotice;

  /// Yarış, kendi satırının altında: XIRR, Performans › Özet ile aynı sayı (R1, 2026-10-01)
  ///
  /// In tr, this message translates to:
  /// **'Paranın getirisi {pct}'**
  String raceMoneyReturn(String pct);

  /// No description provided for @raceMoneyReturnHint.
  ///
  /// In tr, this message translates to:
  /// **'Para ekleme zamanı dahil · Performans ile aynı'**
  String get raceMoneyReturnHint;

  /// Kıyas kartı başlığı (Özet sekmesi)
  ///
  /// In tr, this message translates to:
  /// **'Başka yere koysaydın'**
  String get kiyasBaslik;

  /// Kıyas kartı açıklaması; satırların ne anlattığı
  ///
  /// In tr, this message translates to:
  /// **'Aynı paraları aynı günlerde buraya yatırsaydın.'**
  String get kiyasAciklama;

  /// Kıyas kartında kullanıcının kendi satırı
  ///
  /// In tr, this message translates to:
  /// **'Senin portföyün'**
  String get kiyasSenin;

  /// Kıyas kartında TL mevduat satırı (TCMB haftalık ortalama faiz, stopaj düşülmüş)
  ///
  /// In tr, this message translates to:
  /// **'Mevduatta'**
  String get kiyasMevduat;

  /// Kıyasla aradaki fark sıfıra yuvarlandığında
  ///
  /// In tr, this message translates to:
  /// **'Başa baş'**
  String get kiyasBasaBas;

  /// Dönemde nakit temettü varken kıyas kartının dipnotu
  ///
  /// In tr, this message translates to:
  /// **'Bu dönemdeki nakit temettüler iki tarafta da cebine giren para sayıldı.'**
  String get kiyasTemettuNotu;

  /// Kıyas kartı: hiçbir kıyas hesaplanamadığında
  ///
  /// In tr, this message translates to:
  /// **'Kıyas için fiyat verisi şu an alınamadı.'**
  String get kiyasVeriYok;

  /// No description provided for @pensionDayHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn. 15'**
  String get pensionDayHint;

  /// No description provided for @pensionDayNote.
  ///
  /// In tr, this message translates to:
  /// **'Aylık katkının her ay hesabından çekildiği gün. 29-31 her ayda olmadığı için en fazla 28; ay sonunda çekiliyorsa 28 yaz.'**
  String get pensionDayNote;

  /// No description provided for @pensionDayError.
  ///
  /// In tr, this message translates to:
  /// **'1 ile 28 arasında bir gün yaz.'**
  String get pensionDayError;

  /// No description provided for @pensionAuto.
  ///
  /// In tr, this message translates to:
  /// **'Katkıyı otomatik ekle'**
  String get pensionAuto;

  /// No description provided for @pensionAutoNote.
  ///
  /// In tr, this message translates to:
  /// **'Katkı günü gelince aylık katkını o günün fon fiyatıyla ekleriz, sonra tutarı sana sorarız. Kapalıysa yalnızca hatırlatırız.'**
  String get pensionAutoNote;

  /// Ağ düştüğünde grafik diskteki son ölçülmüş seriyle kalır; seriyi ne zaman ölçtüğümüzü söyler (önce-eski-seri, 2026-10-24).
  ///
  /// In tr, this message translates to:
  /// **'Son güncelleme: {time} · şu an yenilenemedi'**
  String chartLastUpdated(String time);

  /// No description provided for @pensionAutoNeedsPlan.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik ekleme için aylık katkıyı ve katkı gününü yaz.'**
  String get pensionAutoNeedsPlan;

  /// No description provided for @pensionAutoLotNote.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik katkı'**
  String get pensionAutoLotNote;

  /// No description provided for @pensionAutoAdded.
  ///
  /// In tr, this message translates to:
  /// **'{date} katkın otomatik eklendi: {amount}. Tutarı güncellemek ister misin?'**
  String pensionAutoAdded(String date, String amount);

  /// No description provided for @pensionAutoConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Tutar doğru'**
  String get pensionAutoConfirm;

  /// No description provided for @pensionAutoUpdate.
  ///
  /// In tr, this message translates to:
  /// **'Tutarı güncelle'**
  String get pensionAutoUpdate;

  /// No description provided for @pensionAutoUpdateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik katkıyı güncelle'**
  String get pensionAutoUpdateTitle;

  /// No description provided for @pensionAutoUpdatePlan.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki aylar da bu tutarla eklensin'**
  String get pensionAutoUpdatePlan;

  /// No description provided for @pensionAutoUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Katkı güncellendi'**
  String get pensionAutoUpdated;

  /// No description provided for @pensionAutoSnack.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{BES katkın eklendi.} other{{count} aylık BES katkın eklendi.}}'**
  String pensionAutoSnack(int count);

  /// No description provided for @pensionAddExtraContribution.
  ///
  /// In tr, this message translates to:
  /// **'Ek katkı ekle'**
  String get pensionAddExtraContribution;

  /// No description provided for @pensionFundCount.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 fon} other{{count} fon}}'**
  String pensionFundCount(int count);

  /// No description provided for @pensionFundsNowHint.
  ///
  /// In tr, this message translates to:
  /// **'Paylar fonların bugünkü değerinden; fiyatlar farklı yürüdüğü için katkı talimatından ayrışabilir.'**
  String get pensionFundsNowHint;

  /// No description provided for @pensionContributionPlan.
  ///
  /// In tr, this message translates to:
  /// **'Yeni katkılar: {plan}'**
  String pensionContributionPlan(String plan);

  /// No description provided for @pensionFundRowSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{code}, sözleşmenin {share} kadarı, {amount}'**
  String pensionFundRowSemantics(String code, String share, String amount);

  /// No description provided for @pensionPickCompany.
  ///
  /// In tr, this message translates to:
  /// **'Emeklilik şirketini seç'**
  String get pensionPickCompany;

  /// No description provided for @pensionCompanyUseTyped.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" olarak kullan'**
  String pensionCompanyUseTyped(String name);

  /// No description provided for @pensionCompanyListUnavailable.
  ///
  /// In tr, this message translates to:
  /// **'Şirket listesi şu an yüklenemedi. Şirketin adını yazıp kullanabilirsin.'**
  String get pensionCompanyListUnavailable;

  /// No description provided for @pensionCompanyFunds.
  ///
  /// In tr, this message translates to:
  /// **'{company} fonları'**
  String pensionCompanyFunds(String company);

  /// No description provided for @pensionAllFunds.
  ///
  /// In tr, this message translates to:
  /// **'Tüm fonlar'**
  String get pensionAllFunds;

  /// No description provided for @cpiSentenceMonth.
  ///
  /// In tr, this message translates to:
  /// **'{month} ayında birikimin {change}, aylık enflasyon {cpi} oldu.'**
  String cpiSentenceMonth(String month, String change, String cpi);

  /// No description provided for @cpiSentenceRange.
  ///
  /// In tr, this message translates to:
  /// **'{start} - {end} arasında birikimin {change}, enflasyon {cpi} oldu.'**
  String cpiSentenceRange(String start, String end, String change, String cpi);

  /// No description provided for @cpiSentenceYear.
  ///
  /// In tr, this message translates to:
  /// **'Son bir yılda ({start} - {end}) birikimin {change}, enflasyon {cpi} oldu.'**
  String cpiSentenceYear(String start, String end, String change, String cpi);

  /// No description provided for @cpiSentenceSinceFirstBuy.
  ///
  /// In tr, this message translates to:
  /// **'İlk alımından ({date}) {end} sonuna birikimin {change}, enflasyon {cpi} oldu.'**
  String cpiSentenceSinceFirstBuy(
      String date, String end, String change, String cpi);

  /// No description provided for @savingsRose.
  ///
  /// In tr, this message translates to:
  /// **'{pct} arttı'**
  String savingsRose(String pct);

  /// No description provided for @savingsFell.
  ///
  /// In tr, this message translates to:
  /// **'{pct} azaldı'**
  String savingsFell(String pct);

  /// No description provided for @savingsFlat.
  ///
  /// In tr, this message translates to:
  /// **'değişmedi'**
  String get savingsFlat;

  /// No description provided for @purchasingPowerUp.
  ///
  /// In tr, this message translates to:
  /// **'alım gücün arttı.'**
  String get purchasingPowerUp;

  /// No description provided for @purchasingPowerDown.
  ///
  /// In tr, this message translates to:
  /// **'alım gücün geriledi.'**
  String get purchasingPowerDown;

  /// No description provided for @purchasingPowerKept.
  ///
  /// In tr, this message translates to:
  /// **'alım gücün korundu.'**
  String get purchasingPowerKept;

  /// No description provided for @cpiNextNote.
  ///
  /// In tr, this message translates to:
  /// **'{month} TÜFE\'si {date} tarihinde açıklanınca karşılaştırma {month} ayını da kapsar.'**
  String cpiNextNote(String month, String date);

  /// No description provided for @cpiNextNoteLate.
  ///
  /// In tr, this message translates to:
  /// **'{month} TÜFE\'si yüklenince karşılaştırma {month} ayını da kapsar.'**
  String cpiNextNoteLate(String month);

  /// No description provided for @cpiShortenedNote.
  ///
  /// In tr, this message translates to:
  /// **'Bu kadar geriye giden TÜFE verisi yok; karşılaştırma {month} ayından başlıyor.'**
  String cpiShortenedNote(String month);

  /// No description provided for @cpiHowComputed.
  ///
  /// In tr, this message translates to:
  /// **'Nasıl hesaplandı'**
  String get cpiHowComputed;

  /// No description provided for @compoundRealReturn.
  ///
  /// In tr, this message translates to:
  /// **'Bileşik reel getiri'**
  String get compoundRealReturn;

  /// No description provided for @cpiSourceLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kaynak'**
  String get cpiSourceLabel;

  /// No description provided for @cpiSourceValue.
  ///
  /// In tr, this message translates to:
  /// **'TÜİK TÜFE'**
  String get cpiSourceValue;

  /// No description provided for @vsInflationIn.
  ///
  /// In tr, this message translates to:
  /// **'Enflasyona göre ({window})'**
  String vsInflationIn(String window);

  /// No description provided for @investedRow.
  ///
  /// In tr, this message translates to:
  /// **'Yatırdığın'**
  String get investedRow;

  /// No description provided for @marketAddedRow.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat etkisi'**
  String get marketAddedRow;

  /// No description provided for @dividendPocketRow.
  ///
  /// In tr, this message translates to:
  /// **'Cebine aldığın temettü'**
  String get dividendPocketRow;

  /// No description provided for @flowBuyBalance.
  ///
  /// In tr, this message translates to:
  /// **'Alım +{flow} · toplam {change}'**
  String flowBuyBalance(String flow, String change);

  /// No description provided for @flowSellBalance.
  ///
  /// In tr, this message translates to:
  /// **'Satış −{flow} · toplam {change}'**
  String flowSellBalance(String flow, String change);

  /// No description provided for @ofLastNMonths.
  ///
  /// In tr, this message translates to:
  /// **'Son {n} ayın'**
  String ofLastNMonths(String n);

  /// No description provided for @ofLastNWeeks.
  ///
  /// In tr, this message translates to:
  /// **'Son {n} haftanın'**
  String ofLastNWeeks(String n);

  /// No description provided for @ofLastNYears.
  ///
  /// In tr, this message translates to:
  /// **'Son {n} yılın'**
  String ofLastNYears(String n);

  /// No description provided for @inMonthPhrase.
  ///
  /// In tr, this message translates to:
  /// **'{month} ayında'**
  String inMonthPhrase(String month);

  /// No description provided for @inWeekPhrase.
  ///
  /// In tr, this message translates to:
  /// **'{date} haftasında'**
  String inWeekPhrase(String date);

  /// No description provided for @inYearPhrase.
  ///
  /// In tr, this message translates to:
  /// **'{year} yılında'**
  String inYearPhrase(String year);

  /// No description provided for @singleContribution.
  ///
  /// In tr, this message translates to:
  /// **'{period} yalnızca birinde para yatırdın: {bucket} {amount}.'**
  String singleContribution(String period, String bucket, String amount);

  /// No description provided for @singleWithdrawal.
  ///
  /// In tr, this message translates to:
  /// **'{bucket} {amount} çektin.'**
  String singleWithdrawal(String bucket, String amount);

  /// No description provided for @onlySalesInWindow.
  ///
  /// In tr, this message translates to:
  /// **'Bu pencerede yeni para girmedi; satış var: {bucket} {amount}.'**
  String onlySalesInWindow(String bucket, String amount);

  /// No description provided for @onlySalesInWindowTotal.
  ///
  /// In tr, this message translates to:
  /// **'Bu pencerede yeni para girmedi; toplam {amount} satış var.'**
  String onlySalesInWindowTotal(String amount);

  /// No description provided for @marketPound.
  ///
  /// In tr, this message translates to:
  /// **'Sterlin'**
  String get marketPound;

  /// No description provided for @depositInterestAtMaturity.
  ///
  /// In tr, this message translates to:
  /// **'Vade sonunda net faiz'**
  String get depositInterestAtMaturity;

  /// No description provided for @depositInterestAdded.
  ///
  /// In tr, this message translates to:
  /// **'Eklenen net faiz'**
  String get depositInterestAdded;

  /// No description provided for @depositPaidAtMaturityNote.
  ///
  /// In tr, this message translates to:
  /// **'Faiz vade sonunda eklenir; o güne kadar değer anaparada kalır. Vade içinde oranı güncellersen kazanç son girdiğin orana göre hesaplanır.'**
  String get depositPaidAtMaturityNote;

  /// No description provided for @depositRateMidTermHint.
  ///
  /// In tr, this message translates to:
  /// **'Vade ve başlangıç aynı kalır. Vade sonundaki kazanç bu yeni orana göre hesaplanır.'**
  String get depositRateMidTermHint;

  /// No description provided for @depositRateSavedMidTerm.
  ///
  /// In tr, this message translates to:
  /// **'Oran %{rate} oldu. Vade sonundaki kazanç bu orana göre hesaplanacak.'**
  String depositRateSavedMidTerm(String rate);

  /// No description provided for @depositStripRate.
  ///
  /// In tr, this message translates to:
  /// **'%{rate} brüt faiz'**
  String depositStripRate(String rate);

  /// No description provided for @cihazOtpBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazı doğrula'**
  String get cihazOtpBaslik;

  /// No description provided for @cihazOtpAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın listede olmayan bir cihazda açılıyor. Güvenliğin için e-postana gönderdiğimiz kodu gir.'**
  String get cihazOtpAciklama;

  /// No description provided for @cihazOtpIpucu.
  ///
  /// In tr, this message translates to:
  /// **'Bu sen değilsen vazgeç ve şifreni değiştir. Doğrulanan cihaz, diğer cihazlardaki oturumu kapatır.'**
  String get cihazOtpIpucu;

  /// No description provided for @cihazOtpVazgec.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç ve çıkış yap'**
  String get cihazOtpVazgec;

  /// No description provided for @cihazKapisiHata.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihaz doğrulanamadı. Bağlantını kontrol edip tekrar dene.'**
  String get cihazKapisiHata;

  /// No description provided for @baskaCihazdaAcildi.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın başka bir cihazda açıldı. Bu cihazda oturum kapatıldı.'**
  String get baskaCihazdaAcildi;

  /// No description provided for @kayitliCihazlar.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yaptığın cihazlar'**
  String get kayitliCihazlar;

  /// No description provided for @kayitliCihazlarAlt.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın aynı anda tek cihazda açık kalır'**
  String get kayitliCihazlarAlt;

  /// No description provided for @kayitliCihazlarAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Listede olmayan cihazdan girişte e-postana kod gelir. Tanımadığın cihazı kaldır ve şifreni değiştir.'**
  String get kayitliCihazlarAciklama;

  /// No description provided for @buCihaz.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihaz'**
  String get buCihaz;

  /// No description provided for @cihazSonKullanim.
  ///
  /// In tr, this message translates to:
  /// **'Son kullanım: {tarih}'**
  String cihazSonKullanim(String tarih);

  /// No description provided for @cihazKaldir.
  ///
  /// In tr, this message translates to:
  /// **'Kaldır'**
  String get cihazKaldir;

  /// No description provided for @cihazKaldirBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Cihaz kaldırılsın mı?'**
  String get cihazKaldirBaslik;

  /// No description provided for @cihazKaldirMesaj.
  ///
  /// In tr, this message translates to:
  /// **'{ad} bir sonraki girişte e-posta koduyla yeniden doğrulanmak zorunda kalır.'**
  String cihazKaldirMesaj(String ad);

  /// No description provided for @cihazKaldirildi.
  ///
  /// In tr, this message translates to:
  /// **'Cihaz kaldırıldı'**
  String get cihazKaldirildi;

  /// No description provided for @cihazListesiBos.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlı cihaz yok.'**
  String get cihazListesiBos;

  /// No description provided for @ePostaKesinHata.
  ///
  /// In tr, this message translates to:
  /// **'Alan adında yazım hatası var, aşağıdan düzelt'**
  String get ePostaKesinHata;

  /// No description provided for @ePostaOneriSoru.
  ///
  /// In tr, this message translates to:
  /// **'Bunu mu demek istedin? '**
  String get ePostaOneriSoru;

  /// No description provided for @otpEpostayiDegistir.
  ///
  /// In tr, this message translates to:
  /// **'E-postayı değiştir'**
  String get otpEpostayiDegistir;

  /// No description provided for @otpAdresKontrol.
  ///
  /// In tr, this message translates to:
  /// **'Kod hâlâ gelmediyse adresi kontrol et: {eposta}'**
  String otpAdresKontrol(String eposta);

  /// No description provided for @otpSpamIpucu.
  ///
  /// In tr, this message translates to:
  /// **'Kod gelmediyse Gereksiz / Spam klasörüne de bak.'**
  String get otpSpamIpucu;

  /// No description provided for @welcomeSkip.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get welcomeSkip;

  /// No description provided for @welcomeNext.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get welcomeNext;

  /// No description provided for @welcomeCreateAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesap oluştur'**
  String get welcomeCreateAccount;

  /// No description provided for @welcomeTryDemo.
  ///
  /// In tr, this message translates to:
  /// **'Örnek portföye göz at'**
  String get welcomeTryDemo;

  /// No description provided for @welcomeHaveAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabım var, giriş yap'**
  String get welcomeHaveAccount;

  /// No description provided for @welcomePageOf.
  ///
  /// In tr, this message translates to:
  /// **'Tanıtım, sayfa {sayfa} / {toplam}'**
  String welcomePageOf(int sayfa, int toplam);

  /// No description provided for @welcomeP1Title.
  ///
  /// In tr, this message translates to:
  /// **'Tüm birikimin tek ekranda'**
  String get welcomeP1Title;

  /// No description provided for @welcomeP1Body.
  ///
  /// In tr, this message translates to:
  /// **'Ne aldığını bir kez yaz, fiyatları sandık güncellesin. Toplamını, kârını ve dağılımını her an gör.'**
  String get welcomeP1Body;

  /// No description provided for @welcomeP2Title.
  ///
  /// In tr, this message translates to:
  /// **'Gerçekten kazanıyor musun?'**
  String get welcomeP2Title;

  /// No description provided for @welcomeP2Body.
  ///
  /// In tr, this message translates to:
  /// **'Getirini enflasyonla, dolarla ve altınla kıyasla. Yeni alımlar değil, paranın kendisinin ne getirdiğini gör.'**
  String get welcomeP2Body;

  /// No description provided for @welcomeP3Title.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamayı açmadan takip et'**
  String get welcomeP3Title;

  /// No description provided for @welcomeP3Body.
  ///
  /// In tr, this message translates to:
  /// **'Ana ekran widget\'ı ve sabah özeti portföyünü sana getirir. iPhone\'da kilit ekranında canlı takip edersin.'**
  String get welcomeP3Body;

  /// No description provided for @welcomeP4Title.
  ///
  /// In tr, this message translates to:
  /// **'Alarm kur, birlikte takip et'**
  String get welcomeP4Title;

  /// No description provided for @welcomeP4Body.
  ///
  /// In tr, this message translates to:
  /// **'Hedef fiyata gelince haber verelim. Eşinle ya da ailenle ortak portföyü birlikte izle.'**
  String get welcomeP4Body;

  /// No description provided for @welcomeTagStock.
  ///
  /// In tr, this message translates to:
  /// **'Hisse'**
  String get welcomeTagStock;

  /// No description provided for @welcomeTagFund.
  ///
  /// In tr, this message translates to:
  /// **'Fon'**
  String get welcomeTagFund;

  /// No description provided for @welcomeTagGold.
  ///
  /// In tr, this message translates to:
  /// **'Altın'**
  String get welcomeTagGold;

  /// No description provided for @welcomeTagFx.
  ///
  /// In tr, this message translates to:
  /// **'Döviz'**
  String get welcomeTagFx;

  /// No description provided for @welcomeTagCrypto.
  ///
  /// In tr, this message translates to:
  /// **'Kripto'**
  String get welcomeTagCrypto;

  /// No description provided for @welcomeTagPension.
  ///
  /// In tr, this message translates to:
  /// **'BES'**
  String get welcomeTagPension;

  /// No description provided for @welcomeTagInflation.
  ///
  /// In tr, this message translates to:
  /// **'Enflasyon'**
  String get welcomeTagInflation;

  /// No description provided for @welcomeTagUsd.
  ///
  /// In tr, this message translates to:
  /// **'Dolar'**
  String get welcomeTagUsd;

  /// No description provided for @welcomeTagWidget.
  ///
  /// In tr, this message translates to:
  /// **'Widget'**
  String get welcomeTagWidget;

  /// No description provided for @welcomeTagLock.
  ///
  /// In tr, this message translates to:
  /// **'Kilit ekranı'**
  String get welcomeTagLock;

  /// No description provided for @welcomeTagBrief.
  ///
  /// In tr, this message translates to:
  /// **'Sabah özeti'**
  String get welcomeTagBrief;

  /// No description provided for @welcomeTagAlarm.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat alarmı'**
  String get welcomeTagAlarm;

  /// No description provided for @welcomeTagPartner.
  ///
  /// In tr, this message translates to:
  /// **'Ortak portföy'**
  String get welcomeTagPartner;

  /// No description provided for @levelBeginnerDescSade.
  ///
  /// In tr, this message translates to:
  /// **'Sade görünüm: yalnızca temel rakamlar. Teknik sinyaller, grafik araçları ve ileri metrikler gizlenir.'**
  String get levelBeginnerDescSade;

  /// No description provided for @levelSurveyIntro.
  ///
  /// In tr, this message translates to:
  /// **'Üç kısa soru; ekranları sana göre ayarlayalım.'**
  String get levelSurveyIntro;

  /// No description provided for @levelSurveyProgress.
  ///
  /// In tr, this message translates to:
  /// **'Soru {no} / {toplam}'**
  String levelSurveyProgress(int no, int toplam);

  /// No description provided for @levelSurveyQ1.
  ///
  /// In tr, this message translates to:
  /// **'Ne kadar süredir yatırım yapıyorsun?'**
  String get levelSurveyQ1;

  /// No description provided for @levelSurveyQ1A0.
  ///
  /// In tr, this message translates to:
  /// **'Yeni başlıyorum'**
  String get levelSurveyQ1A0;

  /// No description provided for @levelSurveyQ1A1.
  ///
  /// In tr, this message translates to:
  /// **'1-3 yıldır'**
  String get levelSurveyQ1A1;

  /// No description provided for @levelSurveyQ1A2.
  ///
  /// In tr, this message translates to:
  /// **'3 yıldan fazla'**
  String get levelSurveyQ1A2;

  /// No description provided for @levelSurveyQ2.
  ///
  /// In tr, this message translates to:
  /// **'Birikimin daha çok nerede?'**
  String get levelSurveyQ2;

  /// No description provided for @levelSurveyQ2A0.
  ///
  /// In tr, this message translates to:
  /// **'Altın, döviz, mevduat'**
  String get levelSurveyQ2A0;

  /// No description provided for @levelSurveyQ2A1.
  ///
  /// In tr, this message translates to:
  /// **'Fon ve hisse'**
  String get levelSurveyQ2A1;

  /// No description provided for @levelSurveyQ2A2.
  ///
  /// In tr, this message translates to:
  /// **'Aktif hisse ve kripto alım satımı'**
  String get levelSurveyQ2A2;

  /// No description provided for @levelSurveyQ3.
  ///
  /// In tr, this message translates to:
  /// **'Bu terimlerden hangileri sana tanıdık?'**
  String get levelSurveyQ3;

  /// No description provided for @levelSurveyQ3A0.
  ///
  /// In tr, this message translates to:
  /// **'Pek tanıdık değil'**
  String get levelSurveyQ3A0;

  /// No description provided for @levelSurveyQ3A1.
  ///
  /// In tr, this message translates to:
  /// **'Enflasyona göre getiri, dağılım'**
  String get levelSurveyQ3A1;

  /// No description provided for @levelSurveyQ3A2.
  ///
  /// In tr, this message translates to:
  /// **'Oynaklık, XIRR, RSI'**
  String get levelSurveyQ3A2;

  /// No description provided for @levelSurveyResult.
  ///
  /// In tr, this message translates to:
  /// **'Sana {seviye} görünümü uygun.'**
  String levelSurveyResult(String seviye);

  /// No description provided for @levelSurveyResultNote.
  ///
  /// In tr, this message translates to:
  /// **'İstediğin an Ayarlar › Görünüm\'den değiştirebilirsin.'**
  String get levelSurveyResultNote;

  /// No description provided for @levelSurveyRetake.
  ///
  /// In tr, this message translates to:
  /// **'Anketi yeniden yap'**
  String get levelSurveyRetake;

  /// No description provided for @levelSurveyOpen.
  ///
  /// In tr, this message translates to:
  /// **'3 soruyla seviyemi bul'**
  String get levelSurveyOpen;

  /// No description provided for @levelSurveyBack.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get levelSurveyBack;

  /// No description provided for @todaysReturn.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü getirin'**
  String get todaysReturn;

  /// No description provided for @returnSince.
  ///
  /// In tr, this message translates to:
  /// **'{date} itibarıyla getirin'**
  String returnSince(String date);

  /// No description provided for @balanceChangeInclBuys.
  ///
  /// In tr, this message translates to:
  /// **'Toplam değişim (alımlar dahil)'**
  String get balanceChangeInclBuys;

  /// No description provided for @firstAssetGoldGram.
  ///
  /// In tr, this message translates to:
  /// **'Gram altın'**
  String get firstAssetGoldGram;

  /// No description provided for @firstAssetUsd.
  ///
  /// In tr, this message translates to:
  /// **'Dolar'**
  String get firstAssetUsd;

  /// No description provided for @firstAssetEur.
  ///
  /// In tr, this message translates to:
  /// **'Euro'**
  String get firstAssetEur;

  /// No description provided for @addDetails.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıntı ekle (komisyon, not)'**
  String get addDetails;

  /// No description provided for @addByTyping.
  ///
  /// In tr, this message translates to:
  /// **'Yazarak ekle'**
  String get addByTyping;

  /// No description provided for @importFromStatement.
  ///
  /// In tr, this message translates to:
  /// **'Ekstreden ekle'**
  String get importFromStatement;

  /// No description provided for @orWithEmail.
  ///
  /// In tr, this message translates to:
  /// **'veya e-postayla'**
  String get orWithEmail;

  /// No description provided for @todayTopMoverLabel.
  ///
  /// In tr, this message translates to:
  /// **'En çok oynayan'**
  String get todayTopMoverLabel;

  /// No description provided for @vitrinWelcome.
  ///
  /// In tr, this message translates to:
  /// **'Hoş geldin'**
  String get vitrinWelcome;

  /// No description provided for @vitrinTitle.
  ///
  /// In tr, this message translates to:
  /// **'Neye sahipsin?'**
  String get vitrinTitle;

  /// No description provided for @vitrinHint.
  ///
  /// In tr, this message translates to:
  /// **'Dokun, miktarını yaz. Fiyat canlı gelir, sandığın kendini günceller.'**
  String get vitrinHint;

  /// No description provided for @vitrinLive.
  ///
  /// In tr, this message translates to:
  /// **'Fiyatlar canlı'**
  String get vitrinLive;

  /// No description provided for @vitrinQuarterGold.
  ///
  /// In tr, this message translates to:
  /// **'Çeyrek altın'**
  String get vitrinQuarterGold;

  /// No description provided for @vitrinFundHint.
  ///
  /// In tr, this message translates to:
  /// **'TEFAS\'taki tüm fonlar'**
  String get vitrinFundHint;

  /// No description provided for @vitrinStockHint.
  ///
  /// In tr, this message translates to:
  /// **'Borsa İstanbul'**
  String get vitrinStockHint;

  /// No description provided for @vitrinOtherTypes.
  ///
  /// In tr, this message translates to:
  /// **'Kripto, emtia, mevduat, BES ve diğerleri'**
  String get vitrinOtherTypes;

  /// No description provided for @vitrinOtherTypesShort.
  ///
  /// In tr, this message translates to:
  /// **'Kripto, BES ve diğer türler'**
  String get vitrinOtherTypesShort;

  /// No description provided for @vitrinStatementHint.
  ///
  /// In tr, this message translates to:
  /// **'Aracı kurum PDF, Excel ya da CSV; hepsi tek seferde'**
  String get vitrinStatementHint;

  /// No description provided for @vitrinStatementHintShort.
  ///
  /// In tr, this message translates to:
  /// **'PDF, Excel ya da CSV; tek seferde'**
  String get vitrinStatementHintShort;

  /// No description provided for @watchlistSuggestGold.
  ///
  /// In tr, this message translates to:
  /// **'Gram altın'**
  String get watchlistSuggestGold;

  /// No description provided for @watchlistSuggestUsd.
  ///
  /// In tr, this message translates to:
  /// **'Dolar'**
  String get watchlistSuggestUsd;

  /// No description provided for @watchlistSuggestBist.
  ///
  /// In tr, this message translates to:
  /// **'BIST 100'**
  String get watchlistSuggestBist;

  /// No description provided for @watchlistSuggestGoldSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Gram altını takibe al'**
  String get watchlistSuggestGoldSemantics;

  /// No description provided for @watchlistSuggestUsdSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Doları takibe al'**
  String get watchlistSuggestUsdSemantics;

  /// No description provided for @watchlistSuggestBistSemantics.
  ///
  /// In tr, this message translates to:
  /// **'BIST 100\'ü takibe al'**
  String get watchlistSuggestBistSemantics;

  /// No description provided for @watchlistSuggestFailed.
  ///
  /// In tr, this message translates to:
  /// **'Takibe alınamadı. Bağlantını kontrol et.'**
  String get watchlistSuggestFailed;

  /// No description provided for @watchlistAlertSet.
  ///
  /// In tr, this message translates to:
  /// **'{price} için alarm kurulu'**
  String watchlistAlertSet(String price);

  /// No description provided for @watchlistYuzdeAlarmSet.
  ///
  /// In tr, this message translates to:
  /// **'{etiket} alarmı kurulu'**
  String watchlistYuzdeAlarmSet(String etiket);

  /// No description provided for @watchlistYuzdeAlarmCaldi.
  ///
  /// In tr, this message translates to:
  /// **'bugün çaldı, yarın yeniden kurulur'**
  String get watchlistYuzdeAlarmCaldi;

  /// No description provided for @watchlistAlertMore.
  ///
  /// In tr, this message translates to:
  /// **'ve {count} alarm daha'**
  String watchlistAlertMore(int count);

  /// No description provided for @watchlistAlertExtra.
  ///
  /// In tr, this message translates to:
  /// **'+{count}'**
  String watchlistAlertExtra(int count);

  /// No description provided for @watchlistOpenAlerts.
  ///
  /// In tr, this message translates to:
  /// **'Alarmları aç'**
  String get watchlistOpenAlerts;

  /// No description provided for @vitrinTapToAdd.
  ///
  /// In tr, this message translates to:
  /// **'Eklemek için dokun'**
  String get vitrinTapToAdd;

  /// No description provided for @vitrinPriceUnknown.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat henüz yok'**
  String get vitrinPriceUnknown;

  /// No description provided for @rankingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sıralama'**
  String get rankingTitle;

  /// No description provided for @rankingTabPartners.
  ///
  /// In tr, this message translates to:
  /// **'Ortaklarım'**
  String get rankingTabPartners;

  /// No description provided for @rankingTabEveryone.
  ///
  /// In tr, this message translates to:
  /// **'Zirvedekiler'**
  String get rankingTabEveryone;

  /// No description provided for @todaysPortfolioBadge.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü portföyle'**
  String get todaysPortfolioBadge;

  /// No description provided for @todaysPortfolioBadgeHint.
  ///
  /// In tr, this message translates to:
  /// **'Bu görünümü Ayarlar › Görünüm\'den kapatabilirsin.'**
  String get todaysPortfolioBadgeHint;

  /// No description provided for @todaysPortfolioSettingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü portföyle göster'**
  String get todaysPortfolioSettingTitle;

  /// No description provided for @todaysPortfolioSettingSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Performans, bugünkü varlıklarını dönem boyunca elinde tutmuşsun gibi çizilir. Kapalıyken gerçek geçmişin görünür.'**
  String get todaysPortfolioSettingSubtitle;

  /// No description provided for @settingsGroupGeneral.
  ///
  /// In tr, this message translates to:
  /// **'Genel'**
  String get settingsGroupGeneral;

  /// No description provided for @settingsGroupPortfolioView.
  ///
  /// In tr, this message translates to:
  /// **'Portföy görünümü'**
  String get settingsGroupPortfolioView;

  /// No description provided for @settingsGroupData.
  ///
  /// In tr, this message translates to:
  /// **'Veri'**
  String get settingsGroupData;

  /// No description provided for @settingsGroupAbout.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama hakkında'**
  String get settingsGroupAbout;

  /// No description provided for @settingsAdvancedUpper.
  ///
  /// In tr, this message translates to:
  /// **'Gelişmiş'**
  String get settingsAdvancedUpper;

  /// No description provided for @settingsAdvancedSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Gelişmiş ayarlar'**
  String get settingsAdvancedSemantics;

  /// No description provided for @settingsThemeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get settingsThemeLabel;

  /// No description provided for @settingsBaseCurrencyLabel.
  ///
  /// In tr, this message translates to:
  /// **'Baz para birimi'**
  String get settingsBaseCurrencyLabel;

  /// No description provided for @tekOnayBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Yasal Koşullar'**
  String get tekOnayBaslik;

  /// Tek onay kutusunun açıklaması (kutu 1.1, 2026-10-05: açık rıza cümlesi çıktı — rıza yalnız Açık Rıza Metni'nin sonunda verilir). ulke = bağlanılan Supabase projesinin ülkesi (SunucuSecimi), bilinmiyorsa tekOnayUlkeBilinmiyor.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama yatırım tavsiyesi değildir; gösterilen fiyatlar ve teknik analiz bilgi amaçlıdır. Verilerin Supabase ({ulke}) ve Firebase (ABD/Küresel) üzerinde saklanır; ayrıntısı Gizlilik Politikası ve KVKK Aydınlatma Metni\'nde.'**
  String tekOnayAciklama(String ulke);

  /// No description provided for @tekOnayUlkeBilinmiyor.
  ///
  /// In tr, this message translates to:
  /// **'yurt dışı'**
  String get tekOnayUlkeBilinmiyor;

  /// Kayıt formunun ve yeniden onay kapısının tek onay kutusu (kutu 1.1, 2026-10-05). Kullanım Koşulları sözleşmedir, kutuyla kabul edilir; Gizlilik ve KVKK bilgilendirmedir, 'kabul' değil 'bilgilendirildim' denir. AÇIK RIZA İÇERMEZ: rıza yalnız Açık Rıza Metni'nin sonunda verilir (başka beyanla paketlenmez). kosullar, gizlilik ve kvkk yerine dokunulabilir bağlantı metinleri gelir (tekOnayKosullarBaglanti, tekOnayGizlilikBaglanti, tekOnayKvkkBaglanti). Okunan cümle değişirse kutu sürümü artar (YasalMetinKatalogu.kutuSurumu).
  ///
  /// In tr, this message translates to:
  /// **'{kosullar}\'nı kabul ediyorum ve 18 yaşından büyüğüm. {gizlilik} ve {kvkk} ile bilgilendirildim.'**
  String tekOnayCumle(String kosullar, String gizlilik, String kvkk);

  /// No description provided for @tekOnayKosullarBaglanti.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım Koşulları'**
  String get tekOnayKosullarBaglanti;

  /// No description provided for @tekOnayKvkkBaglanti.
  ///
  /// In tr, this message translates to:
  /// **'KVKK Aydınlatma Metni'**
  String get tekOnayKvkkBaglanti;

  /// No description provided for @tekOnayGerekli.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek için kutuyu işaretleyip Kullanım Koşulları\'nı kabul etmelisin.'**
  String get tekOnayGerekli;

  /// No description provided for @arenaMeasuring.
  ///
  /// In tr, this message translates to:
  /// **'Fark ölçülüyor…'**
  String get arenaMeasuring;

  /// No description provided for @arenaBehind.
  ///
  /// In tr, this message translates to:
  /// **'{ad} {fark} puan önde · yetişebilirsin'**
  String arenaBehind(String ad, String fark);

  /// No description provided for @arenaNoDataYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz veri yok'**
  String get arenaNoDataYet;

  /// No description provided for @arenaWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Getiriler ölçülünce düello başlar'**
  String get arenaWaiting;

  /// No description provided for @arenaStripDaily.
  ///
  /// In tr, this message translates to:
  /// **'Gün gün önde olan'**
  String get arenaStripDaily;

  /// No description provided for @arenaStripMonthly.
  ///
  /// In tr, this message translates to:
  /// **'Ay ay önde olan'**
  String get arenaStripMonthly;

  /// No description provided for @arenaSwaps.
  ///
  /// In tr, this message translates to:
  /// **'{n, plural, =0{Yer hiç değişmedi} other{{n} kez yer değişti}}'**
  String arenaSwaps(int n);

  /// Yeniden onay kapısı (bayrak yeniden_onay_kapisi) başlığı: kullanıcı belgelerin eski bir sürümünü onaylamış, güncel sürüm onay bekliyor.
  ///
  /// In tr, this message translates to:
  /// **'Güncellenen belgeler'**
  String get yasalKapiBaslikGuncel;

  /// Yeniden onay kapısı başlığı: hiç onay kaydı olmayan kullanıcı (Apple/Google ile ilk giriş ya da onay kaydından önceki hesap).
  ///
  /// In tr, this message translates to:
  /// **'Yasal belgeler'**
  String get yasalKapiBaslikIlk;

  /// No description provided for @yasalKapiAciklamaGuncel.
  ///
  /// In tr, this message translates to:
  /// **'Yasal belgelerimizi güncelledik. Devam etmek için aşağıdaki kutuları işaretle.'**
  String get yasalKapiAciklamaGuncel;

  /// No description provided for @yasalKapiAciklamaIlk.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamayı kullanmaya başlamadan önce aşağıdaki kutuları işaretle.'**
  String get yasalKapiAciklamaIlk;

  /// No description provided for @yasalKapiNelerDegisti.
  ///
  /// In tr, this message translates to:
  /// **'Neler değişti'**
  String get yasalKapiNelerDegisti;

  /// Kapının 'Neler değişti' kartı. Belge sürümü (legal/tr/*.md 'Sürüm' satırı) her arttığında yalnız en yeni sürümün değişikliğini anlatacak biçimde yeniden yazılır (eski sürümlerin notları silinir; tam geçmiş web'deki belge sürüm notunda); uydurma iddia yazılmaz.
  ///
  /// In tr, this message translates to:
  /// **'Sürüm 1.15: Açık rıza ve yatırım uyarısı artık metnin sonunda değil, her birine ait ayrı onay kutusuyla veriliyor; verilerinin işlenişinde bir şey değişmedi.'**
  String get yasalKapiDegisiklikNotu;

  /// No description provided for @yasalBelgeKosullar.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım Koşulları'**
  String get yasalBelgeKosullar;

  /// No description provided for @yasalBelgeGizlilik.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik Politikası'**
  String get yasalBelgeGizlilik;

  /// No description provided for @yasalBelgeKvkk.
  ///
  /// In tr, this message translates to:
  /// **'KVKK Aydınlatma Metni'**
  String get yasalBelgeKvkk;

  /// No description provided for @yasalBelgeKvkkKisa.
  ///
  /// In tr, this message translates to:
  /// **'KVKK Metni'**
  String get yasalBelgeKvkkKisa;

  /// No description provided for @yasalBelgelerTurkce.
  ///
  /// In tr, this message translates to:
  /// **'Belgeler Türkçedir.'**
  String get yasalBelgelerTurkce;

  /// No description provided for @yasalKapiOnayla.
  ///
  /// In tr, this message translates to:
  /// **'Okudum, kabul ediyorum'**
  String get yasalKapiOnayla;

  /// No description provided for @yasalKapiOnaylaKisa.
  ///
  /// In tr, this message translates to:
  /// **'Kabul ediyorum'**
  String get yasalKapiOnaylaKisa;

  /// No description provided for @yasalKapiKayitHatasi.
  ///
  /// In tr, this message translates to:
  /// **'Onayın kaydedilemedi. Bağlantını kontrol edip tekrar dene.'**
  String get yasalKapiKayitHatasi;

  /// No description provided for @yasalKapiCikis.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yap'**
  String get yasalKapiCikis;

  /// legal/tr/ACIK_RIZA_METNI.md (yurt dışı aktarım açık rızası) — kayıttaki ve kapıdaki 'açık rıza' bağlantısı ile Ayarlar › Yasal bunu açar.
  ///
  /// In tr, this message translates to:
  /// **'Açık Rıza Metni'**
  String get yasalBelgeAcikRiza;

  /// No description provided for @yasalBelgeAcikRizaAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Yurt dışına veri aktarımı'**
  String get yasalBelgeAcikRizaAciklama;

  /// Zorunlu okuma (bayrak zorunlu_okuma): sona ulaşılana kadar ekranın altındaki ipucu. Onay düğmesi metnin sonunda.
  ///
  /// In tr, this message translates to:
  /// **'Onaylamak için metni sona kadar oku'**
  String get zorunluOkumaIpucu;

  /// No description provided for @zorunluOkumaIpucuKisa.
  ///
  /// In tr, this message translates to:
  /// **'Sona kadar oku'**
  String get zorunluOkumaIpucuKisa;

  /// No description provided for @zorunluOkumaIlerleme.
  ///
  /// In tr, this message translates to:
  /// **'Okuma ilerlemesi'**
  String get zorunluOkumaIlerleme;

  /// No description provided for @zorunluOkumaOnayla.
  ///
  /// In tr, this message translates to:
  /// **'Okudum ve onaylıyorum'**
  String get zorunluOkumaOnayla;

  /// No description provided for @zorunluOkumaOnaylaKisa.
  ///
  /// In tr, this message translates to:
  /// **'Onaylıyorum'**
  String get zorunluOkumaOnaylaKisa;

  /// No description provided for @zorunluOkumaRizaVer.
  ///
  /// In tr, this message translates to:
  /// **'Okudum ve açık rıza veriyorum'**
  String get zorunluOkumaRizaVer;

  /// No description provided for @zorunluOkumaRizaVerKisa.
  ///
  /// In tr, this message translates to:
  /// **'Açık rıza veriyorum'**
  String get zorunluOkumaRizaVerKisa;

  /// No description provided for @zorunluOkumaEksik.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek için şunları onaylamalısın: {belgeler}'**
  String zorunluOkumaEksik(String belgeler);

  /// No description provided for @yasalBelgeYatirimUyarisi.
  ///
  /// In tr, this message translates to:
  /// **'Yatırım Uyarısı'**
  String get yasalBelgeYatirimUyarisi;

  /// No description provided for @flowTitleUpper.
  ///
  /// In tr, this message translates to:
  /// **'Para akışı'**
  String get flowTitleUpper;

  /// Para akışı kartında son haftanın tarih aralığı: '29 Eyl - 2 Eki'.
  ///
  /// In tr, this message translates to:
  /// **'{from} - {to}'**
  String flowRange(String from, String to);

  /// No description provided for @flowChartCaption.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık net akış · son 8 hafta'**
  String get flowChartCaption;

  /// No description provided for @flowChartSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Son 8 haftanın haftalık net para akışı. Son hafta {amount}.'**
  String flowChartSemantics(String amount);

  /// No description provided for @flowFundSize.
  ///
  /// In tr, this message translates to:
  /// **'Fon büyüklüğü'**
  String get flowFundSize;

  /// No description provided for @flowInvestors.
  ///
  /// In tr, this message translates to:
  /// **'Yatırımcı sayısı'**
  String get flowInvestors;

  /// No description provided for @flowEventIn.
  ///
  /// In tr, this message translates to:
  /// **'Büyük giriş · {date}'**
  String flowEventIn(String date);

  /// No description provided for @flowEventOut.
  ///
  /// In tr, this message translates to:
  /// **'Büyük çıkış · {date}'**
  String flowEventOut(String date);

  /// Olayın kanıt satırı. amount işaretli tutar, pct yüzde, times bir ondalıklı kat.
  ///
  /// In tr, this message translates to:
  /// **'{amount} · fon büyüklüğüne oranı {pct} · olağan günlük hareketin {times} katı'**
  String flowEventEvidence(String amount, String pct, String times);

  /// No description provided for @flowEventInvestors.
  ///
  /// In tr, this message translates to:
  /// **'Aynı gün yatırımcı sayısı {delta}'**
  String flowEventInvestors(String delta);

  /// No description provided for @flowNoEvents.
  ///
  /// In tr, this message translates to:
  /// **'Son 30 günde olağandışı büyüklükte bir giriş ya da çıkış yok.'**
  String get flowNoEvents;

  /// No description provided for @flowStreakIn.
  ///
  /// In tr, this message translates to:
  /// **'{count} haftadır üst üste net giriş'**
  String flowStreakIn(String count);

  /// No description provided for @flowStreakOut.
  ///
  /// In tr, this message translates to:
  /// **'{count} haftadır üst üste net çıkış'**
  String flowStreakOut(String count);

  /// No description provided for @flowPeriod1m.
  ///
  /// In tr, this message translates to:
  /// **'Son 1 ay'**
  String get flowPeriod1m;

  /// No description provided for @flowPeriod3m.
  ///
  /// In tr, this message translates to:
  /// **'Son 3 ay'**
  String get flowPeriod3m;

  /// Dönem akışı: işaretli tutar ve dönem başındaki fon büyüklüğüne oranı.
  ///
  /// In tr, this message translates to:
  /// **'{amount} · {pct}'**
  String flowPeriodValue(String amount, String pct);

  /// No description provided for @flowEventEvidenceMulti.
  ///
  /// In tr, this message translates to:
  /// **'{amount} · fon büyüklüğüne oranı {pct} · {days} işlem günü üst üste'**
  String flowEventEvidenceMulti(String amount, String pct, String days);

  /// No description provided for @weekTitle.
  ///
  /// In tr, this message translates to:
  /// **'Haftanın özeti'**
  String get weekTitle;

  /// No description provided for @weekEmptyNoData.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta gösterecek bir şey yok. Fonlarının para akışı ve hisse ya da kriptolarının hacmi, verisi gelince burada görünür.'**
  String get weekEmptyNoData;

  /// No description provided for @weekLink.
  ///
  /// In tr, this message translates to:
  /// **'Tüm fonlarımın haftası'**
  String get weekLink;

  /// No description provided for @volTitleUpper.
  ///
  /// In tr, this message translates to:
  /// **'Hacim radarı'**
  String get volTitleUpper;

  /// No description provided for @volVsAverage.
  ///
  /// In tr, this message translates to:
  /// **'Önceki 20 günün ortalamasının {times} katı'**
  String volVsAverage(String times);

  /// No description provided for @volChartCaption.
  ///
  /// In tr, this message translates to:
  /// **'Günlük para hacmi · son 20 işlem günü'**
  String get volChartCaption;

  /// No description provided for @volChartSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Son 20 işlem gününün günlük para hacmi. Son gün {amount}.'**
  String volChartSemantics(String amount);

  /// No description provided for @volEventTitle.
  ///
  /// In tr, this message translates to:
  /// **'Olağandışı hacim · {date}'**
  String volEventTitle(String date);

  /// No description provided for @volEventEvidence.
  ///
  /// In tr, this message translates to:
  /// **'{amount} · ortalamanın {times} katı · fiyat {pct}'**
  String volEventEvidence(String amount, String times, String pct);

  /// No description provided for @volNoEvents.
  ///
  /// In tr, this message translates to:
  /// **'Son 30 günde olağandışı hacim günü yok.'**
  String get volNoEvents;

  /// No description provided for @cryTitleUpper.
  ///
  /// In tr, this message translates to:
  /// **'Alıcı baskısı'**
  String get cryTitleUpper;

  /// No description provided for @cryVolumeLabel.
  ///
  /// In tr, this message translates to:
  /// **'İşlem hacmi {amount}'**
  String cryVolumeLabel(String amount);

  /// No description provided for @cryEventEvidence.
  ///
  /// In tr, this message translates to:
  /// **'{amount} · ortalamanın {times} katı · fiyat {pct} · alıcı payı {share}'**
  String cryEventEvidence(
      String amount, String times, String pct, String share);

  /// No description provided for @tekOnayGizlilikBaglanti.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik Politikası'**
  String get tekOnayGizlilikBaglanti;

  /// Bilgilendirme belgesinin (Koşullar, Gizlilik, KVKK) satırında hafif iz: belge en az bir kez açıldı. Onay DEĞİL — onay işareti yalnız sonuna kadar okunan metinlerde.
  ///
  /// In tr, this message translates to:
  /// **'Açıldı'**
  String get yasalBelgeAcildi;

  /// Kayıt ekranındaki onay kartının başlığı (sade düzen 2026-12-07).
  ///
  /// In tr, this message translates to:
  /// **'Kayıt için {sayi} onay'**
  String yasalAdimKayitBaslik(int sayi);

  /// Yeniden onay kapısındaki adım kartının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'{sayi} onay'**
  String yasalAdimKapiBaslik(int sayi);

  /// No description provided for @yasalAdimKutuBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım Koşulları\'nı kabul et'**
  String get yasalAdimKutuBaslik;

  /// Kapıda kutu adımının başlığı: güncellenen belge adları.
  ///
  /// In tr, this message translates to:
  /// **'{belgeler} güncellendi'**
  String yasalAdimGuncellendi(String belgeler);

  /// No description provided for @yasalAdimListeVe.
  ///
  /// In tr, this message translates to:
  /// **'{onceki} ve {son}'**
  String yasalAdimListeVe(String onceki, String son);

  /// No description provided for @yasalAdimKosulGuncelAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikleri belgeden okuyabilirsin; okuman zorunlu değil. Devam etmek için kutuyu işaretle.'**
  String get yasalAdimKosulGuncelAciklama;

  /// No description provided for @yasalAdimBilgiGuncelAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Bilgilendirme amaçlıdır; okuman zorunlu değil. Kutuyu işaretleyerek bilgilendirildiğini belirt.'**
  String get yasalAdimBilgiGuncelAciklama;

  /// No description provided for @yasalAdimDigerBelgeler.
  ///
  /// In tr, this message translates to:
  /// **'Diğer belgeler (bilgi amaçlı) · {sayi}'**
  String yasalAdimDigerBelgeler(int sayi);

  /// Kayıt/kapı sade düzeni (2026-12-07): yatırım uyarısı kutusunun cümlesi; {belge} bağlantıdır.
  ///
  /// In tr, this message translates to:
  /// **'{belge}\'nı okudum ve onaylıyorum.'**
  String yasalSadeUyariCumle(String belge);

  /// Kayıt/kapı sade düzeni (2026-12-07): Açık Rıza kutusunun cümlesi; {belge} bağlantıdır. Rıza yalnız bu kutuyla verilir.
  ///
  /// In tr, this message translates to:
  /// **'{belge}\'ni okudum, verilerimin yurt dışına aktarılmasına açık rıza veriyorum.'**
  String yasalSadeRizaCumle(String belge);

  /// No description provided for @yasalAdimSayac.
  ///
  /// In tr, this message translates to:
  /// **'{tamam}/{toplam} onay verildi'**
  String yasalAdimSayac(int tamam, int toplam);

  /// No description provided for @yasalKapiBaslikGuncelTek.
  ///
  /// In tr, this message translates to:
  /// **'Güncellenen belge'**
  String get yasalKapiBaslikGuncelTek;

  /// No description provided for @streakTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birikim serin'**
  String get streakTitle;

  /// No description provided for @streakMonths.
  ///
  /// In tr, this message translates to:
  /// **'{n} ay art arda'**
  String streakMonths(String n);

  /// No description provided for @streakRestarted.
  ///
  /// In tr, this message translates to:
  /// **'Seri yeniden başladı'**
  String get streakRestarted;

  /// No description provided for @streakLongest.
  ///
  /// In tr, this message translates to:
  /// **'En uzun seri'**
  String get streakLongest;

  /// No description provided for @streakMonthsValue.
  ///
  /// In tr, this message translates to:
  /// **'{n} ay'**
  String streakMonthsValue(String n);

  /// No description provided for @streakPause.
  ///
  /// In tr, this message translates to:
  /// **'Mola hakkı'**
  String get streakPause;

  /// No description provided for @streakPauseAvailable.
  ///
  /// In tr, this message translates to:
  /// **'1 ay, kullanılabilir'**
  String get streakPauseAvailable;

  /// No description provided for @streakPauseUsed.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıldı · {month} ayında açılır'**
  String streakPauseUsed(String month);

  /// No description provided for @streakOpenMonth.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay henüz ekleme yok; ay sonuna kadar açık.'**
  String get streakOpenMonth;

  /// No description provided for @streakExplain.
  ///
  /// In tr, this message translates to:
  /// **'Portföyüne para eklediğin ayları sayar. Son 12 ayda bir boş ay seriyi bozmaz.'**
  String get streakExplain;

  /// No description provided for @streakBesIncluded.
  ///
  /// In tr, this message translates to:
  /// **'BES otomatik katkıları dahil.'**
  String get streakBesIncluded;

  /// No description provided for @streakLegendSaving.
  ///
  /// In tr, this message translates to:
  /// **'birikim'**
  String get streakLegendSaving;

  /// No description provided for @streakLegendPause.
  ///
  /// In tr, this message translates to:
  /// **'mola'**
  String get streakLegendPause;

  /// No description provided for @streakLegendGap.
  ///
  /// In tr, this message translates to:
  /// **'ara'**
  String get streakLegendGap;

  /// No description provided for @streakLegendOpen.
  ///
  /// In tr, this message translates to:
  /// **'bu ay'**
  String get streakLegendOpen;

  /// No description provided for @streakStripSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Son {total} ay: {saved} birikim ayı'**
  String streakStripSemantics(String total, String saved);

  /// No description provided for @savingReminderTitle.
  ///
  /// In tr, this message translates to:
  /// **'Maaş günü hatırlatması'**
  String get savingReminderTitle;

  /// No description provided for @savingReminderOff.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı'**
  String get savingReminderOff;

  /// No description provided for @savingReminderOn.
  ///
  /// In tr, this message translates to:
  /// **'Ayın {day}. günü, 10:30 · o ay ekleme yoksa'**
  String savingReminderOn(String day);

  /// No description provided for @savingReminderSheetBody.
  ///
  /// In tr, this message translates to:
  /// **'O ay hiç ekleme yapmadıysan seçtiğin gün bir hatırlatma gelir. Gün o ayda yoksa ayın son günü gelir.'**
  String get savingReminderSheetBody;

  /// No description provided for @savingReminderDay.
  ///
  /// In tr, this message translates to:
  /// **'Ayın {day}. günü'**
  String savingReminderDay(String day);

  /// No description provided for @rdrKademeSakin.
  ///
  /// In tr, this message translates to:
  /// **'sakin'**
  String get rdrKademeSakin;

  /// No description provided for @rdrKademeHareketli.
  ///
  /// In tr, this message translates to:
  /// **'hareketli'**
  String get rdrKademeHareketli;

  /// No description provided for @rdrKademeCok.
  ///
  /// In tr, this message translates to:
  /// **'çok hareketli'**
  String get rdrKademeCok;

  /// No description provided for @rdrHaftaSakin.
  ///
  /// In tr, this message translates to:
  /// **'Sakin hafta'**
  String get rdrHaftaSakin;

  /// No description provided for @rdrHaftaHareketli.
  ///
  /// In tr, this message translates to:
  /// **'Hareketli hafta'**
  String get rdrHaftaHareketli;

  /// No description provided for @rdrHaftaCok.
  ///
  /// In tr, this message translates to:
  /// **'Çok hareketli hafta'**
  String get rdrHaftaCok;

  /// No description provided for @rdrGunSakin.
  ///
  /// In tr, this message translates to:
  /// **'Sakin gün'**
  String get rdrGunSakin;

  /// No description provided for @rdrGunHareketli.
  ///
  /// In tr, this message translates to:
  /// **'Hareketli gün'**
  String get rdrGunHareketli;

  /// No description provided for @rdrGunCok.
  ///
  /// In tr, this message translates to:
  /// **'Çok hareketli gün'**
  String get rdrGunCok;

  /// No description provided for @rdrOlcekSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Kendi olağanına göre: {kademe}'**
  String rdrOlcekSemantics(String kademe);

  /// No description provided for @rdrAyrinti.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıntı'**
  String get rdrAyrinti;

  /// No description provided for @rdrKaynakSatiri.
  ///
  /// In tr, this message translates to:
  /// **'{kaynak} · {tarih} · tavsiye değildir'**
  String rdrKaynakSatiri(String kaynak, String tarih);

  /// No description provided for @rdrYasal.
  ///
  /// In tr, this message translates to:
  /// **'Veriler {kaynak} kaynaklıdır ve kimin alıp sattığını göstermez. Geçmişteki hareket gelecekteki getiriyi göstermez; yatırım tavsiyesi değildir.'**
  String rdrYasal(String kaynak);

  /// No description provided for @rdrNasilOkunur.
  ///
  /// In tr, this message translates to:
  /// **'Nasıl okunur'**
  String get rdrNasilOkunur;

  /// No description provided for @rdrKoc1.
  ///
  /// In tr, this message translates to:
  /// **'Üstteki cümle bu varlığın son durumunu tek satırda anlatır. Altındaki sayı o cümlenin kanıtıdır.'**
  String get rdrKoc1;

  /// No description provided for @rdrKoc2.
  ///
  /// In tr, this message translates to:
  /// **'Ölçek, sayının bu varlığın kendi olağanına göre ne kadar büyük olduğunu gösterir: sakin, hareketli, çok hareketli.'**
  String get rdrKoc2;

  /// No description provided for @rdrKoc3.
  ///
  /// In tr, this message translates to:
  /// **'Altı noktalı kelimelere dokunursan ne anlama geldiğini görürsün.'**
  String get rdrKoc3;

  /// No description provided for @rdrKocAdim.
  ///
  /// In tr, this message translates to:
  /// **'{adim} / 3'**
  String rdrKocAdim(String adim);

  /// No description provided for @rdrIleri.
  ///
  /// In tr, this message translates to:
  /// **'İleri'**
  String get rdrIleri;

  /// No description provided for @rdrAnladim.
  ///
  /// In tr, this message translates to:
  /// **'Anladım'**
  String get rdrAnladim;

  /// No description provided for @rdrTerimNetAkis.
  ///
  /// In tr, this message translates to:
  /// **'Net akış'**
  String get rdrTerimNetAkis;

  /// No description provided for @rdrTerimNetAkisTanim.
  ///
  /// In tr, this message translates to:
  /// **'Fona giren paradan çıkan para düşülünce kalan tutar. Fon fiyatının artması ya da düşmesi buna girmez; yalnız yatırımcıların koyduğu ve çektiği para sayılır.'**
  String get rdrTerimNetAkisTanim;

  /// No description provided for @rdrTerimBuyukluk.
  ///
  /// In tr, this message translates to:
  /// **'Fon büyüklüğü'**
  String get rdrTerimBuyukluk;

  /// No description provided for @rdrTerimBuyuklukTanim.
  ///
  /// In tr, this message translates to:
  /// **'Fondaki toplam paranın bugünkü değeri. Hem yeni para girince hem de fonun içindekiler değer kazanınca büyür.'**
  String get rdrTerimBuyuklukTanim;

  /// No description provided for @rdrTerimAyristirma.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat ve yeni para'**
  String get rdrTerimAyristirma;

  /// No description provided for @rdrTerimAyristirmaTanim.
  ///
  /// In tr, this message translates to:
  /// **'Fon büyüklüğündeki değişim iki kaynaktan gelir: fondaki varlıkların değerinin değişmesi (fiyat) ve yatırımcıların koyup çektiği para (yeni para). İkisinin toplamı büyüklük değişimidir.'**
  String get rdrTerimAyristirmaTanim;

  /// No description provided for @rdrTerimYatirimci.
  ///
  /// In tr, this message translates to:
  /// **'Yatırımcı sayısı'**
  String get rdrTerimYatirimci;

  /// No description provided for @rdrTerimYatirimciTanim.
  ///
  /// In tr, this message translates to:
  /// **'Fonda payı olan kişi sayısı. Aynı tutar az kişiden büyük paralarla da, çok kişiden küçük paralarla da gelebilir; bu sayı farkı gösterir.'**
  String get rdrTerimYatirimciTanim;

  /// No description provided for @rdrTerimSira.
  ///
  /// In tr, this message translates to:
  /// **'Kategoride akış sırası'**
  String get rdrTerimSira;

  /// No description provided for @rdrTerimSiraTanim.
  ///
  /// In tr, this message translates to:
  /// **'Aynı TEFAS kategorisindeki fonların, aynı hafta en çok net para girişi olandan en çok net çıkışı olana sırası. Yalnız o haftanın her gününde verisi olan fonlar sıralanır.'**
  String get rdrTerimSiraTanim;

  /// No description provided for @rdrTerimBuyukHareket.
  ///
  /// In tr, this message translates to:
  /// **'Büyük hareket'**
  String get rdrTerimBuyukHareket;

  /// No description provided for @rdrTerimBuyukHareketTanim.
  ///
  /// In tr, this message translates to:
  /// **'Bir günde fona olağanın çok üstünde para girmesi ya da çıkması. Eşik: fon büyüklüğünün en az %3\'ü ve olağan günlük hareketin en az 4 katı.'**
  String get rdrTerimBuyukHareketTanim;

  /// No description provided for @rdrTerimOlcek.
  ///
  /// In tr, this message translates to:
  /// **'Ölçek'**
  String get rdrTerimOlcek;

  /// No description provided for @rdrTerimOlcekTanim.
  ///
  /// In tr, this message translates to:
  /// **'Sayının bu varlığın kendi geçmişine göre ne kadar büyük olduğu. Kriptoda alıcı payı %50\'den 2 puan uzaksa hareketli, 5 puan uzaksa çok hareketli.'**
  String get rdrTerimOlcekTanim;

  /// No description provided for @rdrTerimHacim.
  ///
  /// In tr, this message translates to:
  /// **'Para hacmi'**
  String get rdrTerimHacim;

  /// No description provided for @rdrTerimHacimTanim.
  ///
  /// In tr, this message translates to:
  /// **'O gün el değiştiren hisselerin toplam tutarı. Her işlemin bir alıcısı ve bir satıcısı vardır; yüksek hacim tek başına para girişi demek değildir.'**
  String get rdrTerimHacimTanim;

  /// No description provided for @rdrTerimKat.
  ///
  /// In tr, this message translates to:
  /// **'Ortalamanın katı'**
  String get rdrTerimKat;

  /// No description provided for @rdrTerimKatTanim.
  ///
  /// In tr, this message translates to:
  /// **'Son günün hacminin önceki 20 işlem gününün ortalamasına oranı. 1 kat olağan bir gün demektir.'**
  String get rdrTerimKatTanim;

  /// No description provided for @rdrTerimOlagandisi.
  ///
  /// In tr, this message translates to:
  /// **'Olağandışı hacim'**
  String get rdrTerimOlagandisi;

  /// No description provided for @rdrTerimOlagandisiTanim.
  ///
  /// In tr, this message translates to:
  /// **'Hacmin önceki 20 günün ortalamasının en az 2 katı olduğu ve bu sıçramanın o varlığın olağan dalgalanmasının çok dışında kaldığı gün.'**
  String get rdrTerimOlagandisiTanim;

  /// No description provided for @rdrTerimAliciPayi.
  ///
  /// In tr, this message translates to:
  /// **'Alıcı payı'**
  String get rdrTerimAliciPayi;

  /// No description provided for @rdrTerimAliciPayiTanim.
  ///
  /// In tr, this message translates to:
  /// **'İşlem hacminin piyasa emriyle hemen alanlardan gelen payı. %50\'nin üstü alıcıların, altı satıcıların daha istekli olduğunu gösterir.'**
  String get rdrTerimAliciPayiTanim;

  /// No description provided for @rdrTerimNetAlim.
  ///
  /// In tr, this message translates to:
  /// **'Net alım'**
  String get rdrTerimNetAlim;

  /// No description provided for @rdrTerimNetAlimTanim.
  ///
  /// In tr, this message translates to:
  /// **'Piyasa emriyle alanların hacminden satanların hacmi düşülünce kalan tutar (USDT). Yalnız Binance\'teki işlemleri kapsar.'**
  String get rdrTerimNetAlimTanim;

  /// No description provided for @rdrTerimOrnek.
  ///
  /// In tr, this message translates to:
  /// **'Bu varlıkta: {deger}'**
  String rdrTerimOrnek(String deger);

  /// No description provided for @rdrFonGirisSakin.
  ///
  /// In tr, this message translates to:
  /// **'Bu fona son hafta olağan ölçüde para girdi.'**
  String get rdrFonGirisSakin;

  /// No description provided for @rdrFonGirisHareketli.
  ///
  /// In tr, this message translates to:
  /// **'Bu fona son hafta olağandan fazla para girdi.'**
  String get rdrFonGirisHareketli;

  /// No description provided for @rdrFonGirisCok.
  ///
  /// In tr, this message translates to:
  /// **'Bu fona son hafta olağanın çok üstünde para girdi.'**
  String get rdrFonGirisCok;

  /// No description provided for @rdrFonCikisSakin.
  ///
  /// In tr, this message translates to:
  /// **'Bu fondan son hafta olağan ölçüde para çıktı.'**
  String get rdrFonCikisSakin;

  /// No description provided for @rdrFonCikisHareketli.
  ///
  /// In tr, this message translates to:
  /// **'Bu fondan son hafta olağandan fazla para çıktı.'**
  String get rdrFonCikisHareketli;

  /// No description provided for @rdrFonCikisCok.
  ///
  /// In tr, this message translates to:
  /// **'Bu fondan son hafta olağanın çok üstünde para çıktı.'**
  String get rdrFonCikisCok;

  /// No description provided for @rdrFonGiris.
  ///
  /// In tr, this message translates to:
  /// **'Bu fona son hafta para girdi.'**
  String get rdrFonGiris;

  /// No description provided for @rdrFonCikis.
  ///
  /// In tr, this message translates to:
  /// **'Bu fondan son hafta para çıktı.'**
  String get rdrFonCikis;

  /// No description provided for @rdrFonDenge.
  ///
  /// In tr, this message translates to:
  /// **'Bu fonda son hafta giren ve çıkan para dengedeydi.'**
  String get rdrFonDenge;

  /// No description provided for @rdrFonKarisik.
  ///
  /// In tr, this message translates to:
  /// **'Bu fonda son hafta büyük para hareketi oldu.'**
  String get rdrFonKarisik;

  /// No description provided for @rdrFonNetAralik.
  ///
  /// In tr, this message translates to:
  /// **'net akış · {aralik}'**
  String rdrFonNetAralik(String aralik);

  /// No description provided for @rdrSon8Hafta.
  ///
  /// In tr, this message translates to:
  /// **'son 8 hafta'**
  String get rdrSon8Hafta;

  /// No description provided for @rdrBuyukHareketSayisi.
  ///
  /// In tr, this message translates to:
  /// **'{sayi} büyük hareket'**
  String rdrBuyukHareketSayisi(String sayi);

  /// No description provided for @rdrBuyukHareketYok.
  ///
  /// In tr, this message translates to:
  /// **'büyük hareket yok'**
  String get rdrBuyukHareketYok;

  /// No description provided for @rdrFonDetayBaslik.
  ///
  /// In tr, this message translates to:
  /// **'{kod} · Para akışı'**
  String rdrFonDetayBaslik(String kod);

  /// No description provided for @rdrHaftayaDokun.
  ///
  /// In tr, this message translates to:
  /// **'Bir haftaya dokun, o haftanın rakamı burada görünür.'**
  String get rdrHaftayaDokun;

  /// No description provided for @rdrSecilenHafta.
  ///
  /// In tr, this message translates to:
  /// **'{aralik} haftası'**
  String rdrSecilenHafta(String aralik);

  /// No description provided for @rdrVeriYok.
  ///
  /// In tr, this message translates to:
  /// **'veri yok'**
  String get rdrVeriYok;

  /// No description provided for @rdrAyristirmaCumle.
  ///
  /// In tr, this message translates to:
  /// **'Son 1 ayda fon büyüklüğü {yuzde} değişti.'**
  String rdrAyristirmaCumle(String yuzde);

  /// No description provided for @rdrFiyat.
  ///
  /// In tr, this message translates to:
  /// **'fiyat {yuzde}'**
  String rdrFiyat(String yuzde);

  /// No description provided for @rdrYeniPara.
  ///
  /// In tr, this message translates to:
  /// **'yeni para {yuzde}'**
  String rdrYeniPara(String yuzde);

  /// No description provided for @rdrOlaganinKati.
  ///
  /// In tr, this message translates to:
  /// **'olağan haftanın {kat} katı'**
  String rdrOlaganinKati(String kat);

  /// No description provided for @rdrDonemUpper.
  ///
  /// In tr, this message translates to:
  /// **'Dönem'**
  String get rdrDonemUpper;

  /// No description provided for @rdrBaglamUpper.
  ///
  /// In tr, this message translates to:
  /// **'Bağlam'**
  String get rdrBaglamUpper;

  /// No description provided for @rdrSiraUpper.
  ///
  /// In tr, this message translates to:
  /// **'Kategoride akış sırası'**
  String get rdrSiraUpper;

  /// No description provided for @rdrSiraAlt.
  ///
  /// In tr, this message translates to:
  /// **'{kategori} · aynı haftanın net akışına göre sıra'**
  String rdrSiraAlt(String kategori);

  /// No description provided for @rdrSiraBuFon.
  ///
  /// In tr, this message translates to:
  /// **'bu fon'**
  String get rdrSiraBuFon;

  /// No description provided for @rdrSiraToplam.
  ///
  /// In tr, this message translates to:
  /// **'{sayi} fon içinde'**
  String rdrSiraToplam(String sayi);

  /// No description provided for @rdrHareketlerUpper.
  ///
  /// In tr, this message translates to:
  /// **'Büyük hareketler · son 30 gün'**
  String get rdrHareketlerUpper;

  /// No description provided for @rdrHisseSakin.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} günü bu hissede olağan miktarda işlem yapıldı.'**
  String rdrHisseSakin(String tarih);

  /// No description provided for @rdrHisseHareketli.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} günü bu hissede olağandan fazla işlem yapıldı.'**
  String rdrHisseHareketli(String tarih);

  /// No description provided for @rdrHisseCok.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} günü bu hissede olağanın çok üstünde işlem yapıldı.'**
  String rdrHisseCok(String tarih);

  /// No description provided for @rdrHisseYalin.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} günü bu hissede {tutar} tutarında işlem yapıldı.'**
  String rdrHisseYalin(String tarih, String tutar);

  /// No description provided for @rdrHacimAlt.
  ///
  /// In tr, this message translates to:
  /// **'para hacmi · fiyat {yuzde}'**
  String rdrHacimAlt(String yuzde);

  /// No description provided for @rdrHacimAltFiyatsiz.
  ///
  /// In tr, this message translates to:
  /// **'para hacmi'**
  String get rdrHacimAltFiyatsiz;

  /// No description provided for @rdrOrtalamaCizgisi.
  ///
  /// In tr, this message translates to:
  /// **'kesikli çizgi: önceki 20 günün ortalaması'**
  String get rdrOrtalamaCizgisi;

  /// No description provided for @rdrHacimDetayBaslik.
  ///
  /// In tr, this message translates to:
  /// **'{kod} · Hacim radarı'**
  String rdrHacimDetayBaslik(String kod);

  /// No description provided for @rdrGuneDokun.
  ///
  /// In tr, this message translates to:
  /// **'Bir güne dokun, o günün hacmi ve fiyatı burada görünür.'**
  String get rdrGuneDokun;

  /// No description provided for @rdrSecilenGun.
  ///
  /// In tr, this message translates to:
  /// **'{tarih}: {tutar} · fiyat {yuzde}'**
  String rdrSecilenGun(String tarih, String tutar, String yuzde);

  /// No description provided for @rdrSecilenGunFiyatsiz.
  ///
  /// In tr, this message translates to:
  /// **'{tarih}: {tutar}'**
  String rdrSecilenGunFiyatsiz(String tarih, String tutar);

  /// No description provided for @rdrOlagandisiUpper.
  ///
  /// In tr, this message translates to:
  /// **'Olağandışı hacim günleri · son 30 gün'**
  String get rdrOlagandisiUpper;

  /// No description provided for @rdrKriptoAlici.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} günü alanlar satanlardan daha istekliydi.'**
  String rdrKriptoAlici(String tarih);

  /// No description provided for @rdrKriptoAliciCok.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} günü alanlar satanlardan belirgin biçimde daha istekliydi.'**
  String rdrKriptoAliciCok(String tarih);

  /// No description provided for @rdrKriptoSatici.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} günü satanlar alanlardan daha istekliydi.'**
  String rdrKriptoSatici(String tarih);

  /// No description provided for @rdrKriptoSaticiCok.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} günü satanlar alanlardan belirgin biçimde daha istekliydi.'**
  String rdrKriptoSaticiCok(String tarih);

  /// No description provided for @rdrKriptoDenge.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} günü alanlar ile satanlar dengedeydi.'**
  String rdrKriptoDenge(String tarih);

  /// No description provided for @rdrAlici.
  ///
  /// In tr, this message translates to:
  /// **'Alıcı {yuzde}'**
  String rdrAlici(String yuzde);

  /// No description provided for @rdrSatici.
  ///
  /// In tr, this message translates to:
  /// **'Satıcı {yuzde}'**
  String rdrSatici(String yuzde);

  /// No description provided for @rdrYediGunOrt.
  ///
  /// In tr, this message translates to:
  /// **'7 günde alıcı payı: {yuzde}'**
  String rdrYediGunOrt(String yuzde);

  /// No description provided for @rdrSaatlikUpper.
  ///
  /// In tr, this message translates to:
  /// **'Son 24 saat · saat saat net alım'**
  String get rdrSaatlikUpper;

  /// No description provided for @rdrEnIstekliSaat.
  ///
  /// In tr, this message translates to:
  /// **'{aralik} alıcıların en istekli olduğu saat · {tutar} net alım'**
  String rdrEnIstekliSaat(String aralik, String tutar);

  /// No description provided for @rdrIstekliSaatYok.
  ///
  /// In tr, this message translates to:
  /// **'Son 24 saatte alıcıların ağır bastığı bir saat olmadı.'**
  String get rdrIstekliSaatYok;

  /// No description provided for @rdrSonMum.
  ///
  /// In tr, this message translates to:
  /// **'son mum {saat}'**
  String rdrSonMum(String saat);

  /// No description provided for @rdrKriptoDetayBaslik.
  ///
  /// In tr, this message translates to:
  /// **'{kod} · Alıcı baskısı'**
  String rdrKriptoDetayBaslik(String kod);

  /// No description provided for @rdrIslemHacmiUpper.
  ///
  /// In tr, this message translates to:
  /// **'İşlem hacmi · son 20 gün'**
  String get rdrIslemHacmiUpper;

  /// No description provided for @rdrHaftaBaslikVar.
  ///
  /// In tr, this message translates to:
  /// **'Son haftada {sayi} varlığında olağandışı hareket var.'**
  String rdrHaftaBaslikVar(String sayi);

  /// No description provided for @rdrHaftaBaslikYok.
  ///
  /// In tr, this message translates to:
  /// **'Son haftada varlıklarında olağandışı bir hareket yok.'**
  String get rdrHaftaBaslikYok;

  /// No description provided for @rdrRozetBuyukGiris.
  ///
  /// In tr, this message translates to:
  /// **'Büyük giriş'**
  String get rdrRozetBuyukGiris;

  /// No description provided for @rdrRozetBuyukCikis.
  ///
  /// In tr, this message translates to:
  /// **'Büyük çıkış'**
  String get rdrRozetBuyukCikis;

  /// No description provided for @rdrRozetHacim.
  ///
  /// In tr, this message translates to:
  /// **'Olağandışı hacim'**
  String get rdrRozetHacim;

  /// No description provided for @rdrRozetAlici.
  ///
  /// In tr, this message translates to:
  /// **'Alıcı istekli'**
  String get rdrRozetAlici;

  /// No description provided for @rdrRozetSatici.
  ///
  /// In tr, this message translates to:
  /// **'Satıcı istekli'**
  String get rdrRozetSatici;

  /// No description provided for @rdrRozetHareketli.
  ///
  /// In tr, this message translates to:
  /// **'Hareketli'**
  String get rdrRozetHareketli;

  /// No description provided for @rdrRozetSakin.
  ///
  /// In tr, this message translates to:
  /// **'Sakin'**
  String get rdrRozetSakin;

  /// No description provided for @rdrSatirFon.
  ///
  /// In tr, this message translates to:
  /// **'Net {tutar} · büyüklüğün {yuzde}'**
  String rdrSatirFon(String tutar, String yuzde);

  /// No description provided for @rdrSatirFonOransiz.
  ///
  /// In tr, this message translates to:
  /// **'Net {tutar}'**
  String rdrSatirFonOransiz(String tutar);

  /// No description provided for @rdrSatirHacim.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} · hacim {kat} kat · fiyat {yuzde}'**
  String rdrSatirHacim(String tarih, String kat, String yuzde);

  /// No description provided for @rdrSatirKripto.
  ///
  /// In tr, this message translates to:
  /// **'7 günde alıcı payı {ort} · son gün {yuzde}'**
  String rdrSatirKripto(String ort, String yuzde);

  /// No description provided for @rdrYatirimciHafta.
  ///
  /// In tr, this message translates to:
  /// **'{sayi} · son hafta {fark}'**
  String rdrYatirimciHafta(String sayi, String fark);

  /// No description provided for @rdrKartHaftaOlayi.
  ///
  /// In tr, this message translates to:
  /// **'Son 7 günde olağandışı gün: {olay}'**
  String rdrKartHaftaOlayi(String olay);

  /// No description provided for @rdrDunAralik.
  ///
  /// In tr, this message translates to:
  /// **'Dün {aralik}'**
  String rdrDunAralik(String aralik);

  /// No description provided for @rdrSaateDokun.
  ///
  /// In tr, this message translates to:
  /// **'Bir saate dokun, o saatin net alımı ve alıcı payı burada görünür.'**
  String get rdrSaateDokun;

  /// No description provided for @anzYararli.
  ///
  /// In tr, this message translates to:
  /// **'İşime yaradı'**
  String get anzYararli;

  /// No description provided for @anzYararsiz.
  ///
  /// In tr, this message translates to:
  /// **'İşime yaramadı'**
  String get anzYararsiz;

  /// No description provided for @rdrSatirKriptoOrtsuz.
  ///
  /// In tr, this message translates to:
  /// **'Son gün alıcı payı {yuzde}'**
  String rdrSatirKriptoOrtsuz(String yuzde);

  /// No description provided for @rdrSatirNot.
  ///
  /// In tr, this message translates to:
  /// **'Not: {metin}'**
  String rdrSatirNot(String metin);

  /// No description provided for @rdrHaftaKaynak.
  ///
  /// In tr, this message translates to:
  /// **'Fon akışı TEFAS · hacim Yahoo Finance · kripto Binance · tavsiye değildir'**
  String get rdrHaftaKaynak;

  /// No description provided for @rdrOku.
  ///
  /// In tr, this message translates to:
  /// **'Oku'**
  String get rdrOku;

  /// No description provided for @rdrOkuKilitliSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Oku, Premium'**
  String get rdrOkuKilitliSemantics;

  /// No description provided for @rdrHaftaSakinGizli.
  ///
  /// In tr, this message translates to:
  /// **'{sayi} varlık bu hafta sakin'**
  String rdrHaftaSakinGizli(int sayi);

  /// No description provided for @rdrHaftaSakinGoster.
  ///
  /// In tr, this message translates to:
  /// **'Göster'**
  String get rdrHaftaSakinGoster;

  /// No description provided for @rdrSeritSayi.
  ///
  /// In tr, this message translates to:
  /// **'{sayi} varlığında son haftada olağandışı hareket var'**
  String rdrSeritSayi(String sayi);

  /// No description provided for @rdrAyarHareketSatiri.
  ///
  /// In tr, this message translates to:
  /// **'Pazartesi özetinde hareket satırı'**
  String get rdrAyarHareketSatiri;

  /// No description provided for @rdrAyarHareketSatiriAlt.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık bildirimde fonlarındaki büyük giriş-çıkışı ve olağandışı hacmi de yaz.'**
  String get rdrAyarHareketSatiriAlt;

  /// No description provided for @rdrAyarSakinGoster.
  ///
  /// In tr, this message translates to:
  /// **'Sakin varlıkları özette göster'**
  String get rdrAyarSakinGoster;

  /// No description provided for @rdrAyarSakinGosterAlt.
  ///
  /// In tr, this message translates to:
  /// **'Haftanın özetinde hareketsiz geçen varlıkları da listele.'**
  String get rdrAyarSakinGosterAlt;

  /// No description provided for @prmSinirsiz.
  ///
  /// In tr, this message translates to:
  /// **'sınırsız'**
  String get prmSinirsiz;

  /// No description provided for @prmSinyalUcretsiz.
  ///
  /// In tr, this message translates to:
  /// **'3 gösterge, günde 1 bildirim'**
  String get prmSinyalUcretsiz;

  /// No description provided for @prmYillikTasarruf.
  ///
  /// In tr, this message translates to:
  /// **'%{oran} tasarruf'**
  String prmYillikTasarruf(String oran);

  /// No description provided for @prmAkisUcretsiz.
  ///
  /// In tr, this message translates to:
  /// **'son hafta'**
  String get prmAkisUcretsiz;

  /// No description provided for @prmAkisPremium.
  ///
  /// In tr, this message translates to:
  /// **'8 hafta + olaylar'**
  String get prmAkisPremium;

  /// No description provided for @prmHacimUcretsiz.
  ///
  /// In tr, this message translates to:
  /// **'son gün'**
  String get prmHacimUcretsiz;

  /// No description provided for @prmHacimPremium.
  ///
  /// In tr, this message translates to:
  /// **'20 gün'**
  String get prmHacimPremium;

  /// No description provided for @prmNotUcretsiz.
  ///
  /// In tr, this message translates to:
  /// **'ilk cümle'**
  String get prmNotUcretsiz;

  /// No description provided for @prmNotPremium.
  ///
  /// In tr, this message translates to:
  /// **'tamamı'**
  String get prmNotPremium;

  /// No description provided for @prmKilitAkis.
  ///
  /// In tr, this message translates to:
  /// **'8 haftalık seyir ve {sayi} büyük hareket Premium\'da'**
  String prmKilitAkis(String sayi);

  /// No description provided for @prmKilitAyrinti.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıntılar Premium\'da'**
  String get prmKilitAyrinti;

  /// No description provided for @prmKilitNot.
  ///
  /// In tr, this message translates to:
  /// **'Notun tamamı Premium\'da'**
  String get prmKilitNot;

  /// No description provided for @prmKilitHacim.
  ///
  /// In tr, this message translates to:
  /// **'{gun} günlük hacim grafiği ve {n} olağan dışı gün Premium\'da'**
  String prmKilitHacim(int gun, int n);

  /// No description provided for @prmKilitHacimSayisiz.
  ///
  /// In tr, this message translates to:
  /// **'{gun} günlük hacim grafiği Premium\'da'**
  String prmKilitHacimSayisiz(int gun);

  /// No description provided for @prmKilitKriptoBaski.
  ///
  /// In tr, this message translates to:
  /// **'Saat saat alıcı baskısı Premium\'da'**
  String get prmKilitKriptoBaski;

  /// No description provided for @prmKilitKriptoBaskiGunlu.
  ///
  /// In tr, this message translates to:
  /// **'{gun} günlük alıcı-satıcı grafiği ve son 24 saat saat saat Premium\'da'**
  String prmKilitKriptoBaskiGunlu(int gun);

  /// No description provided for @anzKilitMaddeli.
  ///
  /// In tr, this message translates to:
  /// **'{n} maddelik notun tamamı Premium\'da'**
  String anzKilitMaddeli(int n);

  /// No description provided for @prmKilitEkstreAi.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâyla eşleme Premium\'da'**
  String get prmKilitEkstreAi;

  /// No description provided for @prmHediyeBaslik.
  ///
  /// In tr, this message translates to:
  /// **'İlk kullanıcılarımızdansın'**
  String get prmHediyeBaslik;

  /// No description provided for @prmHediyeGovde.
  ///
  /// In tr, this message translates to:
  /// **'{gun} gün Premium senin; kart bilgisi gerekmez. {tarih} tarihinde biter, bitince verilerinden hiçbiri silinmez.'**
  String prmHediyeGovde(String gun, String tarih);

  /// No description provided for @prmTesekkurler.
  ///
  /// In tr, this message translates to:
  /// **'Teşekkürler'**
  String get prmTesekkurler;

  /// No description provided for @prmHediyeKalan.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} tarihinde biter · {gun} gün kaldı'**
  String prmHediyeKalan(String tarih, int gun);

  /// No description provided for @prmHediyeDevam.
  ///
  /// In tr, this message translates to:
  /// **'Premium\'la devam et'**
  String get prmHediyeDevam;

  /// No description provided for @prmBittiHediyeBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Hediye süren doldu'**
  String get prmBittiHediyeBaslik;

  /// No description provided for @prmBittiHediyeGovde.
  ///
  /// In tr, this message translates to:
  /// **'Verilerinden hiçbiri silinmedi; {sayi} varlık ve temel özellikler ücretsiz kalır. Raporlar, sinyaller ve sınırsız varlık için Premium\'la kaldığın yerden devam edebilirsin.'**
  String prmBittiHediyeGovde(int sayi);

  /// No description provided for @prmBittiBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Premium süren doldu'**
  String get prmBittiBaslik;

  /// No description provided for @prmBittiGovde.
  ///
  /// In tr, this message translates to:
  /// **'Premium\'un {tarih} tarihinde bitti. Verilerinden hiçbiri silinmedi; {sayi} varlık ve temel özellikler ücretsiz kalır.'**
  String prmBittiGovde(String tarih, int sayi);

  /// No description provided for @prmBittiGor.
  ///
  /// In tr, this message translates to:
  /// **'Premium\'u gör'**
  String get prmBittiGor;

  /// No description provided for @prmBittiSonra.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi değil'**
  String get prmBittiSonra;

  /// No description provided for @prmKullanim.
  ///
  /// In tr, this message translates to:
  /// **'Premium\'la kullandıkların: {liste}'**
  String prmKullanim(String liste);

  /// No description provided for @prmKullanimVarlik.
  ///
  /// In tr, this message translates to:
  /// **'{sayi, plural, other{{sayi} varlık}}'**
  String prmKullanimVarlik(int sayi);

  /// No description provided for @prmKullanimTakip.
  ///
  /// In tr, this message translates to:
  /// **'{sayi, plural, other{{sayi} takip}}'**
  String prmKullanimTakip(int sayi);

  /// No description provided for @prmKullanimFiyatAlarmi.
  ///
  /// In tr, this message translates to:
  /// **'{sayi, plural, other{{sayi} fiyat alarmı}}'**
  String prmKullanimFiyatAlarmi(int sayi);

  /// No description provided for @prmKullanimGostergeAlarmi.
  ///
  /// In tr, this message translates to:
  /// **'{sayi, plural, other{{sayi} gösterge alarmı}}'**
  String prmKullanimGostergeAlarmi(int sayi);

  /// No description provided for @prmKullanimCizgiAlarmi.
  ///
  /// In tr, this message translates to:
  /// **'{sayi, plural, other{{sayi} çizgi alarmı}}'**
  String prmKullanimCizgiAlarmi(int sayi);

  /// No description provided for @prmKullanimPortfoy.
  ///
  /// In tr, this message translates to:
  /// **'{sayi, plural, other{{sayi} portföy}}'**
  String prmKullanimPortfoy(int sayi);

  /// No description provided for @denemeHatirlatmaBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz deneme hatırlatması'**
  String get denemeHatirlatmaBaslik;

  /// No description provided for @denemeHatirlatmaGovde.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz denemen {tarih} tarihinde bitiyor; sonra {tutar}. Devam etmek istemezsen mağazanın abonelik sayfasından iptal edebilirsin.'**
  String denemeHatirlatmaGovde(String tarih, String tutar);

  /// No description provided for @denemeHatirlatmaGovdeTutarsiz.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz denemen {tarih} tarihinde bitiyor; sonra abonelik ücreti başlar. Devam etmek istemezsen mağazanın abonelik sayfasından iptal edebilirsin.'**
  String denemeHatirlatmaGovdeTutarsiz(String tarih);

  /// No description provided for @denemeHatirlatmaKullandiklarin.
  ///
  /// In tr, this message translates to:
  /// **'Denemede kullandıkların: {liste}.'**
  String denemeHatirlatmaKullandiklarin(String liste);

  /// No description provided for @prmYillikGecTasarruf.
  ///
  /// In tr, this message translates to:
  /// **'Yıllığa geçersen yılda {tutar} az ödersin'**
  String prmYillikGecTasarruf(String tutar);

  /// No description provided for @prmAbonelikAylik.
  ///
  /// In tr, this message translates to:
  /// **'Premium · aylık'**
  String get prmAbonelikAylik;

  /// No description provided for @prmAbonelikYillik.
  ///
  /// In tr, this message translates to:
  /// **'Premium · yıllık'**
  String get prmAbonelikYillik;

  /// No description provided for @prmAbonelikHediye.
  ///
  /// In tr, this message translates to:
  /// **'Premium · erken kullanıcı hediyesi'**
  String get prmAbonelikHediye;

  /// No description provided for @prmYenileme.
  ///
  /// In tr, this message translates to:
  /// **'Yenileme {tarih} · {magaza}'**
  String prmYenileme(String tarih, String magaza);

  /// No description provided for @prmDenemeIlkOdeme.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz deneme · ilk ödeme {tarih} · {magaza}'**
  String prmDenemeIlkOdeme(String tarih, String magaza);

  /// No description provided for @prmDenemeIlkOdemeTutar.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz deneme · ilk ödeme {tarih}, {tutar} · {magaza}'**
  String prmDenemeIlkOdemeTutar(String tarih, String tutar, String magaza);

  /// No description provided for @prmBitis.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} tarihinde biter'**
  String prmBitis(String tarih);

  /// No description provided for @prmYonet.
  ///
  /// In tr, this message translates to:
  /// **'Yönet'**
  String get prmYonet;

  /// No description provided for @aboneligiYonet.
  ///
  /// In tr, this message translates to:
  /// **'Aboneliği yönet'**
  String get aboneligiYonet;

  /// No description provided for @prmGeriYukle.
  ///
  /// In tr, this message translates to:
  /// **'Satın alımları geri yükle'**
  String get prmGeriYukle;

  /// No description provided for @prmIptalIpucu.
  ///
  /// In tr, this message translates to:
  /// **'İptal ve plan değişikliği mağazanın abonelik sayfasında yapılır.'**
  String get prmIptalIpucu;

  /// No description provided for @prmIptalIpucuYeniden.
  ///
  /// In tr, this message translates to:
  /// **'Aboneliği yeniden başlatmak için de mağazanın abonelik sayfasını kullan.'**
  String get prmIptalIpucuYeniden;

  /// No description provided for @prmYonetAcilamadiIos.
  ///
  /// In tr, this message translates to:
  /// **'Mağazanın abonelik sayfası açılamadı. Ayarlar › Apple Kimliği › Abonelikler\'den yönetebilirsin.'**
  String get prmYonetAcilamadiIos;

  /// No description provided for @prmYonetAcilamadiAndroid.
  ///
  /// In tr, this message translates to:
  /// **'Mağazanın abonelik sayfası açılamadı. Play Store › Ödemeler ve abonelikler\'den yönetebilirsin.'**
  String get prmYonetAcilamadiAndroid;

  /// No description provided for @anzNotUpper.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık not · yapay zekâ'**
  String get anzNotUpper;

  /// No description provided for @anzMeta.
  ///
  /// In tr, this message translates to:
  /// **'{sayi} madde · {aralik}'**
  String anzMeta(String sayi, String aralik);

  /// No description provided for @anzNotuOku.
  ///
  /// In tr, this message translates to:
  /// **'Notu oku'**
  String get anzNotuOku;

  /// No description provided for @anzDetayBaslik.
  ///
  /// In tr, this message translates to:
  /// **'{kod} · haftalık not'**
  String anzDetayBaslik(String kod);

  /// No description provided for @anzAylikDetayBaslik.
  ///
  /// In tr, this message translates to:
  /// **'{kod} · aylık not'**
  String anzAylikDetayBaslik(String kod);

  /// No description provided for @anzAltSatir.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ ile oluşturuldu · girdi {kaynak}, {tarih} · yatırım tavsiyesi değildir'**
  String anzAltSatir(String kaynak, String tarih);

  /// No description provided for @anzIseYaradi.
  ///
  /// In tr, this message translates to:
  /// **'İşine yaradı mı?'**
  String get anzIseYaradi;

  /// No description provided for @anzYanlisSayi.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış bir sayı gördüm'**
  String get anzYanlisSayi;

  /// No description provided for @anzYanlisIpucu.
  ///
  /// In tr, this message translates to:
  /// **'Hangi sayı yanlış? (isteğe bağlı)'**
  String get anzYanlisIpucu;

  /// No description provided for @anzGonder.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get anzGonder;

  /// No description provided for @anzTesekkur.
  ///
  /// In tr, this message translates to:
  /// **'Teşekkürler, not incelenecek.'**
  String get anzTesekkur;

  /// No description provided for @anzAylikUpper.
  ///
  /// In tr, this message translates to:
  /// **'Aylık rapor'**
  String get anzAylikUpper;

  /// No description provided for @anzAylikBaslik.
  ///
  /// In tr, this message translates to:
  /// **'{ay} raporu'**
  String anzAylikBaslik(String ay);

  /// No description provided for @anzAylikOzetVar.
  ///
  /// In tr, this message translates to:
  /// **'Notu çıkan {toplam} varlığından {sayi} tanesinde ay boyunca belirgin hareket oldu.'**
  String anzAylikOzetVar(String toplam, String sayi);

  /// No description provided for @anzAylikEksik.
  ///
  /// In tr, this message translates to:
  /// **'{kodlar} için bu ay yapay zekâ notu çıkmadı.'**
  String anzAylikEksik(String kodlar);

  /// No description provided for @anzAylikPdfPaylas.
  ///
  /// In tr, this message translates to:
  /// **'Raporu PDF olarak paylaş'**
  String get anzAylikPdfPaylas;

  /// No description provided for @anzAylikOzetYok.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay varlıklarında belirgin bir hareket olmadı.'**
  String get anzAylikOzetYok;

  /// No description provided for @anzAylikBos.
  ///
  /// In tr, this message translates to:
  /// **'Bu ayın raporu henüz hazır değil.'**
  String get anzAylikBos;

  /// No description provided for @raporKapsam.
  ///
  /// In tr, this message translates to:
  /// **'Kapsam: {aralik}'**
  String raporKapsam(String aralik);

  /// No description provided for @raporKapsamSuren.
  ///
  /// In tr, this message translates to:
  /// **'Kapsam: {aralik}, bugüne kadar'**
  String raporKapsamSuren(String aralik);

  /// No description provided for @raporFiyatTarihi.
  ///
  /// In tr, this message translates to:
  /// **'Fiyatlar {tarih} itibarıyla.'**
  String raporFiyatTarihi(String tarih);

  /// No description provided for @anzAylikVarliklarBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Ayın varlıkları'**
  String get anzAylikVarliklarBaslik;

  /// No description provided for @anzAylikVarliklarDipnot.
  ///
  /// In tr, this message translates to:
  /// **'Ay başına göre değişim; ay içindeki alım ve satımın etkisi ayıklandı.'**
  String get anzAylikVarliklarDipnot;

  /// No description provided for @anzAylikOlculemeyen.
  ///
  /// In tr, this message translates to:
  /// **'{adlar} için fiyat serisi yok, değişimi yazılmadı.'**
  String anzAylikOlculemeyen(String adlar);

  /// No description provided for @anzAylikSemVarlik.
  ///
  /// In tr, this message translates to:
  /// **'{ad}: ayın değişimi {yuzde}, piyasa etkisi {tutar}'**
  String anzAylikSemVarlik(String ad, String yuzde, String tutar);

  /// No description provided for @anzAylikAkisBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Para girişi ve çıkışı'**
  String get anzAylikAkisBaslik;

  /// No description provided for @anzAylikAkisAlim.
  ///
  /// In tr, this message translates to:
  /// **'Alımlar'**
  String get anzAylikAkisAlim;

  /// No description provided for @anzAylikAkisSatis.
  ///
  /// In tr, this message translates to:
  /// **'Satışlar'**
  String get anzAylikAkisSatis;

  /// No description provided for @anzAylikAkisTemettu.
  ///
  /// In tr, this message translates to:
  /// **'Temettü'**
  String get anzAylikAkisTemettu;

  /// No description provided for @anzAylikAkisNet.
  ///
  /// In tr, this message translates to:
  /// **'Net katkın'**
  String get anzAylikAkisNet;

  /// No description provided for @anzAylikAkisAdet.
  ///
  /// In tr, this message translates to:
  /// **'{sayi} işlem'**
  String anzAylikAkisAdet(int sayi);

  /// No description provided for @anzAylikAkisDipnot.
  ///
  /// In tr, this message translates to:
  /// **'Performans\'taki köprüyle aynı hesap: alımda ödediğin, satışta eline geçen tutar; temettü portföyden cebine çıkan para.'**
  String get anzAylikAkisDipnot;

  /// No description provided for @anzAylikGelismeBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Ay içindeki olaylar'**
  String get anzAylikGelismeBaslik;

  /// No description provided for @anzAylikGelismeFonGiris.
  ///
  /// In tr, this message translates to:
  /// **'Büyük para girişi {tutar}, fon büyüklüğünün {oran} kadarı'**
  String anzAylikGelismeFonGiris(String tutar, String oran);

  /// No description provided for @anzAylikGelismeFonCikis.
  ///
  /// In tr, this message translates to:
  /// **'Büyük para çıkışı {tutar}, fon büyüklüğünün {oran} kadarı'**
  String anzAylikGelismeFonCikis(String tutar, String oran);

  /// No description provided for @anzAylikGelismeHacim.
  ///
  /// In tr, this message translates to:
  /// **'Olağandışı hacim {tutar}, ortalamanın {kat} katı; fiyat {degisim}'**
  String anzAylikGelismeHacim(String tutar, String kat, String degisim);

  /// No description provided for @anzAylikGelismeTemettu.
  ///
  /// In tr, this message translates to:
  /// **'Temettü {tutar}'**
  String anzAylikGelismeTemettu(String tutar);

  /// No description provided for @anzAylikGelismeDipnot.
  ///
  /// In tr, this message translates to:
  /// **'Fon akışı TEFAS, hacim Yahoo Finance ve Binance verisinden; temettüler kendi kayıtlarından.'**
  String get anzAylikGelismeDipnot;

  /// No description provided for @anzAylikNotlarAralik.
  ///
  /// In tr, this message translates to:
  /// **'Notlar {aralik} verisinden yazıldı.'**
  String anzAylikNotlarAralik(String aralik);

  /// No description provided for @anzAylikHaberYok.
  ///
  /// In tr, this message translates to:
  /// **'Haberler ve KAP duyuruları bu raporda yok: sandık\'ın lisanslı bir haber kaynağı henüz yok, haber metni yazılmaz.'**
  String get anzAylikHaberYok;

  /// No description provided for @anzAylikHaberDipnot.
  ///
  /// In tr, this message translates to:
  /// **'Haberler kamuya açık kaynaklardan yapay zekâyla, kendi cümleleriyle ve rakamsız özetlendi; ayrıntı için kaynağa bak.'**
  String get anzAylikHaberDipnot;

  /// No description provided for @anzAylikHaberEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Haber · {tarih}'**
  String anzAylikHaberEtiket(String tarih);

  /// No description provided for @anzAylikHaberKaynak.
  ///
  /// In tr, this message translates to:
  /// **'Kaynak: {kaynak}'**
  String anzAylikHaberKaynak(String kaynak);

  /// No description provided for @anzAylikHaberSemKaynak.
  ///
  /// In tr, this message translates to:
  /// **'{kaynak} sayfasını tarayıcıda aç'**
  String anzAylikHaberSemKaynak(String kaynak);

  /// No description provided for @anzAylikHaberAcilamadi.
  ///
  /// In tr, this message translates to:
  /// **'Haber sayfası açılamadı. İnternet bağlantını kontrol et.'**
  String get anzAylikHaberAcilamadi;

  /// No description provided for @anzAylikOnemliBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Önemli gelişmeler'**
  String get anzAylikOnemliBaslik;

  /// No description provided for @anzAylikTumBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Varlıklarının ayı'**
  String get anzAylikTumBaslik;

  /// No description provided for @anzAylikNeOldu.
  ///
  /// In tr, this message translates to:
  /// **'Ayın değişimi {yuzde}, piyasa etkisi {tutar}'**
  String anzAylikNeOldu(String yuzde, String tutar);

  /// No description provided for @anzAylikNotVerisi.
  ///
  /// In tr, this message translates to:
  /// **'Not {aralik} verisinden'**
  String anzAylikNotVerisi(String aralik);

  /// No description provided for @anzAylikTumDipnot.
  ///
  /// In tr, this message translates to:
  /// **'Yüzde ay başına göre değişim, tutar piyasanın senin pozisyonuna etkisi. Alttaki cümle yapay zekâ notunun başlığı; dokunursan notun tamamı açılır.'**
  String get anzAylikTumDipnot;

  /// No description provided for @anzAylikKaynak.
  ///
  /// In tr, this message translates to:
  /// **'Kaynaklar: fon akışı TEFAS · hisse, altın, döviz ve emtia fiyatı Yahoo Finance · kripto Binance · eurobond Börse Frankfurt · tavsiye değildir'**
  String get anzAylikKaynak;

  /// No description provided for @hkyDevam.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get hkyDevam;

  /// No description provided for @hkyAtla.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get hkyAtla;

  /// No description provided for @hkyAylikAcilis.
  ///
  /// In tr, this message translates to:
  /// **'Ayın hikâyesi'**
  String get hkyAylikAcilis;

  /// No description provided for @hkyAylikAcilisAlt.
  ///
  /// In tr, this message translates to:
  /// **'Varlıklarının bu ayı, kart kart.'**
  String get hkyAylikAcilisAlt;

  /// No description provided for @hkyAylikSayiUst.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay notu çıkan varlığın'**
  String get hkyAylikSayiUst;

  /// No description provided for @hkyAylikHareketli.
  ///
  /// In tr, this message translates to:
  /// **'{sayi} tanesinde belirgin hareket oldu.'**
  String hkyAylikHareketli(String sayi);

  /// No description provided for @hkyAylikSakin.
  ///
  /// In tr, this message translates to:
  /// **'Hiçbirinde belirgin hareket yok; sakin bir ay.'**
  String get hkyAylikSakin;

  /// No description provided for @hkyAylikOneCikan.
  ///
  /// In tr, this message translates to:
  /// **'Ayın öne çıkanı'**
  String get hkyAylikOneCikan;

  /// No description provided for @hkyAylikRaporuAc.
  ///
  /// In tr, this message translates to:
  /// **'Raporu aç'**
  String get hkyAylikRaporuAc;

  /// No description provided for @hkyAylikTekrar.
  ///
  /// In tr, this message translates to:
  /// **'Hikâye olarak izle'**
  String get hkyAylikTekrar;

  /// No description provided for @anzOkunamadi.
  ///
  /// In tr, this message translates to:
  /// **'Not şu an açılamadı.'**
  String get anzOkunamadi;

  /// No description provided for @sgnPremiumAktif.
  ///
  /// In tr, this message translates to:
  /// **'Premium sinyaller açık'**
  String get sgnPremiumAktif;

  /// No description provided for @sgnPremiumAktifGovde.
  ///
  /// In tr, this message translates to:
  /// **'Sekiz göstergenin tamamı, periyot ayarları ve bildirimler açık.'**
  String get sgnPremiumAktifGovde;

  /// No description provided for @cmpSinirPremium.
  ///
  /// In tr, this message translates to:
  /// **'Premium ile 5 seriye kadar'**
  String get cmpSinirPremium;

  /// No description provided for @cmpSinirDolu.
  ///
  /// In tr, this message translates to:
  /// **'En fazla 5 varlık'**
  String get cmpSinirDolu;

  /// No description provided for @cmpKilitliOnizleme.
  ///
  /// In tr, this message translates to:
  /// **'{ad} bu dönemde {yuzde}. Çizgisini ve sıralamayı Premium\'da görürsün.'**
  String cmpKilitliOnizleme(String ad, String yuzde);

  /// No description provided for @cmpSiraLider.
  ///
  /// In tr, this message translates to:
  /// **'Önde {ad}: {yuzde}.'**
  String cmpSiraLider(String ad, String yuzde);

  /// No description provided for @cmpSiraLiderPortfoy.
  ///
  /// In tr, this message translates to:
  /// **'Önde portföyün: {yuzde}.'**
  String cmpSiraLiderPortfoy(String yuzde);

  /// No description provided for @cmpSiraListe.
  ///
  /// In tr, this message translates to:
  /// **'Sıra: {liste}.'**
  String cmpSiraListe(String liste);

  /// No description provided for @cmpSiraPortfoy.
  ///
  /// In tr, this message translates to:
  /// **'Portföyün {sira}. sırada'**
  String cmpSiraPortfoy(int sira);

  /// No description provided for @cmpSiraOnde.
  ///
  /// In tr, this message translates to:
  /// **'{ad} karşısında {puan} puan önde'**
  String cmpSiraOnde(String ad, String puan);

  /// No description provided for @cmpSiraGeride.
  ///
  /// In tr, this message translates to:
  /// **'{ad} karşısında {puan} puan geride'**
  String cmpSiraGeride(String ad, String puan);

  /// No description provided for @cmpSiraBasabas.
  ///
  /// In tr, this message translates to:
  /// **'{ad} ile başa baş'**
  String cmpSiraBasabas(String ad);

  /// No description provided for @cmpSiraTufeUstunde.
  ///
  /// In tr, this message translates to:
  /// **'Portföyün TÜFE\'nin üstünde.'**
  String get cmpSiraTufeUstunde;

  /// No description provided for @cmpSiraTufeAltinda.
  ///
  /// In tr, this message translates to:
  /// **'Portföyün TÜFE\'nin altında.'**
  String get cmpSiraTufeAltinda;

  /// No description provided for @cmpCipKilitliSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{ad} kıyasa ekle, Premium'**
  String cmpCipKilitliSemantics(String ad);

  /// No description provided for @pwFiyatAylik.
  ///
  /// In tr, this message translates to:
  /// **'{fiyat}/ay'**
  String pwFiyatAylik(String fiyat);

  /// No description provided for @pwFiyatYillik.
  ///
  /// In tr, this message translates to:
  /// **'{fiyat}/yıl'**
  String pwFiyatYillik(String fiyat);

  /// No description provided for @pwDenemeDugme.
  ///
  /// In tr, this message translates to:
  /// **'{gun} gün ücretsiz dene'**
  String pwDenemeDugme(int gun);

  /// No description provided for @pwKosulAndroid.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme Google Play hesabından alınır. Abonelik, dönem bitmeden iptal edilmezse aynı süre ve fiyatla otomatik yenilenir. Google Play › Ödemeler ve abonelikler › Abonelikler\'den yönetebilir ya da iptal edebilirsin.'**
  String get pwKosulAndroid;

  /// No description provided for @pwDenemeKosul.
  ///
  /// In tr, this message translates to:
  /// **'{gun} günlük ücretsiz deneme bitmeden iptal etmezsen deneme sonunda ücret alınır.'**
  String pwDenemeKosul(int gun);

  /// No description provided for @pwKullanilamaz.
  ///
  /// In tr, this message translates to:
  /// **'Satın alma şu an kullanılamıyor. Biraz sonra yeniden dene.'**
  String get pwKullanilamaz;

  /// No description provided for @pwBeklemede.
  ///
  /// In tr, this message translates to:
  /// **'Ödemen onay bekliyor. Onaylanınca Premium kendiliğinden açılır.'**
  String get pwBeklemede;

  /// No description provided for @pwHata.
  ///
  /// In tr, this message translates to:
  /// **'Satın alma tamamlanamadı. Ücret alınmadıysa yeniden deneyebilirsin.'**
  String get pwHata;

  /// No description provided for @pwGeriYuklendi.
  ///
  /// In tr, this message translates to:
  /// **'Aboneliğin geri yüklendi.'**
  String get pwGeriYuklendi;

  /// No description provided for @pwGeriYukBulunamadi.
  ///
  /// In tr, this message translates to:
  /// **'Bu hesapta etkin bir abonelik bulunamadı. Aynı mağaza hesabıyla giriş yaptığından emin ol.'**
  String get pwGeriYukBulunamadi;

  /// No description provided for @pwGeriYukHata.
  ///
  /// In tr, this message translates to:
  /// **'Geri yükleme şu an yapılamadı. Biraz sonra yeniden dene.'**
  String get pwGeriYukHata;

  /// No description provided for @assetTypeEurobond.
  ///
  /// In tr, this message translates to:
  /// **'Eurobond'**
  String get assetTypeEurobond;

  /// No description provided for @tickerHintEurobond.
  ///
  /// In tr, this message translates to:
  /// **'Listeden seç ya da ISIN yaz, örn. US900123DF45'**
  String get tickerHintEurobond;

  /// No description provided for @stockMarketBist.
  ///
  /// In tr, this message translates to:
  /// **'BIST'**
  String get stockMarketBist;

  /// No description provided for @stockMarketUs.
  ///
  /// In tr, this message translates to:
  /// **'ABD'**
  String get stockMarketUs;

  /// No description provided for @portfolioGroupBistStock.
  ///
  /// In tr, this message translates to:
  /// **'BIST hisse'**
  String get portfolioGroupBistStock;

  /// No description provided for @portfolioGroupUsStock.
  ///
  /// In tr, this message translates to:
  /// **'ABD hisse'**
  String get portfolioGroupUsStock;

  /// No description provided for @stockMarketSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Hisse pazarı: {market}'**
  String stockMarketSemantics(String market);

  /// No description provided for @usStocks.
  ///
  /// In tr, this message translates to:
  /// **'ABD hisseleri'**
  String get usStocks;

  /// No description provided for @pickUsStock.
  ///
  /// In tr, this message translates to:
  /// **'ABD hissesi seç'**
  String get pickUsStock;

  /// No description provided for @pickUsStockTap.
  ///
  /// In tr, this message translates to:
  /// **'ABD hissesi seçmek için dokun...'**
  String get pickUsStockTap;

  /// No description provided for @usSymbolHint.
  ///
  /// In tr, this message translates to:
  /// **'Sembol yaz (örn: AAPL, BRK-B)'**
  String get usSymbolHint;

  /// No description provided for @selectedUsStockSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Seçili ABD hissesi: {name}. Değiştirmek için çift dokun.'**
  String selectedUsStockSemantics(String name);

  /// No description provided for @usStockCurrencyLocked.
  ///
  /// In tr, this message translates to:
  /// **'ABD hissesi dolarla kaydedilir'**
  String get usStockCurrencyLocked;

  /// No description provided for @costsUpper.
  ///
  /// In tr, this message translates to:
  /// **'Masraflar'**
  String get costsUpper;

  /// No description provided for @costsPaid.
  ///
  /// In tr, this message translates to:
  /// **'Ödenen'**
  String get costsPaid;

  /// No description provided for @costsEstimatedOnSale.
  ///
  /// In tr, this message translates to:
  /// **'Satarken tahmini'**
  String get costsEstimatedOnSale;

  /// No description provided for @costTagPaid.
  ///
  /// In tr, this message translates to:
  /// **'Ödendi'**
  String get costTagPaid;

  /// No description provided for @costTagEstimated.
  ///
  /// In tr, this message translates to:
  /// **'Tahmini'**
  String get costTagEstimated;

  /// No description provided for @costTagInfo.
  ///
  /// In tr, this message translates to:
  /// **'Bilgi'**
  String get costTagInfo;

  /// No description provided for @costsShowAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü gör ({count})'**
  String costsShowAll(int count);

  /// No description provided for @costsShowLess.
  ///
  /// In tr, this message translates to:
  /// **'Daha az göster'**
  String get costsShowLess;

  /// No description provided for @identityEurobond.
  ///
  /// In tr, this message translates to:
  /// **'Tahvil'**
  String get identityEurobond;

  /// No description provided for @pickEurobondTap.
  ///
  /// In tr, this message translates to:
  /// **'Tahvil seçmek için dokun'**
  String get pickEurobondTap;

  /// No description provided for @pickEurobondPrompt.
  ///
  /// In tr, this message translates to:
  /// **'Bir eurobond seç'**
  String get pickEurobondPrompt;

  /// No description provided for @eurobondSelectedSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Seçili tahvil: {name}. Değiştirmek için çift dokun.'**
  String eurobondSelectedSemantics(String name);

  /// No description provided for @eurobondPickerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eurobondlar'**
  String get eurobondPickerTitle;

  /// No description provided for @eurobondLoading.
  ///
  /// In tr, this message translates to:
  /// **'Tahvil listesi yükleniyor'**
  String get eurobondLoading;

  /// No description provided for @eurobondLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Tahvil listesi yüklenemedi'**
  String get eurobondLoadFailed;

  /// No description provided for @eurobondSourceNote.
  ///
  /// In tr, this message translates to:
  /// **'Şimdilik yalnız USD tahviller. Fiyat temiz fiyattır, nominalin yüzdesi. Yatırım tavsiyesi değildir.'**
  String get eurobondSourceNote;

  /// No description provided for @eurobondMaturityShort.
  ///
  /// In tr, this message translates to:
  /// **'Vade {date}'**
  String eurobondMaturityShort(String date);

  /// No description provided for @eurobondYieldShort.
  ///
  /// In tr, this message translates to:
  /// **'Getiri {pct}'**
  String eurobondYieldShort(String pct);

  /// No description provided for @bozdurAlSatiri.
  ///
  /// In tr, this message translates to:
  /// **'Bozdurursan {alis} · Alırsan {satis} · fark {fark}'**
  String bozdurAlSatiri(String alis, String satis, String fark);

  /// No description provided for @bozdurAlSatiriSemantik.
  ///
  /// In tr, this message translates to:
  /// **'Bozdurursan eline {alis} geçer, alırsan {satis} ödersin. Aradaki fark {fark}.'**
  String bozdurAlSatiriSemantik(String alis, String satis, String fark);

  /// No description provided for @eurobondIsinInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Bu ISIN geçersiz: kontrol hanesi tutmuyor. Bir haneyi yanlış yazmış olabilirsin.'**
  String get eurobondIsinInvalid;

  /// No description provided for @eurobondIsinNotListed.
  ///
  /// In tr, this message translates to:
  /// **'Bu ISIN listede yok. Şimdilik yalnız listedeki USD tahvilleri ekleyebilirsin.'**
  String get eurobondIsinNotListed;

  /// No description provided for @eurobondCleanPrice.
  ///
  /// In tr, this message translates to:
  /// **'Temiz fiyat (%)'**
  String get eurobondCleanPrice;

  /// No description provided for @eurobondCleanPriceRequired.
  ///
  /// In tr, this message translates to:
  /// **'Temiz fiyatı yaz'**
  String get eurobondCleanPriceRequired;

  /// No description provided for @eurobondCurrencyLocked.
  ///
  /// In tr, this message translates to:
  /// **'Tahvilin para birimi'**
  String get eurobondCurrencyLocked;

  /// No description provided for @eurobondAccruedLine.
  ///
  /// In tr, this message translates to:
  /// **'İşlemiş faiz: {accrued} · Ödenen: {paid}'**
  String eurobondAccruedLine(String accrued, String paid);

  /// No description provided for @eurobondAccruedOnly.
  ///
  /// In tr, this message translates to:
  /// **'İşlemiş faiz: {accrued}'**
  String eurobondAccruedOnly(String accrued);

  /// No description provided for @eurobondTotalBreakdown.
  ///
  /// In tr, this message translates to:
  /// **'{nominal} nominal × kirli {dirty}'**
  String eurobondTotalBreakdown(String nominal, String dirty);

  /// No description provided for @bondInfoUpper.
  ///
  /// In tr, this message translates to:
  /// **'Tahvil bilgileri'**
  String get bondInfoUpper;

  /// No description provided for @bondCleanPrice.
  ///
  /// In tr, this message translates to:
  /// **'Temiz fiyat'**
  String get bondCleanPrice;

  /// No description provided for @bondAccrued.
  ///
  /// In tr, this message translates to:
  /// **'İşlemiş faiz'**
  String get bondAccrued;

  /// No description provided for @bondDirtyPrice.
  ///
  /// In tr, this message translates to:
  /// **'Kirli fiyat'**
  String get bondDirtyPrice;

  /// No description provided for @bondPerNominalNote.
  ///
  /// In tr, this message translates to:
  /// **'Fiyatlar 100 nominal başına.'**
  String get bondPerNominalNote;

  /// No description provided for @bondYtm.
  ///
  /// In tr, this message translates to:
  /// **'Vadeye getiri'**
  String get bondYtm;

  /// No description provided for @bondCoupon.
  ///
  /// In tr, this message translates to:
  /// **'Kupon'**
  String get bondCoupon;

  /// No description provided for @bondCouponValue.
  ///
  /// In tr, this message translates to:
  /// **'{rate} · yılda {count} kez'**
  String bondCouponValue(String rate, String count);

  /// No description provided for @bondNextCoupon.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki kupon'**
  String get bondNextCoupon;

  /// No description provided for @bondNextCouponValue.
  ///
  /// In tr, this message translates to:
  /// **'{date} · {amount}'**
  String bondNextCouponValue(String date, String amount);

  /// No description provided for @bondWithholding.
  ///
  /// In tr, this message translates to:
  /// **'Stopaj {rate}'**
  String bondWithholding(String rate);

  /// No description provided for @bondMaturity.
  ///
  /// In tr, this message translates to:
  /// **'Vade'**
  String get bondMaturity;

  /// No description provided for @bondMaturityValue.
  ///
  /// In tr, this message translates to:
  /// **'{date} · {days} gün kaldı'**
  String bondMaturityValue(String date, String days);

  /// No description provided for @bondIssuer.
  ///
  /// In tr, this message translates to:
  /// **'İhraççı'**
  String get bondIssuer;

  /// No description provided for @bondIssuerTreasury.
  ///
  /// In tr, this message translates to:
  /// **'Hazine'**
  String get bondIssuerTreasury;

  /// No description provided for @bondIssuerCorporate.
  ///
  /// In tr, this message translates to:
  /// **'Özel sektör'**
  String get bondIssuerCorporate;

  /// No description provided for @bondBankSellUpper.
  ///
  /// In tr, this message translates to:
  /// **'Bankaya satarsan'**
  String get bondBankSellUpper;

  /// No description provided for @bondBankZiraat.
  ///
  /// In tr, this message translates to:
  /// **'Ziraat Bankası'**
  String get bondBankZiraat;

  /// No description provided for @bondBankUpdated.
  ///
  /// In tr, this message translates to:
  /// **'{bank} · {time}'**
  String bondBankUpdated(String bank, String time);

  /// No description provided for @bondBankBid.
  ///
  /// In tr, this message translates to:
  /// **'Banka alış'**
  String get bondBankBid;

  /// No description provided for @bondBankAsk.
  ///
  /// In tr, this message translates to:
  /// **'Banka satış'**
  String get bondBankAsk;

  /// No description provided for @bondBankSpread.
  ///
  /// In tr, this message translates to:
  /// **'Makas'**
  String get bondBankSpread;

  /// No description provided for @bondBankProceeds.
  ///
  /// In tr, this message translates to:
  /// **'Bugün satarsan eline geçen'**
  String get bondBankProceeds;

  /// No description provided for @bondBankNote.
  ///
  /// In tr, this message translates to:
  /// **'Banka fiyatları kirli fiyattır (işlemiş faiz dahil).'**
  String get bondBankNote;

  /// No description provided for @typePickerSearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Ara: {examples}…'**
  String typePickerSearchHint(String examples);

  /// No description provided for @typePickerGroupMarkets.
  ///
  /// In tr, this message translates to:
  /// **'Borsa ve fon'**
  String get typePickerGroupMarkets;

  /// No description provided for @typePickerGroupFxPrecious.
  ///
  /// In tr, this message translates to:
  /// **'Döviz ve değerli'**
  String get typePickerGroupFxPrecious;

  /// No description provided for @typePickerGroupSavings.
  ///
  /// In tr, this message translates to:
  /// **'Birikim'**
  String get typePickerGroupSavings;

  /// No description provided for @typePickerUsStock.
  ///
  /// In tr, this message translates to:
  /// **'ABD hisse'**
  String get typePickerUsStock;

  /// No description provided for @typePickerChange.
  ///
  /// In tr, this message translates to:
  /// **'Değiştir'**
  String get typePickerChange;

  /// No description provided for @typePickerChangeSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Varlık türünü değiştir'**
  String get typePickerChangeSemantics;

  /// No description provided for @typePickerHintBistOpen.
  ///
  /// In tr, this message translates to:
  /// **'BIST açık'**
  String get typePickerHintBistOpen;

  /// No description provided for @typePickerHintBistClosed.
  ///
  /// In tr, this message translates to:
  /// **'BIST kapalı'**
  String get typePickerHintBistClosed;

  /// No description provided for @typePickerHint247.
  ///
  /// In tr, this message translates to:
  /// **'7/24'**
  String get typePickerHint247;

  /// No description provided for @s7VarliklarimUpper.
  ///
  /// In tr, this message translates to:
  /// **'Varlıklarım'**
  String get s7VarliklarimUpper;

  /// No description provided for @s7PiyasaUpper.
  ///
  /// In tr, this message translates to:
  /// **'Piyasa'**
  String get s7PiyasaUpper;

  /// No description provided for @s7EylemlerUpper.
  ///
  /// In tr, this message translates to:
  /// **'Eylemler'**
  String get s7EylemlerUpper;

  /// No description provided for @s7EylemFiyatAlarmlari.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat alarmları'**
  String get s7EylemFiyatAlarmlari;

  /// No description provided for @s7EylemSinyalAyarlari.
  ///
  /// In tr, this message translates to:
  /// **'Sinyal ayarları'**
  String get s7EylemSinyalAyarlari;

  /// No description provided for @s7EylemEkstreAktar.
  ///
  /// In tr, this message translates to:
  /// **'Ekstreden ekle'**
  String get s7EylemEkstreAktar;

  /// No description provided for @s7EylemTopluEkle.
  ///
  /// In tr, this message translates to:
  /// **'Toplu ekle'**
  String get s7EylemTopluEkle;

  /// No description provided for @s7EylemTumHareketler.
  ///
  /// In tr, this message translates to:
  /// **'Tüm hareketler'**
  String get s7EylemTumHareketler;

  /// No description provided for @s7EylemKarsilastir.
  ///
  /// In tr, this message translates to:
  /// **'Karşılaştır'**
  String get s7EylemKarsilastir;

  /// No description provided for @s7EylemTakipListesi.
  ///
  /// In tr, this message translates to:
  /// **'Takibe al'**
  String get s7EylemTakipListesi;

  /// No description provided for @s7EylemBildirimler.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get s7EylemBildirimler;

  /// No description provided for @s7EylemAyarlar.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get s7EylemAyarlar;

  /// No description provided for @s4AnalysisUpper.
  ///
  /// In tr, this message translates to:
  /// **'Analiz'**
  String get s4AnalysisUpper;

  /// No description provided for @s4HistoryDocsUpper.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş ve belgeler'**
  String get s4HistoryDocsUpper;

  /// No description provided for @s4Details.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıntı'**
  String get s4Details;

  /// No description provided for @s4RowSignals.
  ///
  /// In tr, this message translates to:
  /// **'Teknik sinyaller'**
  String get s4RowSignals;

  /// No description provided for @s4RowFundReport.
  ///
  /// In tr, this message translates to:
  /// **'Fon karnesi'**
  String get s4RowFundReport;

  /// No description provided for @s4RowFlow.
  ///
  /// In tr, this message translates to:
  /// **'Para akışı'**
  String get s4RowFlow;

  /// No description provided for @s4RowVolume.
  ///
  /// In tr, this message translates to:
  /// **'Hacim radarı'**
  String get s4RowVolume;

  /// No description provided for @s4RowCrypto.
  ///
  /// In tr, this message translates to:
  /// **'Alıcı baskısı'**
  String get s4RowCrypto;

  /// No description provided for @s4RowNote.
  ///
  /// In tr, this message translates to:
  /// **'Analiz notu'**
  String get s4RowNote;

  /// No description provided for @s3DagilimBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Dağılım'**
  String get s3DagilimBaslik;

  /// No description provided for @s3HalkayiAc.
  ///
  /// In tr, this message translates to:
  /// **'Dağılımı büyük halkada aç'**
  String get s3HalkayiAc;

  /// No description provided for @s3DigerKatlanan.
  ///
  /// In tr, this message translates to:
  /// **'Diğer ({n})'**
  String s3DigerKatlanan(int n);

  /// No description provided for @s5OnAyarSoru.
  ///
  /// In tr, this message translates to:
  /// **'Ne sıklıkta haber verelim?'**
  String get s5OnAyarSoru;

  /// No description provided for @s5OnAyarAz.
  ///
  /// In tr, this message translates to:
  /// **'Az'**
  String get s5OnAyarAz;

  /// No description provided for @s5OnAyarDengeli.
  ///
  /// In tr, this message translates to:
  /// **'Dengeli'**
  String get s5OnAyarDengeli;

  /// No description provided for @s5OnAyarCok.
  ///
  /// In tr, this message translates to:
  /// **'Çok'**
  String get s5OnAyarCok;

  /// No description provided for @s5OnAyarOzel.
  ///
  /// In tr, this message translates to:
  /// **'Özel'**
  String get s5OnAyarOzel;

  /// No description provided for @s5OnAyarAzAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız güçlü sinyaller (%85 güven), günde 1 kez, RSI ve MACD ile.'**
  String get s5OnAyarAzAciklama;

  /// No description provided for @s5OnAyarDengeliAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Önerilen: %70 güven, günde 2 kez (11:00 ve 15:00), temel göstergelerin tümü.'**
  String get s5OnAyarDengeliAciklama;

  /// No description provided for @s5OnAyarCokAciklama.
  ///
  /// In tr, this message translates to:
  /// **'%50 güvenden itibaren, 2 saatte bir, temel göstergelerin tümü.'**
  String get s5OnAyarCokAciklama;

  /// No description provided for @s5OnAyarOzelAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Kategorilerde kendi ayarların var. Bir seçenek seçersen tüm kategorilere uygulanır.'**
  String get s5OnAyarOzelAciklama;

  /// No description provided for @bildirimOnAyarSoru.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler ne sıklıkta gelsin?'**
  String get bildirimOnAyarSoru;

  /// No description provided for @bildirimOnAyarAzAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız kurduğun fiyat alarmları ve günlük brifing. Sinyaller, dönem özeti ve ortak hareketi susar.'**
  String get bildirimOnAyarAzAciklama;

  /// No description provided for @bildirimOnAyarDengeliAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Önerilen: alarmların, günlük brifing, haftalık ve aylık özet, günde 2 kez güçlü sinyaller.'**
  String get bildirimOnAyarDengeliAciklama;

  /// No description provided for @bildirimOnAyarCokAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Hepsi açık; sinyaller 2 saatte bir, %50 güvenden itibaren.'**
  String get bildirimOnAyarCokAciklama;

  /// No description provided for @bildirimOnAyarPremiumlaAcilir.
  ///
  /// In tr, this message translates to:
  /// **'Premium\'la açılır.'**
  String get bildirimOnAyarPremiumlaAcilir;

  /// No description provided for @bildirimOnAyarPremiumlaAc.
  ///
  /// In tr, this message translates to:
  /// **'Premium\'la aç'**
  String get bildirimOnAyarPremiumlaAc;

  /// No description provided for @bildirimOnAyarOzelAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimleri tek tek ayarlamışsın. Bir seçenek seçersen hepsine uygulanır.'**
  String get bildirimOnAyarOzelAciklama;

  /// No description provided for @bildirimAyrintiliUpper.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıntılı'**
  String get bildirimAyrintiliUpper;

  /// No description provided for @bildirimAyrintiliSemantik.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimleri tek tek ayarla'**
  String get bildirimAyrintiliSemantik;

  /// No description provided for @s5KategoriyeGoreOzellestir.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriye göre özelleştir'**
  String get s5KategoriyeGoreOzellestir;

  /// No description provided for @s2Filtre.
  ///
  /// In tr, this message translates to:
  /// **'Filtre'**
  String get s2Filtre;

  /// No description provided for @s2FiltreSayili.
  ///
  /// In tr, this message translates to:
  /// **'Filtre · {n}'**
  String s2FiltreSayili(int n);

  /// No description provided for @s2FiltreEtkin.
  ///
  /// In tr, this message translates to:
  /// **'Filtre, {n} etkin'**
  String s2FiltreEtkin(int n);

  /// No description provided for @s2FiltreKisi.
  ///
  /// In tr, this message translates to:
  /// **'Kişi'**
  String get s2FiltreKisi;

  /// No description provided for @s2FiltreKategori.
  ///
  /// In tr, this message translates to:
  /// **'Kategori'**
  String get s2FiltreKategori;

  /// No description provided for @s2FiltreSifirla.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırla'**
  String get s2FiltreSifirla;

  /// No description provided for @s2FiltreUygula.
  ///
  /// In tr, this message translates to:
  /// **'Uygula'**
  String get s2FiltreUygula;

  /// No description provided for @s2FiltreYok.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get s2FiltreYok;

  /// No description provided for @s2AkisYok.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönemde alım ya da satış yok.'**
  String get s2AkisYok;

  /// No description provided for @s2BakiyeArttiAlim.
  ///
  /// In tr, this message translates to:
  /// **'Bakiye {tutar} arttı; bunun {alim} kadarı yeni alım.'**
  String s2BakiyeArttiAlim(String tutar, String alim);

  /// No description provided for @s2BakiyeAzaldiAlim.
  ///
  /// In tr, this message translates to:
  /// **'Bakiye {tutar} azaldı; dönemde {alim} yeni alım yaptın.'**
  String s2BakiyeAzaldiAlim(String tutar, String alim);

  /// No description provided for @s2BakiyeArttiSatis.
  ///
  /// In tr, this message translates to:
  /// **'Bakiye {tutar} arttı; dönemde {satis} satış yaptın.'**
  String s2BakiyeArttiSatis(String tutar, String satis);

  /// No description provided for @s2BakiyeAzaldiSatis.
  ///
  /// In tr, this message translates to:
  /// **'Bakiye {tutar} azaldı; bunun {satis} kadarı satış.'**
  String s2BakiyeAzaldiSatis(String tutar, String satis);

  /// No description provided for @s6Raporlar.
  ///
  /// In tr, this message translates to:
  /// **'Raporlar'**
  String get s6Raporlar;

  /// No description provided for @s6HaftaOzetiAlt.
  ///
  /// In tr, this message translates to:
  /// **'Fonlarında ve hisselerinde bu hafta olanlar'**
  String get s6HaftaOzetiAlt;

  /// No description provided for @s6AylikRapor.
  ///
  /// In tr, this message translates to:
  /// **'Aylık rapor'**
  String get s6AylikRapor;

  /// No description provided for @s6YilOzeti.
  ///
  /// In tr, this message translates to:
  /// **'Yıl özeti'**
  String get s6YilOzeti;

  /// No description provided for @s6Siralama.
  ///
  /// In tr, this message translates to:
  /// **'Sıralama'**
  String get s6Siralama;

  /// No description provided for @s6SiralamaAlt.
  ///
  /// In tr, this message translates to:
  /// **'Zirvedeki portföyler ve ortaklarınla yarış'**
  String get s6SiralamaAlt;

  /// No description provided for @pwdSlogan.
  ///
  /// In tr, this message translates to:
  /// **'Sandığının içini aç.'**
  String get pwdSlogan;

  /// No description provided for @pwdOnceki.
  ///
  /// In tr, this message translates to:
  /// **'Önceki özellik'**
  String get pwdOnceki;

  /// No description provided for @pwdSonraki.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki özellik'**
  String get pwdSonraki;

  /// No description provided for @pwdIpucu.
  ///
  /// In tr, this message translates to:
  /// **'Sağa ya da sola kaydırarak diğer Premium özelliklerine geç'**
  String get pwdIpucu;

  /// No description provided for @pwdUcretsiz.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz: {deger}'**
  String pwdUcretsiz(String deger);

  /// No description provided for @pwdPremium.
  ///
  /// In tr, this message translates to:
  /// **'Premium: {deger}'**
  String pwdPremium(String deger);

  /// No description provided for @pwdVarlikEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Varlık sınırı'**
  String get pwdVarlikEtiket;

  /// No description provided for @pwdTakipEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Takip sınırı'**
  String get pwdTakipEtiket;

  /// No description provided for @pwdTakipBaslik.
  ///
  /// In tr, this message translates to:
  /// **'{sayi} takip ücretsiz. Gerisi Premium\'da.'**
  String pwdTakipBaslik(int sayi);

  /// No description provided for @pwdAlarmEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Alarm sınırı'**
  String get pwdAlarmEtiket;

  /// No description provided for @pwdAlarmBaslik.
  ///
  /// In tr, this message translates to:
  /// **'{sayi} etkin alarm ücretsiz. Gerisi Premium\'da.'**
  String pwdAlarmBaslik(int sayi);

  /// No description provided for @pwdAlarmUcretsiz.
  ///
  /// In tr, this message translates to:
  /// **'{sayi} etkin alarm'**
  String pwdAlarmUcretsiz(int sayi);

  /// No description provided for @pwdVarlikBaslik.
  ///
  /// In tr, this message translates to:
  /// **'{sayi} varlık ücretsiz. Gerisi Premium\'da.'**
  String pwdVarlikBaslik(int sayi);

  /// No description provided for @pwdVarlikCubuk.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz sınır'**
  String get pwdVarlikCubuk;

  /// No description provided for @pwdVarlikUcretsiz.
  ///
  /// In tr, this message translates to:
  /// **'{varlik} varlık, {takip} takip'**
  String pwdVarlikUcretsiz(int varlik, int takip);

  /// No description provided for @pwdSinyalEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Sinyal'**
  String get pwdSinyalEtiket;

  /// No description provided for @pwdSinyalBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Sekiz gösterge, kendi periyotların ve portföyündeki her varlıkta bildirim.'**
  String get pwdSinyalBaslik;

  /// No description provided for @pwdSinyalPremium.
  ///
  /// In tr, this message translates to:
  /// **'8 gösterge, saatlik bildirim'**
  String get pwdSinyalPremium;

  /// No description provided for @pwdKarsEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Karşılaştır'**
  String get pwdKarsEtiket;

  /// No description provided for @pwdKarsRozet.
  ///
  /// In tr, this message translates to:
  /// **'{ucretsiz} → {premium} seri'**
  String pwdKarsRozet(int ucretsiz, int premium);

  /// No description provided for @pwdKarsBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Portföyünü altın, dolar ve endeksle aynı grafikte gör.'**
  String get pwdKarsBaslik;

  /// No description provided for @pwdSeri.
  ///
  /// In tr, this message translates to:
  /// **'{sayi} seri'**
  String pwdSeri(int sayi);

  /// No description provided for @pwdOrtakEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Ortak'**
  String get pwdOrtakEtiket;

  /// No description provided for @pwdOrtakBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Eşinle, ailenle, ortağınla; birden fazla ortak.'**
  String get pwdOrtakBaslik;

  /// No description provided for @pwdOrtakSayi.
  ///
  /// In tr, this message translates to:
  /// **'{sayi} ortak'**
  String pwdOrtakSayi(int sayi);

  /// No description provided for @pwdAkisEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Para akışı'**
  String get pwdAkisEtiket;

  /// No description provided for @pwdAkisBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Fonuna para giriyor mu, 8 haftada gör.'**
  String get pwdAkisBaslik;

  /// No description provided for @pwdHacimEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Hacim radarı'**
  String get pwdHacimEtiket;

  /// No description provided for @pwdHacimBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü hacim olağandışı mı, 20 günle kıyasla.'**
  String get pwdHacimBaslik;

  /// No description provided for @pwdNotEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık not'**
  String get pwdNotEtiket;

  /// No description provided for @pwdNotBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık notun devamı Premium\'da.'**
  String get pwdNotBaslik;

  /// No description provided for @pwdNotIlk.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta portföyündeki fonlara para girişi sürdü.'**
  String get pwdNotIlk;

  /// No description provided for @pwdNotDevam.
  ///
  /// In tr, this message translates to:
  /// **' Hangisinin öne çıktığı ve bunun ne anlattığı notun devamında okunur hâle gelir…'**
  String get pwdNotDevam;

  /// No description provided for @pwdEkstreEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Ekstre'**
  String get pwdEkstreEtiket;

  /// No description provided for @pwdEkstreBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Ekstreni yükle, satırları yapay zekâ eşlesin.'**
  String get pwdEkstreBaslik;

  /// No description provided for @pwdEkstrePremium.
  ///
  /// In tr, this message translates to:
  /// **'yapay zekâyla eşleme'**
  String get pwdEkstrePremium;

  /// No description provided for @pwdEkstreGorselBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Portföy ekranının görüntüsünden maliyetleri topluca doldur.'**
  String get pwdEkstreGorselBaslik;

  /// No description provided for @pwdEkstreGorselPremium.
  ///
  /// In tr, this message translates to:
  /// **'ekran görüntüsünden toplu maliyet'**
  String get pwdEkstreGorselPremium;

  /// No description provided for @pwdYillikAlt.
  ///
  /// In tr, this message translates to:
  /// **'Yılda bir kez ödenir · ayda {aylik}'**
  String pwdYillikAlt(String aylik);

  /// No description provided for @pwdYillikAltSade.
  ///
  /// In tr, this message translates to:
  /// **'Yılda bir kez ödenir'**
  String get pwdYillikAltSade;

  /// No description provided for @pwdYillikDenemeAlt.
  ///
  /// In tr, this message translates to:
  /// **'{gun} gün ücretsiz, sonra yılda bir kez {fiyat}'**
  String pwdYillikDenemeAlt(int gun, String fiyat);

  /// No description provided for @pwdAylikAlt.
  ///
  /// In tr, this message translates to:
  /// **'Her ay yenilenir, istediğin ay bırakırsın'**
  String get pwdAylikAlt;

  /// No description provided for @pwdAylikDenemeAlt.
  ///
  /// In tr, this message translates to:
  /// **'{gun} gün ücretsiz, sonra ayda {fiyat}'**
  String pwdAylikDenemeAlt(int gun, String fiyat);

  /// No description provided for @pwdBugun.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get pwdBugun;

  /// No description provided for @pwdHerSeyAcik.
  ///
  /// In tr, this message translates to:
  /// **'Her şey açık'**
  String get pwdHerSeyAcik;

  /// No description provided for @pwdGun.
  ///
  /// In tr, this message translates to:
  /// **'{gun}. gün'**
  String pwdGun(int gun);

  /// No description provided for @pwdHatirlatiriz.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatırız'**
  String get pwdHatirlatiriz;

  /// No description provided for @pwdIlkOdeme.
  ///
  /// In tr, this message translates to:
  /// **'İlk ödeme'**
  String get pwdIlkOdeme;

  /// No description provided for @pwdGuvenTakip.
  ///
  /// In tr, this message translates to:
  /// **'{sayi} varlığın her zaman ücretsiz takipte; verilerin hiç silinmez'**
  String pwdGuvenTakip(int sayi);

  /// No description provided for @pwdGuvenIptal.
  ///
  /// In tr, this message translates to:
  /// **'İstediğin an iptal, dönem sonuna kadar açık'**
  String get pwdGuvenIptal;

  /// No description provided for @pwdYillikAboneOl.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık abone ol'**
  String get pwdYillikAboneOl;

  /// No description provided for @pwdAylikAboneOl.
  ///
  /// In tr, this message translates to:
  /// **'Aylık abone ol'**
  String get pwdAylikAboneOl;

  /// No description provided for @pwdYillikaGec.
  ///
  /// In tr, this message translates to:
  /// **'Yıllıkta %{oran} daha az ödersin'**
  String pwdYillikaGec(String oran);

  /// No description provided for @depositBankPick.
  ///
  /// In tr, this message translates to:
  /// **'Bankanı seç'**
  String get depositBankPick;

  /// No description provided for @depositBankSearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Banka ara'**
  String get depositBankSearchHint;

  /// No description provided for @depositBankUseTyped.
  ///
  /// In tr, this message translates to:
  /// **'\"{ad}\" olarak kullan'**
  String depositBankUseTyped(String ad);

  /// No description provided for @depositBankSectionDeposit.
  ///
  /// In tr, this message translates to:
  /// **'Bankalar'**
  String get depositBankSectionDeposit;

  /// No description provided for @depositBankSectionParticipation.
  ///
  /// In tr, this message translates to:
  /// **'Katılım bankaları'**
  String get depositBankSectionParticipation;

  /// No description provided for @depositBankListUnavailable.
  ///
  /// In tr, this message translates to:
  /// **'Liste şu an yüklenemedi. Bankanın adını yazıp kullanabilirsin.'**
  String get depositBankListUnavailable;

  /// No description provided for @depositRateAnnualGross.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık brüt (%)'**
  String get depositRateAnnualGross;

  /// No description provided for @depositRateMonthlyGross.
  ///
  /// In tr, this message translates to:
  /// **'Aylık brüt (%)'**
  String get depositRateMonthlyGross;

  /// No description provided for @depositRateMarketAverage.
  ///
  /// In tr, this message translates to:
  /// **'Piyasa ortalaması (TCMB, {date} haftası), bankaya özel değil. Sana farklı bir oran verildiyse değiştir.'**
  String depositRateMarketAverage(String date);

  /// No description provided for @depositRateOwn.
  ///
  /// In tr, this message translates to:
  /// **'Bu oranı sen girdin; banka ya da vade değişince ortalama üstüne yazılmaz.'**
  String get depositRateOwn;

  /// No description provided for @depositRateParticipation.
  ///
  /// In tr, this message translates to:
  /// **'Katılım bankasında kâr payı önceden belli değil; bankanın bildirdiği oranı yaz.'**
  String get depositRateParticipation;

  /// No description provided for @depositNote.
  ///
  /// In tr, this message translates to:
  /// **'Not'**
  String get depositNote;

  /// No description provided for @depositNoteHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn. kampanya faizi, hedef, şube'**
  String get depositNoteHint;

  /// No description provided for @prmAylikKilitBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Aylık rapor'**
  String get prmAylikKilitBaslik;

  /// No description provided for @prmAylikKilitGovde.
  ///
  /// In tr, this message translates to:
  /// **'Tuttuğun her varlığın o ayki notu tek raporda: hangi varlıkta belirgin hareket oldu, ayın hikâyesi ve notların tamamı. Haftanın özeti ücretsiz kalır.'**
  String get prmAylikKilitGovde;

  /// No description provided for @prmAylikKilitSatir.
  ///
  /// In tr, this message translates to:
  /// **'Aylık rapor Premium\'da'**
  String get prmAylikKilitSatir;

  /// No description provided for @costsBreakdownLocked.
  ///
  /// In tr, this message translates to:
  /// **'{count} kalemlik döküm Premium\'da'**
  String costsBreakdownLocked(int count);

  /// No description provided for @yrBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık rapor'**
  String get yrBaslik;

  /// No description provided for @yrSatirAlt.
  ///
  /// In tr, this message translates to:
  /// **'Kâr, temettü, stopaj ve masraf; PDF ya da Excel'**
  String get yrSatirAlt;

  /// No description provided for @yrKilitBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık kâr, temettü ve masraf raporu'**
  String get yrKilitBaslik;

  /// No description provided for @yrKilitGovde.
  ///
  /// In tr, this message translates to:
  /// **'Seçtiğin yılın satışlarından gerçekleşen kâr/zarar, temettülerin net ve brüt tutarı, stopaj ve komisyonlar tek raporda. Mali müşavirine PDF ya da Excel olarak gönderebilirsin.'**
  String get yrKilitGovde;

  /// No description provided for @yrKilitSatir.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık rapor Premium\'da'**
  String get yrKilitSatir;

  /// Ücretsiz kullanıcıda yıllık rapor kilit satırı: kaydı olan en yeni yılın satış/temettü ADEDİ kullanıcının kendi defterinden; tutar yok.
  ///
  /// In tr, this message translates to:
  /// **'{yil} yılında {kayitlar} kayıtlı · raporun Premium\'da hazır'**
  String yrKilitSayim(String yil, String kayitlar);

  /// yrKilitSayim içindeki satış adedi parçası.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 satışın} other{{count} satışın}}'**
  String yrKilitSatisParca(int count);

  /// yrKilitSayim içindeki temettü adedi parçası.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 temettün} other{{count} temettün}}'**
  String yrKilitTemettuParca(int count);

  /// İki sayım parçasını bağlar (4 satışın ve 3 temettün).
  ///
  /// In tr, this message translates to:
  /// **'{a} ve {b}'**
  String yrKilitVe(String a, String b);

  /// No description provided for @yrBos.
  ///
  /// In tr, this message translates to:
  /// **'Raporlanacak kayıt yok'**
  String get yrBos;

  /// No description provided for @yrBosAlt.
  ///
  /// In tr, this message translates to:
  /// **'Satış, temettü ya da komisyonlu alım girdiğinde o yılın raporu burada çıkar.'**
  String get yrBosAlt;

  /// No description provided for @yrGerceklesen.
  ///
  /// In tr, this message translates to:
  /// **'Gerçekleşen kâr/zarar'**
  String get yrGerceklesen;

  /// No description provided for @yrYurtDisi.
  ///
  /// In tr, this message translates to:
  /// **'Yurt dışı (ABD) hisse kısmı'**
  String get yrYurtDisi;

  /// No description provided for @yrYurtDisiEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Yurt dışı'**
  String get yrYurtDisiEtiket;

  /// No description provided for @yrTemettuNet.
  ///
  /// In tr, this message translates to:
  /// **'Temettü (net)'**
  String get yrTemettuNet;

  /// No description provided for @yrStopaj.
  ///
  /// In tr, this message translates to:
  /// **'Temettü stopajı'**
  String get yrStopaj;

  /// No description provided for @yrStopajBilinmiyor.
  ///
  /// In tr, this message translates to:
  /// **'oran bilinmiyor'**
  String get yrStopajBilinmiyor;

  /// No description provided for @yrStopajSatir.
  ///
  /// In tr, this message translates to:
  /// **'stopaj {tutar}'**
  String yrStopajSatir(String tutar);

  /// No description provided for @yrMasraf.
  ///
  /// In tr, this message translates to:
  /// **'İşlem masrafları'**
  String get yrMasraf;

  /// No description provided for @yrMusavireGonder.
  ///
  /// In tr, this message translates to:
  /// **'Mali müşavirime gönder'**
  String get yrMusavireGonder;

  /// No description provided for @yrYurtDisiNot.
  ///
  /// In tr, this message translates to:
  /// **'Yurt dışı (ABD) hisse satışın var. Beyan gerekip gerekmediğini mali müşavirine sor; bu rapor vergi hesabı yapmaz.'**
  String get yrYurtDisiNot;

  /// No description provided for @yrYalnizPdf.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız PDF'**
  String get yrYalnizPdf;

  /// No description provided for @yrYalnizExcel.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız Excel'**
  String get yrYalnizExcel;

  /// No description provided for @yrSatislarUpper.
  ///
  /// In tr, this message translates to:
  /// **'Satışlar'**
  String get yrSatislarUpper;

  /// No description provided for @yrTemettulerUpper.
  ///
  /// In tr, this message translates to:
  /// **'Temettüler'**
  String get yrTemettulerUpper;

  /// No description provided for @yrFiyatsiz.
  ///
  /// In tr, this message translates to:
  /// **'Satış fiyatı kayıtlı olmayan {count} eski satış rapora alınmadı.'**
  String yrFiyatsiz(int count);

  /// No description provided for @yrDipnot.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlarından hazırlanır; vergi beyannamesi ya da vergi tavsiyesi değildir. Beyan için mali müşavirine danış. Ortağının işlemleri dahil değildir.'**
  String get yrDipnot;

  /// No description provided for @dsBicimBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Hangi biçimde?'**
  String get dsBicimBaslik;

  /// No description provided for @dsPdf.
  ///
  /// In tr, this message translates to:
  /// **'PDF'**
  String get dsPdf;

  /// No description provided for @dsPdfAlt.
  ///
  /// In tr, this message translates to:
  /// **'Okumak ve göndermek için'**
  String get dsPdfAlt;

  /// No description provided for @dsExcel.
  ///
  /// In tr, this message translates to:
  /// **'Excel'**
  String get dsExcel;

  /// No description provided for @dsExcelAlt.
  ///
  /// In tr, this message translates to:
  /// **'Tutarlar sayı olarak; toplanabilir, süzülebilir'**
  String get dsExcelAlt;

  /// No description provided for @dsPortfoyBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Portföyü dışa aktar'**
  String get dsPortfoyBaslik;

  /// No description provided for @dsPortfoyAlt.
  ///
  /// In tr, this message translates to:
  /// **'Varlıkların ve işlem geçmişin; PDF ya da Excel'**
  String get dsPortfoyAlt;

  /// Raporlar › Portföy dökümü kilitliyken alt metin; kullanıcının belgeye girecek kendi sayıları.
  ///
  /// In tr, this message translates to:
  /// **'{varlik} varlık, {islem} işlem; PDF ya da Excel'**
  String dsPortfoyAltKilitli(int varlik, int islem);

  /// No description provided for @ttBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Temettü tahmini'**
  String get ttBaslik;

  /// No description provided for @ttRaporAlt.
  ///
  /// In tr, this message translates to:
  /// **'Önümüzdeki 12 ayda beklenen temettü, ay ay'**
  String get ttRaporAlt;

  /// No description provided for @ttKilitGovde.
  ///
  /// In tr, this message translates to:
  /// **'BIST hisselerinin son 12 ayda dağıttığı temettü, bugünkü lotunla tekrarlansa önümüzdeki yıl ne kadar eder: ay ay çubuklar, varlık varlık liste, stopaj sonrası net.'**
  String get ttKilitGovde;

  /// No description provided for @ttKilitSatir.
  ///
  /// In tr, this message translates to:
  /// **'Temettü tahmini Premium\'da'**
  String get ttKilitSatir;

  /// No description provided for @ttBos.
  ///
  /// In tr, this message translates to:
  /// **'Tahmin edilecek temettü yok'**
  String get ttBos;

  /// No description provided for @ttBosAlt.
  ///
  /// In tr, this message translates to:
  /// **'Son 12 ayda temettü dağıtmış bir BIST hissen olduğunda tahmin burada çıkar.'**
  String get ttBosAlt;

  /// No description provided for @ttToplamEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Önümüzdeki 12 ay, tahmini'**
  String get ttToplamEtiket;

  /// No description provided for @ttBrutNot.
  ///
  /// In tr, this message translates to:
  /// **'Brüt; stopaj oranı bilinmediği için net hesaplanmadı.'**
  String get ttBrutNot;

  /// No description provided for @ttAyEtiket.
  ///
  /// In tr, this message translates to:
  /// **'{ay}, tahmini'**
  String ttAyEtiket(String ay);

  /// No description provided for @ttAyNot.
  ///
  /// In tr, this message translates to:
  /// **'Brüt; bu ayda ödemesi beklenen varlıklar aşağıda. Tümü için çubuğa yeniden dokun.'**
  String get ttAyNot;

  /// No description provided for @ttAySemantik.
  ///
  /// In tr, this message translates to:
  /// **'{ay}, {tutar}'**
  String ttAySemantik(String ay, String tutar);

  /// No description provided for @ttNetNot.
  ///
  /// In tr, this message translates to:
  /// **'Stopaj sonrası net · brüt {brut}'**
  String ttNetNot(String brut);

  /// No description provided for @ttOzet.
  ///
  /// In tr, this message translates to:
  /// **'Ayda ortalama {aylik} · maliyetine göre {verim}'**
  String ttOzet(String aylik, String verim);

  /// No description provided for @ttOzetAylik.
  ///
  /// In tr, this message translates to:
  /// **'Ayda ortalama {aylik}'**
  String ttOzetAylik(String aylik);

  /// No description provided for @ttOzetSemantik.
  ///
  /// In tr, this message translates to:
  /// **'Tahmin ayda ortalama {aylik} ediyor. Bu, temettü dağıtan hisselerinin maliyetinin yılda {verim} kadarı.'**
  String ttOzetSemantik(String aylik, String verim);

  /// No description provided for @ttOzetAylikSemantik.
  ///
  /// In tr, this message translates to:
  /// **'Tahmin ayda ortalama {aylik} ediyor.'**
  String ttOzetAylikSemantik(String aylik);

  /// No description provided for @ttKiyas.
  ///
  /// In tr, this message translates to:
  /// **'Geçen 12 ayda {tutar} aldın · tahmin {fark}'**
  String ttKiyas(String tutar, String fark);

  /// No description provided for @ttKiyasTutar.
  ///
  /// In tr, this message translates to:
  /// **'Geçen 12 ayda {tutar} aldın'**
  String ttKiyasTutar(String tutar);

  /// No description provided for @ttKiyasSemantik.
  ///
  /// In tr, this message translates to:
  /// **'Geçen 12 ayda deftere kaydettiğin net temettü {tutar}. Önümüzdeki 12 ayın tahmini buna göre {fark}.'**
  String ttKiyasSemantik(String tutar, String fark);

  /// No description provided for @ttKiyasTutarSemantik.
  ///
  /// In tr, this message translates to:
  /// **'Geçen 12 ayda deftere kaydettiğin net temettü {tutar}.'**
  String ttKiyasTutarSemantik(String tutar);

  /// No description provided for @ttVarliklarUpper.
  ///
  /// In tr, this message translates to:
  /// **'Varlıklar'**
  String get ttVarliklarUpper;

  /// No description provided for @ttSatirAlt.
  ///
  /// In tr, this message translates to:
  /// **'pay başına {pay} · {aylar}'**
  String ttSatirAlt(String pay, String aylar);

  /// No description provided for @ttKural.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız BIST hisseleri. Son 12 ayın temettüsü bugünkü lotunla aynı aylarda tekrarlanırsa. Bölünme ve bedelsiz hesaba katılmaz; yatırım tavsiyesi değildir.'**
  String get ttKural;

  /// No description provided for @pwdRaporEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık rapor'**
  String get pwdRaporEtiket;

  /// No description provided for @pwdRaporBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Aylık ve yıllık rapor: kâr, temettü ve stopaj tek belgede; müşavirine gönder.'**
  String get pwdRaporBaslik;

  /// No description provided for @pwdRaporPremium.
  ///
  /// In tr, this message translates to:
  /// **'aylık, yıllık, PDF, Excel'**
  String get pwdRaporPremium;

  /// No description provided for @pwdTemettuEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Temettü tahmini'**
  String get pwdTemettuEtiket;

  /// No description provided for @pwdTemettuBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Önümüzdeki 12 ayda ne kadar temettü gelir, ay ay gör.'**
  String get pwdTemettuBaslik;

  /// No description provided for @pwdTemettuPremium.
  ///
  /// In tr, this message translates to:
  /// **'12 aylık tahmin'**
  String get pwdTemettuPremium;

  /// No description provided for @pwdSinyalRozet.
  ///
  /// In tr, this message translates to:
  /// **'8 gösterge'**
  String get pwdSinyalRozet;

  /// No description provided for @xrKartBaslikUpper.
  ///
  /// In tr, this message translates to:
  /// **'Fonun içinde ne var'**
  String get xrKartBaslikUpper;

  /// No description provided for @xrSatirFonunIci.
  ///
  /// In tr, this message translates to:
  /// **'Fonun içi'**
  String get xrSatirFonunIci;

  /// No description provided for @xrKaynakTefas.
  ///
  /// In tr, this message translates to:
  /// **'TEFAS · {tarih}'**
  String xrKaynakTefas(String tarih);

  /// No description provided for @xrToplamSapiyor.
  ///
  /// In tr, this message translates to:
  /// **'Kaynaktaki sınıfların toplamı {toplam}; fark hiçbir sınıfa eklenmedi.'**
  String xrToplamSapiyor(String toplam);

  /// No description provided for @xrKilitBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Fon X-Ray'**
  String get xrKilitBaslik;

  /// No description provided for @xrKilitGovde.
  ///
  /// In tr, this message translates to:
  /// **'Fonun parası nerede duruyor: hisse, devlet tahvili, mevduat, altın, döviz… TEFAS\'ın günlük dağılımından, tarih ve kaynakla.'**
  String get xrKilitGovde;

  /// No description provided for @xrKilitSatir.
  ///
  /// In tr, this message translates to:
  /// **'Fonun içinde ne var Premium\'da'**
  String get xrKilitSatir;

  /// No description provided for @xrKalemlerBaslik.
  ///
  /// In tr, this message translates to:
  /// **'En büyük {n} kalem'**
  String xrKalemlerBaslik(int n);

  /// No description provided for @xrKaynakKap.
  ///
  /// In tr, this message translates to:
  /// **'KAP Portföy Dağılım Raporu · {donem} sonu'**
  String xrKaynakKap(String donem);

  /// No description provided for @xrKapAc.
  ///
  /// In tr, this message translates to:
  /// **'Raporu KAP\'ta aç'**
  String get xrKapAc;

  /// No description provided for @xrKovaBistHisse.
  ///
  /// In tr, this message translates to:
  /// **'BIST hisse'**
  String get xrKovaBistHisse;

  /// No description provided for @xrKovaYabanciHisse.
  ///
  /// In tr, this message translates to:
  /// **'Yabancı hisse'**
  String get xrKovaYabanciHisse;

  /// No description provided for @xrKovaDevlet.
  ///
  /// In tr, this message translates to:
  /// **'Devlet borçlanması (TL)'**
  String get xrKovaDevlet;

  /// No description provided for @xrKovaOzel.
  ///
  /// In tr, this message translates to:
  /// **'Özel sektör borçlanması'**
  String get xrKovaOzel;

  /// No description provided for @xrKovaDovizBorc.
  ///
  /// In tr, this message translates to:
  /// **'Döviz / dış borçlanma'**
  String get xrKovaDovizBorc;

  /// No description provided for @xrKovaParaPiyasasi.
  ///
  /// In tr, this message translates to:
  /// **'Para piyasası / repo'**
  String get xrKovaParaPiyasasi;

  /// No description provided for @xrKovaMevduat.
  ///
  /// In tr, this message translates to:
  /// **'Mevduat / katılma hesabı'**
  String get xrKovaMevduat;

  /// No description provided for @xrKovaMaden.
  ///
  /// In tr, this message translates to:
  /// **'Kıymetli maden'**
  String get xrKovaMaden;

  /// No description provided for @xrKovaFon.
  ///
  /// In tr, this message translates to:
  /// **'Fon / BYF payı'**
  String get xrKovaFon;

  /// No description provided for @xrKovaGayrimenkul.
  ///
  /// In tr, this message translates to:
  /// **'Gayrimenkul / girişim'**
  String get xrKovaGayrimenkul;

  /// No description provided for @xrKovaDiger.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get xrKovaDiger;

  /// No description provided for @xrKovaEtiketsiz.
  ///
  /// In tr, this message translates to:
  /// **'Etiketsiz sınıf'**
  String get xrKovaEtiketsiz;

  /// No description provided for @xrKovaDoviz.
  ///
  /// In tr, this message translates to:
  /// **'Döviz'**
  String get xrKovaDoviz;

  /// No description provided for @xrKovaKripto.
  ///
  /// In tr, this message translates to:
  /// **'Kripto'**
  String get xrKovaKripto;

  /// No description provided for @xrKovaEmtia.
  ///
  /// In tr, this message translates to:
  /// **'Emtia'**
  String get xrKovaEmtia;

  /// No description provided for @xrEkranBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Portföy X-Ray'**
  String get xrEkranBaslik;

  /// No description provided for @xrRaporAlt.
  ///
  /// In tr, this message translates to:
  /// **'Fonlarının içi dahil, paran gerçekte nerede'**
  String get xrRaporAlt;

  /// No description provided for @xrToplamEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü portföyün'**
  String get xrToplamEtiket;

  /// No description provided for @xrDagilimUpper.
  ///
  /// In tr, this message translates to:
  /// **'Gerçek dağılım'**
  String get xrDagilimUpper;

  /// No description provided for @xrDisi.
  ///
  /// In tr, this message translates to:
  /// **'X-Ray dışı'**
  String get xrDisi;

  /// No description provided for @xrDisiAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Dağılımı bulunamayan fonlar ve kaynak toplamının %100\'ü tutmadığı fonlardaki fark. Başka sınıflara dağıtılmadı.'**
  String get xrDisiAciklama;

  /// No description provided for @xrDisiFonlar.
  ///
  /// In tr, this message translates to:
  /// **'Dağılımı bulunamayan: {fonlar}'**
  String xrDisiFonlar(String fonlar);

  /// No description provided for @xrKaynakFonlar.
  ///
  /// In tr, this message translates to:
  /// **'Fonlar: TEFAS günlük dağılımı · {tarih}'**
  String xrKaynakFonlar(String tarih);

  /// No description provided for @xrKaynakDogrudan.
  ///
  /// In tr, this message translates to:
  /// **'Doğrudan tuttukların bugünkü fiyatla; ortaklarının varlıkları dahil değil.'**
  String get xrKaynakDogrudan;

  /// No description provided for @xrBos.
  ///
  /// In tr, this message translates to:
  /// **'X-Ray\'lenecek bir varlığın yok'**
  String get xrBos;

  /// No description provided for @xrBosAlt.
  ///
  /// In tr, this message translates to:
  /// **'Varlık ekleyince fonlarının içi dahil gerçek dağılımın burada görünür.'**
  String get xrBosAlt;

  /// No description provided for @xrEkranKilitGovde.
  ///
  /// In tr, this message translates to:
  /// **'Fonlarının içindeki hisse, tahvil, mevduat ve altın, doğrudan tuttuklarınla birlikte: paran gerçekte nerede. TEFAS\'ın günlük dağılımından, tarih ve kaynakla.'**
  String get xrEkranKilitGovde;

  /// No description provided for @xrEkranKilitSatir.
  ///
  /// In tr, this message translates to:
  /// **'Portföy X-Ray Premium\'da'**
  String get xrEkranKilitSatir;

  /// No description provided for @xrOrtusmeUpper.
  ///
  /// In tr, this message translates to:
  /// **'Birden çok yerden tuttukların'**
  String get xrOrtusmeUpper;

  /// No description provided for @xrOrtusmeAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Aynı hisseyi birden çok fonunda (ya da hem fonunda hem doğrudan) tutuyorsan toplam payın.'**
  String get xrOrtusmeAciklama;

  /// No description provided for @xrOrtusmeKaynak.
  ///
  /// In tr, this message translates to:
  /// **'{n} yerden'**
  String xrOrtusmeKaynak(int n);

  /// No description provided for @xrDogrudan.
  ///
  /// In tr, this message translates to:
  /// **'doğrudan'**
  String get xrDogrudan;

  /// No description provided for @xrKaynakKalemler.
  ///
  /// In tr, this message translates to:
  /// **'Kalemler: KAP Portföy Dağılım Raporları · {donem} sonu'**
  String xrKaynakKalemler(String donem);

  /// No description provided for @pwdXrayEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Fon X-Ray'**
  String get pwdXrayEtiket;

  /// No description provided for @pwdXrayBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Fonlarının içinde ne var, paran gerçekte nerede gör.'**
  String get pwdXrayBaslik;

  /// No description provided for @pwdXrayPremium.
  ///
  /// In tr, this message translates to:
  /// **'X-Ray ve masraf dökümü'**
  String get pwdXrayPremium;

  /// No description provided for @pwdAnalizEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Getiri analizi'**
  String get pwdAnalizEtiket;

  /// No description provided for @pwdAnalizBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Başa baş noktası, ay ay getiri, kurun payı: kârının nereden geldiğini gör.'**
  String get pwdAnalizBaslik;

  /// No description provided for @pwdAnalizPremium.
  ///
  /// In tr, this message translates to:
  /// **'başa baş, aylık getiri, kur payı'**
  String get pwdAnalizPremium;

  /// No description provided for @pwdYorumEtiket.
  ///
  /// In tr, this message translates to:
  /// **'AI yorumu'**
  String get pwdYorumEtiket;

  /// No description provided for @pwdYorumBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Geçen hafta ve geçen ay portföyünde ne olduğunu yapay zekâ sade dille anlatır.'**
  String get pwdYorumBaslik;

  /// No description provided for @pwdYorumPremium.
  ///
  /// In tr, this message translates to:
  /// **'portföy ve varlık yorumu'**
  String get pwdYorumPremium;

  /// No description provided for @portfoyTumu.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get portfoyTumu;

  /// No description provided for @portfoyAna.
  ///
  /// In tr, this message translates to:
  /// **'Ana'**
  String get portfoyAna;

  /// No description provided for @portfoyAnaUzun.
  ///
  /// In tr, this message translates to:
  /// **'Ana portföy'**
  String get portfoyAnaUzun;

  /// No description provided for @portfoyYeni.
  ///
  /// In tr, this message translates to:
  /// **'Yeni portföy'**
  String get portfoyYeni;

  /// Portföy yönetimi kartı, ücretsiz planda: Premium bitince kayıtlı hedef silinmez; kilit satırı durduğunu söyler. Tutar ya da yüzde içermez.
  ///
  /// In tr, this message translates to:
  /// **'Hedefin kayıtlı, Premium\'la görünür.'**
  String get portfoyHedefKayitliPremium;

  /// Portföy yönetimi, Yeni portföy düğmesinin altı: ücretsiz sınır doluyken düğmenin paywall açacağını önceden söyler.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz planda tek portföy (Ana) var. Premium\'da istediğin kadar.'**
  String get portfoyTekUcretsizNot;

  /// No description provided for @portfoyYonet.
  ///
  /// In tr, this message translates to:
  /// **'Portföyleri yönet'**
  String get portfoyYonet;

  /// No description provided for @portfoySeciciEtiketi.
  ///
  /// In tr, this message translates to:
  /// **'Portföy'**
  String get portfoySeciciEtiketi;

  /// No description provided for @portfoyAdi.
  ///
  /// In tr, this message translates to:
  /// **'Portföy adı'**
  String get portfoyAdi;

  /// No description provided for @portfoyAdiIpucu.
  ///
  /// In tr, this message translates to:
  /// **'ör. Emeklilik, Çocuğum için'**
  String get portfoyAdiIpucu;

  /// No description provided for @portfoyAdiGecersiz.
  ///
  /// In tr, this message translates to:
  /// **'Ad 1 ile 40 karakter arasında olmalı.'**
  String get portfoyAdiGecersiz;

  /// No description provided for @portfoyAdiKullaniliyor.
  ///
  /// In tr, this message translates to:
  /// **'Bu adda bir portföyün zaten var.'**
  String get portfoyAdiKullaniliyor;

  /// No description provided for @portfoyOlustur.
  ///
  /// In tr, this message translates to:
  /// **'Oluştur'**
  String get portfoyOlustur;

  /// No description provided for @portfoyYenidenAdlandir.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden adlandır'**
  String get portfoyYenidenAdlandir;

  /// No description provided for @portfoySil.
  ///
  /// In tr, this message translates to:
  /// **'Portföyü sil'**
  String get portfoySil;

  /// No description provided for @portfoySilBaslik.
  ///
  /// In tr, this message translates to:
  /// **'{ad} silinsin mi?'**
  String portfoySilBaslik(String ad);

  /// No description provided for @portfoySilAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Aşağıdaki varlıklar portföyle birlikte silinir ve toplamından düşer. Geri alınamaz.'**
  String get portfoySilAciklama;

  /// No description provided for @portfoySilindi.
  ///
  /// In tr, this message translates to:
  /// **'{ad} içindeki varlıklarla silindi.'**
  String portfoySilindi(String ad);

  /// No description provided for @portfoyVarliklarlaSil.
  ///
  /// In tr, this message translates to:
  /// **'Portföyü ve varlıkları sil'**
  String get portfoyVarliklarlaSil;

  /// No description provided for @portfoyAktarVeSil.
  ///
  /// In tr, this message translates to:
  /// **'Varlıkları aktarıp sil'**
  String get portfoyAktarVeSil;

  /// No description provided for @portfoyAktarHedefBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Varlıklar nereye aktarılsın?'**
  String get portfoyAktarHedefBaslik;

  /// No description provided for @portfoyAktarHedefAciklama.
  ///
  /// In tr, this message translates to:
  /// **'{ad} silinmeden önce bütün varlıkları ve geçmişi seçtiğin portföye geçer.'**
  String portfoyAktarHedefAciklama(String ad);

  /// No description provided for @portfoyAktarilipSilindi.
  ///
  /// In tr, this message translates to:
  /// **'{ad} silindi. Varlıkları şurada: {hedef}.'**
  String portfoyAktarilipSilindi(String ad, String hedef);

  /// No description provided for @portfoySilBosAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Bu portföyde varlık yok.'**
  String get portfoySilBosAciklama;

  /// No description provided for @portfoySilGecmisAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Kapanmış pozisyonlara ait {sayi} geçmiş kayıt da silinir.'**
  String portfoySilGecmisAciklama(int sayi);

  /// No description provided for @portfoySilVarliklar.
  ///
  /// In tr, this message translates to:
  /// **'İçindeki varlıklar · {sayi}'**
  String portfoySilVarliklar(int sayi);

  /// No description provided for @portfoySilindiBos.
  ///
  /// In tr, this message translates to:
  /// **'{ad} silindi.'**
  String portfoySilindiBos(String ad);

  /// No description provided for @portfoySilinemedi.
  ///
  /// In tr, this message translates to:
  /// **'Portföy silinemedi'**
  String get portfoySilinemedi;

  /// No description provided for @portfoyKaydedilemedi.
  ///
  /// In tr, this message translates to:
  /// **'Portföy kaydedilemedi'**
  String get portfoyKaydedilemedi;

  /// No description provided for @portfoyYonetimiBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Portföyler'**
  String get portfoyYonetimiBaslik;

  /// No description provided for @portfoyYonetimiAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Varlıklarını amacına göre ayır: emeklilik, çocuğun için, deneme. Tümü görünümü ve ana sayfa toplamı değişmez; widget ve kilit ekranı da toplamı gösterir.'**
  String get portfoyYonetimiAciklama;

  /// No description provided for @portfoyAnaAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Portföy seçmeden eklediklerin burada. Silinemez, adını değiştirebilirsin.'**
  String get portfoyAnaAciklama;

  /// No description provided for @portfoySiralaIpucu.
  ///
  /// In tr, this message translates to:
  /// **'Sırayı değiştirmek için basılı tutup sürükle.'**
  String get portfoySiralaIpucu;

  /// No description provided for @portfoyIslemSec.
  ///
  /// In tr, this message translates to:
  /// **'Hangi portföydeki pozisyon?'**
  String get portfoyIslemSec;

  /// No description provided for @portfoyIslemSecAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Bu varlık birden çok portföyde. İşlem seçtiğin portföyün pozisyonuna, onun maliyetiyle yazılır.'**
  String get portfoyIslemSecAciklama;

  /// No description provided for @portfoyTasi.
  ///
  /// In tr, this message translates to:
  /// **'Taşı'**
  String get portfoyTasi;

  /// No description provided for @portfoyTasiBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Hangi portföye taşınsın?'**
  String get portfoyTasiBaslik;

  /// No description provided for @portfoyTasiAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Geçmişiyle birlikte taşınır: alımlar, satışlar ve temettüler. Toplamın değişmez.'**
  String get portfoyTasiAciklama;

  /// No description provided for @portfoyTasindi.
  ///
  /// In tr, this message translates to:
  /// **'{ad} portföyüne taşındı.'**
  String portfoyTasindi(String ad);

  /// No description provided for @portfoyTasinamadi.
  ///
  /// In tr, this message translates to:
  /// **'Taşınamadı'**
  String get portfoyTasinamadi;

  /// No description provided for @portfoyKaynakSec.
  ///
  /// In tr, this message translates to:
  /// **'Hangi portföydeki pozisyon taşınsın?'**
  String get portfoyKaynakSec;

  /// No description provided for @pwdPortfoyPremium.
  ///
  /// In tr, this message translates to:
  /// **'sınırsız, kısmi aktarım'**
  String get pwdPortfoyPremium;

  /// No description provided for @pwdPortfoyEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Portföy'**
  String get pwdPortfoyEtiket;

  /// No description provided for @pwdPortfoyBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Her amaca ayrı portföy; toplamın hep yerinde.'**
  String get pwdPortfoyBaslik;

  /// No description provided for @pwdPortfoySayi.
  ///
  /// In tr, this message translates to:
  /// **'{sayi} portföy'**
  String pwdPortfoySayi(int sayi);

  /// No description provided for @pwdPortfoyVeri.
  ///
  /// In tr, this message translates to:
  /// **'{varlik} varlığın tek listede · {tur} türde'**
  String pwdPortfoyVeri(int varlik, int tur);

  /// No description provided for @portfoyPay.
  ///
  /// In tr, this message translates to:
  /// **'Tümünde {pay}'**
  String portfoyPay(String pay);

  /// No description provided for @portfoyPayKar.
  ///
  /// In tr, this message translates to:
  /// **'Tümünde {pay} · {fark} ({yuzde})'**
  String portfoyPayKar(String pay, String fark, String yuzde);

  /// No description provided for @ortakGorurBaslik.
  ///
  /// In tr, this message translates to:
  /// **'{ad} neyi görsün?'**
  String ortakGorurBaslik(String ad);

  /// No description provided for @ortakGorurAciklama.
  ///
  /// In tr, this message translates to:
  /// **'{ad} seçtiklerini tek liste olarak görür, portföy adlarını görmez. Seçmediklerin onun telefonuna hiç gitmez.'**
  String ortakGorurAciklama(String ad);

  /// No description provided for @ortakGorurHepsi.
  ///
  /// In tr, this message translates to:
  /// **'Hepsi'**
  String get ortakGorurHepsi;

  /// No description provided for @ortakGorurYeniAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Hepsi açıkken sonradan açacağın portföyler de görünür. Birini kapatırsan yeni portföyler sen açana kadar gizli kalır.'**
  String get ortakGorurYeniAciklama;

  /// No description provided for @ortakGorurHicbiri.
  ///
  /// In tr, this message translates to:
  /// **'Hiçbirini seçmezsen {ad} varlıklarını göremez; ortaklık sürer.'**
  String ortakGorurHicbiri(String ad);

  /// No description provided for @ortakGorurKaydedilemedi.
  ///
  /// In tr, this message translates to:
  /// **'Seçim kaydedilemedi'**
  String get ortakGorurKaydedilemedi;

  /// No description provided for @ortakGorurSatir.
  ///
  /// In tr, this message translates to:
  /// **'Görebildiği portföyler'**
  String get ortakGorurSatir;

  /// No description provided for @ortakGorurSayi.
  ///
  /// In tr, this message translates to:
  /// **'{n} / {toplam} portföy'**
  String ortakGorurSayi(int n, int toplam);

  /// No description provided for @portfoyOrtakGoruyor.
  ///
  /// In tr, this message translates to:
  /// **'{ad} görüyor'**
  String portfoyOrtakGoruyor(String ad);

  /// No description provided for @portfoyOrtakGizli.
  ///
  /// In tr, this message translates to:
  /// **'{ad} görmüyor'**
  String portfoyOrtakGizli(String ad);

  /// No description provided for @portfoyOrtakBolum.
  ///
  /// In tr, this message translates to:
  /// **'Ortağın ne görür'**
  String get portfoyOrtakBolum;

  /// No description provided for @portfoyAktarBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Ne kadarı aktarılsın?'**
  String get portfoyAktarBaslik;

  /// No description provided for @portfoyAktarAciklama.
  ///
  /// In tr, this message translates to:
  /// **'{varlik} · {hedef} portföyüne. Bu portföyde {miktar} var.'**
  String portfoyAktarAciklama(String varlik, String hedef, String miktar);

  /// No description provided for @portfoyAktarTamami.
  ///
  /// In tr, this message translates to:
  /// **'Tamamı'**
  String get portfoyAktarTamami;

  /// No description provided for @portfoyAktarBirKismi.
  ///
  /// In tr, this message translates to:
  /// **'Bir kısmı'**
  String get portfoyAktarBirKismi;

  /// No description provided for @portfoyAktarMiktar.
  ///
  /// In tr, this message translates to:
  /// **'Aktarılacak miktar'**
  String get portfoyAktarMiktar;

  /// No description provided for @portfoyAktarNot.
  ///
  /// In tr, this message translates to:
  /// **'Alımlar, satışlar ve temettüler aynı oranla bölünür. Ortalama maliyet ve getiri iki portföyde de aynı kalır, toplamın değişmez.'**
  String get portfoyAktarNot;

  /// No description provided for @portfoyAktarGecersiz.
  ///
  /// In tr, this message translates to:
  /// **'0 ile {miktar} arasında bir miktar yaz.'**
  String portfoyAktarGecersiz(String miktar);

  /// No description provided for @portfoyAktarDugme.
  ///
  /// In tr, this message translates to:
  /// **'Aktar'**
  String get portfoyAktarDugme;

  /// No description provided for @portfoyAktarTamaminiDugme.
  ///
  /// In tr, this message translates to:
  /// **'Tamamını aktar'**
  String get portfoyAktarTamaminiDugme;

  /// No description provided for @portfoyAktarMiktarDugme.
  ///
  /// In tr, this message translates to:
  /// **'{miktar} aktar'**
  String portfoyAktarMiktarDugme(String miktar);

  /// No description provided for @portfoyAktarPremium.
  ///
  /// In tr, this message translates to:
  /// **'Premium ile.'**
  String get portfoyAktarPremium;

  /// No description provided for @portfoyAktarildi.
  ///
  /// In tr, this message translates to:
  /// **'{miktar}, {hedef} portföyüne aktarıldı.'**
  String portfoyAktarildi(String miktar, String hedef);

  /// No description provided for @ortakGorurOnizleme.
  ///
  /// In tr, this message translates to:
  /// **'{ad} görecek'**
  String ortakGorurOnizleme(String ad);

  /// No description provided for @ortakGorurHicbiriKisa.
  ///
  /// In tr, this message translates to:
  /// **'Hiçbiri'**
  String get ortakGorurHicbiriKisa;

  /// No description provided for @compareRemoveSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{name} karşılaştırmasını kaldır'**
  String compareRemoveSemantics(String name);

  /// No description provided for @chartPriceSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat grafiği'**
  String get chartPriceSemantics;

  /// No description provided for @chartPortfolioSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Portföy değeri grafiği'**
  String get chartPortfolioSemantics;

  /// No description provided for @chartAssetSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{name} fiyat grafiği'**
  String chartAssetSemantics(String name);

  /// No description provided for @chartComparisonSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{count} seri, {days} günlük yüzde karşılaştırması'**
  String chartComparisonSemantics(int count, int days);

  /// Grafik ekran okuyucu özeti: görünen pencerede artış.
  ///
  /// In tr, this message translates to:
  /// **'Görünen aralıkta yüzde {yuzde} arttı'**
  String chartSummaryUp(String yuzde);

  /// No description provided for @chartSummaryDown.
  ///
  /// In tr, this message translates to:
  /// **'Görünen aralıkta yüzde {yuzde} azaldı'**
  String chartSummaryDown(String yuzde);

  /// No description provided for @chartSummaryFlat.
  ///
  /// In tr, this message translates to:
  /// **'Görünen aralıkta değişmedi'**
  String get chartSummaryFlat;

  /// No description provided for @chartSummaryRange.
  ///
  /// In tr, this message translates to:
  /// **'en düşük {enDusuk}, en yüksek {enYuksek}'**
  String chartSummaryRange(String enDusuk, String enYuksek);

  /// Karşılaştırma grafiği: seri adı ve görünen aralık özeti.
  ///
  /// In tr, this message translates to:
  /// **'{seri}: {ozet}'**
  String chartSummarySeries(String seri, String ozet);

  /// No description provided for @cihazHesapAcikKalir.
  ///
  /// In tr, this message translates to:
  /// **'{ad} açık kalır. Yeni hesaba giriş yap ya da kayıt ol; sonra Profil\'den hesaplar arasında geçebilirsin.'**
  String cihazHesapAcikKalir(String ad);

  /// No description provided for @cihazHesaplari.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazdaki hesaplar'**
  String get cihazHesaplari;

  /// No description provided for @cihazHesapGeriDon.
  ///
  /// In tr, this message translates to:
  /// **'Geri dön'**
  String get cihazHesapGeriDon;

  /// No description provided for @cihazHesapDevamEt.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get cihazHesapDevamEt;

  /// No description provided for @cihazHesapTekrarGiris.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar giriş gerekli · {eposta}'**
  String cihazHesapTekrarGiris(String eposta);

  /// No description provided for @cihazHesapBaskaHesapla.
  ///
  /// In tr, this message translates to:
  /// **'ya da başka bir hesapla giriş yap'**
  String get cihazHesapBaskaHesapla;

  /// No description provided for @ozgCipSemantik.
  ///
  /// In tr, this message translates to:
  /// **'Kendi göstergelerin'**
  String get ozgCipSemantik;

  /// No description provided for @ozgBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Göstergelerim'**
  String get ozgBaslik;

  /// No description provided for @ozgAciklama.
  ///
  /// In tr, this message translates to:
  /// **'TradingView\'deki Pine Script kodunu olduğu gibi yapıştır ya da kendin yaz. Grafikte seçili aralığın çubuklarında çalışır.'**
  String get ozgAciklama;

  /// No description provided for @ozgBos.
  ///
  /// In tr, this message translates to:
  /// **'Henüz gösterge yazmadın. Bir şablonla başlayabilirsin.'**
  String get ozgBos;

  /// No description provided for @ozgYeni.
  ///
  /// In tr, this message translates to:
  /// **'Yeni gösterge'**
  String get ozgYeni;

  /// No description provided for @ozgSablondan.
  ///
  /// In tr, this message translates to:
  /// **'Şablondan başla'**
  String get ozgSablondan;

  /// No description provided for @ozgFiyatUstunde.
  ///
  /// In tr, this message translates to:
  /// **'Fiyatın üstünde'**
  String get ozgFiyatUstunde;

  /// No description provided for @ozgAyriPanel.
  ///
  /// In tr, this message translates to:
  /// **'Ayrı panel'**
  String get ozgAyriPanel;

  /// No description provided for @ozgHatali.
  ///
  /// In tr, this message translates to:
  /// **'Hatalı, düzenle'**
  String get ozgHatali;

  /// No description provided for @ozgEditorYeni.
  ///
  /// In tr, this message translates to:
  /// **'Gösterge yaz'**
  String get ozgEditorYeni;

  /// No description provided for @ozgEditorDuzenle.
  ///
  /// In tr, this message translates to:
  /// **'Göstergeyi düzenle'**
  String get ozgEditorDuzenle;

  /// No description provided for @ozgAdEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Adı'**
  String get ozgAdEtiket;

  /// No description provided for @ozgAdIpucu.
  ///
  /// In tr, this message translates to:
  /// **'Ör. Hızlı EMA kesişimi'**
  String get ozgAdIpucu;

  /// No description provided for @ozgKodEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Pine Script kodu'**
  String get ozgKodEtiket;

  /// No description provided for @ozgGecerli.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli · {sayi} çizgi · {yer}'**
  String ozgGecerli(int sayi, String yer);

  /// No description provided for @ozgHataSatir.
  ///
  /// In tr, this message translates to:
  /// **'Satır {satir}: {mesaj}'**
  String ozgHataSatir(int satir, String mesaj);

  /// No description provided for @ozgEksikVeri.
  ///
  /// In tr, this message translates to:
  /// **'Bu grafikte henüz yüksek, düşük ve hacim verisi yok. Bunları kullanan çizgiler boş kalır.'**
  String get ozgEksikVeri;

  /// No description provided for @ozgOnizleme.
  ///
  /// In tr, this message translates to:
  /// **'Önizleme · {varlik} · son {sayi} çubuk'**
  String ozgOnizleme(String varlik, int sayi);

  /// No description provided for @ozgOnizlemeYok.
  ///
  /// In tr, this message translates to:
  /// **'Bu aralıkta önizleme için yeterli çubuk yok. Grafikte daha uzun bir aralık seç.'**
  String get ozgOnizlemeYok;

  /// No description provided for @ozgKilitliAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Yaz, şablonları dene, kendi grafiğinde önizle. Kaydedip grafikte tutmak Premium.'**
  String get ozgKilitliAciklama;

  /// No description provided for @ozgFonksiyonlar.
  ///
  /// In tr, this message translates to:
  /// **'Fonksiyonlar'**
  String get ozgFonksiyonlar;

  /// No description provided for @ozgGuvenlik.
  ///
  /// In tr, this message translates to:
  /// **'Kod yalnız telefonunda, kapalı bir yorumlayıcıda çalışır. İnternete, dosyalara ya da hesabına erişemez.'**
  String get ozgGuvenlik;

  /// No description provided for @ozgSil.
  ///
  /// In tr, this message translates to:
  /// **'Göstergeyi sil'**
  String get ozgSil;

  /// No description provided for @ozgSilBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Gösterge silinsin mi?'**
  String get ozgSilBaslik;

  /// No description provided for @ozgSilMesaj.
  ///
  /// In tr, this message translates to:
  /// **'{ad} kalıcı olarak silinir.'**
  String ozgSilMesaj(String ad);

  /// No description provided for @ozgVazgecBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikler kaydedilmedi'**
  String get ozgVazgecBaslik;

  /// No description provided for @ozgVazgecMesaj.
  ///
  /// In tr, this message translates to:
  /// **'Çıkarsan yazdıkların kaybolur.'**
  String get ozgVazgecMesaj;

  /// No description provided for @ozgVazgecOnay.
  ///
  /// In tr, this message translates to:
  /// **'Çık'**
  String get ozgVazgecOnay;

  /// No description provided for @ozgVazgecIptal.
  ///
  /// In tr, this message translates to:
  /// **'Düzenlemeye dön'**
  String get ozgVazgecIptal;

  /// No description provided for @ozgSinir.
  ///
  /// In tr, this message translates to:
  /// **'En fazla {sayi} gösterge kaydedebilirsin.'**
  String ozgSinir(int sayi);

  /// No description provided for @ozgAdGerekli.
  ///
  /// In tr, this message translates to:
  /// **'Bir ad yaz (en fazla 40 karakter).'**
  String get ozgAdGerekli;

  /// No description provided for @ozgGrafikteGoster.
  ///
  /// In tr, this message translates to:
  /// **'{ad}, grafikte göster'**
  String ozgGrafikteGoster(String ad);

  /// No description provided for @ozgPanelSemantik.
  ///
  /// In tr, this message translates to:
  /// **'{ad} göstergesi, ayrı panel'**
  String ozgPanelSemantik(String ad);

  /// No description provided for @ozgNotCizimNesnesi.
  ///
  /// In tr, this message translates to:
  /// **'label, line, box ve table çizimleri gösterilmez; kodun geri kalanı çalışır.'**
  String get ozgNotCizimNesnesi;

  /// No description provided for @ozgNotBoyama.
  ///
  /// In tr, this message translates to:
  /// **'bgcolor ve barcolor boyamaları gösterilmez.'**
  String get ozgNotBoyama;

  /// No description provided for @ozgNotStrateji.
  ///
  /// In tr, this message translates to:
  /// **'Strateji emirleri (strategy.entry …) yürütülmez; yalnız çizimler gösterilir.'**
  String get ozgNotStrateji;

  /// No description provided for @ozgNotFazlaCizgi.
  ///
  /// In tr, this message translates to:
  /// **'İlk {sayi} çizgi gösterilir.'**
  String ozgNotFazlaCizgi(int sayi);

  /// No description provided for @ozgNotPaneldeIsaret.
  ///
  /// In tr, this message translates to:
  /// **'Ayrı paneldeki işaretler (plotshape) gösterilmez.'**
  String get ozgNotPaneldeIsaret;

  /// No description provided for @ozgNotOzet.
  ///
  /// In tr, this message translates to:
  /// **'{sayi} öğe gösterilmez · Ayrıntı'**
  String ozgNotOzet(int sayi);

  /// No description provided for @ozgCizilemedi.
  ///
  /// In tr, this message translates to:
  /// **'Bu grafikte çizilemedi'**
  String get ozgCizilemedi;

  /// No description provided for @ozgCizilemediHacim.
  ///
  /// In tr, this message translates to:
  /// **'Bu grafikte çizilemedi: hacim verisi yok'**
  String get ozgCizilemediHacim;

  /// No description provided for @ozgCizilemediOhlc.
  ///
  /// In tr, this message translates to:
  /// **'Bu grafikte çizilemedi: yüksek ve düşük verisi yok'**
  String get ozgCizilemediOhlc;

  /// No description provided for @ozgCizilemediAgir.
  ///
  /// In tr, this message translates to:
  /// **'Bu grafikte çizilemedi: hesap çok ağır, aralığı kısalt'**
  String get ozgCizilemediAgir;

  /// No description provided for @ozgKaydetKilitli.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet ve grafikte tut'**
  String get ozgKaydetKilitli;

  /// No description provided for @varlikGuncelleBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Varlığı güncelle'**
  String get varlikGuncelleBaslik;

  /// No description provided for @varlikGuncelleIpucu.
  ///
  /// In tr, this message translates to:
  /// **'Varlığı güncelle'**
  String get varlikGuncelleIpucu;

  /// No description provided for @varlikGuncelleUyariBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Tek kayıt olarak yeniden yazılır'**
  String get varlikGuncelleUyariBaslik;

  /// No description provided for @varlikGuncelleUyariGovde.
  ///
  /// In tr, this message translates to:
  /// **'{n, plural, =1{1 hareketi silinir, yerine tek kayıt kalır. Varlığı silip yeniden eklemekle aynıdır.} other{{n} hareketi silinir, yerine tek kayıt kalır. Varlığı silip yeniden eklemekle aynıdır.}}'**
  String varlikGuncelleUyariGovde(int n);

  /// No description provided for @varlikGuncelleOnayBaslik.
  ///
  /// In tr, this message translates to:
  /// **'{n, plural, =1{Kayıt yeniden yazılsın mı?} other{{n} hareket silinsin mi?}}'**
  String varlikGuncelleOnayBaslik(int n);

  /// No description provided for @varlikGuncelleOnayGovde.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem geri alınamaz.'**
  String get varlikGuncelleOnayGovde;

  /// No description provided for @sgnPremiumGostergeSatiri.
  ///
  /// In tr, this message translates to:
  /// **'EMA, Stokastik, Trend Gücü, Williams %R, CCI ve saatlik bildirim Premium\'da'**
  String get sgnPremiumGostergeSatiri;

  /// No description provided for @sgnAyarAciklamaUcretsiz.
  ///
  /// In tr, this message translates to:
  /// **'Her varlık türü için hangi göstergelerin sinyal üretmesini istediğini seç. RSI, MACD ve Bollinger ücretsiz; bildirimi günde 1 kez gelir.'**
  String get sgnAyarAciklamaUcretsiz;

  /// No description provided for @sgnOrnekBildirim.
  ///
  /// In tr, this message translates to:
  /// **'Örnek bildirimi gönder'**
  String get sgnOrnekBildirim;

  /// No description provided for @sgnIzinKapaliAyarlar.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim izni kapalı · Ayarlar\'da aç'**
  String get sgnIzinKapaliAyarlar;

  /// No description provided for @sgnIzinSorulmadi.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim izni kapalı · İzin ver'**
  String get sgnIzinSorulmadi;

  /// No description provided for @sgnParametreAciklama.
  ///
  /// In tr, this message translates to:
  /// **'{tur} için. Değiştirdiğin değer ekranda ve bildirimlerde kullanılır.'**
  String sgnParametreAciklama(String tur);

  /// No description provided for @sgnParametreSiraHatasi.
  ///
  /// In tr, this message translates to:
  /// **'Kısa/hızlı değer, uzun/yavaş değerden küçük olmalı.'**
  String get sgnParametreSiraHatasi;

  /// No description provided for @sgnParametreVarsayilan.
  ///
  /// In tr, this message translates to:
  /// **'Varsayılana dön'**
  String get sgnParametreVarsayilan;

  /// No description provided for @sgnParametreVarsayilanDeger.
  ///
  /// In tr, this message translates to:
  /// **'Varsayılan {deger}'**
  String sgnParametreVarsayilanDeger(int deger);

  /// No description provided for @sgnParametreAzalt.
  ///
  /// In tr, this message translates to:
  /// **'Azalt'**
  String get sgnParametreAzalt;

  /// No description provided for @sgnParametreArtir.
  ///
  /// In tr, this message translates to:
  /// **'Artır'**
  String get sgnParametreArtir;

  /// No description provided for @sgnParametreKilitli.
  ///
  /// In tr, this message translates to:
  /// **'Periyot ayarı Premium\'da'**
  String get sgnParametreKilitli;

  /// No description provided for @sgnParametreAyarla.
  ///
  /// In tr, this message translates to:
  /// **'{ad} ayarları'**
  String sgnParametreAyarla(String ad);

  /// No description provided for @pwdOzelEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Kendi göstergen'**
  String get pwdOzelEtiket;

  /// No description provided for @pwdOzelBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Pine Script ile kendi göstergeni yaz, her varlıkta seçtiğin mum aralığında çalıştır.'**
  String get pwdOzelBaslik;

  /// No description provided for @pwdOzelPremium.
  ///
  /// In tr, this message translates to:
  /// **'20 gösterge, her aralıkta'**
  String get pwdOzelPremium;

  /// No description provided for @alarmLimitReached.
  ///
  /// In tr, this message translates to:
  /// **'En fazla {n} aktif alarm kurabilirsin. Yeni kurmak için birini kapat.'**
  String alarmLimitReached(int n);

  /// No description provided for @alarmLimitFree.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz planda en fazla {n} aktif alarm kurabilirsin. Yeni kurmak için birini kapat.'**
  String alarmLimitFree(int n);

  /// No description provided for @partnerLimitFree.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz planda en fazla {n} ortak ekleyebilirsin. Yeni ortak için mevcut ortaklığını bitirebilirsin.'**
  String partnerLimitFree(int n);

  /// No description provided for @watchlistLimitPremiumIpucu.
  ///
  /// In tr, this message translates to:
  /// **'Premium\'u açar'**
  String get watchlistLimitPremiumIpucu;

  /// No description provided for @varlikKotasiKalan.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz planda {kalan} yeni varlık hakkın kaldı ({sinir} varlık).'**
  String varlikKotasiKalan(int kalan, int sinir);

  /// No description provided for @varlikKotasiPremiumuGor.
  ///
  /// In tr, this message translates to:
  /// **'Premium\'u gör'**
  String get varlikKotasiPremiumuGor;

  /// No description provided for @varlikKotasiDolu.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz plandaki {sinir} varlık doldu. Var olan varlığına alım ekleyebilirsin; yeni varlık Premium\'da.'**
  String varlikKotasiDolu(int sinir);

  /// No description provided for @sgnSlotNotu.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz sürümde RSI, MACD ve Bollinger sinyalleri her tür için günde 1 kez bildirilir. Premium\'da sekiz göstergenin tamamı, seçtiğin sıklıkta gelir.'**
  String get sgnSlotNotu;

  /// No description provided for @sgnSlotKilitli.
  ///
  /// In tr, this message translates to:
  /// **'{secenek}, Premium'**
  String sgnSlotKilitli(String secenek);

  /// No description provided for @chartIntervalM5.
  ///
  /// In tr, this message translates to:
  /// **'5 dk'**
  String get chartIntervalM5;

  /// No description provided for @chartIntervalM15.
  ///
  /// In tr, this message translates to:
  /// **'15 dk'**
  String get chartIntervalM15;

  /// No description provided for @chartIntervalM5Long.
  ///
  /// In tr, this message translates to:
  /// **'5 dakikalık'**
  String get chartIntervalM5Long;

  /// No description provided for @chartIntervalM15Long.
  ///
  /// In tr, this message translates to:
  /// **'15 dakikalık'**
  String get chartIntervalM15Long;

  /// Karşılaştır: araç çubuğu katmanlarının uygulandığı seri.
  ///
  /// In tr, this message translates to:
  /// **'Mum ve ortalamalar: {ad}. Başka seriye dokunarak değiştir.'**
  String cmpKatmanHedefi(String ad);

  /// Paywall destesi, kendi göstergen kartı: ücretsiz kalan grafik araçları (başına 'Ücretsiz:' eklenir).
  ///
  /// In tr, this message translates to:
  /// **'mum, 1 dk ile 1 ay arası aralık, EMA'**
  String get pwdOzelUcretsiz;

  /// Mum aralığı kısa adı: 30 dakika.
  ///
  /// In tr, this message translates to:
  /// **'30 dk'**
  String get chartIntervalM30;

  /// Mum aralığı uzun adı (menü, ekran okuyucu).
  ///
  /// In tr, this message translates to:
  /// **'30 dakikalık'**
  String get chartIntervalM30Long;

  /// Geri bildirim türü.
  ///
  /// In tr, this message translates to:
  /// **'Şikayet'**
  String get feedbackTypeComplaint;

  /// Geri bildirim türü.
  ///
  /// In tr, this message translates to:
  /// **'Tavsiye'**
  String get feedbackTypeSuggestion;

  /// Geri bildirim türü.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get feedbackTypeOther;

  /// Karşılaştırma arama sayfası sekmesi.
  ///
  /// In tr, this message translates to:
  /// **'Varlıklar'**
  String get searchTabAssets;

  /// No description provided for @xrTuttuklarin.
  ///
  /// In tr, this message translates to:
  /// **'Tuttukların'**
  String get xrTuttuklarin;

  /// No description provided for @xrTurSayisi.
  ///
  /// In tr, this message translates to:
  /// **'{n} tür'**
  String xrTurSayisi(int n);

  /// No description provided for @xrIcAcilinca.
  ///
  /// In tr, this message translates to:
  /// **'Fonların içi açılınca'**
  String get xrIcAcilinca;

  /// No description provided for @xrSinifSayisi.
  ///
  /// In tr, this message translates to:
  /// **'{n} sınıf'**
  String xrSinifSayisi(int n);

  /// No description provided for @xrIcgoru.
  ///
  /// In tr, this message translates to:
  /// **'{ad} payın {gorunen} görünüyor, fonlarınla birlikte {gercek}.'**
  String xrIcgoru(String ad, String gorunen, String gercek);

  /// No description provided for @xrIcgoruHisse.
  ///
  /// In tr, this message translates to:
  /// **'Hisse'**
  String get xrIcgoruHisse;

  /// No description provided for @xrIcgoruAltin.
  ///
  /// In tr, this message translates to:
  /// **'Altın'**
  String get xrIcgoruAltin;

  /// No description provided for @xrIcgoruDoviz.
  ///
  /// In tr, this message translates to:
  /// **'Döviz'**
  String get xrIcgoruDoviz;

  /// No description provided for @xrIcgoruFaiz.
  ///
  /// In tr, this message translates to:
  /// **'Faiz getiren'**
  String get xrIcgoruFaiz;

  /// No description provided for @xrKaynakBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Bu paranın nereden geldiği'**
  String get xrKaynakBaslik;

  /// No description provided for @xrKaynakNot.
  ///
  /// In tr, this message translates to:
  /// **'Fon payları TEFAS dağılımından. Toplam, yukarıdaki tutarın aynısı.'**
  String get xrKaynakNot;

  /// No description provided for @xrSinifEtiket.
  ///
  /// In tr, this message translates to:
  /// **'{ad}, {pay}, {tutar}. Kaynakları göster.'**
  String xrSinifEtiket(String ad, String pay, String tutar);

  /// No description provided for @xrKilitKisisel.
  ///
  /// In tr, this message translates to:
  /// **'{n} fonun var, portföyünün {pay}\'{ek}. İçlerinde ne olduğu Premium\'da.'**
  String xrKilitKisisel(int n, String pay, String ek);

  /// No description provided for @xrRaporAltKilitli.
  ///
  /// In tr, this message translates to:
  /// **'{n} fonun · portföyünün {pay}\'{ek}'**
  String xrRaporAltKilitli(int n, String pay, String ek);

  /// No description provided for @xrTlDisi.
  ///
  /// In tr, this message translates to:
  /// **'TL dışı payın {fonlarla} · fonların olmadan {fonsuz}'**
  String xrTlDisi(String fonlarla, String fonsuz);

  /// No description provided for @xrTlDisiTek.
  ///
  /// In tr, this message translates to:
  /// **'TL dışı payın {pay}'**
  String xrTlDisiTek(String pay);

  /// No description provided for @xrKaynakAcEtiket.
  ///
  /// In tr, this message translates to:
  /// **'{ad}, {tutar}. Varlık sayfasını aç.'**
  String xrKaynakAcEtiket(String ad, String tutar);

  /// No description provided for @xrFonsuzNot.
  ///
  /// In tr, this message translates to:
  /// **'Fonun olmadığı için gerçek dağılımın tuttuklarınla aynı. Fon eklersen içi burada açılır.'**
  String get xrFonsuzNot;

  /// No description provided for @xrRaporAltFonsuz.
  ///
  /// In tr, this message translates to:
  /// **'Varlık sınıflarına göre dağılımın'**
  String get xrRaporAltFonsuz;

  /// No description provided for @pyzBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ yorumu'**
  String get pyzBaslik;

  /// No description provided for @pyzGecenHafta.
  ///
  /// In tr, this message translates to:
  /// **'Geçen hafta'**
  String get pyzGecenHafta;

  /// No description provided for @pyzGecenAy.
  ///
  /// In tr, this message translates to:
  /// **'Geçen ay'**
  String get pyzGecenAy;

  /// No description provided for @pyzTamaminiOku.
  ///
  /// In tr, this message translates to:
  /// **'Tamamını oku'**
  String get pyzTamaminiOku;

  /// No description provided for @pyzNotPortfoy.
  ///
  /// In tr, this message translates to:
  /// **'Portföy yorumu'**
  String get pyzNotPortfoy;

  /// No description provided for @pyzNotVarlik.
  ///
  /// In tr, this message translates to:
  /// **'Varlık yorumu'**
  String get pyzNotVarlik;

  /// No description provided for @pyzNotDegerlendirme.
  ///
  /// In tr, this message translates to:
  /// **'Değerlendirme'**
  String get pyzNotDegerlendirme;

  /// No description provided for @pyzPdfPaylas.
  ///
  /// In tr, this message translates to:
  /// **'PDF olarak paylaş'**
  String get pyzPdfPaylas;

  /// No description provided for @pyzNotAlt.
  ///
  /// In tr, this message translates to:
  /// **'AI ile yazıldı · Yatırım tavsiyesi değildir'**
  String get pyzNotAlt;

  /// AI portföy yorumu kartı açıklaması. donem: 'Geçen hafta (6 Eki - 12 Eki)'.
  ///
  /// In tr, this message translates to:
  /// **'{donem} portföyünde ne olduğunu, kendi verinle birkaç maddede anlatır.'**
  String pyzAciklama(String donem);

  /// No description provided for @pyzYorumla.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönemi yorumla'**
  String get pyzYorumla;

  /// No description provided for @pyzYeniden.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden yorumla'**
  String get pyzYeniden;

  /// No description provided for @pyzEskidi.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönemin portföyü yorum yazıldıktan sonra değişti.'**
  String get pyzEskidi;

  /// No description provided for @pyzVeriYok.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönem için yorum yazacak kadar veri yok.'**
  String get pyzVeriYok;

  /// Yorumun yazıldığı gün ve bir sonraki dönemin açılacağı gün.
  ///
  /// In tr, this message translates to:
  /// **'{yazildi} tarihinde yazıldı · sıradaki yorum {siradaki}'**
  String pyzMeta(String yazildi, String siradaki);

  /// No description provided for @pyzUyari.
  ///
  /// In tr, this message translates to:
  /// **'Yatırım tavsiyesi değildir. Bu yorum yapay zekâ tarafından, yalnız geçmiş verine bakılarak otomatik yazılır. Sayılar uygulamanın hesabından gelir; yine de hata olabilir.'**
  String get pyzUyari;

  /// No description provided for @pyzRizaBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ yorumunu aç'**
  String get pyzRizaBaslik;

  /// No description provided for @pyzRizaMetin.
  ///
  /// In tr, this message translates to:
  /// **'Yorum için portföyünün ve varlıklarının yüzdeleri (varlık payları, getiriler, düşüşler, oynaklık, enflasyon ve piyasa kıyasları) sunucumuz üzerinden Anthropic\'e (ABD) gönderilir. Tutar, adet, adın ve e-postan gönderilmez. İstediğin zaman bu karttan kapatabilirsin; kapatınca yazılmış yorumlar silinir.'**
  String get pyzRizaMetin;

  /// No description provided for @pyzRizaUyari.
  ///
  /// In tr, this message translates to:
  /// **'Yorum geçmişi anlatır; al, sat ya da tut önerisi içermez.'**
  String get pyzRizaUyari;

  /// No description provided for @pyzKatiliyorum.
  ///
  /// In tr, this message translates to:
  /// **'Katılıyorum'**
  String get pyzKatiliyorum;

  /// No description provided for @pyzSimdiDegil.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi değil'**
  String get pyzSimdiDegil;

  /// No description provided for @pyzKapat.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ yorumunu kapat'**
  String get pyzKapat;

  /// No description provided for @pyzKapatOnay.
  ///
  /// In tr, this message translates to:
  /// **'Yazılmış yorumların silinir ve portföy yüzdelerin artık gönderilmez.'**
  String get pyzKapatOnay;

  /// No description provided for @pyzHataKota.
  ///
  /// In tr, this message translates to:
  /// **'Günlük yorum hakkın doldu, birkaç saat sonra yeniden dene.'**
  String get pyzHataKota;

  /// Günlük AI yorum hakkı (son 24 saat) doldu; sunucunun söylediği açılış anı. saat: '21:40' ya da '14 Kas 09:12'.
  ///
  /// In tr, this message translates to:
  /// **'Günlük yorum hakkın doldu, {saat} itibarıyla yeniden deneyebilirsin.'**
  String pyzHataKotaSaat(String saat);

  /// No description provided for @pyzHataKotaAy.
  ///
  /// In tr, this message translates to:
  /// **'Bu ayki yorum hakkın doldu, gelecek ay yeniden dene.'**
  String get pyzHataKotaAy;

  /// Ortak aylık AI maliyet tavanı doldu (kişisel hak değil). tarih: '1 Aralık'.
  ///
  /// In tr, this message translates to:
  /// **'Yorumlar bu ay için geçici olarak durdu, {tarih} itibarıyla yeniden açılır.'**
  String pyzHataTavan(String tarih);

  /// No description provided for @pyzHataRed.
  ///
  /// In tr, this message translates to:
  /// **'Yorum şu an hazırlanamadı. Biraz sonra yeniden dene.'**
  String get pyzHataRed;

  /// No description provided for @pyzHataKapali.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ yorumu şu an kullanılamıyor.'**
  String get pyzHataKapali;

  /// No description provided for @pyzHataGenel.
  ///
  /// In tr, this message translates to:
  /// **'Yorum alınamadı. Bağlantını kontrol edip yeniden dene.'**
  String get pyzHataGenel;

  /// No description provided for @pyzKilit.
  ///
  /// In tr, this message translates to:
  /// **'Portföyünü yapay zekâyla yorumlamak Premium\'da.'**
  String get pyzKilit;

  /// No description provided for @pyzKilitVarlik.
  ///
  /// In tr, this message translates to:
  /// **'{varlik} için bu dönemin yorumu Premium\'da.'**
  String pyzKilitVarlik(String varlik);

  /// Ücretsiz hesapta kilitli AI yorum kartı; dönem değişimi cihazda hesaplanır. donem: hafta|ay, yuzde: '%3,2', yon: artti|azaldi.
  ///
  /// In tr, this message translates to:
  /// **'{donem, select, hafta{Geçen hafta} other{Geçen ay}} portföyün {yuzde} {yon, select, artti{arttı} other{azaldı}} · nedenini yapay zekâ Premium\'da anlatır.'**
  String pyzKilitOzet(String donem, String yuzde, String yon);

  /// pyzKilitOzet + dönemi en çok etkileyen varlık. varlik: 'THYAO'.
  ///
  /// In tr, this message translates to:
  /// **'{donem, select, hafta{Geçen hafta} other{Geçen ay}} portföyün {yuzde} {yon, select, artti{arttı} other{azaldı}}, en çok {varlik} etkiledi · nedenini yapay zekâ Premium\'da anlatır.'**
  String pyzKilitOzetEtkili(
      String donem, String yuzde, String yon, String varlik);

  /// No description provided for @pyzDonemSecici.
  ///
  /// In tr, this message translates to:
  /// **'Yorum dönemi'**
  String get pyzDonemSecici;

  /// AI yorum kartında seçili dönem sekmesi. donem: '3A'.
  ///
  /// In tr, this message translates to:
  /// **'Seçili ({donem})'**
  String pyzSecili(String donem);

  /// AI yorum kartı, seçili dönem açıklaması. aralik: '14 Tem - 14 Eki'.
  ///
  /// In tr, this message translates to:
  /// **'Seçili dönemde ({aralik}) portföyünde ne olduğunu; enflasyon, dolar, altın ve BIST 100 ile kıyaslayarak bir ekonomist gözüyle anlatır.'**
  String pyzSeciliAciklama(String aralik);

  /// No description provided for @seviyeDestek.
  ///
  /// In tr, this message translates to:
  /// **'Destek'**
  String get seviyeDestek;

  /// No description provided for @seviyeDirenc.
  ///
  /// In tr, this message translates to:
  /// **'Direnç'**
  String get seviyeDirenc;

  /// No description provided for @seviyeIcinde.
  ///
  /// In tr, this message translates to:
  /// **'Fiyatın bulunduğu bölge'**
  String get seviyeIcinde;

  /// Destek/direnç bölgesinde dönem içinde fiyatın kaç kez döndüğü.
  ///
  /// In tr, this message translates to:
  /// **'{n, plural, other{dönemde {n} kez dönülmüş}}'**
  String seviyeTemas(int n);

  /// Ekran okuyucu için bölge satırı.
  ///
  /// In tr, this message translates to:
  /// **'{ad}: {aralik}, dönemde {n} kez dönülmüş'**
  String seviyeSatiri(String ad, String aralik, int n);

  /// Varlık detayı AI yorum kartı açıklaması. aralik: '14 Tem - 14 Eki'.
  ///
  /// In tr, this message translates to:
  /// **'Seçili dönemde ({aralik}) bu varlıkta ne olduğunu; portföyündeki yeri, enflasyon, dolar, altın ve BIST 100 ile kıyaslayarak anlatır.'**
  String pyzVarlikAciklama(String aralik);

  /// Seçili dönem GÜNLÜK iken AI yorum kartı.
  ///
  /// In tr, this message translates to:
  /// **'Gün içi dönem yorumlanmaz. Yukarıdaki seçiciden 1H ya da daha uzun bir dönem seç.'**
  String get pyzGunIci;

  /// No description provided for @pyzYilBasiErken.
  ///
  /// In tr, this message translates to:
  /// **'Yılın ilk haftasında yıl başı yorumu yazılmaz. Geçen yılı okumak için yukarıdan 1Y\'yi seç.'**
  String get pyzYilBasiErken;

  /// Seçili dönem yorumunun yazıldığı saat.
  ///
  /// In tr, this message translates to:
  /// **'Bugün saat {saat} itibarıyla yazıldı · yarın yeni pencereyle yeniden yazılabilir'**
  String pyzSeciliMeta(String saat);

  /// Varlık yorumu yazıldıktan sonra alım/satım olduysa.
  ///
  /// In tr, this message translates to:
  /// **'Bu varlıktaki miktarın yorum yazıldıktan sonra değişti.'**
  String get pyzVarlikEskidi;

  /// No description provided for @pwdZirveEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Zirve'**
  String get pwdZirveEtiket;

  /// No description provided for @pwdZirveBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Zirvedeki portföyler neye yatırıyor, varlık varlık gör.'**
  String get pwdZirveBaslik;

  /// No description provided for @prmZirveUcretsiz.
  ///
  /// In tr, this message translates to:
  /// **'Kendi sıran'**
  String get prmZirveUcretsiz;

  /// No description provided for @prmZirvePremium.
  ///
  /// In tr, this message translates to:
  /// **'1. portföyün dağılımı + örtüşme'**
  String get prmZirvePremium;

  /// No description provided for @vkSeritSayi.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 varlıkta bilgi eksik} other{{count} varlıkta bilgi eksik}}'**
  String vkSeritSayi(int count);

  /// No description provided for @vkSeritAlt.
  ///
  /// In tr, this message translates to:
  /// **'Dokun, sırayla tamamlayalım'**
  String get vkSeritAlt;

  /// No description provided for @vkSeritKapat.
  ///
  /// In tr, this message translates to:
  /// **'Bilgi eksik satırını kapat'**
  String get vkSeritKapat;

  /// No description provided for @vkAlisFiyatiEksik.
  ///
  /// In tr, this message translates to:
  /// **'Alış fiyatı eksik'**
  String get vkAlisFiyatiEksik;

  /// No description provided for @vkFiyatGunOnce.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{Fiyat 1 gün önce girildi} other{Fiyat {count} gün önce girildi}}'**
  String vkFiyatGunOnce(int count);

  /// No description provided for @vkFiyatAyOnce.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{Fiyat 1 ay önce girildi} other{Fiyat {count} ay önce girildi}}'**
  String vkFiyatAyOnce(int count);

  /// No description provided for @vkFiyatYildanEski.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat 1 yıldan eski'**
  String get vkFiyatYildanEski;

  /// Fonun gösterilen fiyatı bugünün değilse fiyatın günü (Fiyat 30 Eki)
  ///
  /// In tr, this message translates to:
  /// **'Fiyat {tarih}'**
  String fundPriceDate(String tarih);

  /// No description provided for @fundPriceYesterday.
  ///
  /// In tr, this message translates to:
  /// **'Dünkü fiyat'**
  String get fundPriceYesterday;

  /// No description provided for @fundPriceOfDay.
  ///
  /// In tr, this message translates to:
  /// **'{gun} fiyatı'**
  String fundPriceOfDay(String gun);

  /// Tutarla bugün alınan fonun adedi dünkü fiyatla; alım gününün TEFAS fiyatı yarın gelir
  ///
  /// In tr, this message translates to:
  /// **'Fiyat yarın kesinleşir'**
  String get fonFiyatYarinKesinlesir;

  /// No description provided for @fonAlimOneri.
  ///
  /// In tr, this message translates to:
  /// **'Yeni fiyatla adet {adet} olur'**
  String fonAlimOneri(String adet);

  /// No description provided for @fonAlimOneriSemantik.
  ///
  /// In tr, this message translates to:
  /// **'Yeni fiyatla adet {adet} olur. Güncellemek için dokun.'**
  String fonAlimOneriSemantik(String adet);

  /// No description provided for @fonAlimYokSay.
  ///
  /// In tr, this message translates to:
  /// **'Yok say'**
  String get fonAlimYokSay;

  /// No description provided for @vkFiyatBaslik.
  ///
  /// In tr, this message translates to:
  /// **'{name} güncel fiyatı'**
  String vkFiyatBaslik(String name);

  /// No description provided for @vkFiyatAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Bu varlığın fiyatını sen giriyorsun; toplamın bu sayıyla hesaplanır. Son girdiğin fiyat {date} tarihli.'**
  String vkFiyatAciklama(String date);

  /// No description provided for @vkHepsiTamam.
  ///
  /// In tr, this message translates to:
  /// **'Bilgiler tamam, toplamın güncel.'**
  String get vkHepsiTamam;

  /// No description provided for @vkFiyatGelmiyor.
  ///
  /// In tr, this message translates to:
  /// **'Fiyatı {gun} gündür gelmiyor'**
  String vkFiyatGelmiyor(int gun);

  /// No description provided for @vkFiyatGelmiyorBaslik.
  ///
  /// In tr, this message translates to:
  /// **'{name} fiyatı gelmiyor'**
  String vkFiyatGelmiyorBaslik(String name);

  /// No description provided for @vkFiyatGelmiyorAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Fon kapanmış ya da başka fonla birleşmiş olabilir. Elle fiyat girebilir ya da satış kaydedebilirsin.'**
  String get vkFiyatGelmiyorAciklama;

  /// No description provided for @onerAlarmBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat alarmı kur'**
  String get onerAlarmBaslik;

  /// No description provided for @onerAlarmAlt.
  ///
  /// In tr, this message translates to:
  /// **'Bir varlığın belirlediğin fiyata gelince haber verelim'**
  String get onerAlarmAlt;

  /// No description provided for @onerTakipBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Almadan önce takibe al'**
  String get onerTakipBaslik;

  /// No description provided for @onerTakipAlt.
  ///
  /// In tr, this message translates to:
  /// **'Merak ettiğin hisse ve fonları portföye eklemeden izle'**
  String get onerTakipAlt;

  /// No description provided for @onerOrtakBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Ortak ekle, birlikte izleyin'**
  String get onerOrtakBaslik;

  /// No description provided for @onerOrtakAlt.
  ///
  /// In tr, this message translates to:
  /// **'Eşinin ya da ailenin portföyünü seninkiyle tek ekranda gör'**
  String get onerOrtakAlt;

  /// No description provided for @onerZirveBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Zirvedeki portföylerde ne var?'**
  String get onerZirveBaslik;

  /// No description provided for @onerZirveAlt.
  ///
  /// In tr, this message translates to:
  /// **'En iyi getiren portföylerin varlık dağılımına göz at'**
  String get onerZirveAlt;

  /// No description provided for @onerKapat.
  ///
  /// In tr, this message translates to:
  /// **'Bu öneriyi gizle'**
  String get onerKapat;

  /// No description provided for @sigBugun.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get sigBugun;

  /// No description provided for @sigYarin.
  ///
  /// In tr, this message translates to:
  /// **'Yarın'**
  String get sigYarin;

  /// No description provided for @sigTcmb.
  ///
  /// In tr, this message translates to:
  /// **'{gun}: TCMB faiz kararı'**
  String sigTcmb(String gun);

  /// No description provided for @sigFomc.
  ///
  /// In tr, this message translates to:
  /// **'{gun}: Fed faiz kararı'**
  String sigFomc(String gun);

  /// No description provided for @sigTemettu.
  ///
  /// In tr, this message translates to:
  /// **'{gun}: {kod} temettü günü'**
  String sigTemettu(String gun, String kod);

  /// No description provided for @sigTcmbAlt.
  ///
  /// In tr, this message translates to:
  /// **'Para Politikası Kurulu, karar 14:00\'te'**
  String get sigTcmbAlt;

  /// No description provided for @sigFomcAlt.
  ///
  /// In tr, this message translates to:
  /// **'ABD Merkez Bankası, karar Türkiye saatiyle akşam'**
  String get sigFomcAlt;

  /// No description provided for @sigTemettuAlt.
  ///
  /// In tr, this message translates to:
  /// **'Geçen yıl bu gün dağıttı; bu yılın günü farklı olabilir'**
  String get sigTemettuAlt;

  /// No description provided for @sigSayfaBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşan günler'**
  String get sigSayfaBaslik;

  /// No description provided for @sigSayfaNot.
  ///
  /// In tr, this message translates to:
  /// **'Önümüzdeki {gun} gün. Faiz kararı günleri resmî takvimlerden, temettü günleri geçen yılın hak günlerinden. Sonuç tahmini yapılmaz.'**
  String sigSayfaNot(int gun);

  /// No description provided for @sigKapat.
  ///
  /// In tr, this message translates to:
  /// **'Bu günü gizle'**
  String get sigKapat;

  /// No description provided for @sigBos.
  ///
  /// In tr, this message translates to:
  /// **'Önümüzdeki iki haftada gösterilecek gün kalmadı.'**
  String get sigBos;

  /// No description provided for @ziBaslikUpper.
  ///
  /// In tr, this message translates to:
  /// **'Fonların içinde ne var'**
  String get ziBaslikUpper;

  /// No description provided for @ziOzetHisse.
  ///
  /// In tr, this message translates to:
  /// **'Hisse payı listede {gorunen}, fonların içindekilerle birlikte {gercek}.'**
  String ziOzetHisse(String gorunen, String gercek);

  /// No description provided for @ziDogrudan.
  ///
  /// In tr, this message translates to:
  /// **'Kendi aldığı'**
  String get ziDogrudan;

  /// No description provided for @ziBilinmeyen.
  ///
  /// In tr, this message translates to:
  /// **'İçi bilinmeyen fonlar'**
  String get ziBilinmeyen;

  /// No description provided for @ziBilinmeyenAlt.
  ///
  /// In tr, this message translates to:
  /// **'Bu fonlar içeriğini yayımlamıyor ya da payı %1\'in altında'**
  String get ziBilinmeyenAlt;

  /// No description provided for @ziKaynak.
  ///
  /// In tr, this message translates to:
  /// **'Fonların içi TEFAS\'ın günlük raporundan, {tarih}. Fonun tek tek hangi hisseleri aldığı değil, ne tür varlıklara yatırım yaptığı gösterilir.'**
  String ziKaynak(String tarih);

  /// No description provided for @ziKilitBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Fonların içi'**
  String get ziKilitBaslik;

  /// No description provided for @ziKilitGovde.
  ///
  /// In tr, this message translates to:
  /// **'Zirvedeki portföyün fonları ve BES\'i açılınca parası gerçekte nerede duruyor: hisse, tahvil, altın, döviz, kripto… TEFAS\'ın günlük dağılımından.'**
  String get ziKilitGovde;

  /// No description provided for @ziKilitSatir.
  ///
  /// In tr, this message translates to:
  /// **'Fonların içi Premium\'da'**
  String get ziKilitSatir;

  /// No description provided for @ziSatirEtiket.
  ///
  /// In tr, this message translates to:
  /// **'{ad} {pay}. {kaynaklar}'**
  String ziSatirEtiket(String ad, String pay, String kaynaklar);

  /// No description provided for @ziAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Fonlar ve BES kendi içinde neye yatırım yapıyorsa o paya eklendi. Satırın altında payın nereden geldiği yazar.'**
  String get ziAciklama;

  /// No description provided for @ziGrupBistHisse.
  ///
  /// In tr, this message translates to:
  /// **'Türkiye hisseleri'**
  String get ziGrupBistHisse;

  /// No description provided for @ziGrupYabanciHisse.
  ///
  /// In tr, this message translates to:
  /// **'Yurt dışı hisseleri'**
  String get ziGrupYabanciHisse;

  /// No description provided for @ziGrupTahvil.
  ///
  /// In tr, this message translates to:
  /// **'Tahvil ve bono (TL)'**
  String get ziGrupTahvil;

  /// No description provided for @ziGrupDovizTahvil.
  ///
  /// In tr, this message translates to:
  /// **'Döviz cinsi tahvil'**
  String get ziGrupDovizTahvil;

  /// No description provided for @ziGrupNakit.
  ///
  /// In tr, this message translates to:
  /// **'Mevduat ve nakit'**
  String get ziGrupNakit;

  /// No description provided for @ziGrupAltin.
  ///
  /// In tr, this message translates to:
  /// **'Altın ve gümüş'**
  String get ziGrupAltin;

  /// No description provided for @ziGrupFon.
  ///
  /// In tr, this message translates to:
  /// **'Başka fonlar'**
  String get ziGrupFon;

  /// No description provided for @ziGrupGayrimenkul.
  ///
  /// In tr, this message translates to:
  /// **'Gayrimenkul'**
  String get ziGrupGayrimenkul;

  /// No description provided for @ziGrupDiger.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get ziGrupDiger;

  /// No description provided for @ziGrupDoviz.
  ///
  /// In tr, this message translates to:
  /// **'Döviz'**
  String get ziGrupDoviz;

  /// No description provided for @ziGrupKripto.
  ///
  /// In tr, this message translates to:
  /// **'Kripto'**
  String get ziGrupKripto;

  /// No description provided for @ziGrupEmtia.
  ///
  /// In tr, this message translates to:
  /// **'Emtia'**
  String get ziGrupEmtia;

  /// No description provided for @biKapaliBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler kapalı'**
  String get biKapaliBaslik;

  /// No description provided for @biKapaliAlt.
  ///
  /// In tr, this message translates to:
  /// **'Alarm ya da sinyal çalınca sana haber veremeyiz.'**
  String get biKapaliAlt;

  /// No description provided for @biAyarlariAc.
  ///
  /// In tr, this message translates to:
  /// **'Ayarları aç'**
  String get biAyarlariAc;

  /// No description provided for @biAyarlariAcSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Telefon ayarlarında Sandık bildirimlerini aç'**
  String get biAyarlariAcSemantics;

  /// No description provided for @pwnBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Premium\'u şimdilik neden almadın?'**
  String get pwnBaslik;

  /// No description provided for @pwnAlt.
  ///
  /// In tr, this message translates to:
  /// **'Tek dokunuş yeter, kararını değiştirmez.'**
  String get pwnAlt;

  /// No description provided for @pwnFiyat.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat yüksek geldi'**
  String get pwnFiyat;

  /// No description provided for @pwnGerekYok.
  ///
  /// In tr, this message translates to:
  /// **'Şimdilik gerek duymuyorum'**
  String get pwnGerekYok;

  /// No description provided for @pwnSonra.
  ///
  /// In tr, this message translates to:
  /// **'Sonra bakacağım'**
  String get pwnSonra;

  /// No description provided for @hsnSoru.
  ///
  /// In tr, this message translates to:
  /// **'İstersen neden ayrıldığını söyle'**
  String get hsnSoru;

  /// No description provided for @hsnKullanmiyorum.
  ///
  /// In tr, this message translates to:
  /// **'Artık kullanmıyorum'**
  String get hsnKullanmiyorum;

  /// No description provided for @hsnEksikOzellik.
  ///
  /// In tr, this message translates to:
  /// **'Aradığım özellik yok'**
  String get hsnEksikOzellik;

  /// No description provided for @hsnFiyatSorunu.
  ///
  /// In tr, this message translates to:
  /// **'Fiyatlar yanlış ya da geç'**
  String get hsnFiyatSorunu;

  /// No description provided for @hsnBaskaUygulama.
  ///
  /// In tr, this message translates to:
  /// **'Başka uygulamaya geçtim'**
  String get hsnBaskaUygulama;

  /// No description provided for @tegKapat.
  ///
  /// In tr, this message translates to:
  /// **'Tam ekrandan çık'**
  String get tegKapat;

  /// No description provided for @tegAracImlec.
  ///
  /// In tr, this message translates to:
  /// **'İmleç'**
  String get tegAracImlec;

  /// No description provided for @tegAracTrend.
  ///
  /// In tr, this message translates to:
  /// **'Trend çizgisi'**
  String get tegAracTrend;

  /// No description provided for @tegAracIsin.
  ///
  /// In tr, this message translates to:
  /// **'Işın'**
  String get tegAracIsin;

  /// No description provided for @tegAracYatay.
  ///
  /// In tr, this message translates to:
  /// **'Yatay çizgi'**
  String get tegAracYatay;

  /// No description provided for @tegAracYatayIsin.
  ///
  /// In tr, this message translates to:
  /// **'Yatay ışın'**
  String get tegAracYatayIsin;

  /// No description provided for @tegAracKutu.
  ///
  /// In tr, this message translates to:
  /// **'Dikdörtgen'**
  String get tegAracKutu;

  /// No description provided for @tegMiknatis.
  ///
  /// In tr, this message translates to:
  /// **'Mıknatıs: çizimi mumun açılış, yüksek, düşük ya da kapanışına yapıştır'**
  String get tegMiknatis;

  /// No description provided for @tegMiknatisAcik.
  ///
  /// In tr, this message translates to:
  /// **'Mıknatıs açık'**
  String get tegMiknatisAcik;

  /// No description provided for @tegMiknatisKapali.
  ///
  /// In tr, this message translates to:
  /// **'Mıknatıs kapalı'**
  String get tegMiknatisKapali;

  /// No description provided for @tegGeriAl.
  ///
  /// In tr, this message translates to:
  /// **'Geri al'**
  String get tegGeriAl;

  /// No description provided for @tegHepsiniSil.
  ///
  /// In tr, this message translates to:
  /// **'Bu grafikteki tüm çizimleri sil'**
  String get tegHepsiniSil;

  /// No description provided for @tegCizimiSil.
  ///
  /// In tr, this message translates to:
  /// **'Çizimi sil'**
  String get tegCizimiSil;

  /// No description provided for @tegIpucuTek.
  ///
  /// In tr, this message translates to:
  /// **'Grafiğe dokun'**
  String get tegIpucuTek;

  /// No description provided for @tegIpucuIki.
  ///
  /// In tr, this message translates to:
  /// **'İki noktaya dokun ya da sürükle'**
  String get tegIpucuIki;

  /// No description provided for @tegIpucuIkinci.
  ///
  /// In tr, this message translates to:
  /// **'İkinci noktaya dokun'**
  String get tegIpucuIkinci;

  /// No description provided for @tegCizildi.
  ///
  /// In tr, this message translates to:
  /// **'Çizildi. Seçip taşıyabilir ya da silebilirsin'**
  String get tegCizildi;

  /// No description provided for @tegSilindi.
  ///
  /// In tr, this message translates to:
  /// **'Çizim silindi'**
  String get tegSilindi;

  /// No description provided for @tegHepsiSilindi.
  ///
  /// In tr, this message translates to:
  /// **'Çizimler silindi. Geri al ile geri getirebilirsin'**
  String get tegHepsiSilindi;

  /// No description provided for @tegGeriYok.
  ///
  /// In tr, this message translates to:
  /// **'Geri alınacak bir şey yok'**
  String get tegGeriYok;

  /// No description provided for @tegSilinecekYok.
  ///
  /// In tr, this message translates to:
  /// **'Silinecek çizim yok'**
  String get tegSilinecekYok;

  /// No description provided for @tegGorunumSifir.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm sıfırlandı'**
  String get tegGorunumSifir;

  /// No description provided for @tegYuklenemedi.
  ///
  /// In tr, this message translates to:
  /// **'Mumlar yüklenemedi. Tekrar denemek için dokun.'**
  String get tegYuklenemedi;

  /// No description provided for @tegMumaGec.
  ///
  /// In tr, this message translates to:
  /// **'Mum grafiğe geç'**
  String get tegMumaGec;

  /// No description provided for @tegCizgiyeGec.
  ///
  /// In tr, this message translates to:
  /// **'Çizgi grafiğe geç'**
  String get tegCizgiyeGec;

  /// No description provided for @tegGrafikSemantik.
  ///
  /// In tr, this message translates to:
  /// **'{ad}, {aralik} grafik. Son {fiyat}. {sayi} çizim.'**
  String tegGrafikSemantik(String ad, String aralik, String fiyat, int sayi);

  /// No description provided for @periodNotEnoughData.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönem için yeterli veri yok'**
  String get periodNotEnoughData;

  /// No description provided for @periodCoverage.
  ///
  /// In tr, this message translates to:
  /// **'son {sure} (veri bu kadar)'**
  String periodCoverage(String sure);

  /// No description provided for @durationDaysN.
  ///
  /// In tr, this message translates to:
  /// **'{n} gün'**
  String durationDaysN(int n);

  /// No description provided for @durationMonthsN.
  ///
  /// In tr, this message translates to:
  /// **'{n} ay'**
  String durationMonthsN(int n);

  /// No description provided for @softUpdateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni sürüm hazır'**
  String get softUpdateTitle;

  /// No description provided for @softUpdateBody.
  ///
  /// In tr, this message translates to:
  /// **'Son düzeltmeler ve yenilikler için mağazadan güncelle.'**
  String get softUpdateBody;

  /// No description provided for @softUpdateDismiss.
  ///
  /// In tr, this message translates to:
  /// **'Şimdilik kapat'**
  String get softUpdateDismiss;

  /// No description provided for @alertCostBreakEven.
  ///
  /// In tr, this message translates to:
  /// **'Maliyetim'**
  String get alertCostBreakEven;

  /// No description provided for @alertCostPct.
  ///
  /// In tr, this message translates to:
  /// **'Maliyet {pct}'**
  String alertCostPct(String pct);

  /// No description provided for @alertCostBreakEvenSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Hedefi maliyetine ayarla'**
  String get alertCostBreakEvenSemantics;

  /// No description provided for @alertCostPctSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Hedef maliyetin {sign} yüzde {pct}'**
  String alertCostPctSemantics(String sign, int pct);

  /// No description provided for @alertYil52Zirve.
  ///
  /// In tr, this message translates to:
  /// **'52 hafta zirvesi {fiyat}'**
  String alertYil52Zirve(String fiyat);

  /// No description provided for @alertYil52Dip.
  ///
  /// In tr, this message translates to:
  /// **'52 hafta dibi {fiyat}'**
  String alertYil52Dip(String fiyat);

  /// No description provided for @alertYil52ZirveSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Hedefi 52 hafta zirvesine ayarla: {fiyat}'**
  String alertYil52ZirveSemantics(String fiyat);

  /// No description provided for @alertYil52DipSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Hedefi 52 hafta dibine ayarla: {fiyat}'**
  String alertYil52DipSemantics(String fiyat);

  /// No description provided for @alarmModFiyat.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat'**
  String get alarmModFiyat;

  /// No description provided for @alarmModYuzde.
  ///
  /// In tr, this message translates to:
  /// **'Günlük yüzde'**
  String get alarmModYuzde;

  /// No description provided for @alarmYuzdeEsikBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Bugün ne kadar oynarsa?'**
  String get alarmYuzdeEsikBaslik;

  /// No description provided for @alarmYuzdeEsikSemantik.
  ///
  /// In tr, this message translates to:
  /// **'Günlük yüzde {n} eşiği'**
  String alarmYuzdeEsikSemantik(int n);

  /// No description provided for @alarmYuzdeYonBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Hangi yöne?'**
  String get alarmYuzdeYonBaslik;

  /// No description provided for @alarmYonDusus.
  ///
  /// In tr, this message translates to:
  /// **'Düşerse'**
  String get alarmYonDusus;

  /// No description provided for @alarmYonYukselis.
  ///
  /// In tr, this message translates to:
  /// **'Yükselirse'**
  String get alarmYonYukselis;

  /// No description provided for @alarmYonIkisi.
  ///
  /// In tr, this message translates to:
  /// **'İkisi de'**
  String get alarmYonIkisi;

  /// No description provided for @alarmYuzdeOzetDusus.
  ///
  /// In tr, this message translates to:
  /// **'{name} bugün %{pct} düşerse haber vereceğiz.'**
  String alarmYuzdeOzetDusus(String name, int pct);

  /// No description provided for @alarmYuzdeOzetYukselis.
  ///
  /// In tr, this message translates to:
  /// **'{name} bugün %{pct} yükselirse haber vereceğiz.'**
  String alarmYuzdeOzetYukselis(String name, int pct);

  /// No description provided for @alarmYuzdeOzetIkisi.
  ///
  /// In tr, this message translates to:
  /// **'{name} bugün %{pct} düşer ya da yükselirse haber vereceğiz.'**
  String alarmYuzdeOzetIkisi(String name, int pct);

  /// No description provided for @alarmYuzdeGundeBir.
  ///
  /// In tr, this message translates to:
  /// **'Günde en çok bir kez çalar; ertesi gün kendiliğinden yeniden kurulur.'**
  String get alarmYuzdeGundeBir;

  /// No description provided for @yuzdeAlarmEtiketDusus.
  ///
  /// In tr, this message translates to:
  /// **'Günlük %{pct} düşüş'**
  String yuzdeAlarmEtiketDusus(String pct);

  /// No description provided for @yuzdeAlarmEtiketYukselis.
  ///
  /// In tr, this message translates to:
  /// **'Günlük %{pct} yükseliş'**
  String yuzdeAlarmEtiketYukselis(String pct);

  /// No description provided for @yuzdeAlarmEtiketIkisi.
  ///
  /// In tr, this message translates to:
  /// **'Günlük %{pct} hareket'**
  String yuzdeAlarmEtiketIkisi(String pct);

  /// No description provided for @yuzdeAlarmKuruldu.
  ///
  /// In tr, this message translates to:
  /// **'{name} için alarm kuruldu: {etiket}'**
  String yuzdeAlarmKuruldu(String name, String etiket);

  /// No description provided for @yuzdeAlarmSilSoru.
  ///
  /// In tr, this message translates to:
  /// **'{etiket} alarmı silinsin mi? Her gün yeniden kurulmayı bırakır.'**
  String yuzdeAlarmSilSoru(String etiket);

  /// No description provided for @yuzdeCipBugunCaldi.
  ///
  /// In tr, this message translates to:
  /// **'{etiket} · bugün çaldı'**
  String yuzdeCipBugunCaldi(String etiket);

  /// No description provided for @yuzdeAlarmHerGun.
  ///
  /// In tr, this message translates to:
  /// **'{etiket} · her gün'**
  String yuzdeAlarmHerGun(String etiket);

  /// No description provided for @yuzdeAlarmBugunCaldi.
  ///
  /// In tr, this message translates to:
  /// **'Bugün çaldı · {pct} · yarın yeniden kurulur'**
  String yuzdeAlarmBugunCaldi(String pct);

  /// No description provided for @notifTypeAlarm.
  ///
  /// In tr, this message translates to:
  /// **'Alarm'**
  String get notifTypeAlarm;

  /// No description provided for @ortakPortfoySatirAlt.
  ///
  /// In tr, this message translates to:
  /// **'Bir yakınınla portföyünü tek ekranda birleştir'**
  String get ortakPortfoySatirAlt;

  /// No description provided for @ortakPortfoyKartBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Ortak portföy'**
  String get ortakPortfoyKartBaslik;

  /// No description provided for @notifOpenAction.
  ///
  /// In tr, this message translates to:
  /// **'Aç'**
  String get notifOpenAction;

  /// No description provided for @notifExpandHint.
  ///
  /// In tr, this message translates to:
  /// **'Tamamını göster'**
  String get notifExpandHint;

  /// No description provided for @notifCollapseHint.
  ///
  /// In tr, this message translates to:
  /// **'Daralt'**
  String get notifCollapseHint;

  /// No description provided for @alarmTileBody.
  ///
  /// In tr, this message translates to:
  /// **'{price} · hedef {target}'**
  String alarmTileBody(String price, String target);

  /// No description provided for @alarmTileOneShot.
  ///
  /// In tr, this message translates to:
  /// **'Tek seferlik alarmdı, kapatıldı. Yeniden kurmak için varlığı aç.'**
  String get alarmTileOneShot;

  /// No description provided for @alarmModGosterge.
  ///
  /// In tr, this message translates to:
  /// **'Gösterge'**
  String get alarmModGosterge;

  /// No description provided for @alarmDuzenlemekIcinPremium.
  ///
  /// In tr, this message translates to:
  /// **'Düzenlemek için Premium'**
  String get alarmDuzenlemekIcinPremium;

  /// No description provided for @alarmPremiumGerekli.
  ///
  /// In tr, this message translates to:
  /// **'Premium gerekir'**
  String get alarmPremiumGerekli;

  /// No description provided for @gostergeBbUst.
  ///
  /// In tr, this message translates to:
  /// **'Bollinger üst'**
  String get gostergeBbUst;

  /// No description provided for @gostergeBbAlt.
  ///
  /// In tr, this message translates to:
  /// **'Bollinger alt'**
  String get gostergeBbAlt;

  /// No description provided for @gostergeBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Hangi gösterge?'**
  String get gostergeBaslik;

  /// No description provided for @gostergeYonYukari.
  ///
  /// In tr, this message translates to:
  /// **'Yukarı keserse'**
  String get gostergeYonYukari;

  /// No description provided for @gostergeYonAsagi.
  ///
  /// In tr, this message translates to:
  /// **'Aşağı keserse'**
  String get gostergeYonAsagi;

  /// No description provided for @gostergeOzetYukari.
  ///
  /// In tr, this message translates to:
  /// **'{name} fiyatı {gosterge} çizgisini yukarı keserse haber vereceğiz.'**
  String gostergeOzetYukari(String name, String gosterge);

  /// No description provided for @gostergeOzetAsagi.
  ///
  /// In tr, this message translates to:
  /// **'{name} fiyatı {gosterge} çizgisini aşağı keserse haber vereceğiz.'**
  String gostergeOzetAsagi(String name, String gosterge);

  /// No description provided for @gostergeOzetIkisi.
  ///
  /// In tr, this message translates to:
  /// **'{name} fiyatı {gosterge} çizgisini hangi yöne keserse haber vereceğiz.'**
  String gostergeOzetIkisi(String name, String gosterge);

  /// No description provided for @gostergeNot.
  ///
  /// In tr, this message translates to:
  /// **'Günlük kapanışlarla hesaplanır, bugün için canlı fiyat kullanılır (Bollinger 20 gün, 2σ). Tek seferliktir: çalınca kapanır.'**
  String get gostergeNot;

  /// No description provided for @gostergeAlarmEtiketYukari.
  ///
  /// In tr, this message translates to:
  /// **'{gosterge} · yukarı keserse'**
  String gostergeAlarmEtiketYukari(String gosterge);

  /// No description provided for @gostergeAlarmEtiketAsagi.
  ///
  /// In tr, this message translates to:
  /// **'{gosterge} · aşağı keserse'**
  String gostergeAlarmEtiketAsagi(String gosterge);

  /// No description provided for @gostergeAlarmEtiketIkisi.
  ///
  /// In tr, this message translates to:
  /// **'{gosterge} · keserse'**
  String gostergeAlarmEtiketIkisi(String gosterge);

  /// No description provided for @gostergeAlarmKuruldu.
  ///
  /// In tr, this message translates to:
  /// **'{name} için alarm kuruldu: {etiket}'**
  String gostergeAlarmKuruldu(String name, String etiket);

  /// No description provided for @cizimAlarmEtiketUst.
  ///
  /// In tr, this message translates to:
  /// **'Çizgi alarmı · üstüne çıkınca'**
  String get cizimAlarmEtiketUst;

  /// No description provided for @cizimAlarmEtiketAlt.
  ///
  /// In tr, this message translates to:
  /// **'Çizgi alarmı · altına inince'**
  String get cizimAlarmEtiketAlt;

  /// No description provided for @cizimAlarmEtiketIkisi.
  ///
  /// In tr, this message translates to:
  /// **'Çizgi alarmı · kesince'**
  String get cizimAlarmEtiketIkisi;

  /// No description provided for @tegAlarmKur.
  ///
  /// In tr, this message translates to:
  /// **'Bu çizgiye alarm kur'**
  String get tegAlarmKur;

  /// No description provided for @tegAlarmKurPremium.
  ///
  /// In tr, this message translates to:
  /// **'Çizgi alarmı kur (Premium)'**
  String get tegAlarmKurPremium;

  /// No description provided for @tegAlarmKaldir.
  ///
  /// In tr, this message translates to:
  /// **'Çizgi alarmını kaldır'**
  String get tegAlarmKaldir;

  /// No description provided for @tegAlarmKaldirildi.
  ///
  /// In tr, this message translates to:
  /// **'Çizgi alarmı kaldırıldı'**
  String get tegAlarmKaldirildi;

  /// No description provided for @tegAlarmKurulduUst.
  ///
  /// In tr, this message translates to:
  /// **'Alarm kuruldu: fiyat çizginin üstüne çıkınca haber vereceğiz'**
  String get tegAlarmKurulduUst;

  /// No description provided for @tegAlarmKurulduAlt.
  ///
  /// In tr, this message translates to:
  /// **'Alarm kuruldu: fiyat çizginin altına inince haber vereceğiz'**
  String get tegAlarmKurulduAlt;

  /// No description provided for @tegAlarmKurulduIkisi.
  ///
  /// In tr, this message translates to:
  /// **'Alarm kuruldu: fiyat çizgiyi kesince haber vereceğiz'**
  String get tegAlarmKurulduIkisi;

  /// No description provided for @tegAlarmBitti.
  ///
  /// In tr, this message translates to:
  /// **'Bu çizgi geçmişte bitiyor. Alarm için bugünü geçen bir çizgi ya da ışın çiz'**
  String get tegAlarmBitti;

  /// No description provided for @tegAlarmYonsuz.
  ///
  /// In tr, this message translates to:
  /// **'Bu ışın ileriye uzanmıyor; alarm kurulamadı'**
  String get tegAlarmYonsuz;

  /// No description provided for @tegAlarmGecersiz.
  ///
  /// In tr, this message translates to:
  /// **'Çizgi sıfırın altına iniyor; alarm kurulamadı'**
  String get tegAlarmGecersiz;

  /// No description provided for @tegAlarmSilindi.
  ///
  /// In tr, this message translates to:
  /// **'Çizim silindi, çizgi alarmı da kaldırıldı'**
  String get tegAlarmSilindi;

  /// No description provided for @tegAlarmGeriGeldi.
  ///
  /// In tr, this message translates to:
  /// **'Çizginin alarmı da geri geldi'**
  String get tegAlarmGeriGeldi;

  /// No description provided for @tegAlarmEskiYerde.
  ///
  /// In tr, this message translates to:
  /// **'Çizgi taşındı; alarmı eski seviyede bekliyor. Taşımak için Premium'**
  String get tegAlarmEskiYerde;

  /// No description provided for @tegCizgiGeriAlEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Çizgi alarmını geri al'**
  String get tegCizgiGeriAlEtiket;

  /// No description provided for @nActiveAlarmsAll.
  ///
  /// In tr, this message translates to:
  /// **'{n} aktif alarm'**
  String nActiveAlarmsAll(int n);

  /// No description provided for @seviyeAlarmOzetCipi.
  ///
  /// In tr, this message translates to:
  /// **'{n} gösterge/çizgi alarmı'**
  String seviyeAlarmOzetCipi(int n);

  /// No description provided for @seviyeAlarmOzetCipiEtiket.
  ///
  /// In tr, this message translates to:
  /// **'{n} gösterge ve çizgi alarmı. Alarmlarım\'da gör'**
  String seviyeAlarmOzetCipiEtiket(int n);

  /// No description provided for @cizimAlarmSeviyesi.
  ///
  /// In tr, this message translates to:
  /// **'Çizgi şu an {fiyat}'**
  String cizimAlarmSeviyesi(String fiyat);

  /// No description provided for @cizimAlarmSeviyesiBitisli.
  ///
  /// In tr, this message translates to:
  /// **'Çizgi şu an {fiyat} · {tarih} tarihine kadar'**
  String cizimAlarmSeviyesiBitisli(String fiyat, String tarih);

  /// No description provided for @bolumAcik.
  ///
  /// In tr, this message translates to:
  /// **'açık'**
  String get bolumAcik;

  /// No description provided for @bolumKapali.
  ///
  /// In tr, this message translates to:
  /// **'kapalı'**
  String get bolumKapali;

  /// No description provided for @alarmCalanlar.
  ///
  /// In tr, this message translates to:
  /// **'Çalanlar ({n})'**
  String alarmCalanlar(int n);

  /// No description provided for @alarmCalanlariTemizle.
  ///
  /// In tr, this message translates to:
  /// **'Çalanları temizle'**
  String get alarmCalanlariTemizle;

  /// No description provided for @alarmCalanlariTemizleSoru.
  ///
  /// In tr, this message translates to:
  /// **'Çalmış {n} alarm silinsin mi? Bekleyen alarmların yerinde kalır.'**
  String alarmCalanlariTemizleSoru(int n);

  /// No description provided for @cizgiAdiEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Çizginin adı (isteğe bağlı)'**
  String get cizgiAdiEtiket;

  /// No description provided for @cizgiAdiIpucu.
  ///
  /// In tr, this message translates to:
  /// **'ör. Destek 245, Kırılım'**
  String get cizgiAdiIpucu;

  /// No description provided for @cizgiAdiAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimde ve Alarmlarım\'da bu adla görünür.'**
  String get cizgiAdiAciklama;

  /// No description provided for @cizgiAlarmiBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Çizgi alarmı'**
  String get cizgiAlarmiBaslik;

  /// No description provided for @cizgiAlarmiAdlandir.
  ///
  /// In tr, this message translates to:
  /// **'Adlandır'**
  String get cizgiAlarmiAdlandir;

  /// No description provided for @cizgiAlarmiAdlandirBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Çizgi alarmının adı'**
  String get cizgiAlarmiAdlandirBaslik;

  /// No description provided for @cizgiyiGrafikteAc.
  ///
  /// In tr, this message translates to:
  /// **'Grafikte aç'**
  String get cizgiyiGrafikteAc;

  /// No description provided for @tegAdliAlarmKurulduUst.
  ///
  /// In tr, this message translates to:
  /// **'«{ad}» alarmı kuruldu: fiyat çizginin üstüne çıkınca haber vereceğiz'**
  String tegAdliAlarmKurulduUst(String ad);

  /// No description provided for @tegAdliAlarmKurulduAlt.
  ///
  /// In tr, this message translates to:
  /// **'«{ad}» alarmı kuruldu: fiyat çizginin altına inince haber vereceğiz'**
  String tegAdliAlarmKurulduAlt(String ad);

  /// No description provided for @tegAdliAlarmKurulduIkisi.
  ///
  /// In tr, this message translates to:
  /// **'«{ad}» alarmı kuruldu: fiyat çizgiyi kesince haber vereceğiz'**
  String tegAdliAlarmKurulduIkisi(String ad);

  /// No description provided for @tekDokunusYuzdeOneri.
  ///
  /// In tr, this message translates to:
  /// **'{name} eklendi. Bugün %2 oynarsa haber verelim mi?'**
  String tekDokunusYuzdeOneri(String name);

  /// No description provided for @tekDokunusYuzdeKur.
  ///
  /// In tr, this message translates to:
  /// **'Kur'**
  String get tekDokunusYuzdeKur;

  /// No description provided for @tekDokunusYuzdeKuruldu.
  ///
  /// In tr, this message translates to:
  /// **'{name}: {etiket} alarmı kuruldu. Alarmlarım\'dan değiştirebilirsin.'**
  String tekDokunusYuzdeKuruldu(String name, String etiket);

  /// No description provided for @alarmlarGuncellenemedi.
  ///
  /// In tr, this message translates to:
  /// **'Güncellenemedi; son bilinen durum gösteriliyor. Yenilemek için aşağı çek.'**
  String get alarmlarGuncellenemedi;

  /// No description provided for @alarmHerGeciste.
  ///
  /// In tr, this message translates to:
  /// **'her geçişte'**
  String get alarmHerGeciste;

  /// No description provided for @alarmTekrarAnahtar.
  ///
  /// In tr, this message translates to:
  /// **'Her geçişte haber ver'**
  String get alarmTekrarAnahtar;

  /// No description provided for @alarmTekrarAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Günde en çok 3 kez.'**
  String get alarmTekrarAciklama;

  /// No description provided for @alarmFiyatOzetYukselis.
  ///
  /// In tr, this message translates to:
  /// **'{name} {price} seviyesine çıkarsa haber vereceğiz.'**
  String alarmFiyatOzetYukselis(String name, String price);

  /// No description provided for @alarmFiyatOzetDusus.
  ///
  /// In tr, this message translates to:
  /// **'{name} {price} seviyesine inerse haber vereceğiz.'**
  String alarmFiyatOzetDusus(String name, String price);

  /// No description provided for @alarmMaliyetin.
  ///
  /// In tr, this message translates to:
  /// **'Maliyetin {price}'**
  String alarmMaliyetin(String price);

  /// No description provided for @alarmSonCaldi.
  ///
  /// In tr, this message translates to:
  /// **'Son çaldı: {zaman}'**
  String alarmSonCaldi(String zaman);

  /// No description provided for @alarmTileTekrar.
  ///
  /// In tr, this message translates to:
  /// **'Her geçişte alarmı: açık kalır, fiyat geri dönüp yeniden geçerse yine haber verir.'**
  String get alarmTileTekrar;

  /// Bugün kartındaki paylaşım düğmesinin ipucu ve erişilebilirlik etiketi. Görselde tutar yok, yalnız yüzde.
  ///
  /// In tr, this message translates to:
  /// **'Bugünü paylaş'**
  String get todayShareTooltip;

  /// Bugün paylaşım görselinde büyük yüzdenin üstündeki etiket.
  ///
  /// In tr, this message translates to:
  /// **'Portföyüm bugün'**
  String get todayShareLabel;

  /// Bugün paylaşım metninin ilk satırı. Tutar yok; tavsiye dili yok.
  ///
  /// In tr, this message translates to:
  /// **'Portföyüm bugün {pct} · {tarih}'**
  String todayShareText(String pct, String tarih);

  /// Paylaşım görseli ve metnindeki kısa uyarı.
  ///
  /// In tr, this message translates to:
  /// **'Yatırım tavsiyesi değildir.'**
  String get notInvestmentAdvice;

  /// No description provided for @tekrarAlBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar al'**
  String get tekrarAlBaslik;

  /// No description provided for @tekrarAlSemantik.
  ///
  /// In tr, this message translates to:
  /// **'{ad} tekrar al, son alım {miktar}'**
  String tekrarAlSemantik(String ad, String miktar);

  /// No description provided for @baskaYoldanEkle.
  ///
  /// In tr, this message translates to:
  /// **'Başka yoldan ekle'**
  String get baskaYoldanEkle;

  /// No description provided for @yazarakEkleAlt.
  ///
  /// In tr, this message translates to:
  /// **'\"10 gram altın 4500 lira\" yaz ya da söyle'**
  String get yazarakEkleAlt;

  /// No description provided for @ekstredenAktarAlt.
  ///
  /// In tr, this message translates to:
  /// **'Aracı kurum ekstresi: PDF, Excel ya da CSV'**
  String get ekstredenAktarAlt;

  /// No description provided for @ekranGoruntusuAlt.
  ///
  /// In tr, this message translates to:
  /// **'Kurum uygulamandaki portföy ekranı'**
  String get ekranGoruntusuAlt;

  /// No description provided for @varlikEklendiBirDaha.
  ///
  /// In tr, this message translates to:
  /// **'{ad} eklendi'**
  String varlikEklendiBirDaha(String ad);

  /// No description provided for @birTaneDahaEkle.
  ///
  /// In tr, this message translates to:
  /// **'Bir tane daha ekle'**
  String get birTaneDahaEkle;

  /// No description provided for @altinTumTurler.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get altinTumTurler;

  /// No description provided for @altinTumTurlerSemantik.
  ///
  /// In tr, this message translates to:
  /// **'Tüm altın türleri'**
  String get altinTumTurlerSemantik;

  /// No description provided for @varlikEklendiGenel.
  ///
  /// In tr, this message translates to:
  /// **'Eklendi'**
  String get varlikEklendiGenel;

  /// No description provided for @veriBekleniyor.
  ///
  /// In tr, this message translates to:
  /// **'Veri bekleniyor'**
  String get veriBekleniyor;

  /// No description provided for @intradayMissingShort.
  ///
  /// In tr, this message translates to:
  /// **'{names}: son bilinen fiyatla gösteriliyor'**
  String intradayMissingShort(String names);

  /// No description provided for @alarmSilindi.
  ///
  /// In tr, this message translates to:
  /// **'Alarm silindi'**
  String get alarmSilindi;

  /// No description provided for @alarmiDuzenle.
  ///
  /// In tr, this message translates to:
  /// **'Alarmı düzenle'**
  String get alarmiDuzenle;

  /// No description provided for @alarmiSil.
  ///
  /// In tr, this message translates to:
  /// **'Alarmı sil'**
  String get alarmiSil;

  /// No description provided for @alarmKaldi.
  ///
  /// In tr, this message translates to:
  /// **'{pct} kaldı'**
  String alarmKaldi(String pct);

  /// No description provided for @alarmKaldiSemantik.
  ///
  /// In tr, this message translates to:
  /// **'Hedefe {pct} kaldı'**
  String alarmKaldiSemantik(String pct);

  /// No description provided for @alarmKosulUst.
  ///
  /// In tr, this message translates to:
  /// **'Üstüne çıkınca · {fiyat}'**
  String alarmKosulUst(String fiyat);

  /// No description provided for @alarmKosulAlt.
  ///
  /// In tr, this message translates to:
  /// **'Altına inince · {fiyat}'**
  String alarmKosulAlt(String fiyat);

  /// No description provided for @alarmCaldiCikti.
  ///
  /// In tr, this message translates to:
  /// **'{fiyat}\'{ek} çıktı'**
  String alarmCaldiCikti(String fiyat, String ek);

  /// No description provided for @alarmCaldiIndi.
  ///
  /// In tr, this message translates to:
  /// **'{fiyat}\'{ek} indi'**
  String alarmCaldiIndi(String fiyat, String ek);

  /// No description provided for @seviyeAlarmCaldiYukari.
  ///
  /// In tr, this message translates to:
  /// **'{gosterge} yukarı kesildi'**
  String seviyeAlarmCaldiYukari(String gosterge);

  /// No description provided for @seviyeAlarmCaldiAsagi.
  ///
  /// In tr, this message translates to:
  /// **'{gosterge} aşağı kesildi'**
  String seviyeAlarmCaldiAsagi(String gosterge);

  /// No description provided for @seviyeAlarmCaldiIkisi.
  ///
  /// In tr, this message translates to:
  /// **'{gosterge} kesildi'**
  String seviyeAlarmCaldiIkisi(String gosterge);

  /// No description provided for @cizimAlarmCaldiUst.
  ///
  /// In tr, this message translates to:
  /// **'çizginin üstüne çıktı'**
  String get cizimAlarmCaldiUst;

  /// No description provided for @cizimAlarmCaldiAlt.
  ///
  /// In tr, this message translates to:
  /// **'çizginin altına indi'**
  String get cizimAlarmCaldiAlt;

  /// No description provided for @cizimAlarmCaldiIkisi.
  ///
  /// In tr, this message translates to:
  /// **'çizgiyi kesti'**
  String get cizimAlarmCaldiIkisi;

  /// No description provided for @alarmSinyalSatiri.
  ///
  /// In tr, this message translates to:
  /// **'Sinyal bildirimleri · {n} varlık'**
  String alarmSinyalSatiri(int n);

  /// No description provided for @alarmGrupSimdi.
  ///
  /// In tr, this message translates to:
  /// **'Şu an {fiyat}'**
  String alarmGrupSimdi(String fiyat);

  /// No description provided for @alarmOneriBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı başla'**
  String get alarmOneriBaslik;

  /// No description provided for @alarmOneriAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Gün içinde %2 oynarsa haber verelim'**
  String get alarmOneriAciklama;

  /// No description provided for @kilometreTaslariUpper.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre taşların'**
  String get kilometreTaslariUpper;

  /// No description provided for @kilometreTaslariTumuEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Tüm kilometre taşlarını göster'**
  String get kilometreTaslariTumuEtiket;

  /// No description provided for @kilometreTasiSiradaki.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki'**
  String get kilometreTasiSiradaki;

  /// No description provided for @kilometreTasiSiradakiEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki kilometre taşı: {baslik}'**
  String kilometreTasiSiradakiEtiket(String baslik);

  /// No description provided for @kilometreTasiKalan.
  ///
  /// In tr, this message translates to:
  /// **'{tutar} kaldı'**
  String kilometreTasiKalan(String tutar);

  /// No description provided for @kilometreTasiPaylasAlt.
  ///
  /// In tr, this message translates to:
  /// **'sandık ile birikimimi takip ediyorum'**
  String get kilometreTasiPaylasAlt;

  /// No description provided for @kilometreTasiPaylasNot.
  ///
  /// In tr, this message translates to:
  /// **'Kartta portföy tutarın yok; yalnız geçtiğin taş.'**
  String get kilometreTasiPaylasNot;

  /// No description provided for @kilometreTasiPaylasBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre taşını paylaş'**
  String get kilometreTasiPaylasBaslik;

  /// No description provided for @kilometreTasiPaylasMetni.
  ///
  /// In tr, this message translates to:
  /// **'{baslik}. sandık ile birikimimi takip ediyorum: {link}'**
  String kilometreTasiPaylasMetni(String baslik, String link);

  /// No description provided for @kilometreTasiSiradakiIlerlemeEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki kilometre taşı: {baslik}, yüzde {yuzde}, {kalan} kaldı'**
  String kilometreTasiSiradakiIlerlemeEtiket(
      String baslik, int yuzde, String kalan);

  /// No description provided for @kilometreTasiSiradakiYuzdeEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki kilometre taşı: {baslik}, yüzde {yuzde}'**
  String kilometreTasiSiradakiYuzdeEtiket(String baslik, int yuzde);

  /// No description provided for @kilometreTaslariBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Kilometre taşların'**
  String get kilometreTaslariBaslik;

  /// No description provided for @kilometreTaslariNot.
  ///
  /// In tr, this message translates to:
  /// **'Geçtiğin eşik kalıcıdır; piyasa düşse de taş yerinde kalır.'**
  String get kilometreTaslariNot;

  /// Kâr zirvesi kilometre taşının başlığı; tutar fmtTRY ile.
  ///
  /// In tr, this message translates to:
  /// **'Toplam kârın en yüksek seviyesinde: {tutar}'**
  String kilometreKarZirvesiBaslik(String tutar);

  /// No description provided for @kilometreKarZirvesiGovde.
  ///
  /// In tr, this message translates to:
  /// **'Kâr, portföy değerinden yatırdığın net tutar çıkarılarak bulunur.'**
  String get kilometreKarZirvesiGovde;

  /// Paylaşım kartı başlığı; kart tutar göstermez.
  ///
  /// In tr, this message translates to:
  /// **'Toplam kârım en yüksek seviyesinde'**
  String get kilometreKarZirvesiPaylas;

  /// No description provided for @bosCanAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat alarmı kurduğunda, hedefe gelince burada ve bildirimde haber veririz.'**
  String get bosCanAciklama;

  /// No description provided for @goalPreview.
  ///
  /// In tr, this message translates to:
  /// **'Şu an {deger} · {yuzde} tamam · {kalan} kaldı'**
  String goalPreview(String deger, String yuzde, String kalan);

  /// No description provided for @goalPreviewHidden.
  ///
  /// In tr, this message translates to:
  /// **'{yuzde} tamam'**
  String goalPreviewHidden(String yuzde);

  /// No description provided for @goalPreviewDone.
  ///
  /// In tr, this message translates to:
  /// **'Şu an {deger} · bu hedefi zaten geçtin'**
  String goalPreviewDone(String deger);

  /// No description provided for @goalPreviewDoneHidden.
  ///
  /// In tr, this message translates to:
  /// **'Bu hedefi zaten geçtin'**
  String get goalPreviewDoneHidden;

  /// No description provided for @pricePreviewToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü piyasa fiyatı. Kayıtta bu fiyat kullanılacak'**
  String get pricePreviewToday;

  /// No description provided for @fiyatBirimiyle.
  ///
  /// In tr, this message translates to:
  /// **'{fiyat} / {birim}'**
  String fiyatBirimiyle(String fiyat, String birim);

  /// No description provided for @notInListAddBySymbol.
  ///
  /// In tr, this message translates to:
  /// **'Listede yok mu? Sembolle ekle'**
  String get notInListAddBySymbol;

  /// No description provided for @tlCurrencyLocked.
  ///
  /// In tr, this message translates to:
  /// **'Fon ve BIST hissesi TL ile kaydedilir'**
  String get tlCurrencyLocked;

  /// No description provided for @unitFundShare.
  ///
  /// In tr, this message translates to:
  /// **'pay'**
  String get unitFundShare;

  /// No description provided for @fonGunlukTekFiyatNotu.
  ///
  /// In tr, this message translates to:
  /// **'Fon fiyatı günde bir kez açıklanır; gün içi hareket gösterilmez.'**
  String get fonGunlukTekFiyatNotu;

  /// No description provided for @allChangeFromPrice.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönemde para yatırmadın ya da çekmedin; değişimin tamamı fiyattan.'**
  String get allChangeFromPrice;

  /// Alarm bildiriminden açılan varlık sayfasının bandı
  ///
  /// In tr, this message translates to:
  /// **'Alarmın çaldı: {fiyat} üstü'**
  String alarmCaldiBandiUst(String fiyat);

  /// Alarm bildiriminden açılan varlık sayfasının bandı
  ///
  /// In tr, this message translates to:
  /// **'Alarmın çaldı: {fiyat} altı'**
  String alarmCaldiBandiAlt(String fiyat);

  /// Ücretsiz planda tavana yaklaşınca alarm sayacı
  ///
  /// In tr, this message translates to:
  /// **'Kurulu alarm: {sayi}/{limit}'**
  String alarmSayaci(int sayi, int limit);

  /// No description provided for @alarmSayaciSinirsiz.
  ///
  /// In tr, this message translates to:
  /// **'Sınırsız ›'**
  String get alarmSayaciSinirsiz;

  /// No description provided for @todayPeriodNoData.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönemin verisi yok'**
  String get todayPeriodNoData;

  /// Bugün kartı dönem segmenti ekran okuyucu
  ///
  /// In tr, this message translates to:
  /// **'Dönem: {name}, {n} seçenekten {i}'**
  String todayPeriodSemantics(String name, int i, int n);

  /// No description provided for @todayOpenInPerformance.
  ///
  /// In tr, this message translates to:
  /// **'Performans\'ta aç'**
  String get todayOpenInPerformance;

  /// No description provided for @todayGoalHideSuggestion.
  ///
  /// In tr, this message translates to:
  /// **'Hedef önerisini gizle'**
  String get todayGoalHideSuggestion;

  /// No description provided for @goalProfileRowTitle.
  ///
  /// In tr, this message translates to:
  /// **'Portföy hedefi'**
  String get goalProfileRowTitle;

  /// No description provided for @goalProfileRowSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir tutar seç, kalanı Ana sayfada gör'**
  String get goalProfileRowSubtitle;

  /// No description provided for @goalDateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ne zamana kadar?'**
  String get goalDateTitle;

  /// No description provided for @goalDateNone.
  ///
  /// In tr, this message translates to:
  /// **'Tarihsiz'**
  String get goalDateNone;

  /// No description provided for @goalDateOneYear.
  ///
  /// In tr, this message translates to:
  /// **'1 yıl'**
  String get goalDateOneYear;

  /// No description provided for @goalDateYearEnd.
  ///
  /// In tr, this message translates to:
  /// **'Yıl sonu'**
  String get goalDateYearEnd;

  /// No description provided for @goalDatePick.
  ///
  /// In tr, this message translates to:
  /// **'Tarih seç'**
  String get goalDatePick;

  /// No description provided for @goalDateLocked.
  ///
  /// In tr, this message translates to:
  /// **'Hedefine tarih koy, Premium ile'**
  String get goalDateLocked;

  /// No description provided for @goalDateLockedLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kilitli'**
  String get goalDateLockedLabel;

  /// No description provided for @goalDateLockedSaved.
  ///
  /// In tr, this message translates to:
  /// **'Hedef günün kayıtlı · Premium\'la görünür'**
  String get goalDateLockedSaved;

  /// No description provided for @goalDateLockedRemaining.
  ///
  /// In tr, this message translates to:
  /// **'Kalan {kalan} için ayda ne kadar gerektiğini gör'**
  String goalDateLockedRemaining(String kalan);

  /// No description provided for @goalDateLockedHidden.
  ///
  /// In tr, this message translates to:
  /// **'Hedefine ayda ne kadar gerektiğini gör'**
  String get goalDateLockedHidden;

  /// No description provided for @goalRemovedSnack.
  ///
  /// In tr, this message translates to:
  /// **'Hedef kaldırıldı'**
  String get goalRemovedSnack;

  /// No description provided for @goalDateMonthly.
  ///
  /// In tr, this message translates to:
  /// **'Ayda yaklaşık {tutar} eklersen yetişirsin (getiri hariç)'**
  String goalDateMonthly(String tutar);

  /// No description provided for @goalDateBy.
  ///
  /// In tr, this message translates to:
  /// **'{tarih}\'{ek} kadar'**
  String goalDateBy(String tarih, String ek);

  /// No description provided for @goalDatePassed.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} geçti · {pct}\'{ek} ulaştın · yeni gün seç'**
  String goalDatePassed(String tarih, String pct, String ek);

  /// No description provided for @goalDatePassedShort.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} geçti · yeni gün seç'**
  String goalDatePassedShort(String tarih);

  /// No description provided for @goalPaceOnTrack.
  ///
  /// In tr, this message translates to:
  /// **'Son 3 ayda ayda {tutar} ekledin · plandasın'**
  String goalPaceOnTrack(String tutar);

  /// No description provided for @goalPaceBehind.
  ///
  /// In tr, this message translates to:
  /// **'Son 3 ayda ayda {tutar} ekledin · ayda {eksik} daha gerek'**
  String goalPaceBehind(String tutar, String eksik);

  /// No description provided for @goalPaceNone.
  ///
  /// In tr, this message translates to:
  /// **'Son 3 ayda net ekleme olmadı · ayda {eksik} gerek'**
  String goalPaceNone(String eksik);

  /// No description provided for @goalPaceOnTrackShort.
  ///
  /// In tr, this message translates to:
  /// **'plandasın'**
  String get goalPaceOnTrackShort;

  /// No description provided for @goalPaceBehindShort.
  ///
  /// In tr, this message translates to:
  /// **'ayda {eksik} daha gerek'**
  String goalPaceBehindShort(String eksik);

  /// No description provided for @goalPaceNoneShort.
  ///
  /// In tr, this message translates to:
  /// **'ayda {eksik} gerek'**
  String goalPaceNoneShort(String eksik);

  /// No description provided for @goalPaceOnTrackAlone.
  ///
  /// In tr, this message translates to:
  /// **'Plandasın'**
  String get goalPaceOnTrackAlone;

  /// No description provided for @goalPaceBehindAlone.
  ///
  /// In tr, this message translates to:
  /// **'Ayda {eksik} daha gerek'**
  String goalPaceBehindAlone(String eksik);

  /// No description provided for @goalPaceNoneAlone.
  ///
  /// In tr, this message translates to:
  /// **'Ayda {eksik} gerek'**
  String goalPaceNoneAlone(String eksik);

  /// No description provided for @kiyasPaylasTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Kıyası paylaş'**
  String get kiyasPaylasTooltip;

  /// No description provided for @kiyasPaylasKartBaslik.
  ///
  /// In tr, this message translates to:
  /// **'{donem} kıyası'**
  String kiyasPaylasKartBaslik(String donem);

  /// No description provided for @kiyasPaylasAlt.
  ///
  /// In tr, this message translates to:
  /// **'sandık ile kıyasladım'**
  String get kiyasPaylasAlt;

  /// No description provided for @kiyasPaylasNot.
  ///
  /// In tr, this message translates to:
  /// **'Kartta tutar yok; yalnız dönem yüzdeleri.'**
  String get kiyasPaylasNot;

  /// No description provided for @kiyasPaylasMetni.
  ///
  /// In tr, this message translates to:
  /// **'{donem} kıyası: {ozet}. sandık ile kıyasladım: {link}'**
  String kiyasPaylasMetni(String donem, String ozet, String link);

  /// No description provided for @takipPaylasTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Takip listesini paylaş'**
  String get takipPaylasTooltip;

  /// No description provided for @takipPaylasKartBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Takip listem'**
  String get takipPaylasKartBaslik;

  /// No description provided for @takipPaylasAlt.
  ///
  /// In tr, this message translates to:
  /// **'sandık ile takip ediyorum'**
  String get takipPaylasAlt;

  /// No description provided for @takipPaylasNot.
  ///
  /// In tr, this message translates to:
  /// **'Kartta tutar ve adet yok; yalnız eklediğimden beri yüzdeler.'**
  String get takipPaylasNot;

  /// No description provided for @takipPaylasMetni.
  ///
  /// In tr, this message translates to:
  /// **'Takip listem, eklediğimden beri: {ozet}. sandık ile takip ediyorum: {link} Yatırım tavsiyesi değildir.'**
  String takipPaylasMetni(String ozet, String link);

  /// No description provided for @yardimVeDestek.
  ///
  /// In tr, this message translates to:
  /// **'Yardım ve destek'**
  String get yardimVeDestek;

  /// No description provided for @kilometreTasiSiradakiSatir.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki: {baslik}'**
  String kilometreTasiSiradakiSatir(String baslik);

  /// No description provided for @kilometreTasiHepsiGecildi.
  ///
  /// In tr, this message translates to:
  /// **'Bütün portföy eşiklerini geçtin'**
  String get kilometreTasiHepsiGecildi;

  /// No description provided for @kilometreTasiSayac.
  ///
  /// In tr, this message translates to:
  /// **'{gecilen} / {toplam}'**
  String kilometreTasiSayac(int gecilen, int toplam);

  /// No description provided for @kilometreTasiSayacEtiket.
  ///
  /// In tr, this message translates to:
  /// **'{toplam} portföy eşiğinden {gecilen} tanesi geçildi'**
  String kilometreTasiSayacEtiket(int gecilen, int toplam);

  /// No description provided for @premiumDurum.
  ///
  /// In tr, this message translates to:
  /// **'Premium'**
  String get premiumDurum;

  /// No description provided for @premiumDurumDetay.
  ///
  /// In tr, this message translates to:
  /// **'{plan}, {detay}'**
  String premiumDurumDetay(String plan, String detay);

  /// No description provided for @premiumDurumYenilenir.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} tarihinde yenilenir'**
  String premiumDurumYenilenir(String tarih);

  /// No description provided for @premiumDurumDenemeIlkOdeme.
  ///
  /// In tr, this message translates to:
  /// **'deneme, ilk ödeme {tarih}'**
  String premiumDurumDenemeIlkOdeme(String tarih);

  /// No description provided for @premiumDurumBiter.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} tarihinde biter'**
  String premiumDurumBiter(String tarih);

  /// No description provided for @premiumDurumHediyeKalan.
  ///
  /// In tr, this message translates to:
  /// **'{tarih} tarihinde biter, {gun} gün kaldı'**
  String premiumDurumHediyeKalan(String tarih, int gun);

  /// No description provided for @premiumDurumGec.
  ///
  /// In tr, this message translates to:
  /// **'Premium\'a geç'**
  String get premiumDurumGec;

  /// No description provided for @premiumDurumAyrintiEtiket.
  ///
  /// In tr, this message translates to:
  /// **'{durum}. Aboneliği yönetmek için dokun'**
  String premiumDurumAyrintiEtiket(String durum);

  /// Ücretsiz Premium satırı, sınırın %80'ine gelen sayaçla: Premium'a geç · 9/10 varlık
  ///
  /// In tr, this message translates to:
  /// **'{durum} · {sayac}'**
  String premiumDurumGecSayac(String durum, String sayac);

  /// Premium satırı sayacı, varlık
  ///
  /// In tr, this message translates to:
  /// **'{sayi}/{sinir} varlık'**
  String premiumSayacVarlik(int sayi, int sinir);

  /// Premium satırı sayacı, takip listesi
  ///
  /// In tr, this message translates to:
  /// **'{sayi}/{sinir} takip'**
  String premiumSayacTakip(int sayi, int sinir);

  /// Premium satırı sayacı, etkin alarm
  ///
  /// In tr, this message translates to:
  /// **'{sayi}/{sinir} alarm'**
  String premiumSayacAlarm(int sayi, int sinir);

  /// No description provided for @premiumDurumYeniden.
  ///
  /// In tr, this message translates to:
  /// **'Premium\'u yeniden başlat'**
  String get premiumDurumYeniden;

  /// No description provided for @prmPlanYillik.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık plan'**
  String get prmPlanYillik;

  /// No description provided for @prmPlanAylik.
  ///
  /// In tr, this message translates to:
  /// **'Aylık plan'**
  String get prmPlanAylik;

  /// No description provided for @prmPlanHediye.
  ///
  /// In tr, this message translates to:
  /// **'Hediye'**
  String get prmPlanHediye;

  /// No description provided for @hesapEkleSatiri.
  ///
  /// In tr, this message translates to:
  /// **'Hesap ekle'**
  String get hesapEkleSatiri;

  /// No description provided for @hesapEkleSatiriAlt.
  ///
  /// In tr, this message translates to:
  /// **'Bu telefona ikinci bir hesap ekle; mevcut hesabın açık kalır'**
  String get hesapEkleSatiriAlt;

  /// Varlık ekranı: gün/dönem ve 52 haftalık aralığı birleştiren kartın başlığı
  ///
  /// In tr, this message translates to:
  /// **'Aralık'**
  String get aralikBaslik;

  /// No description provided for @aralikGun.
  ///
  /// In tr, this message translates to:
  /// **'Gün'**
  String get aralikGun;

  /// No description provided for @aralikDonem.
  ///
  /// In tr, this message translates to:
  /// **'Seçili dönem'**
  String get aralikDonem;

  /// No description provided for @ya52Hafta.
  ///
  /// In tr, this message translates to:
  /// **'52 hafta'**
  String get ya52Hafta;

  /// No description provided for @yaBaslikYil.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık aralık'**
  String get yaBaslikYil;

  /// Varlık ekranı yıllık aralık satırı; seri bir yıldan kısaysa başlık
  ///
  /// In tr, this message translates to:
  /// **'{ay, plural, other{Son {ay} ay}}'**
  String yaBaslikAy(int ay);

  /// No description provided for @yaDonemYil.
  ///
  /// In tr, this message translates to:
  /// **'Yılın'**
  String get yaDonemYil;

  /// No description provided for @yaDonemAy.
  ///
  /// In tr, this message translates to:
  /// **'{ay, plural, other{Son {ay} ayın}}'**
  String yaDonemAy(int ay);

  /// donem = yaDonemYil ya da yaDonemAy; pct = %8,4
  ///
  /// In tr, this message translates to:
  /// **'{donem} en yükseğinin {pct} altında'**
  String yaYuksekAlti(String donem, String pct);

  /// No description provided for @yaDusukUstu.
  ///
  /// In tr, this message translates to:
  /// **'{donem} en düşüğünün {pct} üstünde'**
  String yaDusukUstu(String donem, String pct);

  /// No description provided for @yaYuksekte.
  ///
  /// In tr, this message translates to:
  /// **'{donem} en yükseğinde'**
  String yaYuksekte(String donem);

  /// No description provided for @yaDusukte.
  ///
  /// In tr, this message translates to:
  /// **'{donem} en düşüğünde'**
  String yaDusukte(String donem);

  /// Ekran okuyucu için tek etiket
  ///
  /// In tr, this message translates to:
  /// **'{baslik}: en düşük {dusuk}, en yüksek {yuksek}, bugün {bugun}. {cumle}'**
  String yaSemantik(
      String baslik, String dusuk, String yuksek, String bugun, String cumle);

  /// No description provided for @noChangeBridgeToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün para yatırmadın ya da çekmedin, fiyatlar da değişmedi.'**
  String get noChangeBridgeToday;

  /// No description provided for @noChangeBridgePeriod.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönemde para yatırmadın ya da çekmedin, fiyatlar da değişmedi.'**
  String get noChangeBridgePeriod;

  /// Performans dipnotunun tek satırlık özeti; tam metin Ayrıntı ile açılır
  ///
  /// In tr, this message translates to:
  /// **'Yatırım tavsiyesi değildir. Geçmiş getiri geleceği göstermez.'**
  String get disclaimerShort;

  /// No description provided for @disclaimerDetails.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıntı'**
  String get disclaimerDetails;

  /// No description provided for @disclaimerDetailsHint.
  ///
  /// In tr, this message translates to:
  /// **'Yasal uyarının tamamını açar'**
  String get disclaimerDetailsHint;

  /// No description provided for @disclaimerSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yasal uyarı'**
  String get disclaimerSheetTitle;

  /// No description provided for @digerIslemler.
  ///
  /// In tr, this message translates to:
  /// **'Diğer işlemler'**
  String get digerIslemler;

  /// Varlık sayfası ⋯ menüsü: bedelli sermaye artırımı (rüçhan hakkı kullanımı); işlem notu etiketi olarak da yazılır
  ///
  /// In tr, this message translates to:
  /// **'Bedelli artırım'**
  String get bedelliBaslik;

  /// No description provided for @bedelliSatirAlt.
  ///
  /// In tr, this message translates to:
  /// **'Rüçhan hakkını kullandıysan yeni lotları ekle'**
  String get bedelliSatirAlt;

  /// No description provided for @bedelliAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Yeni lotlar lot başı {birim} alış olarak eklenir'**
  String bedelliAciklama(String birim);

  /// No description provided for @bedelliOran.
  ///
  /// In tr, this message translates to:
  /// **'Artırım oranı'**
  String get bedelliOran;

  /// No description provided for @bedelliOranIpucu.
  ///
  /// In tr, this message translates to:
  /// **'Ör. 100'**
  String get bedelliOranIpucu;

  /// No description provided for @bedelliTarih.
  ///
  /// In tr, this message translates to:
  /// **'Hakkı kullandığın tarih'**
  String get bedelliTarih;

  /// No description provided for @bedelliOnizleme.
  ///
  /// In tr, this message translates to:
  /// **'Elindeki {elde} lota {yeni} yeni lot, lot başı {birim}, toplam {toplam}'**
  String bedelliOnizleme(String elde, String yeni, String birim, String toplam);

  /// Bedelli önizlemesinin altı: kayıttan sonra Portföy'deki lot başı ortalama maliyet; tutar vurgulu yazılır
  ///
  /// In tr, this message translates to:
  /// **'Yeni ortalama maliyetin {tutar} olur.'**
  String bedelliYeniOrtalama(String tutar);

  /// No description provided for @bedelliYuvarlama.
  ///
  /// In tr, this message translates to:
  /// **'{hak} hakkın {yeni} tanesi lot olur, kesir aşağı yuvarlanır'**
  String bedelliYuvarlama(String hak, String yeni);

  /// No description provided for @bedelliLotYok.
  ///
  /// In tr, this message translates to:
  /// **'Bu tarihte elinde lot yok'**
  String get bedelliLotYok;

  /// No description provided for @bedelliKaydet.
  ///
  /// In tr, this message translates to:
  /// **'Lotları ekle'**
  String get bedelliKaydet;

  /// No description provided for @bedelliKaydedildi.
  ///
  /// In tr, this message translates to:
  /// **'{yeni} yeni lot eklendi'**
  String bedelliKaydedildi(String yeni);

  /// No description provided for @kapanisBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Pozisyon kapandı'**
  String get kapanisBaslik;

  /// No description provided for @kapanisTuttun.
  ///
  /// In tr, this message translates to:
  /// **'{adBelirtme} {sure} tuttun'**
  String kapanisTuttun(String ad, String adBelirtme, String sure);

  /// No description provided for @kapanisSureAy.
  ///
  /// In tr, this message translates to:
  /// **'{ay} ay'**
  String kapanisSureAy(int ay);

  /// No description provided for @kapanisSureGun.
  ///
  /// In tr, this message translates to:
  /// **'{gun} gün'**
  String kapanisSureGun(int gun);

  /// No description provided for @kapanisSureBirGundenKisa.
  ///
  /// In tr, this message translates to:
  /// **'bir günden kısa'**
  String get kapanisSureBirGundenKisa;

  /// No description provided for @kapanisGerceklesenKar.
  ///
  /// In tr, this message translates to:
  /// **'Gerçekleşen kâr'**
  String get kapanisGerceklesenKar;

  /// No description provided for @kapanisGerceklesenZarar.
  ///
  /// In tr, this message translates to:
  /// **'Gerçekleşen zarar'**
  String get kapanisGerceklesenZarar;

  /// No description provided for @kapanisYillik.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık ortalama {pct}'**
  String kapanisYillik(String pct);

  /// No description provided for @kapanisZarar.
  ///
  /// In tr, this message translates to:
  /// **'Bu pozisyon zararla kapandı.'**
  String get kapanisZarar;

  /// No description provided for @kapanisMaliyetBilinmiyor.
  ///
  /// In tr, this message translates to:
  /// **'Maliyeti bilinmediği için kâr ve zarar hesaplanmadı.'**
  String get kapanisMaliyetBilinmiyor;

  /// No description provided for @kapanisYillikRapor.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık raporda gör'**
  String get kapanisYillikRapor;

  /// Kapanış özetinde ücretsiz kullanıcıya rapor bağlantısı; dokununca doğrudan paywall.
  ///
  /// In tr, this message translates to:
  /// **'Bu satışın yıllık raporu Premium\'da'**
  String get kapanisYillikRaporKilitli;

  /// No description provided for @sattiklarinSatir.
  ///
  /// In tr, this message translates to:
  /// **'Sattıkların ({count})'**
  String sattiklarinSatir(int count);

  /// No description provided for @sattiklarinBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Sattıkların'**
  String get sattiklarinBaslik;

  /// No description provided for @sattiklarinAltMetin.
  ///
  /// In tr, this message translates to:
  /// **'Tamamını sattığın pozisyonlar, son kapanan önde'**
  String get sattiklarinAltMetin;

  /// Ücretsiz kullanıcıda Sattıkların satırı: kapatılan pozisyon sayısı kullanıcının kendi defterinden açık, gerçekleşen kâr kilitli.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 pozisyonu kapattın · gerçekleşen kârın Premium\'da} other{{count} pozisyonu kapattın · gerçekleşen kârın Premium\'da}}'**
  String sattiklarinKilitli(int count);

  /// Sattıkların sayfasının başı: maliyeti bilinen kapanmış pozisyonların gerçekleşen kâr/zarar toplamı ve kaç pozisyonun toplandığı.
  ///
  /// In tr, this message translates to:
  /// **'Gerçekleşen toplam {tutar} · {count, plural, =1{1 pozisyon} other{{count} pozisyon}}'**
  String sattiklarinToplam(String tutar, int count);

  /// No description provided for @sattiklarinToplamA11y.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{Maliyeti bilinen 1 kapanmış pozisyonun gerçekleşen kâr ya da zararı {tutar}.} other{Maliyeti bilinen {count} kapanmış pozisyonun gerçekleşen toplam kâr ya da zararı {tutar}.}}'**
  String sattiklarinToplamA11y(String tutar, int count);

  /// No description provided for @sattiklarinToplamGizliA11y.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{Maliyeti bilinen 1 kapanmış pozisyonun gerçekleşen kâr ya da zararı, bakiye gizli olduğu için okunmuyor.} other{Maliyeti bilinen {count} kapanmış pozisyonun gerçekleşen toplamı, bakiye gizli olduğu için okunmuyor.}}'**
  String sattiklarinToplamGizliA11y(int count);

  /// No description provided for @sattiklarinDipnot.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 pozisyonun maliyeti bilinmiyor, toplama girmedi} other{{count} pozisyonun maliyeti bilinmiyor, toplama girmedi}}'**
  String sattiklarinDipnot(int count);

  /// No description provided for @sattiklarinTuttun.
  ///
  /// In tr, this message translates to:
  /// **'{sure} tuttun'**
  String sattiklarinTuttun(String sure);

  /// No description provided for @sattiklarinMaliyetYok.
  ///
  /// In tr, this message translates to:
  /// **'Maliyet bilinmiyor'**
  String get sattiklarinMaliyetYok;

  /// No description provided for @kapanisTamam.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get kapanisTamam;

  /// No description provided for @kapanisPaylasEtiketi.
  ///
  /// In tr, this message translates to:
  /// **'Gerçekleşen getiri'**
  String get kapanisPaylasEtiketi;

  /// No description provided for @kapanisPaylasMetni.
  ///
  /// In tr, this message translates to:
  /// **'{ad} pozisyonumu {pct} getiriyle kapattım'**
  String kapanisPaylasMetni(String ad, String pct);

  /// No description provided for @aramaOneriBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Bunu mu demek istedin?'**
  String get aramaOneriBaslik;

  /// No description provided for @aramaOneriSemantik.
  ///
  /// In tr, this message translates to:
  /// **'Öneri: {kod}, {ad}'**
  String aramaOneriSemantik(String kod, String ad);

  /// No description provided for @zirveGuvenKuresel.
  ///
  /// In tr, this message translates to:
  /// **'Sıralamalar ve dağılımlar anonimdir; kimlik, miktar ve TL bilgisi asla paylaşılmaz.'**
  String get zirveGuvenKuresel;

  /// No description provided for @zirveGuvenOrtaklar.
  ///
  /// In tr, this message translates to:
  /// **'Kimsenin varlık listesi görünmez.'**
  String get zirveGuvenOrtaklar;

  /// No description provided for @zirveNasilOlculur.
  ///
  /// In tr, this message translates to:
  /// **'Nasıl ölçülür?'**
  String get zirveNasilOlculur;

  /// No description provided for @bestToughestDayTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dönemin en iyi ve en zor günü'**
  String get bestToughestDayTitle;

  /// En iyi gün kartının başlığı, dönemde tek gün ölçüldüyse ve artıdaysa (başlık satırla aynı kuraldan, Ar-Ge 7 Ara 22:06 #1).
  ///
  /// In tr, this message translates to:
  /// **'Dönemin en iyi günü'**
  String get bestDayTitle;

  /// bestDayTitle'ın tek ölçülen gün ekside iken söylenişi (kayıp gün 'en iyi' diye kutlanmaz).
  ///
  /// In tr, this message translates to:
  /// **'Dönemin en az düşen günü'**
  String get leastDownDayTitle;

  /// İki gün ölçüldü ama dönemde hiç artı ya da hiç eksi gün yok: 'en iyi ve en zor' vaadi tutmaz, nötr başlık.
  ///
  /// In tr, this message translates to:
  /// **'Dönemin uç günleri'**
  String get extremeDaysTitle;

  /// Kilitli en iyi/en zor gün kartının alt kilit satırı; iki gün satırı tarihleriyle açık, yüzdeler kilitli.
  ///
  /// In tr, this message translates to:
  /// **'Ne kadar olduğu Premium\'da'**
  String get bestDayLockedHint;

  /// bestDayLockedHint'in o günün en çok etkileyen varlığı ölçüldüğünde söylenişi: nedenin var olduğunu söyler, ad ve tutar kilitli.
  ///
  /// In tr, this message translates to:
  /// **'Ne kadar olduğu ve o gün seni en çok etkileyen varlık Premium\'da'**
  String get bestDayMoverLocked;

  /// No description provided for @bestDayRow.
  ///
  /// In tr, this message translates to:
  /// **'En iyi gün · {tarih}'**
  String bestDayRow(String tarih);

  /// No description provided for @leastDownDayRow.
  ///
  /// In tr, this message translates to:
  /// **'En az düşen gün · {tarih}'**
  String leastDownDayRow(String tarih);

  /// No description provided for @toughestDayRow.
  ///
  /// In tr, this message translates to:
  /// **'En zor gün · {tarih}'**
  String toughestDayRow(String tarih);

  /// No description provided for @leastUpDayRow.
  ///
  /// In tr, this message translates to:
  /// **'En az yükselen gün · {tarih}'**
  String leastUpDayRow(String tarih);

  /// No description provided for @bestDayFootnote.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız piyasa hareketi; eklediğin ve çektiğin para hariç.'**
  String get bestDayFootnote;

  /// En zor gün satırının altındaki gri satır: o günün kapanışından bugüne değişim (eklenen/çekilen para hariç).
  ///
  /// In tr, this message translates to:
  /// **'O günden beri {pct}'**
  String toughestDaySince(String pct);

  /// No description provided for @toughestDaySinceA11y.
  ///
  /// In tr, this message translates to:
  /// **'{satir}, {pct}. O günden beri değişim {degisim}.'**
  String toughestDaySinceA11y(String satir, String pct, String degisim);

  /// En iyi gün satırının altındaki gri satır: o gün portföyü en çok yükselten varlık ve TL etkisi.
  ///
  /// In tr, this message translates to:
  /// **'O gün en çok taşıyan: {ad} {tutar}'**
  String bestDayMover(String ad, String tutar);

  /// En zor gün satırının altındaki gri satır: o gün portföyü en çok düşüren varlık ve TL etkisi.
  ///
  /// In tr, this message translates to:
  /// **'O gün en çok düşüren: {ad} {tutar}'**
  String toughestDayMover(String ad, String tutar);

  /// No description provided for @dayRowA11y.
  ///
  /// In tr, this message translates to:
  /// **'{satir}, {pct}.'**
  String dayRowA11y(String satir, String pct);

  /// No description provided for @tarihCipiBugun.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get tarihCipiBugun;

  /// No description provided for @tarihCipiDun.
  ///
  /// In tr, this message translates to:
  /// **'Dün'**
  String get tarihCipiDun;

  /// No description provided for @tarihCipiBaskaTarih.
  ///
  /// In tr, this message translates to:
  /// **'Başka tarih'**
  String get tarihCipiBaskaTarih;

  /// No description provided for @tarihCipiSonIsGunuSemantik.
  ///
  /// In tr, this message translates to:
  /// **'{gun}, son işlem günü'**
  String tarihCipiSonIsGunuSemantik(String gun);

  /// No description provided for @tarihCipiSeciliTarihSemantik.
  ///
  /// In tr, this message translates to:
  /// **'İşlem tarihi {tarih}, değiştir'**
  String tarihCipiSeciliTarihSemantik(String tarih);

  /// iOS sayı klavyesi üstü çubuk: sonraki giriş alanına geç
  ///
  /// In tr, this message translates to:
  /// **'Sonraki'**
  String get klavyeSonraki;

  /// iOS sayı klavyesi üstü çubuk: klavyeyi kapat
  ///
  /// In tr, this message translates to:
  /// **'Bitti'**
  String get klavyeBitti;

  /// Performans: yıl × ay getiri tablosu kartı başlığı
  ///
  /// In tr, this message translates to:
  /// **'Aylık getiri'**
  String get aylikGetiriBaslik;

  /// Aylık getiri tablosu kilit satırı
  ///
  /// In tr, this message translates to:
  /// **'Hangi ay kazandığını, hangi ay kaybettiğini Premium\'la gör'**
  String get aylikGetiriKilitli;

  /// Aylık getiri kilit satırı, kullanıcının defterindeki ay sayısıyla (seri çekilmez)
  ///
  /// In tr, this message translates to:
  /// **'{ay, plural, =1{1 aylık geçmişin var. Hangi ayları artıda kapattığını Premium\'la gör.} other{{ay} aylık geçmişin var. Hangi ayları artıda kapattığını Premium\'la gör.}}'**
  String aylikGetiriKilitliKisisel(int ay);

  /// Aylık getiri tablosu: yıl toplamı sütunu
  ///
  /// In tr, this message translates to:
  /// **'Yıl'**
  String get aylikGetiriYil;

  /// Aylık getiri tablosu: içinde bulunulan ayın etiketi (bugüne kadar)
  ///
  /// In tr, this message translates to:
  /// **'bu ay'**
  String get aylikGetiriBuAy;

  /// Ekran okuyucu: pozitif aylık getiri
  ///
  /// In tr, this message translates to:
  /// **'yüzde {deger} kazanç'**
  String aylikGetiriKazanc(String deger);

  /// Ekran okuyucu: negatif aylık getiri
  ///
  /// In tr, this message translates to:
  /// **'yüzde {deger} kayıp'**
  String aylikGetiriKayip(String deger);

  /// Ekran okuyucu: ölçülemeyen ay (ekranda —)
  ///
  /// In tr, this message translates to:
  /// **'veri yok'**
  String get aylikGetiriVeriYok;

  /// Ekran okuyucu: ay adı ve getirisi
  ///
  /// In tr, this message translates to:
  /// **'{ay}: {deger}'**
  String aylikGetiriHucre(String ay, String deger);

  /// Aylık getiri tablosu dipnotu
  ///
  /// In tr, this message translates to:
  /// **'Her ay, Özet\'teki getiriyle aynı yöntemle ölçülür: ay içinde para eklemen ya da çekmen yüzdeyi değiştirmez. Yıl, ayların bileşiğidir.'**
  String get aylikGetiriDipnot;

  /// Aylık getiri kartı, Premium kullanıcıda 6 aydan kısa geçmiş. hazir: ayın bulunma hâli (Şubat'ta / Şubat 2027'de)
  ///
  /// In tr, this message translates to:
  /// **'Tablo {asgari} ay dolunca burada açılır. Şu an {olculen} ay ölçüldü, {hazir} hazır.'**
  String aylikGetiriIlerleme(int asgari, int olculen, String hazir);

  /// Ekran okuyucu: 6 bölmeli ilerleme göstergesi. olculenEkli: sayı ve iyelik eki (3'ü)
  ///
  /// In tr, this message translates to:
  /// **'{asgari} aydan {olculenEkli} ölçüldü'**
  String aylikGetiriIlerlemeOkunan(int asgari, String olculenEkli);

  /// Aylık getiri kartı: seri hatası (ham hata gösterilmez)
  ///
  /// In tr, this message translates to:
  /// **'Tablo hesaplanamadı.'**
  String get aylikGetiriHata;

  /// Ekran okuyucu: sıfıra yuvarlanan aylık getiri (yönsüz)
  ///
  /// In tr, this message translates to:
  /// **'yüzde {deger}'**
  String aylikGetiriYuzde(String deger);

  /// Ekran okuyucu: çerçeveli en iyi ay hücresi
  ///
  /// In tr, this message translates to:
  /// **'{ay}: {deger}, tablonun en iyi ayı'**
  String aylikGetiriHucreEnIyi(String ay, String deger);

  /// Ekran okuyucu: çerçeveli en zor ay hücresi
  ///
  /// In tr, this message translates to:
  /// **'{ay}: {deger}, tablonun en zor ayı'**
  String aylikGetiriHucreEnZor(String ay, String deger);

  /// Aylık getiri kartı alt cümlesi. artiEkli: sayı + iyelik/belirtme eki (14'ünü)
  ///
  /// In tr, this message translates to:
  /// **'{n} ayın {artiEkli} artıda kapattın.'**
  String aylikGetiriOzetArti(int n, String artiEkli);

  /// Aylık getiri kartı alt cümlesi: hiç artı ay yok
  ///
  /// In tr, this message translates to:
  /// **'{n} ayda artıda kapanan ay olmadı.'**
  String aylikGetiriOzetArtiYok(int n);

  /// Aylık getiri kartı: en iyi ve en zor ay
  ///
  /// In tr, this message translates to:
  /// **'En iyi ay {iyiAy} {iyiDeger}, en zor {zorAy} {zorDeger}.'**
  String aylikGetiriOzetUclar(
      String iyiAy, String iyiDeger, String zorAy, String zorDeger);

  /// Aylık getiri kartı: yalnız en iyi ay (aylar eşit)
  ///
  /// In tr, this message translates to:
  /// **'En iyi ay {iyiAy} {iyiDeger}.'**
  String aylikGetiriOzetEnIyi(String iyiAy, String iyiDeger);

  /// Aylık getiri dipnotu, tek satır; dokununca ayrıntı açılır
  ///
  /// In tr, this message translates to:
  /// **'Para ekleyip çekmen yüzdeyi değiştirmez.'**
  String get aylikGetiriDipnotKisa;

  /// Aylık getiri yıl satırı: TÜFE etiketi (ardından o yılın aynı aylarının TÜFE yüzdesi)
  ///
  /// In tr, this message translates to:
  /// **'TÜFE'**
  String get aylikGetiriTufe;

  /// Aylık getiri yıl satırı: reel getiri etiketi (ardından ok + yüzde)
  ///
  /// In tr, this message translates to:
  /// **'reel'**
  String get aylikGetiriReel;

  /// Ekran okuyucu: yıl satırı TÜFE ve reel getiriyle
  ///
  /// In tr, this message translates to:
  /// **'{yil}: {getiri}. TÜFE yüzde {tufe}, reel getiri {reel}.'**
  String aylikGetiriYilReelOkunan(
      String yil, String getiri, String tufe, String reel);

  /// Aylık getiri dipnot ayrıntısı: enflasyon kaynağı
  ///
  /// In tr, this message translates to:
  /// **'Enflasyon: TÜİK TÜFE. Yılın TÜFE\'si tablodaki aynı aylardan zincirlenir; aylardan birinin TÜFE\'si açıklanmadıysa reel yazılmaz.'**
  String get aylikGetiriKaynak;

  /// Profil satırı başlığı
  ///
  /// In tr, this message translates to:
  /// **'Zekât hesabı'**
  String get zkSatirBaslik;

  /// Profil satırı alt metni
  ///
  /// In tr, this message translates to:
  /// **'Portföyünden Diyanet ölçüsüyle tahmini hesap'**
  String get zkSatirAlt;

  /// Sheet açıklaması
  ///
  /// In tr, this message translates to:
  /// **'Elinde bir kameri yıldır (354 gün) nisap kadar varlık varsa, yıl içinde eklenenler dahil tüm varlıklarının bugünkü değerinden hesaplanır.'**
  String get zkAciklama;

  /// Zekâta tabi tutar satırı
  ///
  /// In tr, this message translates to:
  /// **'Bir yılı dolan varlıklar'**
  String get zkTabi;

  /// Havli dolmamış tutar satırı
  ///
  /// In tr, this message translates to:
  /// **'Yıl içinde eklenenler'**
  String get zkYeni;

  /// Havli dolmamış satır açıklaması
  ///
  /// In tr, this message translates to:
  /// **'Hesaba dahil'**
  String get zkYeniAlt;

  /// Borç giriş alanı etiketi
  ///
  /// In tr, this message translates to:
  /// **'Düşülecek borç (isteğe bağlı)'**
  String get zkBorcEtiket;

  /// Borç alanı yardım metni
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilmez'**
  String get zkBorcIpucu;

  /// Borç satırı
  ///
  /// In tr, this message translates to:
  /// **'Düşülen borç'**
  String get zkBorcSatir;

  /// Matrah satırı
  ///
  /// In tr, this message translates to:
  /// **'Hesaba giren tutar'**
  String get zkMatrah;

  /// Nisap satırı
  ///
  /// In tr, this message translates to:
  /// **'Nisap'**
  String get zkNisap;

  /// Nisap gramı ve kullanılan gram fiyatı
  ///
  /// In tr, this message translates to:
  /// **'{gram} g altın × {fiyat} (24 ayar gram)'**
  String zkNisapAyrinti(String gram, String fiyat);

  /// Sonuç başlığı
  ///
  /// In tr, this message translates to:
  /// **'Verilecek zekât (%2,5)'**
  String get zkSonuc;

  /// Nisap altı sonucu
  ///
  /// In tr, this message translates to:
  /// **'Hesaba giren tutar nisabın altında; bu hesaba göre zekât düşmüyor.'**
  String get zkNisapAlti;

  /// Fiyatsız varlık notu
  ///
  /// In tr, this message translates to:
  /// **'{sayi} varlığın fiyatı alınamadı, hesaba girmedi.'**
  String zkFiyatsiz(int sayi);

  /// Kapsam dışı türler
  ///
  /// In tr, this message translates to:
  /// **'Hesaba girmeyen türler: {turler}'**
  String zkHaric(String turler);

  /// Kur yok boş durumu
  ///
  /// In tr, this message translates to:
  /// **'Altın fiyatı şu an alınamadı'**
  String get zkKurYok;

  /// Kur yok boş durumu açıklaması
  ///
  /// In tr, this message translates to:
  /// **'Nisap gram altın fiyatıyla hesaplanır. Fiyat gelince hesap burada görünür.'**
  String get zkKurYokAlt;

  /// Zekât dipnotu (tam metin)
  ///
  /// In tr, this message translates to:
  /// **'Diyanet\'in yayımladığı ölçüyle tahmini hesaptır; dini hüküm için müftülüğe danış.'**
  String get zkDipnot;

  /// Havl dolmamış sonucu
  ///
  /// In tr, this message translates to:
  /// **'Bir yıl dolunca hesaplanır.'**
  String get zkHavlBekliyor;

  /// Havlin dolacağı gün
  ///
  /// In tr, this message translates to:
  /// **'Portföyün böyle kalırsa yıl {tarih} günü dolar.'**
  String zkHavlTarihi(String tarih);

  /// Çoklu seçim kipinin üst çubuk başlığı (Hareketler).
  ///
  /// In tr, this message translates to:
  /// **'{n} seçili'**
  String secimSayisi(int n);

  /// Hareketler toplu silme sonrası snack; yanında Geri al.
  ///
  /// In tr, this message translates to:
  /// **'{n} işlem silindi'**
  String hareketlerSilindi(int n);

  /// Ekran okuyucu: hareket satırında uzun basma eyleminin adı (seçim kipini açar).
  ///
  /// In tr, this message translates to:
  /// **'Seçmek için uzun bas'**
  String get hareketSecimIpucu;

  /// Kilitli temettü tahmini kartında kullanıcının kendi hisselerinden tek satır; tutar yok.
  ///
  /// In tr, this message translates to:
  /// **'Portföyündeki {n} hisse son 12 ayda temettü dağıttı: {adlar}'**
  String ttKancaVar(int n, String adlar);

  /// No description provided for @ttKancaYok.
  ///
  /// In tr, this message translates to:
  /// **'Portföyünde şu an temettü dağıtan BIST hissesi yok'**
  String get ttKancaYok;

  /// İlk üç kodun ardından kalan hisse sayısı.
  ///
  /// In tr, this message translates to:
  /// **'{adlar} +{n}'**
  String ttKancaFazla(String adlar, int n);

  /// No description provided for @prmAylikKancaAlim.
  ///
  /// In tr, this message translates to:
  /// **'{n} alımın'**
  String prmAylikKancaAlim(int n);

  /// No description provided for @prmAylikKancaSatis.
  ///
  /// In tr, this message translates to:
  /// **'{n} satışın'**
  String prmAylikKancaSatis(int n);

  /// No description provided for @prmAylikKancaTemettu.
  ///
  /// In tr, this message translates to:
  /// **'{n} temettün'**
  String prmAylikKancaTemettu(int n);

  /// Sayım listesinin son bağlacı.
  ///
  /// In tr, this message translates to:
  /// **'{bas} ve {son}'**
  String prmAylikKancaVe(String bas, String son);

  /// Kilitli aylık rapor kartında kullanıcının kendi defterinden tek satır; tutar yok.
  ///
  /// In tr, this message translates to:
  /// **'{ay} ayında {liste} var.'**
  String prmAylikKancaHareket(String ay, String liste);

  /// No description provided for @prmAylikKancaNot.
  ///
  /// In tr, this message translates to:
  /// **'{ay} ayı için {n} varlığının notu hazır.'**
  String prmAylikKancaNot(String ay, int n);

  /// No description provided for @prmAylikKancaIkisi.
  ///
  /// In tr, this message translates to:
  /// **'{ay} ayında {liste} var; {n} varlığının ay notu hazır.'**
  String prmAylikKancaIkisi(String ay, String liste, int n);

  /// Aylık raporda ayın kullanıcının kendi son 12 ayı içindeki yeri; renk yok.
  ///
  /// In tr, this message translates to:
  /// **'{arti, plural, =0{Bu ay son {n} ayın en iyisi.} other{Bu ay son {n} ayın en iyisi; {n} ayda {arti} ay artıdaydın.}}'**
  String prmKiyasEnIyi(int arti, int n);

  /// No description provided for @prmKiyasEnZayif.
  ///
  /// In tr, this message translates to:
  /// **'{arti, plural, =0{Bu ay son {n} ayın en zayıfı.} other{Bu ay son {n} ayın en zayıfı; {n} ayda {arti} ay artıdaydın.}}'**
  String prmKiyasEnZayif(int arti, int n);

  /// No description provided for @prmKiyasOrta.
  ///
  /// In tr, this message translates to:
  /// **'{arti, plural, =0{Son {n} ayda artıda kapanan ay olmadı; bu ay {n} ay içinde {sira}. sırada.} other{Son {n} ayda {arti} ay artıdaydın; bu ay {n} ay içinde {sira}. sırada.}}'**
  String prmKiyasOrta(int arti, int n, int sira);

  /// No description provided for @kilitli.
  ///
  /// In tr, this message translates to:
  /// **'Kilitli'**
  String get kilitli;

  /// Kilit satırının ikinci satırı; yalnız mağaza deneme hakkı uygun dediğinde.
  ///
  /// In tr, this message translates to:
  /// **'{gun} gün ücretsiz dene'**
  String kilitDenemeSatiri(int gun);

  /// No description provided for @xrKilitFonKisisel.
  ///
  /// In tr, this message translates to:
  /// **'Bu fon portföyünün {pay}\'{ek}.'**
  String xrKilitFonKisisel(String pay, String ek);

  /// No description provided for @ziKilitKisisel.
  ///
  /// In tr, this message translates to:
  /// **'Bu portföyün {pay}\'{ek} fon ve BES\'te.'**
  String ziKilitKisisel(String pay, String ek);

  /// No description provided for @todayGoalDateSaved.
  ///
  /// In tr, this message translates to:
  /// **'Hedef günün kayıtlı'**
  String get todayGoalDateSaved;

  /// No description provided for @portfolioLimitFree.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz planda tek portföy var. Varlıklarını Ana portföyde tutmaya devam edebilirsin.'**
  String get portfolioLimitFree;

  /// No description provided for @zirveKatilimPremiumNotu.
  ///
  /// In tr, this message translates to:
  /// **'Zirve\'ye katılım Premium ile. Metni okuyup onayladığında Premium sayfası açılır.'**
  String get zirveKatilimPremiumNotu;

  /// No description provided for @ziOkunamadi.
  ///
  /// In tr, this message translates to:
  /// **'Fonların içi şu an okunamadı'**
  String get ziOkunamadi;

  /// No description provided for @ziYayimlanmadi.
  ///
  /// In tr, this message translates to:
  /// **'Bu fonların dağılımı henüz yayımlanmadı'**
  String get ziYayimlanmadi;

  /// No description provided for @saatliBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Saatli bildirimler'**
  String get saatliBaslik;

  /// No description provided for @saatliTekil.
  ///
  /// In tr, this message translates to:
  /// **'Saatli bildirim'**
  String get saatliTekil;

  /// No description provided for @saatliEkle.
  ///
  /// In tr, this message translates to:
  /// **'Saatli bildirim ekle'**
  String get saatliEkle;

  /// No description provided for @saatliAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Seçtiğin saatlerde varlığın o anki fiyatını bildirim olarak gönderiyoruz.'**
  String get saatliAciklama;

  /// No description provided for @saatliKilitSatiri.
  ///
  /// In tr, this message translates to:
  /// **'Seçtiğin saatte fiyat bildirimi Premium\'da'**
  String get saatliKilitSatiri;

  /// No description provided for @saatliYenidenGonderilir.
  ///
  /// In tr, this message translates to:
  /// **'Premium\'la yeniden gönderilir'**
  String get saatliYenidenGonderilir;

  /// No description provided for @saatliSaatEkle.
  ///
  /// In tr, this message translates to:
  /// **'Saat ekle'**
  String get saatliSaatEkle;

  /// No description provided for @saatliSaatlerEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Saatler'**
  String get saatliSaatlerEtiket;

  /// No description provided for @saatliEnFazlaSaat.
  ///
  /// In tr, this message translates to:
  /// **'Varlık başına en fazla {n} saat'**
  String saatliEnFazlaSaat(int n);

  /// No description provided for @saatliSessizUyari.
  ///
  /// In tr, this message translates to:
  /// **'{saat} sessiz saatlerine denk geliyor; seçtiğin için yine de gönderilir.'**
  String saatliSessizUyari(String saat);

  /// No description provided for @saatliSinir.
  ///
  /// In tr, this message translates to:
  /// **'En fazla {varlik} varlık, varlık başına {saat} saat seçebilirsin.'**
  String saatliSinir(int varlik, int saat);

  /// No description provided for @saatliVarlikSec.
  ///
  /// In tr, this message translates to:
  /// **'Varlık seç'**
  String get saatliVarlikSec;

  /// No description provided for @saatliAra.
  ///
  /// In tr, this message translates to:
  /// **'Varlık ara'**
  String get saatliAra;

  /// No description provided for @saatliSonucYok.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşen varlık yok'**
  String get saatliSonucYok;

  /// No description provided for @saatliSaatSayisi.
  ///
  /// In tr, this message translates to:
  /// **'{n, plural, =1{1 saat} other{{n} saat}}'**
  String saatliSaatSayisi(int n);

  /// No description provided for @saatliKuruluEtiket.
  ///
  /// In tr, this message translates to:
  /// **'{n, plural, =1{1 saatte bildirim kurulu} other{{n} saatte bildirim kurulu}}'**
  String saatliKuruluEtiket(int n);

  /// No description provided for @saatliAyarAlt.
  ///
  /// In tr, this message translates to:
  /// **'Seçtiğin saatte fiyat'**
  String get saatliAyarAlt;

  /// No description provided for @saatliAktifSayi.
  ///
  /// In tr, this message translates to:
  /// **'{n, plural, =1{1 varlık} other{{n} varlık}}'**
  String saatliAktifSayi(int n);

  /// No description provided for @saatliSaatSil.
  ///
  /// In tr, this message translates to:
  /// **'{saat} saatini kaldır'**
  String saatliSaatSil(String saat);

  /// No description provided for @saatliSayac.
  ///
  /// In tr, this message translates to:
  /// **'{n}/{enFazla}'**
  String saatliSayac(int n, int enFazla);

  /// No description provided for @saatliZatenEkli.
  ///
  /// In tr, this message translates to:
  /// **'{saat} listede'**
  String saatliZatenEkli(String saat);

  /// No description provided for @saatliDolu.
  ///
  /// In tr, this message translates to:
  /// **'Yeni saat için birini kaldır.'**
  String get saatliDolu;

  /// No description provided for @saatliSaatYok.
  ///
  /// In tr, this message translates to:
  /// **'Henüz saat seçmedin.'**
  String get saatliSaatYok;

  /// No description provided for @saatliEkleVeKaydet.
  ///
  /// In tr, this message translates to:
  /// **'{saat}\'i ekle ve kaydet'**
  String saatliEkleVeKaydet(String saat);

  /// No description provided for @saatliSilindi.
  ///
  /// In tr, this message translates to:
  /// **'Saatli bildirim silindi'**
  String get saatliSilindi;

  /// No description provided for @pwdSaatliEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Saatli bildirim'**
  String get pwdSaatliEtiket;

  /// No description provided for @pwdSaatliBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Seçtiğin varlığın fiyatı, seçtiğin saatte telefonuna gelsin.'**
  String get pwdSaatliBaslik;

  /// No description provided for @pwdSaatliUcretsiz.
  ///
  /// In tr, this message translates to:
  /// **'Sabah ve akşam özeti'**
  String get pwdSaatliUcretsiz;

  /// No description provided for @pwdSaatliPremium.
  ///
  /// In tr, this message translates to:
  /// **'{varlik} varlık, günde {saat} saat'**
  String pwdSaatliPremium(int varlik, int saat);

  /// No description provided for @yenilemeBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Yenileme sıklığı'**
  String get yenilemeBaslik;

  /// No description provided for @canliEtkinlikYenilemeBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama kapalıyken yenileme'**
  String get canliEtkinlikYenilemeBaslik;

  /// No description provided for @yenilemeHerDakika.
  ///
  /// In tr, this message translates to:
  /// **'Her dakika'**
  String get yenilemeHerDakika;

  /// No description provided for @yenilemeDakika.
  ///
  /// In tr, this message translates to:
  /// **'{dk} dk'**
  String yenilemeDakika(int dk);

  /// No description provided for @yenilemeBirSaat.
  ///
  /// In tr, this message translates to:
  /// **'1 saat'**
  String get yenilemeBirSaat;

  /// No description provided for @yenilemeSemantik.
  ///
  /// In tr, this message translates to:
  /// **'Yenileme sıklığı: {secenek}'**
  String yenilemeSemantik(String secenek);

  /// No description provided for @widgetYenilemeDipnot.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama kapalıyken altın, döviz ve kripto widget\'ı fiyatını bu sıklıkla tazeler. Portföy widget\'ı uygulamayı açtığında güncellenir. Sık yenileme pili daha çok tüketebilir. Telefon, pil durumuna göre yenilemeyi geciktirebilir.'**
  String get widgetYenilemeDipnot;

  /// No description provided for @canliEtkinlikYenilemeDipnot.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama açıkken rakamlar anında güncellenir. Sık yenileme pili daha çok tüketebilir. iOS, pil ve bağlantı durumuna göre güncellemeyi geciktirebilir.'**
  String get canliEtkinlikYenilemeDipnot;

  /// No description provided for @kosulBaslik.
  ///
  /// In tr, this message translates to:
  /// **'{ad} için gösterge alarmı'**
  String kosulBaslik(String ad);

  /// No description provided for @kosulGosterge.
  ///
  /// In tr, this message translates to:
  /// **'Gösterge'**
  String get kosulGosterge;

  /// No description provided for @kosulKendi.
  ///
  /// In tr, this message translates to:
  /// **'Kendi göstergen'**
  String get kosulKendi;

  /// No description provided for @kosulKosul.
  ///
  /// In tr, this message translates to:
  /// **'Koşul'**
  String get kosulKosul;

  /// No description provided for @kosulEsik.
  ///
  /// In tr, this message translates to:
  /// **'Kendi eşiğin'**
  String get kosulEsik;

  /// No description provided for @kosulEsikIpucu.
  ///
  /// In tr, this message translates to:
  /// **'Boş bırakırsan seçili değer'**
  String get kosulEsikIpucu;

  /// No description provided for @kosulAltinaIner.
  ///
  /// In tr, this message translates to:
  /// **'{deger} altına inerse'**
  String kosulAltinaIner(String deger);

  /// No description provided for @kosulUstuneCikar.
  ///
  /// In tr, this message translates to:
  /// **'{deger} üstüne çıkarsa'**
  String kosulUstuneCikar(String deger);

  /// No description provided for @kosulYukariKeser.
  ///
  /// In tr, this message translates to:
  /// **'Sinyali yukarı keserse'**
  String get kosulYukariKeser;

  /// No description provided for @kosulAsagiKeser.
  ///
  /// In tr, this message translates to:
  /// **'Sinyali aşağı keserse'**
  String get kosulAsagiKeser;

  /// No description provided for @kosulEmaKesisim.
  ///
  /// In tr, this message translates to:
  /// **'EMA kesişimi'**
  String get kosulEmaKesisim;

  /// No description provided for @kosulBetikKosulu.
  ///
  /// In tr, this message translates to:
  /// **'Koşul: {ad}'**
  String kosulBetikKosulu(String ad);

  /// No description provided for @kosulFiyatYukari.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat {ad} üstüne çıkarsa'**
  String kosulFiyatYukari(String ad);

  /// No description provided for @kosulFiyatAsagi.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat {ad} altına inerse'**
  String kosulFiyatAsagi(String ad);

  /// No description provided for @kosulSimdi.
  ///
  /// In tr, this message translates to:
  /// **'Şu an {ad}: {deger}'**
  String kosulSimdi(String ad, String deger);

  /// No description provided for @kosulOAn.
  ///
  /// In tr, this message translates to:
  /// **'O an {ad}: {deger}'**
  String kosulOAn(String ad, String deger);

  /// No description provided for @kosulGrafigiAc.
  ///
  /// In tr, this message translates to:
  /// **'Grafiği aç'**
  String get kosulGrafigiAc;

  /// No description provided for @gostergeAlarmKur.
  ///
  /// In tr, this message translates to:
  /// **'{ad} için alarm kur'**
  String gostergeAlarmKur(String ad);

  /// No description provided for @bszTumu.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get bszTumu;

  /// No description provided for @bszAlarmlar.
  ///
  /// In tr, this message translates to:
  /// **'Alarmlar'**
  String get bszAlarmlar;

  /// No description provided for @bszSinyaller.
  ///
  /// In tr, this message translates to:
  /// **'Sinyaller'**
  String get bszSinyaller;

  /// No description provided for @bszOzetler.
  ///
  /// In tr, this message translates to:
  /// **'Özetler'**
  String get bszOzetler;

  /// No description provided for @kosulGecis.
  ///
  /// In tr, this message translates to:
  /// **'{n, plural, =0{Son bir yılda bu koşul hiç oluşmadı.} other{Son bir yılda bu koşul {n} kez oluştu.}}'**
  String kosulGecis(int n);

  /// No description provided for @kosulNot.
  ///
  /// In tr, this message translates to:
  /// **'Günlük kapanışlar ve anlık fiyatla değerlendirilir. Bildirim yalnız senin kurduğun koşulu söyler; yatırım tavsiyesi değildir.'**
  String get kosulNot;

  /// No description provided for @kosulUcretsizTekAlarm.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsizde bir koşul alarmı kurulu. İkincisi Premium\'da.'**
  String get kosulUcretsizTekAlarm;

  /// No description provided for @kosulPineYok.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kendi göstergen yok. Grafikteki ƒx düğmesiyle ekleyebilirsin.'**
  String get kosulPineYok;

  /// No description provided for @kosulPineSecenekYok.
  ///
  /// In tr, this message translates to:
  /// **'Bu göstergede alarm kurulacak çizgi ya da koşul bulunamadı.'**
  String get kosulPineSecenekYok;

  /// No description provided for @kosulPineSinir.
  ///
  /// In tr, this message translates to:
  /// **'En fazla 20 kendi gösterge alarmı kurabilirsin.'**
  String get kosulPineSinir;

  /// No description provided for @kosulTekrarAciklama.
  ///
  /// In tr, this message translates to:
  /// **'Koşul her oluştuğunda, günde en fazla bir kez'**
  String get kosulTekrarAciklama;

  /// No description provided for @kosulGir.
  ///
  /// In tr, this message translates to:
  /// **'Göstergeyle kur'**
  String get kosulGir;

  /// No description provided for @kosulGirAlt.
  ///
  /// In tr, this message translates to:
  /// **'RSI, MACD ya da kendi Pine kodun'**
  String get kosulGirAlt;

  /// No description provided for @kosulCumleEsikAlti.
  ///
  /// In tr, this message translates to:
  /// **'{ad} {esik} altına inerse'**
  String kosulCumleEsikAlti(String ad, String esik);

  /// No description provided for @kosulCumleEsikUstu.
  ///
  /// In tr, this message translates to:
  /// **'{ad} {esik} üstüne çıkarsa'**
  String kosulCumleEsikUstu(String ad, String esik);

  /// No description provided for @kosulCumleCizgiYukari.
  ///
  /// In tr, this message translates to:
  /// **'{ad}, {karsi} çizgisini yukarı keserse'**
  String kosulCumleCizgiYukari(String ad, String karsi);

  /// No description provided for @kosulCumleCizgiAsagi.
  ///
  /// In tr, this message translates to:
  /// **'{ad}, {karsi} çizgisini aşağı keserse'**
  String kosulCumleCizgiAsagi(String ad, String karsi);

  /// No description provided for @kosulCumleFiyatYukari.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat {ad} üstüne çıkarsa'**
  String kosulCumleFiyatYukari(String ad);

  /// No description provided for @kosulCumleFiyatAsagi.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat {ad} altına inerse'**
  String kosulCumleFiyatAsagi(String ad);

  /// No description provided for @kosulCumleBetik.
  ///
  /// In tr, this message translates to:
  /// **'{ad} koşulu oluşursa'**
  String kosulCumleBetik(String ad);

  /// No description provided for @kosulBildirimKur.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim kur'**
  String get kosulBildirimKur;

  /// No description provided for @kosulCaldi.
  ///
  /// In tr, this message translates to:
  /// **'Koşul oluştu'**
  String get kosulCaldi;

  /// No description provided for @pwdAlarmKartEtiket.
  ///
  /// In tr, this message translates to:
  /// **'Alarm'**
  String get pwdAlarmKartEtiket;

  /// No description provided for @pwdAlarmKartBaslik.
  ///
  /// In tr, this message translates to:
  /// **'Kendi kuralın, her varlığında.'**
  String get pwdAlarmKartBaslik;

  /// No description provided for @pwdAlarmKartUcretsiz.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat ve yüzde alarmı, 1 gösterge alarmı'**
  String get pwdAlarmKartUcretsiz;

  /// No description provided for @pwdAlarmKartPremium.
  ///
  /// In tr, this message translates to:
  /// **'Her gösterge, çizgi alarmı ve kendi Pine kodun'**
  String get pwdAlarmKartPremium;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
