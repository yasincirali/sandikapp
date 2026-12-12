// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'sandık';

  @override
  String get loginTagline => 'Grow your treasure together.';

  @override
  String get email => 'Email';

  @override
  String get emailInvalid => 'Enter a valid email';

  @override
  String get password => 'Password';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get passwordMin6 => 'At least 6 characters';

  @override
  String get passwordRequired => 'Password required';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get forgotPassword => 'Forgot password';

  @override
  String get signIn => 'Sign In';

  @override
  String get noAccountRegister => 'Don\'t have an account? Sign up';

  @override
  String get register => 'Sign Up';

  @override
  String get registerWelcome => 'Welcome to your sandık.';

  @override
  String get registerSubtitle => 'Create your account in a few steps.';

  @override
  String get fullName => 'Full Name';

  @override
  String get passwordsMismatch => 'Passwords do not match';

  @override
  String get sifreKuralUzunluk => 'At least 8 characters';

  @override
  String get sifreKuralHarf => 'At least one letter';

  @override
  String get sifreKuralRakam => 'At least one number';

  @override
  String get haveAccountSignIn => 'Already have an account? Sign in';

  @override
  String get exit => 'Exit';

  @override
  String get tabHome => 'Home';

  @override
  String get tabPortfolio => 'Portfolio';

  @override
  String get tabPerformance => 'Performance';

  @override
  String get tabProfile => 'Profile';

  @override
  String get addAsset => 'Add asset';

  @override
  String get lockTitle => 'sandık is locked';

  @override
  String get lockFailed => 'Verification failed. Try again.';

  @override
  String get lockPrompt => 'Verify your identity to see your portfolio.';

  @override
  String get lockVerifying => 'Verifying…';

  @override
  String get lockNoDeviceCredential =>
      'Your device has no screen lock (Face ID, fingerprint or passcode) set up, so it cannot verify you.';

  @override
  String get lockDisableAndContinue => 'Turn off the lock and continue';

  @override
  String get lockSwitchAccount => 'Sign in with a different account';

  @override
  String get lockSwitchAccountTitle => 'Sign out';

  @override
  String get lockSwitchAccountBody =>
      'You will be signed out of this account and returned to the login screen. Your data is not deleted; it will be there when you sign back in.';

  @override
  String get unlock => 'Unlock';

  @override
  String get disclaimerTitle => 'Legal Notice';

  @override
  String get disclaimerIntro =>
      'To continue using the app, please read and accept the legal notice below.';

  @override
  String get disclaimerAcceptRow =>
      'I have read and accept the legal notice above.';

  @override
  String get disclaimerMustAccept =>
      'You must accept the legal notice to continue.';

  @override
  String get accept => 'I Accept';

  @override
  String get forgotTitle => 'Forgot Password';

  @override
  String get forgotIntro =>
      'Enter the email address we should send the code to.';

  @override
  String get sendCode => 'Send Code';

  @override
  String codeSentTo(String email) {
    return 'We sent a code to $email. Enter the code and your new password.';
  }

  @override
  String get code => 'Code';

  @override
  String get codeInvalid => 'Code missing or invalid';

  @override
  String get newPassword => 'New Password';

  @override
  String get newPasswordRepeat => 'Repeat New Password';

  @override
  String get updatePassword => 'Update Password';

  @override
  String get tryAnotherEmail => 'Try with a different email';

  @override
  String get passwordUpdatedTitle => 'Password updated';

  @override
  String get passwordUpdatedMessage =>
      'You can sign in with your new password. You will be taken to the home screen now.';

  @override
  String get otpTitle => 'Verify your email';

  @override
  String get otpExpired => 'The code has expired. Request a new one.';

  @override
  String get otpEnterFull => 'Please enter the full 6-digit code.';

  @override
  String get otpSentTitle => 'Code sent';

  @override
  String get otpSentMessage => 'A new 6-digit code was sent to your email.';

  @override
  String get otpExpiredShort => 'Code expired';

  @override
  String otpExpiresIn(String time) {
    return 'Code becomes invalid in $time';
  }

  @override
  String get sending => 'Sending…';

  @override
  String get requestNewCode => 'Request New Code';

  @override
  String get verify => 'Verify';

  @override
  String get otpNotReceived => 'Didn\'t get the code? ';

  @override
  String get resend => 'Resend';

  @override
  String resendIn(int seconds) {
    return 'Resend (${seconds}s)';
  }

  @override
  String get settings => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsAccount => 'Account & Security';

  @override
  String get settingsHelp => 'Help & Legal';

  @override
  String get settingsAppearanceSubtitle =>
      'Theme, base currency, language, investor level';

  @override
  String get settingsAccountSubtitle =>
      'Lock, devices, data download, delete account';

  @override
  String get settingsHelpSubtitle =>
      'FAQ, contact us, what\'s new and legal documents';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageNote =>
      'English is in beta: legal texts, the intro tour and gold/fund sub-category names stay Turkish.';

  @override
  String get textSize => 'Text size';

  @override
  String get textSizeSmall => 'Small';

  @override
  String get textSizeNormal => 'Default';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeXLarge => 'Extra large';

  @override
  String get textSizeNote =>
      'Applied on top of your phone\'s text size setting. Enlarging has a limit so screens stay intact.';

  @override
  String textSizeSemantics(String name) {
    return '$name text size';
  }

  @override
  String get investorLevel => 'Investor level';

  @override
  String get investorLevelNote =>
      'Only changes which metrics are shown; your calculations and data stay the same.';

  @override
  String get levelBeginner => 'Beginner';

  @override
  String get levelIntermediate => 'Intermediate';

  @override
  String get levelAdvanced => 'Advanced';

  @override
  String get levelIntermediateDesc =>
      'Today\'s view: technical signals, percentile, health card and annual return since your first buy.';

  @override
  String get levelAdvancedDesc =>
      'Intermediate + return per unit of risk, effect of your buy timing and recovery from drops (Summary › 1Y).';

  @override
  String get noAssetsYet => 'No assets added yet';

  @override
  String get addAssetVazgecBaslik => 'Discard your changes?';

  @override
  String get addAssetVazgecMetin =>
      'The quantity, commission or note you entered hasn\'t been saved. Leaving will discard it.';

  @override
  String get addAssetVazgecSil => 'Discard';

  @override
  String get addAssetVazgecKal => 'Keep editing';

  @override
  String get addAssetTitle => 'Add Asset';

  @override
  String get editAsset => 'Edit';

  @override
  String get add => 'Add';

  @override
  String get update => 'Update';

  @override
  String get save => 'Save';

  @override
  String get assetType => 'Asset Type';

  @override
  String get assetName => 'Asset name';

  @override
  String get nameRequired => 'Name required';

  @override
  String get quantity => 'Quantity';

  @override
  String get quantityInvalid => 'Valid quantity';

  @override
  String get purchasePrice => 'Purchase Price';

  @override
  String get optional => '· optional';

  @override
  String get auto => 'Automatic';

  @override
  String get invalid => 'Invalid';

  @override
  String get commission => 'Commission / Fees';

  @override
  String get cannotBeNegative => 'Cannot be negative';

  @override
  String get allTypes => 'All';

  @override
  String scopeCategory(String label) {
    return 'Category: $label';
  }

  @override
  String get retry => 'Try again';

  @override
  String get cancel => 'Cancel';

  @override
  String quickAllChip(String qty) {
    return 'All ($qty)';
  }

  @override
  String quickLastBuyChip(String miktar) {
    return 'Your last buy · $miktar';
  }

  @override
  String quickLastBuyChipSemantics(String miktar) {
    return 'Your last buy, $miktar';
  }

  @override
  String quickPrincipalChip(String miktar) {
    return 'Principal · $miktar';
  }

  @override
  String quickPrincipalChipSemantics(String miktar) {
    return 'Principal, $miktar';
  }

  @override
  String get quickPrincipalChipLocked => 'Principal';

  @override
  String get quickPrincipalChipLockedSemantics => 'Principal, locked, Premium';

  @override
  String quickPrincipalNote(String tutar) {
    return 'Selling this much gets you $tutar, your cost back';
  }

  @override
  String quickAmountQtyApprox(String miktar) {
    return '≈ $miktar';
  }

  @override
  String get quickAmountNeedsPrice =>
      'A unit price is needed to enter an amount';

  @override
  String get quickHolding => 'Holding';

  @override
  String quickAvgShort(String price) {
    return 'avg. $price';
  }

  @override
  String quickSaleGain(String tutar, String yuzde) {
    return 'Gain on this sale $tutar · $yuzde';
  }

  @override
  String quickSaleLoss(String tutar, String yuzde) {
    return 'Loss on this sale $tutar · $yuzde';
  }

  @override
  String quickBuyAvgCost(String yeni, String simdi) {
    return 'Your new average cost $yeni (now $simdi)';
  }

  @override
  String get fiyatBosIpucu => 'Leave empty to use that day\'s price';

  @override
  String get toplamKomisyonDahil => 'incl. fees';

  @override
  String get quickTargetAvg => 'Target average';

  @override
  String get quickTargetAvgField => 'Target average cost';

  @override
  String quickTargetAvgResult(String hedef, String adet, String birim) {
    return 'To bring your average down to $hedef: ~$adet $birim';
  }

  @override
  String get quickTargetAvgUnreachable =>
      'This average can\'t be reached at this price.';

  @override
  String get quickTargetAvgFillHint => 'Tap to fill the quantity';

  @override
  String get quickSaleFundTaxNote =>
      'Gross amount; fund withholding tax may be deducted from the gain.';

  @override
  String get quickUnitPrice => 'Unit price';

  @override
  String get quickTotalCost => 'Total cost';

  @override
  String get delete => 'Delete';

  @override
  String get sell => 'Sell';

  @override
  String get dividend => 'Dividend';

  @override
  String get profile => 'Profile';

  @override
  String get portfolio => 'Portfolio';

  @override
  String get myAssets => 'My Assets';

  @override
  String get watchlist => 'Watchlist';

  @override
  String get priceUpdateFailed =>
      'Prices could not be updated. Showing older data.';

  @override
  String offlinePricesAt(String saat, String ek) {
    return 'No internet · prices as of $saat';
  }

  @override
  String get offlinePricesUnknown => 'No internet · showing last prices';

  @override
  String get otpSentPrefix => 'We sent the 6-digit code to\n';

  @override
  String get otpSentSuffix => '';

  @override
  String get registerEmailInvalid => 'Enter a valid email.';

  @override
  String get refreshPrices => 'Refresh prices';

  @override
  String get portfolioActivity => 'Portfolio activity';

  @override
  String get seeAllTransactions => 'See all transactions';

  @override
  String get signalDeleteFailed =>
      'Could not delete the notification. Check your connection.';

  @override
  String get clearAllSignals => 'Clear all signals';

  @override
  String get clearAllLower => 'Clear all';

  @override
  String clearAllSignalsBody(int count) {
    return '$count notifications will move to history. To delete them for good, use the \"Delete History\" button there.';
  }

  @override
  String get clearVerb => 'Clear';

  @override
  String get clearAllUpper => 'Clear';

  @override
  String get noActiveSignals => 'No new notifications';

  @override
  String get historyUpper => 'History';

  @override
  String deleteHistoryCount(int count) {
    return 'Permanently delete $count notifications from history';
  }

  @override
  String get deleteHistoryTitle => 'Delete history';

  @override
  String deleteHistoryBody(int count) {
    return '$count notifications will be permanently deleted. This cannot be undone.';
  }

  @override
  String get permanentDeleteUpper => 'Delete Permanently';

  @override
  String get deleteHistoryButton => 'Delete History';

  @override
  String get signalNeutral => 'Neutral';

  @override
  String signalDeletedAt(String date) {
    return '$date · deleted';
  }

  @override
  String signalConfidence(int count) {
    return '$count indicators agree';
  }

  @override
  String get showBalance => 'Show balance';

  @override
  String get hideBalance => 'Hide balance';

  @override
  String get sortCriterion => 'Sort by';

  @override
  String tabSemanticsCount(String label, int count) {
    return '$label, $count assets';
  }

  @override
  String get noChange => 'No change';

  @override
  String get buyAction => 'Buy';

  @override
  String get sellAction => 'Sell';

  @override
  String get deleteAction => 'Delete';

  @override
  String activeAlertsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active price alerts',
      one: '1 active price alert',
    );
    return '$_temp0';
  }

  @override
  String get lastMonth => 'Last month';

  @override
  String get firstPurchase => 'First Purchase';

  @override
  String get avgCost => 'Avg. Cost';

  @override
  String get totalCost => 'Total Cost';

  @override
  String get currentValue => 'Current Value';

  @override
  String get dividendReceived => 'Dividends Received';

  @override
  String lotSummary(int buys, int sells) {
    String _temp0 = intl.Intl.pluralLogic(
      buys,
      locale: localeName,
      other: '$buys buys',
      one: '1 buy',
    );
    String _temp1 = intl.Intl.pluralLogic(
      sells,
      locale: localeName,
      other: '$buys buys · $sells removals',
      zero: '$_temp0',
    );
    return '$_temp1';
  }

  @override
  String get sortMarketValue => 'Market Value';

  @override
  String get sortHighToLow => 'High to Low';

  @override
  String get sortLowToHigh => 'Low to High';

  @override
  String get sortGainTry => 'Gain (TRY)';

  @override
  String get sortGainPct => 'Gain (%)';

  @override
  String get sortHighestFirst => 'Highest First';

  @override
  String get sortLowestFirst => 'Lowest First';

  @override
  String get assetFullName => 'Full Name';

  @override
  String get fundReportTitleUpper => 'Fund report card';

  @override
  String fundReportCategory(String category, String count) {
    return '$category · $count funds';
  }

  @override
  String get fundReportPeriod1m => '1 month';

  @override
  String get fundReportPeriodYtd => 'Year to date';

  @override
  String get fundReportPeriod1y => '1 year';

  @override
  String fundReportRank(String count, String rank) {
    return '#$rank of $count';
  }

  @override
  String fundReportReturnVsMedian(String ret, String median) {
    return 'Return $ret · category median $median';
  }

  @override
  String fundReportAboveMedian(String pts) {
    return '$pts pts above the median';
  }

  @override
  String fundReportBelowMedian(String pts) {
    return '$pts pts below the median';
  }

  @override
  String get fundReportAtMedian => 'At the median';

  @override
  String get fundReportFootnote =>
      'Source: TEFAS. Past returns do not indicate future returns.';

  @override
  String fundReportRisk(String value, String level) {
    return 'Risk value $value/7 · $level';
  }

  @override
  String fundReportRiskSemantics(String value, String level) {
    return 'Risk value $value out of 7, $level';
  }

  @override
  String get fundReportRiskLow => 'low';

  @override
  String get fundReportRiskMedium => 'medium';

  @override
  String get fundReportRiskHigh => 'high';

  @override
  String fundReportPanelLine(String count, String rank, String period) {
    return '#$rank of $count in its category ($period)';
  }

  @override
  String get assetTypeStock => 'Stocks';

  @override
  String get assetTypeFund => 'Funds';

  @override
  String get assetTypeFx => 'Currency';

  @override
  String get assetTypeGold => 'Gold';

  @override
  String get assetTypeCrypto => 'Crypto';

  @override
  String get assetTypeCommodity => 'Commodities';

  @override
  String get assetTypeOther => 'Other';

  @override
  String get tickerHintStock =>
      'e.g. THYAO.IS, GARAN.IS  (add .IS for Borsa İstanbul)';

  @override
  String get tickerHintFund =>
      'Leave empty if there is no Yahoo Finance code and enter the price manually';

  @override
  String get tickerHintFx => 'e.g. USDTRY=X, EURTRY=X, GBPTRY=X';

  @override
  String get tickerHintGold =>
      'e.g. XAUTRY=X (gram gold in TRY) or GC=F (ounce, USD)';

  @override
  String get tickerHintCrypto => 'Pick from the list, e.g. BTC, ETH';

  @override
  String get tickerHintCommodity =>
      'e.g. CL=F (oil), NG=F (natural gas), GC=F (gold ounce)';

  @override
  String get tickerHintOther => 'A Yahoo Finance symbol, or leave it empty';

  @override
  String assetTypeSemantics(String type) {
    return '$type type';
  }

  @override
  String get miktarModuAdet => 'Units';

  @override
  String miktarModuTutar(String sembol) {
    return 'Amount ($sembol)';
  }

  @override
  String miktarModuSemantik(String mod) {
    return 'Enter quantity as $mod';
  }

  @override
  String get tutarAlani => 'Amount';

  @override
  String get tutarGecersiz => 'Enter a valid amount';

  @override
  String get tutarFiyatGerekli => 'A price is needed to work out units';

  @override
  String tutardanAdetSatiri(String miktar) {
    return 'Calculated quantity: $miktar';
  }

  @override
  String get tutardanAdetFiyatYok =>
      'The quantity is worked out once a price is in. You can also enter the price yourself.';

  @override
  String get fonAdetIpucu =>
      'If your bank shows a different number of units, correct it. If the fund was bought at the next day\'s price, pick that day as the date.';

  @override
  String fiyatBirimBasina(String fiyat) {
    return '$fiyat per unit';
  }

  @override
  String kuyumcuFarkiAltin(String fark, String tutar) {
    return 'Dealer spread $fark. Sold today you\'d get $tutar.';
  }

  @override
  String kuyumcuFarkiDoviz(String fark, String tutar) {
    return 'Buy-sell spread $fark. Sold today you\'d get $tutar.';
  }

  @override
  String get tegPaylas => 'Share chart';

  @override
  String tegPaylasimMetni(String ad, String donem) {
    return '$ad · $donem · drawn with sandık';
  }

  @override
  String tegPaylasimZamani(String zaman) {
    return 'As of $zaman';
  }

  @override
  String tegPaylasimDonem(String aralik, String tarihler) {
    return '$aralik candles, $tarihler';
  }

  @override
  String get tegYanCevirIpucu =>
      'Turn your phone sideways for the detailed chart';

  @override
  String tegOzelPanelDikte(String ad) {
    return '$ad · separate pane in portrait';
  }

  @override
  String get total => 'total';

  @override
  String get bulkAdd => 'Bulk add';

  @override
  String get symbolHint => 'Type a symbol (e.g. AAPL, THYAO.IS)';

  @override
  String get companyNameHint =>
      'Company name (optional, fetched from the symbol)';

  @override
  String goldSemantics(String kind) {
    return '$kind gold';
  }

  @override
  String get commissionNote =>
      'Trading commission is added to your cost, so profit/loss shows the real figure.';

  @override
  String get commissionGold => 'Workmanship / fees';

  @override
  String get commissionNoteGold =>
      'Enter the jeweller\'s workmanship fee here; the gram price stays at the market price so profit/loss starts right.';

  @override
  String totalCostTlEquivalent(String amount, String currency, String rate) {
    return '≈ $amount · 1 $currency = $rate';
  }

  @override
  String get totalCostUpper => 'Total cost';

  @override
  String get transactionDate => 'Transaction date';

  @override
  String get addNote => 'Add a note';

  @override
  String get notesHint => 'Your notes...';

  @override
  String txBalanceChange(String once, String sonra) {
    return '$once → $sonra';
  }

  @override
  String txBalanceSemantics(String once, String sonra) {
    return 'Holding went from $once to $sonra';
  }

  @override
  String txPortfolioValueChange(String once, String sonra) {
    return 'Portfolio $once → $sonra';
  }

  @override
  String txPortfolioValueSemantics(String once, String sonra) {
    return 'Portfolio went from $once to $sonra';
  }

  @override
  String get txHasNote => 'Has a note';

  @override
  String txOpenNote(String name) {
    return '$name transaction, add a note';
  }

  @override
  String txOpenNoteWithNote(String name) {
    return '$name transaction, has a note, open note';
  }

  @override
  String txNoteMatchSemantics(String note) {
    return 'Found in note: $note';
  }

  @override
  String get noteSaved => 'Note saved';

  @override
  String get noteRemoved => 'Note removed';

  @override
  String get noteSaveFailed => 'Couldn\'t save the note';

  @override
  String get noteRemove => 'Remove note';

  @override
  String get txBuyAgain => 'Buy this again';

  @override
  String get noteNone => 'No note on this transaction.';

  @override
  String get noteAddHint =>
      'Why did you buy it, what\'s your target? Write a short note.';

  @override
  String get alertTargetAtCurrent =>
      'Target equals the current price, so the alert would fire right away. Enter a price above or below it.';

  @override
  String get notifTypeDividend => 'Dividend';

  @override
  String get dividendHistoryUpper => 'Dividends · last 12 months';

  @override
  String dividendRecordedTotal(String amount) {
    return 'Recorded (net): $amount';
  }

  @override
  String dividendYieldOnCost(String pct) {
    return 'Yearly yield on cost $pct';
  }

  @override
  String dividendYieldOnCostA11y(String pct) {
    return 'Net dividends you recorded in the last 12 months are $pct of your current cost. Yearly yield on cost.';
  }

  @override
  String get dividendYieldOnCostLocked =>
      'Your yearly yield on cost is part of Premium';

  @override
  String eldeTutmaSureYilAy(String yil, String ay) {
    return '$yil yr $ay mo';
  }

  @override
  String eldeTutmaSureYil(String yil) {
    return '$yil yr';
  }

  @override
  String eldeTutmaSatiri(String sure, String pct) {
    return 'Held for $sure · $pct a year on average';
  }

  @override
  String eldeTutmaA11y(String sure, String pct) {
    return 'You have held this for $sure. Counting your buys, sells and dividends, your average annual return is $pct.';
  }

  @override
  String gunlukGetiriSatiri(String tutar) {
    return 'About $tutar a day on average over the last 30 days';
  }

  @override
  String gunlukGetiriA11y(String tutar) {
    return 'Approximately $tutar a day on average over the last 30 days.';
  }

  @override
  String eldeTutmaKilitli(String sure) {
    return 'Held for $sure · your yearly average is in Premium';
  }

  @override
  String eldeTutmaTufeSatiri(String tufe, String reel) {
    return 'Inflation over the same period $tufe a year · real $reel';
  }

  @override
  String eldeTutmaTufeA11yKazanc(String tufe, String reel) {
    return 'Over the same period, inflation was $tufe percent a year; your real return is a $reel percent gain.';
  }

  @override
  String eldeTutmaTufeA11yKayip(String tufe, String reel) {
    return 'Over the same period, inflation was $tufe percent a year; your real return is a $reel percent loss.';
  }

  @override
  String eldeTutmaTufeA11yBasaBas(String tufe) {
    return 'Over the same period, inflation was $tufe percent a year; your real return is flat.';
  }

  @override
  String get fxSplitPrice => 'From price';

  @override
  String get fxSplitFx => 'From FX';

  @override
  String fxSplitA11y(String price, String fx) {
    return 'Part of your gain from price $price, part from the exchange rate $fx.';
  }

  @override
  String get fxSplitLocked =>
      'How much of your gain is price and how much is FX: Premium';

  @override
  String get fxSplitMissingRate =>
      'The rate on your purchase day isn\'t found yet; we retry daily';

  @override
  String get fxSplitSheetTitle => 'Where your gain came from';

  @override
  String get fxSplitSheetRate => 'Purchase rate → today\'s rate';

  @override
  String fxSplitSheetRateValue(String from, String to) {
    return '$from → $to';
  }

  @override
  String fxSplitSheetPriceBody(String gain, String rate) {
    return 'Gain in currency $gain × purchase rate $rate';
  }

  @override
  String fxSplitSheetFxBody(String value, String diff) {
    return 'Today\'s value in currency $value × rate change $diff';
  }

  @override
  String get fxSplitSheetAvg =>
      'Your average purchase price in currency → today';

  @override
  String fxSplitSheetAvgChange(String pct) {
    return 'Change in currency since purchase $pct';
  }

  @override
  String get fxSplitSheetTotal => 'Together: gain in TRY';

  @override
  String get fxSplitLockedLoss =>
      'How much of your loss is price and how much is FX: Premium';

  @override
  String fxSplitA11yLoss(String price, String fx) {
    return 'Part of your loss from price $price, part from the exchange rate $fx.';
  }

  @override
  String get fxSplitSheetTitleLoss => 'Where your loss came from';

  @override
  String get fxSplitSheetTotalLoss => 'Together: loss in TRY';

  @override
  String get kurVeBasaBasKilitli =>
      'The FX share and the rise needed to break even: Premium';

  @override
  String get fxSplitOpenHint => 'Opens the calculation details';

  @override
  String get gecmisFiyatlarSatiri => 'View as table';

  @override
  String get gecmisFiyatlarKilitli => 'Price history table is in Premium';

  @override
  String gecmisFiyatlarKilitliOzet(String donem, String sayi, String tarih) {
    return '$donem · $sayi closes · high on $tarih · table in Premium';
  }

  @override
  String gecmisFiyatlarSonAlis(String tarih, String pct) {
    return 'Your last buy $tarih · since then $pct';
  }

  @override
  String gecmisFiyatlarAlis(String miktar) {
    return 'Buy · $miktar';
  }

  @override
  String gecmisFiyatlarSatis(String miktar) {
    return 'Sell · $miktar';
  }

  @override
  String get gecmisFiyatlarAlisSatis => 'Buy and sell';

  @override
  String gecmisFiyatlarIslemA11y(String satir, String islem) {
    return '$satir. Your trade day: $islem';
  }

  @override
  String get gecmisFiyatlarBaslik => 'Price history';

  @override
  String gecmisFiyatlarAltMetin(String donem, String sayi) {
    return '$donem · $sayi closes, newest first';
  }

  @override
  String get gecmisFiyatlarTarih => 'Date';

  @override
  String get gecmisFiyatlarKapanis => 'Close';

  @override
  String get gecmisFiyatlarDegisim => 'Change';

  @override
  String get gecmisFiyatlarDipnot =>
      'Close is the day\'s last price; today\'s row is the latest price. Change is against the row below.';

  @override
  String gecmisFiyatlarSatirA11y(String tarih, String fiyat, String degisim) {
    return '$tarih, close $fiyat, $degisim';
  }

  @override
  String gecmisFiyatlarArtis(String yuzde) {
    return 'up $yuzde from the previous close';
  }

  @override
  String gecmisFiyatlarDusus(String yuzde) {
    return 'down $yuzde from the previous close';
  }

  @override
  String get gecmisFiyatlarDegismedi => 'same as the previous close';

  @override
  String get gecmisFiyatlarOncekiYok => 'no previous close';

  @override
  String gecmisFiyatlarAltMetinSon(String donem, String sayi) {
    return '$donem · last $sayi closes, newest first';
  }

  @override
  String gecmisFiyatlarAltMetinHaftalik(String donem, String sayi) {
    return '$donem · $sayi weekly closes';
  }

  @override
  String gecmisFiyatlarAltMetinSonHaftalik(String donem, String sayi) {
    return '$donem · last $sayi weekly closes, newest first';
  }

  @override
  String get gecmisFiyatlarDipnotHaftalik =>
      'Each row is that week\'s last price; change is against the previous week.';

  @override
  String gecmisFiyatlarArtisHaftalik(String yuzde) {
    return 'up $yuzde from the previous week';
  }

  @override
  String gecmisFiyatlarDususHaftalik(String yuzde) {
    return 'down $yuzde from the previous week';
  }

  @override
  String get gecmisFiyatlarDegismediHaftalik => 'same as the previous week';

  @override
  String get gecmisFiyatlarOncekiYokHaftalik => 'no previous week';

  @override
  String get basaBasIcin => 'To break even';

  @override
  String basaBasYukselmeli(String oran) {
    return 'needs a $oran rise';
  }

  @override
  String basaBasCumle(String oran) {
    return 'Needs a $oran rise to break even';
  }

  @override
  String get basaBasIcinTemettuDahil => 'To break even (incl. dividends)';

  @override
  String basaBasYakin(String oran) {
    return '$oran left to break even';
  }

  @override
  String get basaBasKilitli => 'The rise needed to break even is in Premium';

  @override
  String get portfoyAcikPozisyonYok => 'You have no open positions right now';

  @override
  String portfoyHedefKayitliKilit(String portfoy) {
    return 'Your $portfoy goal is saved · progress is in Premium';
  }

  @override
  String get kopyalaKod => 'Copy code';

  @override
  String get kopyalaFiyat => 'Copy price';

  @override
  String get kopyalandi => 'Copied';

  @override
  String get kopyalaIpucu => 'copy options';

  @override
  String dividendEventLine(String lot, String perShare) {
    return '$lot shares × $perShare';
  }

  @override
  String dividendGrossAmount(String amount) {
    return '$amount gross';
  }

  @override
  String get dividendRecorded => 'Recorded';

  @override
  String get dividendRecordAction => 'Record';

  @override
  String get dugmeBasarili => 'Saved';

  @override
  String get dividendSourceNote =>
      'Source: Yahoo Finance · event amounts are gross';

  @override
  String dividendRecordActionA11y(String tarih) {
    return 'Record the $tarih dividend';
  }

  @override
  String dividendSuggestionLine(String ticker, String date) {
    return '$ticker · ex-date $date';
  }

  @override
  String dividendSuggestionGross(String lot, String perShare, String gross) {
    return '$lot shares × $perShare = $gross gross';
  }

  @override
  String dividendWithholdingAssumed(String rate, String cut, String net) {
    return '$rate withholding tax (−$cut) deducted: net $net. Edit if different.';
  }

  @override
  String dividendEnterNet(String gross) {
    return 'Gross $gross. Enter what you received after withholding tax.';
  }

  @override
  String get noteReadOnlyPartner =>
      'This record belongs to your partner; only they can edit its note.';

  @override
  String get noteReadOnlyDeleted =>
      'A deleted record\'s note can\'t be edited.';

  @override
  String get notesSection => 'Notes';

  @override
  String moreNotesCount(int count) {
    return '+$count more notes · in All Transactions';
  }

  @override
  String get searchAssetSymbolOrNote => 'Search asset, symbol or note';

  @override
  String quantitySemantics(String value) {
    return 'Quantity $value';
  }

  @override
  String get quickEntryTitle => 'Quick Entry';

  @override
  String get quickEntryHelp =>
      'One asset per line. Price is optional: leave it blank and the current price is fetched.\ne.g.  100 dollars  /  10 grams gold 4500 lira  /  GARAN 500 units';

  @override
  String get quickEntryPlaceholder =>
      '100 dollars\n10 grams gold 4500 lira\nGARAN 500 units 105 lira';

  @override
  String saveNAssets(int count) {
    return 'Save $count assets';
  }

  @override
  String get fillTheForm => 'Fill the form';

  @override
  String get bistStocks => 'BIST stocks';

  @override
  String get pickerInPortfolio => 'In your portfolio';

  @override
  String pickerFundReturn1y(String pct) {
    return '1Y $pct';
  }

  @override
  String get tefasFunds => 'TEFAS funds';

  @override
  String get fundsLoading => 'Loading funds...';

  @override
  String get nominalReturnInWindow => 'Your return in this window';

  @override
  String rangeChip(String start, String end) {
    return '$start - $end';
  }

  @override
  String get rangeToday => 'today';

  @override
  String get rangeSinceFirstBuy => 'First buy to today';

  @override
  String sinceCpiWindowEnd(String month) {
    return 'Since end of $month';
  }

  @override
  String get demoBannerTitle => 'Sample portfolio';

  @override
  String get demoBannerSubtitle => 'Sample holdings, live prices';

  @override
  String get demoCreateAccount => 'Create account';

  @override
  String get demoExit => 'Exit sample';

  @override
  String get demoAccountCardTitle => 'Build your own portfolio';

  @override
  String get demoAccountCardBody =>
      'Everything you see here works with your own holdings too. Create an account to add assets and save notes and alerts.';

  @override
  String get demoAccountCardSignIn => 'I already have an account';

  @override
  String get demoSaveSheetTitle => 'Create an account to save';

  @override
  String get demoSaveSheetBody =>
      'This is a sample portfolio; changes you make here are not saved. Create an account to build your own portfolio.';

  @override
  String get demoSaveSheetContinue => 'Keep exploring';

  @override
  String get demoPremiumSheetTitle => 'Create an account first for Premium';

  @override
  String get demoPremiumSheetBody =>
      'Premium is tied to your account, so it stays with you if you change phones. It can\'t be bought in the sample portfolio.';

  @override
  String get fundsEmptyRetry =>
      'We couldn\'t get the fund list right now. Try again in a moment.';

  @override
  String get fundsLoadFailed => 'Could not load funds';

  @override
  String get searchEllipsis => 'Search';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get pickStockPrompt => 'Pick a stock from the list or type its symbol';

  @override
  String get pickStock => 'Pick a stock';

  @override
  String get pickStockTap => 'Tap to pick a stock...';

  @override
  String get pickFundPrompt => 'Pick a fund';

  @override
  String get pickFund => 'Pick a fund';

  @override
  String get pickFundTap => 'Pick a fund';

  @override
  String get noResults => 'No results';

  @override
  String get priceNotAvailable => 'No price information';

  @override
  String get assetFallbackName => 'Asset';

  @override
  String get commodityHint => 'e.g. Oil (Brent)';

  @override
  String get identityStock => 'Stock';

  @override
  String get identityFund => 'Fund';

  @override
  String get identityGoldKind => 'Gold Type';

  @override
  String get goldSearchHint => 'Search: quarter, 22 carat, reşat…';

  @override
  String get goldTypes => 'Gold Types';

  @override
  String get goldGroupGram => 'Gram';

  @override
  String get goldGroupZiynet => 'Jewellery coins';

  @override
  String get goldGroupSikke => 'Historic coins';

  @override
  String get goldGroupOns => 'Ounce';

  @override
  String get goldUnitGram => 'g';

  @override
  String get commodityUnitPound => 'lb';

  @override
  String get commodityUnitBarrel => 'bbl';

  @override
  String get commodityUnitMmbtu => 'MMBtu';

  @override
  String get commodityOther => 'Other (enter symbol)';

  @override
  String get pickCommodityPrompt =>
      'Pick a commodity, or use Other to enter a symbol';

  @override
  String get pickCommodityTap => 'Pick a commodity';

  @override
  String get commodityOtherSelected => 'Other (enter the symbol below)';

  @override
  String commoditySelectedSemantics(String name) {
    return 'Selected commodity: $name. Double tap to change.';
  }

  @override
  String get goldUnitOunce => 'oz';

  @override
  String get identityCurrency => 'Currency';

  @override
  String get identityCommodity => 'Commodity';

  @override
  String noResultsFor(String q) {
    return 'No match for \"$q\"';
  }

  @override
  String get periodDaily => 'Daily';

  @override
  String get period1W => '1W';

  @override
  String get period1M => '1M';

  @override
  String get period3M => '3M';

  @override
  String get period6M => '6M';

  @override
  String get periodYtd => 'YTD';

  @override
  String get periodYtdLong => 'Year to date';

  @override
  String get period1Y => '1Y';

  @override
  String assetPerformanceSemantics(String name) {
    return 'Performance: $name';
  }

  @override
  String get setPriceAlert => 'Set a price alert';

  @override
  String get priceHistoryFailed =>
      'This asset\'s price history could not be fetched. Check your connection and try again.';

  @override
  String get otherTab => 'Other';

  @override
  String get noResultsShort => 'No results.';

  @override
  String get compare => 'Compare';

  @override
  String get clearShort => 'Clear';

  @override
  String get searchTickerOrName => 'Search ticker or name…';

  @override
  String get myPortfolioTab => 'My Portfolio';

  @override
  String get deleteAccountTitle => 'You are about to delete your account';

  @override
  String get deleteAccountBody =>
      'This cannot be undone.\n\nAll your portfolio records, performance history and partner links will be permanently deleted immediately.\n\nDo you want to continue?';

  @override
  String get continueAction => 'Continue';

  @override
  String get verifyIdentityTitle => 'Verify your identity';

  @override
  String get verifyIdentityBody =>
      'Your account was created with Apple/Google. You will be asked to sign in once more with the same account before deletion.';

  @override
  String get confirmWithPassword => 'Confirm with your password';

  @override
  String get confirmWithPasswordBody =>
      'For your security you need to confirm with your password.';

  @override
  String get deleteAccountSubscriptionNote =>
      'Note: your App Store / Google Play subscription is not cancelled when the account is deleted. Turn off renewal from the store\'s subscriptions page.';

  @override
  String get deleteAccountUpper => 'Delete account';

  @override
  String get accountDeletedTitle => 'Your account was deleted';

  @override
  String get accountDeletedBody => 'See you around.';

  @override
  String get investmentDisclaimer => 'Investment Advice Disclaimer';

  @override
  String get close => 'Close';

  @override
  String get feedbackTitle => 'Feedback & Suggestions';

  @override
  String get feedbackHint => 'Write your message…';

  @override
  String get send => 'Send';

  @override
  String get deletingAccount => 'Deleting your account…';

  @override
  String get deletingAccountBody =>
      'This can take a few seconds. Don\'t close the app.';

  @override
  String get diagnosticsUpper => 'Diagnostics';

  @override
  String get pushDiagnostics => 'Push Diagnostics';

  @override
  String get pushDiagnosticsSubtitle =>
      'Where the notification chain is broken; device APNs/FCM token state';

  @override
  String get signalNotifications => 'Technical signal notifications';

  @override
  String get signalNotificationsSubtitle =>
      'Get notified when a buy or sell indicator triggers';

  @override
  String get signalSettings => 'Signal settings';

  @override
  String get priceAlerts => 'Price alerts';

  @override
  String get partnerInviteNotifications => 'Partner invite notifications';

  @override
  String get partnerInviteNotificationsSubtitle =>
      'Get notified when a new partner request arrives';

  @override
  String get canliEtkinlikAltBaslik => 'Live activities';

  @override
  String get biometricLock => 'Biometric lock';

  @override
  String biometricLockYontem(String yontem) {
    String _temp0 = intl.Intl.selectLogic(
      yontem,
      {
        'faceId': 'Lock with Face ID',
        'touchId': 'Lock with Touch ID',
        'biyometrik': 'Biometric lock',
        'other': 'Lock with screen lock',
      },
    );
    return '$_temp0';
  }

  @override
  String get downloadMyData => 'Download my data';

  @override
  String get downloadMyDataSubtitle =>
      'Get your transactions as Excel, all your data as JSON';

  @override
  String get downloadMyDataExcel => 'Excel (all transactions)';

  @override
  String get downloadMyDataExcelSubtitle =>
      'Every buy, sell and dividend; opens as a spreadsheet';

  @override
  String get downloadMyDataJson => 'JSON (all data)';

  @override
  String get downloadMyDataJsonSubtitle =>
      'A complete machine-readable copy of your records';

  @override
  String get deleteMyAccount => 'Delete my account';

  @override
  String get deleteMyAccountSubtitle => 'All your data is permanently deleted';

  @override
  String get contactUs => 'Contact us';

  @override
  String get sssFonSoru => 'Why doesn\'t my fund price change during the day?';

  @override
  String get sssFonCevap =>
      'TEFAS publishes fund prices once a day, on business-day evenings. sandık shows that day\'s published price; it does not change during the day.';

  @override
  String get sssSiklikSoru => 'How often are prices updated?';

  @override
  String get sssSiklikCevap =>
      'While the app is open, prices refresh about every 30 seconds. Pull the list down to refresh right away. When the market is closed, the last close is shown.';

  @override
  String get sssKriptoSoru => 'Where do crypto prices come from?';

  @override
  String get sssKriptoCevap =>
      'Crypto prices come from Binance and update every day, weekends included.';

  @override
  String get sssVeriSoru => 'Where is my data stored, and how do I delete it?';

  @override
  String get sssVeriCevap =>
      'Your account and portfolio are stored on sandık\'s cloud servers; the Privacy Notice under Legal documents says which country they are kept in. From Profile › Account & Security you can download your data or delete your account with all its data.';

  @override
  String get sssOrtakSoru => 'How does the shared portfolio work?';

  @override
  String get sssOrtakCevap =>
      'Tap Shared portfolio in Profile, send your code to someone close, or enter theirs. After approval, both portfolios appear combined on one screen. You can leave any time.';

  @override
  String get sssPremiumSoru => 'What\'s in Premium, and how do I cancel?';

  @override
  String get sssPremiumCevap =>
      'Premium\'s features and current price are on the Sandık Premium page in Profile. The subscription runs through the store; to cancel, use the subscription settings in the App Store or Google Play.';

  @override
  String get sssBizeYaz => 'Still stuck? Write to us';

  @override
  String get replayTour => 'Replay the tour';

  @override
  String get yasalBelgelerBaslik => 'Legal documents';

  @override
  String get yasalBelgelerAlt =>
      'Privacy, terms, KVKK notice, explicit consent, investment disclaimer';

  @override
  String get feedbackDogrudanEposta => 'Write by email instead';

  @override
  String get legalUpper => 'Legal';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get privacyPolicySubtitle => 'How your data is processed';

  @override
  String get termsOfUse => 'Terms of Use';

  @override
  String get termsOfUseSubtitle => 'Service agreement';

  @override
  String get kvkkNotice => 'KVKK Disclosure Notice';

  @override
  String get kvkkNoticeSubtitle => 'Personal data processing notice';

  @override
  String get disclaimerSubtitle => 'View the legal notice you accepted';

  @override
  String themeSemantics(String name) {
    return '$name theme';
  }

  @override
  String baseCurrencySemantics(String name) {
    return 'Base currency $name';
  }

  @override
  String levelSemantics(String name) {
    return '$name level';
  }

  @override
  String get showAllDay => 'Show all day';

  @override
  String get showAllDaySubtitle =>
      'When off, it only appears in the hours you choose.';

  @override
  String get displayWindow => 'Display window';

  @override
  String get startTime => 'Start';

  @override
  String get endTime => 'End';

  @override
  String get showOnWeekend => 'Show on weekends too';

  @override
  String get showOnWeekendSubtitle =>
      'BIST is closed on weekends. With only stocks and funds you see the last close; with gold, FX or crypto it stays live.';

  @override
  String get showAmounts => 'Show amounts';

  @override
  String get showAmountsSubtitle =>
      'Shows amounts on the lock screen and in the Live Activity. Off by default because the lock screen is visible to anyone.';

  @override
  String get lockWidgetHowTo =>
      'You can add it to the lock screen too: touch and hold the lock screen → Customize → Lock Screen → tap the widget area → sandık.';

  @override
  String get anaEkranWidgetBaslik => 'Home screen widget';

  @override
  String get anaEkranaWidgetEkle => 'Add widget to home screen';

  @override
  String get anaEkranWidgetHowTo =>
      'To add it to your home screen: touch and hold an empty area of the Home Screen → tap + → choose sandık.';

  @override
  String get partnerActivityNotifications => 'Partner activity notifications';

  @override
  String get partnerActivityNotificationsSubtitle =>
      'Mention it in the daily brief when your partner adds to their portfolio';

  @override
  String get summaryPushTitle => 'Period summary notifications';

  @override
  String get watchlistSortMine => 'My order';

  @override
  String get watchlistSortGainers => 'Top gainers';

  @override
  String get watchlistSortLosers => 'Top losers';

  @override
  String get watchlistSortMineHint => 'Long-press and drag to reorder';

  @override
  String get watchlistSortChangeHint => 'By change in the selected period';

  @override
  String watchlistSortSemantics(String secim) {
    return 'Sort: $secim';
  }

  @override
  String get watchlistMoveUp => 'Move up';

  @override
  String get watchlistMoveDown => 'Move down';

  @override
  String get summaryPushSubtitle =>
      'Your weekly and monthly portfolio summary. The monthly inflation notice comes separately';

  @override
  String get quietHours => 'Quiet hours';

  @override
  String get biometricLockSubtitleIos =>
      'Ask for Face ID or passcode when opening the app';

  @override
  String get biometricLockSubtitleAndroid =>
      'Ask for fingerprint or screen lock when opening the app';

  @override
  String get doneTitle => 'Done';

  @override
  String get alreadyPartners => 'Already Partners';

  @override
  String get ownCode => 'Your Own Code';

  @override
  String get expiredTitle => 'Expired';

  @override
  String get waitABit => 'Hold On';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get cancelInviteTitle => 'Cancel partner request';

  @override
  String get cancelInviteBody =>
      'Are you sure you want to cancel the partner request you sent?';

  @override
  String get yesCancel => 'Yes, cancel it';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get partnerActionsUpper => 'Partner actions';

  @override
  String get myPartnersUpper => 'My partners';

  @override
  String get generateInviteCode => 'Generate invite code';

  @override
  String get shareInviteCode => 'Share invite code';

  @override
  String get generateInviteCodeBody =>
      'Send the code to your partner. Once they enter it, you get an approval request.';

  @override
  String get enterPartnerCode => 'Enter partner code';

  @override
  String get enterPartnerCodeBody =>
      'Enter the code your partner sent you (e.g. KRHNJ-8P2SW). They then need to approve.';

  @override
  String tooManyAttempts(String wait) {
    return 'Too many attempts. You can try again in $wait.';
  }

  @override
  String awaitingApproval(String name) {
    return 'Waiting for $name to approve...';
  }

  @override
  String get removePartnerSemantics => 'Remove partner';

  @override
  String get removePartnerTitle => 'Remove partnership';

  @override
  String removePartnerBody(String name) {
    return 'Are you sure you want to remove your partnership with $name?';
  }

  @override
  String get removeWord => 'Remove';

  @override
  String get pendingRequestsUpper => 'Pending partner requests';

  @override
  String get wantsToPartner => 'Wants to partner up';

  @override
  String get rejectRequest => 'Reject partner request';

  @override
  String get acceptRequest => 'Accept partner request';

  @override
  String get sandikPremium => 'sandık Premium';

  @override
  String get codeCopied => 'Code generated and copied to clipboard';

  @override
  String tooManyFailedAttempts(String wait) {
    return 'Too many failed attempts.\nYou can try again in $wait.';
  }

  @override
  String partnershipCreated(String name) {
    return 'You are now partners with $name.';
  }

  @override
  String get requestRejected => 'The partner request was rejected.';

  @override
  String get requestCancelled => 'The partner request was cancelled.';

  @override
  String get partnershipAccepted => 'Partnership accepted.';

  @override
  String get sendingEllipsis => 'Sending...';

  @override
  String waitFor(String wait) {
    return 'Wait: $wait';
  }

  @override
  String get requestPartnership => 'Request partnership';

  @override
  String get generateCode => 'Generate code';

  @override
  String get tabChart => 'Chart';

  @override
  String get tabSummary => 'Summary';

  @override
  String modeInfoSemantics(String mode) {
    return 'About $mode mode';
  }

  @override
  String get noChartData => 'No chart data';

  @override
  String get noAssetsYetTitle => 'You have no assets yet';

  @override
  String noAssetsOfTypeTitle(String type) {
    return 'No $type in your portfolio';
  }

  @override
  String get noAssetsChartBody =>
      'As you add assets, your portfolio performance turns into a chart here.';

  @override
  String get noAssetsOfTypeChartBody =>
      'Add an asset of this type and its performance appears here. You can pick another type.';

  @override
  String get noHistoryAllBody =>
      'Price history is not tracked for your assets; their value counts in the total but no time chart can be drawn.';

  @override
  String get youngPortfolioTitle => 'No history for this period yet';

  @override
  String get youngPortfolioBody =>
      'Your portfolio is newer than the selected period. The chart fills in as trading days pass. See today\'s move in the Daily view.';

  @override
  String get forceUpdateTitle => 'Update required';

  @override
  String get forceUpdateBody =>
      'This version of Sandık is no longer supported. Update the app to continue; your data is safe.';

  @override
  String get forceUpdateButton => 'Update';

  @override
  String get serverMovedTitle => 'Sandık has moved';

  @override
  String get serverMovedBodyAndroid =>
      'We moved to a faster server. Close and reopen the app to continue. You\'ll be asked to sign in once; your password and data are unchanged.';

  @override
  String get serverMovedBodyIos =>
      'We moved to a faster server. Close the app (swipe it up) and reopen it to continue. You\'ll be asked to sign in once; your password and data are unchanged.';

  @override
  String get serverMovedCloseButton => 'Close the app';

  @override
  String noHistoryTypeBody(String type) {
    return 'Price history is not tracked for $type. Its value counts in the portfolio total, but no time chart can be drawn.';
  }

  @override
  String get simModeTitle => 'Simulation Mode';

  @override
  String get simModeBody =>
      'This is how the chart would look if you had held today\'s portfolio unchanged for the whole period. Past buys and sells are ignored.';

  @override
  String get chartDataFailed => 'Could not load chart data';

  @override
  String get chartDataFailedBody =>
      'Price history could not be fetched. Check your connection and try again.';

  @override
  String get changeByTypeUpper => 'By type · price effect';

  @override
  String get noData => 'No data';

  @override
  String get tooltipReturn => '\nReturn ';

  @override
  String get tooltipBuy => '\nBuy  +';

  @override
  String get tooltipSell => '\nSell −';

  @override
  String get tooltipNet => '\nNet ';

  @override
  String get tooltipInvested => '\nTotal invested ';

  @override
  String chartTxBuy(String when, String price) {
    return 'Buy $when · $price';
  }

  @override
  String chartTxSell(String when, String price) {
    return 'Sell $when · $price';
  }

  @override
  String crosshairNetBuy(String amount) {
    return 'Net buy +$amount';
  }

  @override
  String crosshairNetSell(String amount) {
    return 'Net sell −$amount';
  }

  @override
  String get crosshairNetFlat => 'No net change';

  @override
  String crosshairTxCount(int count) {
    return '$count trades';
  }

  @override
  String crosshairBuySellDetail(String buy, String sell) {
    return 'Buy $buy · Sell $sell';
  }

  @override
  String get performanceTitle => 'Performance';

  @override
  String get intervalWeekly => 'Weekly';

  @override
  String get intervalMonthly => 'Monthly';

  @override
  String get intervalYearly => 'Yearly';

  @override
  String lastNWeeksNet(int n) {
    return 'last $n weeks · net';
  }

  @override
  String lastNMonthsNet(int n) {
    return 'last $n months · net';
  }

  @override
  String lastNYearsNet(int n) {
    return 'last $n years · net';
  }

  @override
  String get avgContributingWeek => 'Average per contributing week';

  @override
  String get avgContributingMonth => 'Average per contributing month';

  @override
  String get avgContributingYear => 'Average per contributing year';

  @override
  String get vsLastWeek => 'Compared to last week';

  @override
  String get vsLastMonth => 'Compared to last month';

  @override
  String get vsLastYear => 'Compared to last year';

  @override
  String get ongoingWeek => ', ongoing week';

  @override
  String get ongoingMonth => ', ongoing month';

  @override
  String get ongoingYear => ', ongoing year';

  @override
  String get trendUpWeek => 'This week is above your earlier contributions.';

  @override
  String get trendUpMonth => 'This month is above your earlier contributions.';

  @override
  String get trendUpYear => 'This year is above your earlier contributions.';

  @override
  String get trendDownWeek => 'This week is below your earlier contributions.';

  @override
  String get trendDownMonth =>
      'This month is below your earlier contributions.';

  @override
  String get trendDownYear => 'This year is below your earlier contributions.';

  @override
  String get trendFlatWeek => 'Your contributions are steady week to week.';

  @override
  String get trendFlatMonth => 'Your contributions are steady month to month.';

  @override
  String get trendFlatYear => 'Your contributions are steady year to year.';

  @override
  String get biggestMoverToday => 'Today\'s biggest mover';

  @override
  String get weekExtremes => 'This week\'s extremes';

  @override
  String get lastMonthPeriod => 'the last month';

  @override
  String get last6MonthsPeriod => 'the last 6 months';

  @override
  String get ytdExtremes => 'Year-to-date extremes';

  @override
  String get ytdPeriod => 'year to date';

  @override
  String get sixMonthExtremes => 'Six-month extremes';

  @override
  String get lastYearPeriod => 'the last year';

  @override
  String get yearCurve => 'Year curve';

  @override
  String get last3MonthsPeriod => 'the last 3 months';

  @override
  String get threeMonthExtremes => 'Three-month extremes';

  @override
  String get last5YearsPeriod => 'the last 5 years';

  @override
  String get fiveYearExtremes => 'Five-year extremes';

  @override
  String get fiveYearCurve => 'Five-year curve';

  @override
  String moneyReturnPeriod(String period) {
    return 'Return on your money · $period';
  }

  @override
  String get whereItCameFrom => 'Where it came from';

  @override
  String get periodStart => 'Period start';

  @override
  String get commissionPaid => 'Commission paid';

  @override
  String get contributionNotReturn =>
      'The percentage comes only from the price effect. Cash dividends are part of the return; they went to your pocket, so the bridge shows them on their own line as an outflow.';

  @override
  String annualRatePct(String pct) {
    return '$pct a year';
  }

  @override
  String periodTotalPct(String pct) {
    return 'Period total $pct';
  }

  @override
  String get periodCourse => 'Course over the period';

  @override
  String greenDaysOfTotal(int total, int up) {
    return '$up of $total trading days closed up.';
  }

  @override
  String get againstInflation => 'Against inflation';

  @override
  String get nominalReturn => 'Your return';

  @override
  String cpiWindowRange(String start, String end) {
    return 'Measured: $start - $end';
  }

  @override
  String cpiWindowMonth(String month) {
    return 'Measured month: $month';
  }

  @override
  String get periodCpi => 'Inflation (CPI)';

  @override
  String get realReturn => 'Real return';

  @override
  String get cpiNotLoaded => 'Inflation data has not loaded yet.';

  @override
  String get cpiNotLoadedBody =>
      'When the inflation index arrives, your portfolio\'s real return appears here. No estimated figure is shown.';

  @override
  String get allocationChange => 'Allocation change';

  @override
  String get sixMonthComparison => 'Six-month comparison';

  @override
  String get portfolioCharacter => 'Your portfolio\'s character';

  @override
  String get mostPatientAsset => 'Your most patient asset';

  @override
  String nDays(int n) {
    return '$n days';
  }

  @override
  String get shareSummary => 'Share your summary';

  @override
  String get savingDiscipline => 'Your saving discipline';

  @override
  String get noNewMoney =>
      'No new money entered your portfolio in this window.';

  @override
  String get highestWord => 'Highest';

  @override
  String get contributingPeriods => 'Periods with contributions';

  @override
  String portfolioHealthPeriod(String period) {
    return 'Portfolio health · $period';
  }

  @override
  String get maxDrawdown => 'Largest drawdown';

  @override
  String get volatility => 'Volatility';

  @override
  String get volatilityBody =>
      'This is how much your portfolio value swung on average over the year. High is neither good nor bad; it just means bigger ups and downs.';

  @override
  String get concentration => 'Concentration';

  @override
  String get moneyReturnAnnual => 'Since you started (annual)';

  @override
  String get xirrBody =>
      'The annual compound return of the money you invested. The calculation takes into account the dates you invested on.';

  @override
  String get periodMarketReturnLabel => 'Selected period\'s return';

  @override
  String get xirrVsMarketBody =>
      'The two numbers do not contradict: the top one runs from your first buy to today and also accounts for when you bought; the bottom one measures only the market\'s move in the selected period.';

  @override
  String get advancedMetricsYear => 'Advanced metrics · last year';

  @override
  String notEnoughHistory(String period) {
    return 'Not enough history for $period';
  }

  @override
  String get notEnoughHistoryBody =>
      'The summary appears on its own once this period fills up.';

  @override
  String nAssetsPeriod(int count, String period) {
    return '$count assets · $period';
  }

  @override
  String get chartLoadFailed => 'The chart could not be loaded.';

  @override
  String get notEnoughPriceHistory => 'Not enough price history for a chart.';

  @override
  String portfolioLineInfoDaily(String name) {
    return 'In the daily view the $name line shows your real value, the same as the daily chart on the Performance screen.';
  }

  @override
  String get portfolioLineInfoSim =>
      'This line shows what would have happened had you held today\'s assets since the start of the period; it is not your realised return.';

  @override
  String addToPortfolioSemantics(String name) {
    return 'Add $name to my portfolio';
  }

  @override
  String get noWatchlistYet => 'You are not watching anything yet';

  @override
  String get noWatchlistBody =>
      'Watch it before you buy. Track the price without touching your portfolio.';

  @override
  String get addToWatchlist => 'Add to watchlist';

  @override
  String get notInPortfolioNote =>
      'These assets are not part of your portfolio.';

  @override
  String get addAssetsToCompare => 'Add assets to compare';

  @override
  String get addAssetsToCompareBody =>
      'You can also add assets you don\'t own.';

  @override
  String get inMyPortfolio => 'In my portfolio';

  @override
  String get noDataShort => 'no data';

  @override
  String get addToMyPortfolio => 'Add to my portfolio';

  @override
  String get comparisonDisclaimer =>
      'Past performance is not an indicator of future returns. Chart values show percentage change from the start of the period; commission, tax and dividends are not included.';

  @override
  String get searchAssetsHint => 'Search stocks, funds, gold or indices';

  @override
  String get noResultsFound => 'No results found';

  @override
  String get portfolioSeriesNote =>
      'Portfolios are computed series, not quoted on any market. Their returns are drawn as a percentage from the start of the period, just like an asset.';

  @override
  String get portfolioActivityTitle => 'Portfolio Activity';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String watchlistRowUp(String pct) {
    return 'up $pct';
  }

  @override
  String watchlistRowDown(String pct) {
    return 'down $pct';
  }

  @override
  String get watchlistRowFollowing => 'on your watchlist';

  @override
  String get watchlistSparklineWindow => '1 mo';

  @override
  String get watchlistPeriodSinceAdded => 'Since added';

  @override
  String watchlistSinceDate(String tarih) {
    return 'Since $tarih';
  }

  @override
  String watchlistRowSinceUp(String tarih, String pct) {
    return 'up $pct since $tarih';
  }

  @override
  String watchlistRowSinceDown(String tarih, String pct) {
    return 'down $pct since $tarih';
  }

  @override
  String watchlistRowSinceFlat(String tarih) {
    return 'unchanged since $tarih';
  }

  @override
  String get watchlistRowSinceUnknown =>
      'no closing price for the day it was added';

  @override
  String notificationsNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new notifications',
      one: '1 new notification',
    );
    return '$_temp0';
  }

  @override
  String get signOutAction => 'Sign out';

  @override
  String get baseCurrencyNameLira => 'Lira';

  @override
  String get baseCurrencyNameDollar => 'Dollar';

  @override
  String get baseCurrencyNameEuro => 'Euro';

  @override
  String get baseCurrencyNameGold => 'Gram gold';

  @override
  String get datePickerHelp => 'Select date';

  @override
  String get datePickerConfirm => 'Select';

  @override
  String get sortAssetsSemantics => 'Sort assets';

  @override
  String get showDetailsSemantics => 'Show details';

  @override
  String get hideDetailsSemantics => 'Hide details';

  @override
  String pricePreviewClose(String date) {
    return '$date close. This price will be saved';
  }

  @override
  String pricePreviewLastTradingClose(String date) {
    return 'Last trading day\'s close ($date). This price will be saved';
  }

  @override
  String priceAssignedClose(String date, String price) {
    return '$date close assigned: $price';
  }

  @override
  String priceAssignedLastTradingClose(String date, String price) {
    return 'Last trading day\'s ($date) close assigned: $price';
  }

  @override
  String todayRealAhead(String pts) {
    return '$pts pts ahead';
  }

  @override
  String todayRealBehind(String pts) {
    return '$pts pts behind';
  }

  @override
  String get todayRealEven => 'even';

  @override
  String recapPointsAhead(String n) {
    return 'You beat inflation by $n points';
  }

  @override
  String recapPointsBehind(String n) {
    return 'You trailed inflation by $n points';
  }

  @override
  String get loadingEllipsis => 'Loading…';

  @override
  String get widenDateRangeHint =>
      'Try widening the date range or clearing the search.';

  @override
  String get quickActionSearch => 'Search';

  @override
  String get createAlert => 'Create an alert';

  @override
  String get noAlertsYet => 'You have no alerts yet';

  @override
  String get noAlertsBody =>
      'Tap the bell on an asset\'s screen or create one here; we\'ll let you know even when the app is closed.';

  @override
  String get recreateAlert => 'Set again';

  @override
  String get raceTitle => 'Race';

  @override
  String get raceOptions => 'Race options';

  @override
  String get leaveRace => 'Leave the race';

  @override
  String get leaveRaceBody =>
      'You leave the ranking; your partners can no longer see your percentage. You can rejoin any time.';

  @override
  String get leaveWord => 'Leave';

  @override
  String get howReturnCalculated => 'How is the return calculated?';

  @override
  String get selectedPeriodReturn => 'Return on your picks';

  @override
  String get depositsDontChangeRank =>
      'Adding money doesn\'t change the ranking';

  @override
  String get everyoneMeasuredSame => 'Everyone is measured the same way';

  @override
  String get rankVsPortfolioNote =>
      'The \"Return on your money\" under your row is the number on the Performance screen: it also accounts for when and how much money you added. The ranking measures only your picks, so the two can differ.';

  @override
  String get rankSwapNote =>
      'Newcomers are measured only for as long as they have held their portfolio. Portfolios without price history are excluded from the ranking.';

  @override
  String get notInRace => 'You haven\'t joined the Race';

  @override
  String get notInRaceBody =>
      'Turn on participation to appear in the return ranking with your partners. Only partners who opt in can see each other\'s percentage. Your assets and total TRY value are never shared.';

  @override
  String get joinRace => 'Join the Race';

  @override
  String get addPartnerToRace => 'Add a partner and race together';

  @override
  String get raceNoListShared =>
      'No one\'s asset list is shared; only return percentages are ranked.';

  @override
  String get yourReturnUpper => 'Return on your picks';

  @override
  String get dataNotReady => 'Data is not ready.';

  @override
  String get leaderUpper => 'Leader';

  @override
  String get loadingUpper => 'Loading';

  @override
  String get globalRanking => 'Global Ranking';

  @override
  String get checkingAnonPool => 'Checking the anonymous pool…';

  @override
  String get comingSoonUpper => 'Soon';

  @override
  String get globalRankingSoon =>
      'Your rank opens once there are enough participants. Anonymous, KVKK compliant';

  @override
  String topPercentile(String period, int pct) {
    return 'You\'re in the top $pct% of the $period ranking';
  }

  @override
  String get topPortfolios => 'Top Portfolios';

  @override
  String get selectedPeriodReturnBody =>
      'The period is split into days; the return is calculated from the days you held each asset. The period choice changes the result.';

  @override
  String get depositsDontChangeRankBody =>
      'What counts is which assets you held, on which days. When and how much money you added does not affect this ratio; everything is valued at market prices.';

  @override
  String everyoneMeasuredSameBody(int gun) {
    return 'Everyone is measured with the same formula and the same prices. To be ranked, at least $gun days must have passed since you acquired your first asset. In anonymous rankings, the return of a buy or sell dated more than 3 days back is measured from the day it was entered.';
  }

  @override
  String get planYearly => 'Yearly';

  @override
  String get planMonthly => 'Monthly';

  @override
  String get subscriptionTerms =>
      'Payment is charged to your App Store account. The subscription renews automatically for the same period and price unless cancelled at least 24 hours before the period ends. Manage or cancel it under Settings › Apple ID › Subscriptions.';

  @override
  String get premiumUnlocked => 'Premium unlocked';

  @override
  String get pwAcildiDon => 'Back to where you were';

  @override
  String pwAcildiRapor(String ay) {
    return 'Your $ay report is ready';
  }

  @override
  String pwAcildiRaporSes(String ay) {
    return 'Your $ay report is ready. Tap to open the report.';
  }

  @override
  String pwAcildiTemettu(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n stocks',
      one: '1 stock',
    );
    return 'Dividend forecast: $_temp0';
  }

  @override
  String pwAcildiTemettuSes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n of your stocks',
      one: '1 of your stocks',
    );
    return 'The dividend forecast is ready for $_temp0. Tap to open the forecast.';
  }

  @override
  String pwAcildiSattiklarin(int n) {
    return 'Closed positions: $n';
  }

  @override
  String pwAcildiSattiklarinSes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n closed positions',
      one: '1 closed position',
    );
    return 'You have $_temp0. Tap to open the list.';
  }

  @override
  String pwAcildiAylikGetiri(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months',
      one: '1 month',
    );
    return 'Monthly returns table: $_temp0';
  }

  @override
  String pwAcildiAylikGetiriSes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months',
      one: '1 month',
    );
    return 'Your monthly returns table covers $_temp0. Tap to open the Performance tab.';
  }

  @override
  String pwAcildiSinir(int n) {
    return 'Asset limit removed: unlimited instead of $n assets';
  }

  @override
  String get sandikPremiumUpper => 'Sandık Premium';

  @override
  String get restorePurchase => 'Restore purchase';

  @override
  String get recapTitle => 'Your sandık Recap';

  @override
  String recapInYear(int year) {
    return 'in $year';
  }

  @override
  String get recapSubtitle => 'A short story of the year.';

  @override
  String recapDays(int n) {
    return '$n days';
  }

  @override
  String myRecapYear(int year) {
    return 'My $year Recap';
  }

  @override
  String recapReady(int year) {
    return 'Your $year Recap is ready';
  }

  @override
  String recapCardSubtitle(String character) {
    return 'A short story of the year: $character';
  }

  @override
  String medianAhead(String pts) {
    return '$pts points ahead of the median';
  }

  @override
  String get returnRanking => 'Return ranking';

  @override
  String returnRankingWith(String detail) {
    return 'Return ranking · $detail';
  }

  @override
  String percentileSemantics(int pct, String detail) {
    return 'Over the last 30 days you are above $pct percent of participants. $detail';
  }

  @override
  String get last30DaysLike => 'Over the last 30 days you\'re ahead of ';

  @override
  String nPeople(int n) {
    return '$n people';
  }

  @override
  String medianBehind(String pts) {
    return '$pts points behind the median';
  }

  @override
  String pointsAhead(String pts) {
    return '$pts points ahead';
  }

  @override
  String pointsBehind(String pts) {
    return '$pts points behind';
  }

  @override
  String get noChangeLower => 'no change';

  @override
  String get totalNetHidden => 'Total net worth hidden';

  @override
  String totalNetWorth(String amount) {
    return 'Total net worth $amount';
  }

  @override
  String get realisedFromSales => 'Realised from sales: ';

  @override
  String get includedDividend => 'Of which dividends: ';

  @override
  String deletedNRecords(int n) {
    return 'Deleted · $n records';
  }

  @override
  String get txDeleted => 'Deleted';

  @override
  String get txVoided => 'removed';

  @override
  String get seeAllShort => 'See all';

  @override
  String nTransactions(int n) {
    return '$n transactions';
  }

  @override
  String ayNetKatki(String tutar) {
    return 'Net $tutar';
  }

  @override
  String get txSell => 'Sale';

  @override
  String get txDividend => 'Dividend';

  @override
  String get txBuy => 'Purchase';

  @override
  String get gainWord => 'gain';

  @override
  String get costBasisGain => 'Gain vs. cost';

  @override
  String get costBasisLoss => 'Loss vs. cost';

  @override
  String get lossWord => 'loss';

  @override
  String get realisedFromSalesSemantics => 'realised from sales ';

  @override
  String get raceNoPartnerBody =>
      'You have no partners yet. You can already see your own period return and global percentile.';

  @override
  String get viewWord => 'View';

  @override
  String get newUpper => 'New';

  @override
  String get racePitch =>
      'A return ranking with your partners. Who is earning more?';

  @override
  String get joinWord => 'Join';

  @override
  String get raceCalculating => 'Calculating the race…';

  @override
  String rankFirst(String period) {
    return 'You\'re 1st in the $period ranking';
  }

  @override
  String rankNth(String period, String rank) {
    return 'You\'re $rank in the $period ranking';
  }

  @override
  String widenTheGap(String gap) {
    return 'Widen the gap, second is $gap% behind';
  }

  @override
  String get atTheTop => 'You\'re at the top. Keep the lead';

  @override
  String toPassPerson(String name, String diff) {
    return '+$diff% to pass $name';
  }

  @override
  String get higherInOtherPeriods =>
      'You rank higher in other periods. Tap to see';

  @override
  String get deleteAssetTitle => 'Delete Asset';

  @override
  String deleteAssetMulti(String name, int n) {
    return 'Permanently delete $n transaction records (buy/sell/dividend) for \"$name\"?';
  }

  @override
  String deleteAssetSingle(String name) {
    return 'Permanently delete \"$name\"?';
  }

  @override
  String get deleteAnyway => 'Delete anyway';

  @override
  String get deleteAssetWarning =>
      'This is not a sale: the asset leaves your totals and the history chart, its transactions stay under \"Deleted\". If you sold it, use \"Sell\".';

  @override
  String alarmAlsoDeleteTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Delete the $n alerts too?',
      one: 'Delete the alert too?',
    );
    return '$_temp0';
  }

  @override
  String alarmAlsoDeleteBody(int n, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$name was deleted. Your $n alerts are still active and keep watching the price.',
      one:
          '$name was deleted. Your alert is still active and keeps watching the price.',
    );
    return '$_temp0';
  }

  @override
  String alarmAlsoDeleteConfirm(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Delete alerts',
      one: 'Delete alert',
    );
    return '$_temp0';
  }

  @override
  String get alarmKeep => 'Keep alert';

  @override
  String get alarmDeleteFailed => 'Could not delete alerts';

  @override
  String get enterValidAmount => 'Enter a valid amount';

  @override
  String get dividendPayDate => 'Dividend payment date';

  @override
  String get addDividend => 'Add Dividend';

  @override
  String netAmountReceived(String name) {
    return '$name · net amount received';
  }

  @override
  String paymentDate(String date) {
    return 'Payment date: $date';
  }

  @override
  String get dividendNote =>
      'A dividend does not change your quantity; it is added to your total return.';

  @override
  String get enterValidQuantity => 'Enter a valid quantity';

  @override
  String get enterValidUnitPrice => 'Enter a valid unit price';

  @override
  String cannotExceedQuantity(String qty) {
    return 'You can\'t exceed the current quantity ($qty)';
  }

  @override
  String get depositAmountLabel => 'Amount';

  @override
  String cannotExceedBalance(String amount) {
    return 'You can\'t exceed the current balance ($amount)';
  }

  @override
  String transactionFailed(String error) {
    return 'Transaction failed. $error';
  }

  @override
  String get sellAllWarning =>
      'You are selling it all. The position leaves the list, the sale and profit/loss record are kept.';

  @override
  String get saleValue => 'Sale value';

  @override
  String get deleteAlertTitle => 'Delete alert';

  @override
  String deleteAlertAbove(String price) {
    return 'Delete the alert for rising above $price?';
  }

  @override
  String triggeredAlertSemantics(String price) {
    return 'Triggered alert $price, tap to set it again';
  }

  @override
  String alertAboveSemantics(String price) {
    return 'Above $price, tap to delete';
  }

  @override
  String alertTriggered(String price) {
    return '$price · triggered';
  }

  @override
  String deleteAlertBelow(String price) {
    return 'Delete the alert for falling below $price?';
  }

  @override
  String alertBelowSemantics(String price) {
    return 'Below $price, tap to delete';
  }

  @override
  String get addAssetFirst =>
      'Add an asset to your portfolio or watchlist first.';

  @override
  String alertSetAbove(String name, String price) {
    return 'Alert set for $name: rising above $price';
  }

  @override
  String get alertSetFailed => 'Could not set the alert';

  @override
  String get enterValidPrice => 'Enter a valid price';

  @override
  String alertForAsset(String name) {
    return 'Alert for $name';
  }

  @override
  String currentlyPrice(String price) {
    return 'Currently $price';
  }

  @override
  String get currentPriceUnknown => 'Current price unknown';

  @override
  String targetPctSemantics(String sign, int pct) {
    return 'Target percent $sign $pct';
  }

  @override
  String get setAlert => 'Set alert';

  @override
  String alertSetBelow(String name, String price) {
    return 'Alert set for $name: falling below $price';
  }

  @override
  String get plusWord => 'plus';

  @override
  String get minusWord => 'minus';

  @override
  String get widgetStepHold =>
      'Press and hold an empty spot on your home screen';

  @override
  String get widgetStepPlus => 'Tap the + in the top-left corner';

  @override
  String get widgetStepPickIos => 'Pick \"sandık\" from the list and add it';

  @override
  String get widgetStepPickAndroid =>
      'Find \"sandık\" and drag it to your home screen';

  @override
  String get widgetInstallTitle => 'See your portfolio on the home screen';

  @override
  String get widgetInstallBody =>
      'See your total and daily change without opening the app.';

  @override
  String get gotIt => 'Got it';

  @override
  String get widgetStepWidgetsTab => 'Tap \"Widgets\"';

  @override
  String get disclaimerText =>
      'This app is for information only. The data, analyses and notifications shown are absolutely not investment advice, a trading recommendation, or financial consultancy. Make your investment decisions in consultation with a licensed financial adviser. Past performance does not guarantee future results.';

  @override
  String get justNow => 'just now';

  @override
  String minutesAgo(int n) {
    return '$n min ago';
  }

  @override
  String hoursAgo(int n) {
    return '$n h ago';
  }

  @override
  String daysAgo(int n) {
    return '$n d ago';
  }

  @override
  String get signalCalculating => 'Calculating signal…';

  @override
  String get trendUp => 'Uptrend';

  @override
  String get trendDown => 'Downtrend';

  @override
  String get trendFlat => 'Flat';

  @override
  String get sinyalAsiriSatim => 'Oversold';

  @override
  String get sinyalAsiriAlim => 'Overbought';

  @override
  String indicatorsConfidence(int lehte, int total) {
    return '$lehte of $total indicators agree';
  }

  @override
  String get technicalPrefix => 'Technical:';

  @override
  String get arrowUp => '▲ up';

  @override
  String get arrowDown => '▼ down';

  @override
  String get arrowFlat => '◆ flat';

  @override
  String get indicatorsCalculating => 'Calculating indicators…';

  @override
  String get indicatorsNoHistory =>
      'This asset\'s price history could not be fetched, so indicators cannot be calculated.';

  @override
  String get noIndicatorsSelected =>
      'No indicators are selected for this asset type. Enable them from Profile → Signal Settings.';

  @override
  String get technicalAnalysisUpper => 'Technical analysis · daily';

  @override
  String nOfMIndicators(int on, int all) {
    return '$on/$all indicators on';
  }

  @override
  String get configureIndicators => 'Configure Indicators';

  @override
  String buySellNeutralCounts(int buy, int sell, int neutral) {
    return '$buy up · $sell down · $neutral neutral';
  }

  @override
  String get csvImportTitle => 'Add from statement';

  @override
  String get csvImportBody =>
      'Choose your statement or paste the table. We find the symbol, quantity, price and date.';

  @override
  String get pasteHere => 'Paste here';

  @override
  String get importPickFile => 'Choose file (PDF, Excel, CSV)';

  @override
  String get importReading => 'Reading file…';

  @override
  String get importMappingTitle => 'Columns were matched like this';

  @override
  String get importLowConfidence =>
      'We\'re not fully sure about this file\'s columns; check the mapping and fix it if needed.';

  @override
  String get importFixColumns => 'Fix columns';

  @override
  String get importCopyDiagnostic => 'Copy diagnostic text';

  @override
  String get importDiagnosticHint =>
      'Copies the table layout so we can fix an unreadable statement. Names, numbers and amounts are masked.';

  @override
  String get importDiagnosticCopied => 'Diagnostic text copied.';

  @override
  String get importAiButton => 'Map with AI';

  @override
  String get importAiHint =>
      'Only the table layout is sent: names, numbers and amounts are hidden, the document never leaves your phone.';

  @override
  String get importAiHintText =>
      'Column and asset names in the table are sent to AI; amounts, quantities and account/ID numbers stay hidden.';

  @override
  String get importAiRizaBaslik => 'Read your statement with AI';

  @override
  String get importAiRizaMetin =>
      'To find the columns, the words in the table (column and asset names) are sent through our server to Anthropic (USA). Amounts, quantities, account and ID numbers are not sent; labelled details such as name and address are hidden. The text sent is not stored. You can withdraw your consent from this screen at any time.';

  @override
  String get importAiRizaKabul => 'I agree';

  @override
  String get importAiRizaGeriCek => 'Withdraw AI consent';

  @override
  String get importAiRizaGeriCekildi =>
      'Consent withdrawn. We\'ll ask again if you tap Map with AI.';

  @override
  String get importAiRizaGerekli =>
      'Matching with AI needs your consent; tap the button again.';

  @override
  String get importAiSuggested =>
      'AI suggested the columns; check the mapping and fix it if needed.';

  @override
  String get importAiNoMatch =>
      'AI couldn\'t find a holdings table in this file either.';

  @override
  String get importAiNoMatchDuzelt =>
      'You can pick them yourself with Fix columns.';

  @override
  String get importAiNoMatchGorsel =>
      'You can also add them from a screenshot of your portfolio screen.';

  @override
  String get importAiLimit =>
      'You\'ve used today\'s AI mapping allowance; try again tomorrow.';

  @override
  String get importAiFailed =>
      'AI mapping isn\'t available right now. Try again a bit later.';

  @override
  String importTradesApplied(int count) {
    return 'Buys and sells for $count holdings taken from account transactions with their actual dates and prices.';
  }

  @override
  String get importScreenshotAdd => 'Add from screenshot';

  @override
  String get importScreenshotFillCosts => 'Fill costs from a screenshot';

  @override
  String get importScreenshotHint =>
      'Pick a screenshot of the portfolio screen showing quantity and average cost. Images are read on your phone.';

  @override
  String get importScreenshotNone =>
      'No holdings found in the image. Pick a screen that shows each holding\'s code or name, quantity and cost.';

  @override
  String get importScreenshotNoCost =>
      'No average cost found in the image; rows were left as they were.';

  @override
  String importScreenshotCostsApplied(int count) {
    return 'Average cost for $count holdings taken from the screenshot.';
  }

  @override
  String importScreenshotRead(int count) {
    return '$count holdings read from the screenshot; check them below.';
  }

  @override
  String importScreenshotSkipped(String codes) {
    return 'Holdings with separate buy/sell rows were left untouched: $codes';
  }

  @override
  String importScreenshotNotInStatement(String codes) {
    return 'Not in the statement, so not added: $codes';
  }

  @override
  String importDepositRow(String name, String amount, String rate, int days) {
    return '$name · $amount · $rate interest · $days-day term';
  }

  @override
  String importFundNotRecognized(String name) {
    return 'Fund not recognized, skipped: $name';
  }

  @override
  String get importFundListFailed =>
      'Couldn\'t load the TEFAS fund list; funds listed by name were skipped. Check your connection and pick the file again.';

  @override
  String importFundPriceMissing(String name) {
    return '$name: couldn\'t get the price on the statement date, skipped.';
  }

  @override
  String importAmountOnly(String date) {
    return 'This document shows no quantities: each quantity is the amount divided by the unit price on $date. Cost is taken as that day\'s price.';
  }

  @override
  String importDepositsFound(int n) {
    return '$n time deposits found (demand accounts are not imported)';
  }

  @override
  String importStatementDate(String date) {
    return 'Statement date $date: fund cost is taken as that day\'s unit price.';
  }

  @override
  String cartDepositSubtitle(String rate, int days) {
    return 'Time deposit · $rate · $days days';
  }

  @override
  String get importColumnNone => 'None';

  @override
  String get importApply => 'Apply';

  @override
  String get importOrPaste => 'or paste the table';

  @override
  String get preview => 'Preview';

  @override
  String csvRowsRead(int n) {
    return '$n rows read';
  }

  @override
  String csvRowsSkipped(int n) {
    return ', $n rows skipped';
  }

  @override
  String get closePriceWillBeFetched => 'close price will be fetched';

  @override
  String get unitPiece => 'units';

  @override
  String assetLimitReachedFor(String name) {
    return '$name: asset limit reached';
  }

  @override
  String get iktKotaBaslik => 'Free quota will be exceeded';

  @override
  String iktKotaGovde(int bulunan, int sigan) {
    return 'Your cart has $bulunan items; $sigan fit the free quota. Add the rest now with Premium or later.';
  }

  @override
  String iktKotaGovdeDolu(int sinir, int bulunan) {
    return 'All $sinir assets on the free plan are used. The $bulunan items in your cart can be added with Premium; the cart will wait.';
  }

  @override
  String iktSepetteBekliyor(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items are waiting in the cart',
      one: '1 item is waiting in the cart',
    );
    return '$_temp0';
  }

  @override
  String get iktKotaPremium => 'Go Premium, add all';

  @override
  String iktKotaSiganlar(int sigan) {
    return 'Save $sigan items, keep the rest in the cart';
  }

  @override
  String get someAssetsNotAdded => 'Some Assets Could Not Be Added';

  @override
  String bulkAddSavingProgress(int saved, int total) {
    return 'Saving $saved / $total';
  }

  @override
  String bulkAddPartialResult(int saved, int failed) {
    return '$saved added, $failed could not be added. The failed ones are still in the cart; trying again adds only those.';
  }

  @override
  String importSellExceedsHolding(String name) {
    return '$name: sell quantity is more than you held on that date; not saved.';
  }

  @override
  String importSellNoPrice(String name) {
    return '$name: sell price not found; enter the price and try again.';
  }

  @override
  String get cartSellTag => 'Sell';

  @override
  String get kapLinkLabel => 'KAP disclosures';

  @override
  String get kapLinkHint => 'Opens the company\'s KAP page in your browser';

  @override
  String get kapLinkFailed =>
      'Couldn\'t open the KAP page. Check your connection.';

  @override
  String get clearCartConfirm =>
      'All assets in the cart will be removed. Are you sure?';

  @override
  String get pasteCsv => 'Paste CSV';

  @override
  String get cartEmpty => 'The cart is empty';

  @override
  String get cartCostLater => 'Cost to be entered later';

  @override
  String bulkScreenshotAdded(int count) {
    return '$count holdings added to the cart.';
  }

  @override
  String bulkScreenshotCostLater(int count) {
    return 'Cost could not be read for $count holdings: they are saved at today\'s price; tap a row to enter its cost.';
  }

  @override
  String bulkScreenshotNoQuantity(String codes) {
    return 'Quantity not read, skipped: $codes';
  }

  @override
  String get cartEmptyBody =>
      'Use the + Add Asset button below to queue several assets and save them all at once.';

  @override
  String get pasteFromStatement => 'Add from statement';

  @override
  String saveAllCount(int n) {
    return 'Save All ($n)';
  }

  @override
  String watchlistRowAdded(String ad) {
    return '$ad added to the list';
  }

  @override
  String get removeFromWatchlist => 'Remove from watchlist';

  @override
  String get removeFromWatchlistFailed =>
      'Could not remove it. Check your connection.';

  @override
  String get currentPriceUpper => 'Current price';

  @override
  String periodNoChange(String period) {
    return '$period · no change';
  }

  @override
  String get unitPriceDiffNote =>
      'The change is a unit price difference; you don\'t own this asset.';

  @override
  String get notEnoughHistoryForAsset =>
      'Not enough price history for this asset.';

  @override
  String get searchingEllipsis => 'Searching…';

  @override
  String noResultForQuery(String q) {
    return 'No results for \"$q\".';
  }

  @override
  String get watchlistInListLabel => 'Watching';

  @override
  String get watchlistFullShort => 'Full';

  @override
  String watchlistCountOfLimit(int n, int limit) {
    return '$n/$limit watched';
  }

  @override
  String get watchlistAddShort => 'Add';

  @override
  String watchlistLimitReached(int n) {
    return 'You can watch up to $n assets. Remove one to add another.';
  }

  @override
  String watchlistLimitFree(int n) {
    return 'On the free plan you can watch up to $n assets. Remove one to make room.';
  }

  @override
  String get partnershipAcceptedShort => 'Partnership accepted.';

  @override
  String get partnershipRejectedShort => 'Partner request rejected.';

  @override
  String get partnershipApprovalTitle => 'Partnership Approval';

  @override
  String get partnershipApprovalBody =>
      'See and approve the people who entered your partner code here.';

  @override
  String get noPendingRequests => 'No pending partner requests.';

  @override
  String get userWord => 'User';

  @override
  String get enteredYourCode =>
      'Entered your partner code and is waiting for approval.';

  @override
  String get portfolioChange => 'Portfolio change';

  @override
  String aheadOfInflationPts(String pts) {
    return '$pts points ahead of inflation';
  }

  @override
  String get trackingWithSandik => 'tracked with sandık';

  @override
  String get shareCardNoAmounts =>
      'The card shows no amounts; only percentages and labels.';

  @override
  String get preparingEllipsis => 'Preparing…';

  @override
  String get shareAsImage => 'Share as image';

  @override
  String get shareAsText => 'Share as text';

  @override
  String behindInflationPts(String pts) {
    return '$pts points behind inflation';
  }

  @override
  String get assetNotFound => 'Asset not found';

  @override
  String get myMarketReturn => 'My market return';

  @override
  String mailAppFailed(String email) {
    return 'Could not open your mail app. Please write to $email.';
  }

  @override
  String get notifSubtitleIos => 'Signals, alerts, quiet hours, Live Activity';

  @override
  String get notifSubtitleAndroid => 'Signals, price alerts, quiet hours';

  @override
  String get alertSetFromAssetScreen => 'Set from the bell on an asset screen';

  @override
  String lockOfferTitle(String yontem) {
    String _temp0 = intl.Intl.selectLogic(
      yontem,
      {
        'faceId': 'Protect with Face ID',
        'touchId': 'Protect with Touch ID',
        'biyometrik': 'Protect with biometrics',
        'other': 'Protect with your screen lock',
      },
    );
    return '$_temp0';
  }

  @override
  String get lockOfferBody =>
      'Your portfolio lives in your pocket. With the lock on, the app recognises you without getting in your way.';

  @override
  String get lockOfferBenefitPrivacy => 'Your portfolio stays hidden';

  @override
  String get lockOfferBenefitPrivacyBody =>
      'If someone else picks up your phone, your balances will not open until you verify it is you.';

  @override
  String lockOfferAccept(String yontem) {
    String _temp0 = intl.Intl.selectLogic(
      yontem,
      {
        'faceId': 'Turn on Face ID',
        'touchId': 'Turn on Touch ID',
        'biyometrik': 'Turn on biometric lock',
        'other': 'Turn on app lock',
      },
    );
    return '$_temp0';
  }

  @override
  String get lockOfferDecline => 'Not now';

  @override
  String get lockOfferLater =>
      'You can turn this on later in Settings › Privacy.';

  @override
  String get noBiometricOnDevice =>
      'No biometrics or PIN is set up on this device.';

  @override
  String get biometricPrompt =>
      'Verify your identity to enable the biometric lock';

  @override
  String get rateNotFetched =>
      'The exchange rate hasn\'t been fetched yet; amounts stay in ₺ for now.';

  @override
  String baseCurrencyNote(String unit) {
    return 'Amounts are shown in $unit at today\'s rate; calculations stay in ₺.';
  }

  @override
  String get startHour => 'Start time';

  @override
  String get endHour => 'End time';

  @override
  String get liveActivityIosNote =>
      'iOS keeps a Live Activity session open for at most 8 hours. Opening the app refreshes it; if you never open it, it may drop off the lock screen.';

  @override
  String get marketClosedNote =>
      'While the exchange is closed, stocks and funds show the last close; gold, FX and crypto stay live.';

  @override
  String get hiddenWeekend =>
      'Not visible right now: weekend display is off. Use the switch above to turn it on.';

  @override
  String hiddenOutsideWindow(String start, String end) {
    return 'Not visible right now: you\'re outside the $start-$end window. The banner appears at $start. To see it now, turn on \"Show all day\".';
  }

  @override
  String get quietStart => 'Quiet start';

  @override
  String get quietEnd => 'Quiet end';

  @override
  String quietHoursOn(String start, String end) {
    return 'No notifications $start-$end';
  }

  @override
  String get quietHoursOff =>
      'Silence all proactive notifications during chosen night hours';

  @override
  String get passwordLabel => 'Password';

  @override
  String aheadOfInflationPeriod(String pts) {
    return 'This period you are $pts points ahead of inflation.';
  }

  @override
  String percentileSentence(int pct) {
    return 'You are above $pct% of participants.';
  }

  @override
  String get noDrawdown =>
      'Your portfolio did not fall from its peak in this window.';

  @override
  String concentrationBody(String pct, String label, int n, String tail) {
    return '$pct% of your portfolio sits in $label; you have $n positions in total.$tail';
  }

  @override
  String get riskAdjustedReturn => 'Risk-adjusted return';

  @override
  String get riskAdjustedBody =>
      'Annual return ÷ annual volatility. The Sharpe ratio without a risk-free rate: how many points of return per unit of swing you take on.';

  @override
  String get timingEffectBody =>
      'Return on your money (XIRR) − market return. Positive means your buy dates beat the market; negative means you bought in expensive.';

  @override
  String recoveryDays(int n) {
    return '$n days';
  }

  @override
  String get recoveryBody =>
      'Time from the bottom of your largest drawdown back to the old peak.';

  @override
  String get notYet => 'Not yet';

  @override
  String get notRecoveredBody =>
      'After the largest drawdown, the old peak has not been reached again.';

  @override
  String get timingEffect => 'Timing effect';

  @override
  String get recoveryWord => 'Recovery';

  @override
  String get intradayWord => 'Intraday';

  @override
  String get todayWord => 'Today';

  @override
  String get nowWord => 'Now';

  @override
  String behindInflationPeriod(String pts) {
    return 'This period you are $pts points behind inflation.';
  }

  @override
  String nPeopleParen(int n) {
    return '($n people)';
  }

  @override
  String recoveredInDays(int n) {
    return ' and recovered in $n days';
  }

  @override
  String get notRecoveredYet => ' and has not returned to that level yet';

  @override
  String get singleAssetHeavy =>
      'A single asset\'s move noticeably affects your portfolio.';

  @override
  String drawdownBody(String pct, String tail) {
    return 'Your portfolio fell at most $pct% from its highest level$tail.';
  }

  @override
  String get rangeAllTime => 'All time';

  @override
  String get rangeLast7 => 'Last 7 days';

  @override
  String get rangeLast30 => 'Last 30 days';

  @override
  String get rangeLast90 => 'Last 90 days';

  @override
  String get rangeThisYear => 'This year';

  @override
  String get rangeCustom => 'Custom';

  @override
  String get noRecords => 'No records';

  @override
  String nRecords(int n) {
    return '$n records';
  }

  @override
  String nShown(int n) {
    return ' · $n shown';
  }

  @override
  String hareketToplamAlim(String tutar) {
    return 'Bought $tutar';
  }

  @override
  String hareketToplamSatis(String tutar) {
    return 'Sold $tutar';
  }

  @override
  String hareketToplamTemettu(String tutar) {
    return 'Dividends $tutar';
  }

  @override
  String get noMatchingRecords => 'No records match the filter';

  @override
  String get noTransactionsYet => 'No transactions yet';

  @override
  String sinceDateToToday(String date) {
    return '$date → today';
  }

  @override
  String periodChangeSim(String period) {
    return '$period change · simulation';
  }

  @override
  String rowExpandedSemantics(String label) {
    return '$label, expanded. Double tap to collapse.';
  }

  @override
  String gainAmount(String amount) {
    return 'gain $amount';
  }

  @override
  String flowBuyLower(String amount) {
    return 'bought $amount in period';
  }

  @override
  String rowCollapsedSemantics(String label) {
    return '$label, collapsed. Double tap to see what\'s inside.';
  }

  @override
  String lossAmount(String amount) {
    return 'loss $amount';
  }

  @override
  String flowSellLower(String amount) {
    return 'sold $amount in period';
  }

  @override
  String get raceWhatIsNeverShared => 'What is never shared';

  @override
  String get calculatingEllipsis => 'Calculating…';

  @override
  String nThousandPeople(String n) {
    return '${n}K people';
  }

  @override
  String nPeopleUpper(int n) {
    return '$n people';
  }

  @override
  String get toneTop5 => 'You\'re in the top few';

  @override
  String get toneTop10 => 'You\'re in sandık\'s top 10%';

  @override
  String get toneTop25 => 'Well above average';

  @override
  String get toneTop50 => 'Above average';

  @override
  String get toneTop75 => 'Close to average';

  @override
  String get toneRest => 'You can do better. Follow the 30D view';

  @override
  String get recapYourPortfolio => 'Your portfolio';

  @override
  String get recapGrewThisYear => 'This is how you grew this year.';

  @override
  String get recapToughYear => 'It was a tough year.';

  @override
  String get recapVsInflation => 'Against inflation · last 12 months';

  @override
  String get recapKeptPower =>
      'You protected your purchasing power and added to it.';

  @override
  String get recapInflationWon =>
      'Inflation was ahead over the last 12 months.';

  @override
  String recapInflationWindow(String start, String end) {
    return 'Measured: $start - $end (CPI is published monthly, so the window ends at the last released month)';
  }

  @override
  String get recapBestAsset => 'Biggest winner';

  @override
  String recapReturnedPct(String pct) {
    return 'It returned $pct% so far.';
  }

  @override
  String get recapMostPatient => 'Your most patient holding';

  @override
  String recapInPortfolioDays(int n) {
    return 'It has been in your portfolio for $n days.';
  }

  @override
  String recapTypeCount(int n) {
    return 'Across $n asset types.';
  }

  @override
  String get recapForAYear => 'For a whole year.';

  @override
  String get recapPremiumSatiri => 'Follow the new year with monthly reports';

  @override
  String recapShareTitle(int year) {
    return 'My sandık Recap $year';
  }

  @override
  String get shareWord => 'Share';

  @override
  String get scopeTogether => 'Together';

  @override
  String get scopeMe => 'Me';

  @override
  String get scopeLabel => 'Scope';

  @override
  String get scopeSearch => 'Search partners';

  @override
  String scopePeopleCount(int n) {
    return '$n people';
  }

  @override
  String get scopeSwipeHint => 'You can also swipe the card left/right';

  @override
  String get scopeNoMatch => 'No matching partner';

  @override
  String get scopeWho => 'Whose portfolio';

  @override
  String get scopePartners => 'Partners';

  @override
  String get chartTypeTooltip => 'Chart type';

  @override
  String get chartIndicatorsButton => 'Indicators';

  @override
  String chartIndicatorsOn(int n) {
    return '$n on';
  }

  @override
  String chartIndicatorsSemantics(int n) {
    return 'Indicators, $n on';
  }

  @override
  String get chartIndicatorsHint =>
      'Shows or hides chart indicators and layers';

  @override
  String get chartCandleChip => 'Candle';

  @override
  String get chartIntervalM1 => '1m';

  @override
  String get chartIntervalH1 => '1h';

  @override
  String get chartIntervalH4 => '4h';

  @override
  String get chartIntervalD1 => '1D';

  @override
  String get chartIntervalW1 => '1W';

  @override
  String get chartIntervalMo1 => '1M';

  @override
  String get chartIntervalM1Long => '1-minute';

  @override
  String get chartIntervalH1Long => '1-hour';

  @override
  String get chartIntervalH4Long => '4-hour';

  @override
  String get chartIntervalD1Long => 'daily';

  @override
  String get chartIntervalW1Long => 'weekly';

  @override
  String get chartIntervalMo1Long => 'monthly';

  @override
  String chartIntervalSemantics(String aralik) {
    return 'Candle interval: $aralik candles';
  }

  @override
  String get chartCandleFromCloses =>
      'This asset publishes one price a day; candles are built from daily prices.';

  @override
  String chartOhlcLine(
      String acilis, String yuksek, String dusuk, String kapanis) {
    return 'O $acilis · H $yuksek · L $dusuk · C $kapanis';
  }

  @override
  String get whatsNewTitle => 'What\'s New';

  @override
  String get whatsNewEmpty => 'No notes for this version.';

  @override
  String appVersionLabel(String surum) {
    return 'sandık · version $surum';
  }

  @override
  String get shareCardBest => 'Best';

  @override
  String get shareCardWorst => 'Weakest';

  @override
  String get shareCardUpDays => 'Up days';

  @override
  String shareCardUpDaysValue(int up, int total) {
    return '$up/$total';
  }

  @override
  String shareCardReal(String pct) {
    return 'real $pct';
  }

  @override
  String get shareCardXirr => 'Annual return';

  @override
  String get shareCardDrawdown => 'Max drawdown';

  @override
  String get shareCardPatient => 'Most patient';

  @override
  String get shareCardAllocation => 'Allocation';

  @override
  String get shareCardTracked => 'Tracked';

  @override
  String get shareCardInvestors => 'Better than';

  @override
  String shareCardBetterThanPct(int pct, String ek) {
    return '$pct% of investors';
  }

  @override
  String shareCardRange(String start, String end) {
    return '$start - $end';
  }

  @override
  String get notifTypePartner => 'Partner';

  @override
  String get notifTypeDailyBrief => 'Daily';

  @override
  String get notifTypeWeekly => 'Weekly';

  @override
  String get notifTypeReminder => 'Reminder';

  @override
  String notifToday(String time) {
    return 'Today $time';
  }

  @override
  String get reviewPromptTitle => 'Enjoying sandık?';

  @override
  String get reviewPromptBody =>
      'A quick rating helps more investors find the app. You can always do it later.';

  @override
  String get reviewPromptYes => 'Yes, rate it';

  @override
  String get reviewPromptLater => 'Later';

  @override
  String get reviewPromptIssue => 'Something\'s off';

  @override
  String get rateAppTitle => 'Rate sandık';

  @override
  String get todayMarketOnly => 'price effect only';

  @override
  String todayOpensAt(String when) {
    return 'opens $when';
  }

  @override
  String get todayClosedWord => 'Market closed';

  @override
  String todayHalfDayClose(String time) {
    return 'Markets close at $time today.';
  }

  @override
  String todayHolidayTomorrow(String date) {
    return 'Markets are closed tomorrow. Next trading day: $date.';
  }

  @override
  String get todayLiveWord => 'Live';

  @override
  String get todayNoDataYet => 'Today\'s data hasn\'t arrived yet';

  @override
  String get todayLoading => 'Intraday data loading';

  @override
  String get todayRealLabel => 'Versus inflation';

  @override
  String get todayGoalLabel => 'Goal';

  @override
  String get todayGoalDone => 'Reached';

  @override
  String todayGoalDoneHint(String goal) {
    return 'Goal $goal · pick a new one';
  }

  @override
  String get todayTitle => 'Today';

  @override
  String todayScopeOf(String name) {
    return '$name\'s today';
  }

  @override
  String todayAt(String time) {
    return 'today at $time';
  }

  @override
  String todayCloseAt(String close) {
    return 'closes $close';
  }

  @override
  String get todayClosedShort => 'Closed';

  @override
  String get todayGoalNewAction => 'Pick a new one';

  @override
  String get todayVerdictUp => 'Up today';

  @override
  String get todayVerdictDown => 'Down today';

  @override
  String get todayVerdictFlat => 'Held steady';

  @override
  String get todayChipWeek => 'Week';

  @override
  String get todayChipMonth => 'Month';

  @override
  String get todayChipYear => 'Year';

  @override
  String get todayMoversTitle => 'Today\'s movers';

  @override
  String get todayMoversAll => 'All';

  @override
  String get todayPurchasingQuestion => 'Is your money keeping up with prices?';

  @override
  String get todayHundredBefore => 'Last year\'s ₺100 is now worth ';

  @override
  String todayHundredAmount(String amount) {
    return '₺$amount';
  }

  @override
  String get todayPricesAhead => 'Prices ahead';

  @override
  String get todayYouAhead => 'You\'re ahead';

  @override
  String todayPurchasingDetail(String you, String cpi) {
    return 'Your money grew $you, prices rose $cpi';
  }

  @override
  String get todayLast12Months => 'last 12 months';

  @override
  String get todayGoalSetAction => 'Set a goal';

  @override
  String todayGoalProgressTitle(int pct) {
    return '$pct% to goal';
  }

  @override
  String todayGoalLeftShort(String left) {
    return '$left to go';
  }

  @override
  String get goalTitle => 'Portfolio goal';

  @override
  String get goalHint =>
      'Shows your progress on the home screen; it does not change any calculation.';

  @override
  String get goalInvalid => 'Enter a valid amount';

  @override
  String get goalRemove => 'Remove goal';

  @override
  String partnerInviteMessage(String code, String link) {
    return 'Hi! I\'d like to share my sandık portfolio with you.\n\nYour partner code: $code\n\nInstall the app, then enter this code under Profile → \"Enter Partner Code\":\n$link';
  }

  @override
  String get partnerInviteSubject => 'sandık partner invite';

  @override
  String get notifTypeMonthly => 'Monthly';

  @override
  String get marketDollar => 'USD';

  @override
  String get marketEuro => 'EUR';

  @override
  String get marketGold => 'Gold (g)';

  @override
  String get marketBist => 'BIST 100';

  @override
  String get marketBitcoin => 'Bitcoin';

  @override
  String get notifTypeWatchlist => 'Watchlist';

  @override
  String get notifTypeInflation => 'CPI';

  @override
  String alarmSuggest(String name) {
    return '$name added. Set a price alert?';
  }

  @override
  String get alarmSuggestAction => 'Set alert';

  @override
  String get briefSlotTitle => 'Brief time';

  @override
  String get briefSlotMorning => 'Morning 09:45';

  @override
  String get briefSlotEvening => 'Evening 18:30 (close)';

  @override
  String get sectionResult => 'What happened?';

  @override
  String get sectionWhy => 'Why?';

  @override
  String get sectionDetail => 'Details';

  @override
  String get sectionDepth => 'More';

  @override
  String get sectionDepthHint => 'Annual return, health, character';

  @override
  String get myAlarms => 'My alerts';

  @override
  String get identityCrypto => 'Cryptocurrency';

  @override
  String get pickCryptoTap => 'Tap to pick a crypto';

  @override
  String get pickCryptoPrompt => 'Pick a cryptocurrency';

  @override
  String cryptoSelectedSemantics(String name) {
    return 'Selected crypto: $name. Double tap to change.';
  }

  @override
  String get cryptoPickerTitle => 'Cryptocurrencies';

  @override
  String get cryptoSearchHint => 'Search name or code (BTC, Ethereum…)';

  @override
  String get cryptoLoading => 'Loading crypto list';

  @override
  String get cryptoLoadFailed => 'Couldn\'t load the crypto list';

  @override
  String get cryptoSourceNote =>
      'Prices from Binance, updated every minute. Not investment advice.';

  @override
  String get priceDelayed => 'Delayed';

  @override
  String priceDelayedSemantics(String time) {
    return 'Price delayed, last updated $time';
  }

  @override
  String get period5Y => '5Y';

  @override
  String get vsPeriodReturnUpper => 'Period return';

  @override
  String get vsTodayUpper => 'Today';

  @override
  String get vsMaxDrawdownUpper => 'Max drawdown';

  @override
  String get vsVolatilityUpper => 'Volatility (annual)';

  @override
  String vsRangePosition(String pct) {
    return 'Price is at $pct% of the period range';
  }

  @override
  String vsDayRangePosition(String pct) {
    return 'Price is at $pct% of the day\'s range';
  }

  @override
  String get adPositionUpper => 'Your position';

  @override
  String adPositionLine(String amount, String pct) {
    return 'Your position: $amount ($pct)';
  }

  @override
  String get adCrossedAboveCost => 'Crossed above your cost';

  @override
  String get adCrossedBelowCost => 'Fell below your cost';

  @override
  String adInflationThrough(String month) {
    return 'through $month CPI';
  }

  @override
  String chartOpenLabel(String time, String value) {
    return 'Open · $time · $value';
  }

  @override
  String get posQuantity => 'Quantity';

  @override
  String get posBuyPrice => 'Your buy price (avg.)';

  @override
  String get posTodayPrice => 'Today\'s price';

  @override
  String get posTotalCost => 'Total paid';

  @override
  String get posCurrentValue => 'Value today';

  @override
  String get posPortfolioShare => 'Share of your portfolio';

  @override
  String get posTotalPnl => 'Total profit/loss';

  @override
  String posPeriodPnl(String period) {
    return '$period profit/loss';
  }

  @override
  String chartPrevCloseLabel(String value) {
    return 'Prev close · $value';
  }

  @override
  String chartDayStartLabel(String value) {
    return 'Day start · $value';
  }

  @override
  String chartStartLabel(String date, String value) {
    return 'Start · $date · $value';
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
    return 'Price alert $price, $detail';
  }

  @override
  String get chartAlarmRises => 'when it rises above';

  @override
  String get chartAlarmFalls => 'when it falls below';

  @override
  String get chartAlarmAboveChart => 'above the chart';

  @override
  String get chartAlarmBelowChart => 'below the chart';

  @override
  String chartCostLabel(String price) {
    return 'Your cost $price';
  }

  @override
  String chartCostOutside(String price, String detail) {
    return 'Your cost $price $detail';
  }

  @override
  String chartCostA11yAbove(String price, String pct) {
    return 'Your average cost $price. Price is $pct above your cost.';
  }

  @override
  String chartCostA11yBelow(String price, String pct) {
    return 'Your average cost $price. Price is $pct below your cost.';
  }

  @override
  String chartCostA11yAt(String price) {
    return 'Your average cost $price. Price is at your cost.';
  }

  @override
  String get configureShort => 'Adjust';

  @override
  String get posAvgCost => 'Average cost';

  @override
  String get costsEmptyRow => 'Costs · not recorded';

  @override
  String get costsHowToAdd => 'How to add';

  @override
  String get costsEmptyA11y =>
      'No costs recorded. Open to see how to add them.';

  @override
  String get costsNoAmountA11y => 'no amount recorded';

  @override
  String pricesRefreshedAt(String time) {
    return 'Prices updated · $time';
  }

  @override
  String get todayGoalNone => 'No goal yet';

  @override
  String get pfModeTotal => 'Total';

  @override
  String get pfModeToday => 'Today';

  @override
  String pfModeA11y(String mode) {
    return 'Cards show: $mode';
  }

  @override
  String pfAssetsHeader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count holdings',
      one: '1 holding',
    );
    return '$_temp0';
  }

  @override
  String pfAltinGramSatiri(String gram, String has) {
    return 'Total $gram g · $has g in 24K';
  }

  @override
  String pfAltinGramSemantik(String gram, String has) {
    return 'Your gold totals $gram grams, $has grams in 24 karat';
  }

  @override
  String get pfTodayTraded => 'Traded today';

  @override
  String get pfTodayNoData => 'No intraday data';

  @override
  String get pfTodayWaiting => 'Waiting for data';

  @override
  String get sortTodayMove => 'Today\'s move';

  @override
  String get sortTodayMoveSub => 'Biggest mover first';

  @override
  String get sortName => 'Name';

  @override
  String get sortNameSub => 'A to Z';

  @override
  String get chartNowLabel => 'Now';

  @override
  String get vsWatch => 'Watch';

  @override
  String get vsSelect => 'Select this';

  @override
  String get vsGoToPosition => 'Go to my position';

  @override
  String get vsOwnedNote =>
      'This asset is in your portfolio. Buy and sell from the position screen.';

  @override
  String vsRemovedFromWatchlist(String name) {
    return '$name removed from watchlist';
  }

  @override
  String vsChartSemantics(String name, String period) {
    return '$name price chart, $period';
  }

  @override
  String vsOpenDetailSemantics(String name) {
    return 'See $name chart and statistics';
  }

  @override
  String vsWatchSemantics(String name) {
    return 'Watch $name';
  }

  @override
  String vsUnwatchSemantics(String name) {
    return 'Stop watching $name';
  }

  @override
  String get vsLoadFailed =>
      'Couldn\'t load price history. Check your connection and pick the period again.';

  @override
  String vsSheetSemantics(String name) {
    return '$name asset page';
  }

  @override
  String get searchRecentUpper => 'Recently viewed';

  @override
  String get searchMarketsUpper => 'Markets';

  @override
  String searchShowAll(int count) {
    return 'All ($count)';
  }

  @override
  String get searchInPortfolioTag => 'In portfolio';

  @override
  String get searchAssetsSemantics => 'Search assets';

  @override
  String get searchChip => 'Search';

  @override
  String get aramaIpucuOrnekli => 'e.g. THYAO or 100 USD';

  @override
  String aramaHizliHesap(String miktar, String ad, String tutar) {
    return '$miktar $ad ≈ $tutar';
  }

  @override
  String get aramaHizliHesapEkle => 'Add to portfolio';

  @override
  String aramaHizliHesapTers(String tutar, String miktar, String ad) {
    return '$tutar ≈ $miktar $ad';
  }

  @override
  String get aramaHizliHesapKuyumcuSatis => 'At the jeweller\'s selling price';

  @override
  String get aramaHizliHesapSatis => 'At the selling price';

  @override
  String get hataBizeYaz => 'Still not working? Write to us';

  @override
  String get hataBizeYazEtiket => 'Still not working? Email us';

  @override
  String get hataMailAcilamadi =>
      'Couldn\'t open your email app. You can write to this address:';

  @override
  String get hataAdresiKopyala => 'Copy address';

  @override
  String get hataAdresKopyalandi => 'Address copied';

  @override
  String get hataBaslik => 'Error';

  @override
  String get hataBaglanti =>
      'Couldn\'t connect. Check your internet; if you use a VPN, turn it off and try again.';

  @override
  String get hataBilinmeyen => 'An unknown error occurred.';

  @override
  String get hataGenel => 'Something went wrong, try again.';

  @override
  String get hataVeriOkunamadi => 'The data from the server couldn\'t be read.';

  @override
  String get hataKayitVar => 'This record already exists.';

  @override
  String get hataYetkiYok => 'You don\'t have permission for this.';

  @override
  String get hataVeriIslemi => 'The data operation failed.';

  @override
  String get hataDosyaIslemi => 'The file operation failed.';

  @override
  String get hataOturumDoldu => 'Your session has expired. Sign in again.';

  @override
  String get hataCokDeneme =>
      'Too many attempts. Please try again in a few minutes.';

  @override
  String get hataIslemTamamlanamadi =>
      'Couldn\'t complete the action. Try again in a little while.';

  @override
  String get grafikYukleniyor => 'Loading chart';

  @override
  String get searchRecentRemove => 'Remove from list';

  @override
  String get searchAllActions => 'All actions';

  @override
  String get searchShortHint => 'Stocks, funds, gold, FX, crypto';

  @override
  String get kullaniciAdiBaslik => 'Choose your username';

  @override
  String get kullaniciAdiAciklama =>
      'Your partner sees you by this name, and it\'s the name shown in the app. You can change it later in Settings > Account.';

  @override
  String get kullaniciAdiZorunluNot =>
      'You need a username to continue. As soon as you pick an available one, you can go on.';

  @override
  String get kullaniciAdiUygunDevam =>
      'This name is available. You can continue.';

  @override
  String get kullaniciAdiEtiket => 'Username';

  @override
  String get kullaniciAdiKurallar =>
      '3-20 characters: letters, digits, dot and underscore. Starts with a letter, no spaces.';

  @override
  String get kullaniciAdiHataBicim =>
      'Must be 3-20 characters, start with a letter and contain only letters, digits, . and _.';

  @override
  String get kullaniciAdiHataUygunsuz =>
      'This name isn\'t allowed. Try another one.';

  @override
  String get kullaniciAdiHataAyrilmis =>
      'This name is reserved. Try another one.';

  @override
  String get kullaniciAdiHataAlinmis => 'This name is taken. Try another one.';

  @override
  String get kullaniciAdiHataBilinmiyor =>
      'Couldn\'t save. Try again in a moment.';

  @override
  String get kullaniciAdiUygun => 'This name is available.';

  @override
  String get kullaniciAdiDevam => 'Continue';

  @override
  String get kullaniciAdiSecilmedi => 'Not chosen yet';

  @override
  String get kullaniciAdiCikis => 'Sign out';

  @override
  String get deletedFilter => 'Deleted';

  @override
  String get deletedEmptyTitle => 'No deleted records';

  @override
  String get deletedEmptyBody =>
      'When you delete an asset, its buys, sells and deletion date stay here; they don\'t count toward your portfolio.';

  @override
  String get ipoTitle => 'IPOs';

  @override
  String get ipoProfileRowSubtitle => 'Calendar, price and participation';

  @override
  String get ipoGroupTalep => 'Taking orders';

  @override
  String get ipoGroupYaklasan => 'Upcoming';

  @override
  String get ipoGroupIslemBekliyor => 'Awaiting listing';

  @override
  String get ipoGroupIslemGoruyor => 'Trading';

  @override
  String get ipoGroupBilinmiyor => 'Dates unknown';

  @override
  String ipoOfflineNote(String tarih) {
    return 'Offline: showing the list from $tarih.';
  }

  @override
  String get ipoOfflineNoDate => 'Offline: showing the saved list.';

  @override
  String ipoListDate(String tarih) {
    return 'List date: $tarih';
  }

  @override
  String get ipoEmpty => 'No IPOs in the list right now.';

  @override
  String get ipoDisclaimer =>
      'For information only, not investment advice. Confirm dates and price with your broker.';

  @override
  String ipoRowTalep(String aralik) {
    return 'Orders: $aralik';
  }

  @override
  String ipoRowIslem(String tarih) {
    return 'Listing: $tarih';
  }

  @override
  String get ipoFieldTalep => 'Order period';

  @override
  String get ipoFieldFiyat => 'Offer price';

  @override
  String get ipoFieldDagitim => 'Allocation';

  @override
  String get ipoFieldIslem => 'First trading day';

  @override
  String get ipoFieldPazar => 'Market';

  @override
  String get ipoFieldGuncelleme => 'Info date';

  @override
  String get ipoDagitimEsit => 'Equal';

  @override
  String get ipoDagitimOransal => 'Pro rata';

  @override
  String get ipoOpenSource => 'Open source';

  @override
  String get ipoSourceFailed => 'Couldn\'t open the link.';

  @override
  String get ipoAddToCalendar => 'Add to calendar';

  @override
  String get ipoAddToCalendarA11y =>
      'Add the last order day and first trading day to your calendar';

  @override
  String ipoCalendarDeadline(String kod) {
    return '$kod IPO last order day';
  }

  @override
  String ipoCalendarFirstTrade(String kod) {
    return '$kod first trading day';
  }

  @override
  String ipoCalendarSubject(String kod) {
    return '$kod IPO dates';
  }

  @override
  String get addToCalendar => 'Add to calendar';

  @override
  String get calendarDepositMaturity => 'Time deposit maturity';

  @override
  String calendarCouponDay(String ad) {
    return '$ad coupon day';
  }

  @override
  String calendarDividendEstimated(String kod) {
    return '$kod dividend date (estimated)';
  }

  @override
  String get calendarDividendNote =>
      'Anniversary of last year\'s record date. Not a date announced by the company.';

  @override
  String get ipoParticipate => 'I participated, add to portfolio';

  @override
  String get ipoParticipateHint =>
      'Enter the lots you were allocated; price and date are filled in. Until trading starts the stock shows at the offer price.';

  @override
  String get ipoParticipateHintTraded =>
      'Enter the lots you were allocated; the offer price and first trading day are filled in. The stock shows at its live price.';

  @override
  String get ipoParticipateNoPrice =>
      'The offer price isn\'t in the list: type the purchase price in the form. A stock that isn\'t trading has no quote; if you leave it empty the cost is saved as 0.';

  @override
  String get ipoParticipateLater =>
      'Allocations are announced after the order period ends. If you took part, you can add it to your portfolio here then.';

  @override
  String get ipoParticipationSaved =>
      'Your IPO lots were added to your portfolio.';

  @override
  String txDateLabeled(String tur, String tarih) {
    return '$tur: $tarih';
  }

  @override
  String deletedOnDate(String tarih) {
    return 'Deleted: $tarih';
  }

  @override
  String get pickGoldPrompt => 'Pick a gold type';

  @override
  String get pickCurrencyPrompt => 'Pick a currency';

  @override
  String get raceLive => 'Live';

  @override
  String get raceLiveJustNow => 'Live · updated just now';

  @override
  String raceLiveSecondsAgo(int n) {
    return 'Live · updated ${n}s ago';
  }

  @override
  String raceLiveMinutesAgo(int n) {
    return 'Live · updated ${n}m ago';
  }

  @override
  String get raceYou => 'You';

  @override
  String get raceYouTag => 'You';

  @override
  String get raceVs => 'VS';

  @override
  String raceGapToLeader(String fark) {
    return '$fark pts behind the leader';
  }

  @override
  String get duelTied => 'Neck and neck';

  @override
  String duelAhead(String ad, String adIyelik, String fark) {
    return '$fark pts ahead of $ad';
  }

  @override
  String raceRankUp(int n) {
    return 'Up $n';
  }

  @override
  String raceRankDown(int n) {
    return 'Down $n';
  }

  @override
  String get filterButton => 'Filter';

  @override
  String filterButtonActive(int n) {
    return 'Filter, $n active';
  }

  @override
  String get filterReset => 'Reset';

  @override
  String get filterPeriodHeader => 'Period';

  @override
  String get filterTypeHeader => 'Type';

  @override
  String filterShowN(int n) {
    return 'Show $n records';
  }

  @override
  String get filterNoMatch => 'No matching records';

  @override
  String filterRemove(String ad) {
    return 'Remove $ad filter';
  }

  @override
  String get assetTypeDeposit => 'Deposit';

  @override
  String get assetTypePension => 'Pension (BES)';

  @override
  String get tickerHintDeposit => 'Calculated from the contract';

  @override
  String get tickerHintPension => 'TEFAS pension fund code';

  @override
  String get depositBank => 'Bank';

  @override
  String get depositPrincipal => 'Amount deposited';

  @override
  String get depositRate => 'Annual interest (gross, %)';

  @override
  String get depositKindTerm => 'Term deposit';

  @override
  String get depositKindDaily => 'Daily interest';

  @override
  String get depositTerm => 'Term';

  @override
  String depositDays(int n) {
    return '$n days';
  }

  @override
  String get depositCustomDays => 'Custom';

  @override
  String get depositCustomDaysHint => 'Number of days';

  @override
  String get depositStart => 'Start date';

  @override
  String get depositWithholding => 'Withholding tax (%)';

  @override
  String get depositWithholdingHint =>
      'Suggested from the term. Change it if your bank applies a different rate.';

  @override
  String get depositMaturity => 'Maturity';

  @override
  String get depositNetReturn => 'Net return';

  @override
  String get depositAtMaturity => 'At maturity';

  @override
  String get depositDailyNet => 'Daily net';

  @override
  String get depositErrorBank => 'Enter the bank\'s name.';

  @override
  String get depositErrorPrincipal => 'Enter the amount.';

  @override
  String get depositErrorRate => 'Enter the interest rate.';

  @override
  String get depositErrorDays => 'Enter the term in days.';

  @override
  String get depositErrorWithholding =>
      'Withholding tax must be between 0 and 100.';

  @override
  String get depositAccrualNote =>
      'Interest is added to the principal at maturity; until then the value stays at the principal. If you break the term early, the bank may not pay the interest.';

  @override
  String depositPeriodN(int n) {
    return 'Period $n';
  }

  @override
  String depositDaysLeft(int n) {
    return '$n days to maturity';
  }

  @override
  String get depositMatured => 'Matured';

  @override
  String get depositMaturedBody =>
      'Interest has been added. Enter the new rate to start the next period; otherwise the value stays as it is.';

  @override
  String get depositThisPeriod => 'This period, net';

  @override
  String get depositRenew => 'Renew';

  @override
  String get depositWithdraw => 'Withdrawn';

  @override
  String get depositRenewTitle => 'New period';

  @override
  String get depositRenewSaved => 'New period started';

  @override
  String get depositRateUpdate => 'Update rate';

  @override
  String get depositWithdrawTitle => 'Did you withdraw the money?';

  @override
  String depositWithdrawBody(String amount) {
    return 'The deposit is recorded as sold at today\'s value ($amount).';
  }

  @override
  String get depositWithdrawConfirm => 'Yes, close it';

  @override
  String get depositWithdrawn => 'Deposit closed';

  @override
  String get pensionCompany => 'Pension company';

  @override
  String get pensionCompanyHint => 'e.g. the name of your provider';

  @override
  String get pensionEntryDate => 'Joined the system';

  @override
  String get pensionEntryDateHint =>
      'The vesting rate of the government contribution depends on this.';

  @override
  String get pensionFunds => 'Fund allocation';

  @override
  String get pensionAddFund => 'Add fund';

  @override
  String pensionShareTotal(String pct) {
    return 'Total $pct';
  }

  @override
  String get pensionShareError => 'Fund shares must add up to 100%.';

  @override
  String get pensionFundError => 'Pick at least one pension fund.';

  @override
  String get pensionGov => 'Government contribution';

  @override
  String get pensionGovFund => 'Government contribution fund';

  @override
  String get pensionGovFundHint =>
      'Leave it empty if you don\'t know; it won\'t be added.';

  @override
  String get pensionMonthly => 'Monthly contribution';

  @override
  String get pensionDay => 'Contribution day';

  @override
  String get pensionErrorCompany => 'Enter the company\'s name.';

  @override
  String get pensionErrorBalance => 'Principal plus return must be above zero.';

  @override
  String get pensionErrorGovFund =>
      'Also pick the fund for the government contribution balance.';

  @override
  String pensionPriceMissing(String code) {
    return 'Couldn\'t get the price for $code. Try again shortly.';
  }

  @override
  String get pensionPickFund => 'Pick a pension fund';

  @override
  String get pensionPickGovFund => 'Pick the government contribution fund';

  @override
  String get pensionSearchFund => 'Fund code or name';

  @override
  String get pensionNoFundFound => 'No matching pension fund';

  @override
  String get pensionCardTitle => 'Pension (BES)';

  @override
  String pensionYear(int n) {
    return 'Year $n';
  }

  @override
  String get pensionTotal => 'Total savings';

  @override
  String get pensionOwn => 'Your contributions';

  @override
  String get pensionGovShort => 'Government';

  @override
  String get pensionReturn => 'Return';

  @override
  String get pensionIfLeave => 'If you left today (before tax)';

  @override
  String get pensionVesting => 'Government contribution vesting';

  @override
  String get currentValueUpper => 'Current value';

  @override
  String get depositCardRate => 'Interest';

  @override
  String depositCardRateValue(String rate, String wht) {
    return '$rate% gross · $wht% withholding';
  }

  @override
  String get depositWithholdingManual =>
      'You entered this rate; changing the term or date won\'t overwrite it.';

  @override
  String get depositAccrualNoteDaily =>
      'Net interest is added at the end of each day; the value does not change during the day.';

  @override
  String depositAlreadyMatured(String date) {
    return 'This term matured on $date. After saving, start the next period from the card.';
  }

  @override
  String get depositRenewStartHint =>
      'Banks renew a term deposit on its maturity date. If you renewed on another day, change the date; the days in between earn no interest.';

  @override
  String pensionVestingNextIn(String now, String duration, String next) {
    return '$now · $next in $duration';
  }

  @override
  String pensionVestingSoon(String now, String next) {
    return '$now · $next within a month';
  }

  @override
  String pensionYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String pensionMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String pensionYearsMonths(int years, int months) {
    return '$years yr $months mo';
  }

  @override
  String dividendAboveGross(String gross) {
    return 'The net amount can\'t be more than the gross ($gross). Check the field.';
  }

  @override
  String get pensionAddContribution => 'Add this month\'s contribution';

  @override
  String get pensionContributionTitle => 'Add contribution';

  @override
  String get pensionContributionAmount => 'Contribution';

  @override
  String get pensionContributionGovCapped =>
      'This year\'s government contribution limit is reached.';

  @override
  String get pensionContributionSaved => 'Contribution added';

  @override
  String get pensionContributionDue =>
      'This month\'s contribution isn\'t added yet.';

  @override
  String get pensionNoGovFund =>
      'No government contribution fund is set; it won\'t be added.';

  @override
  String get pensionPrincipal => 'Principal (contributions paid)';

  @override
  String get pensionPrincipalHint =>
      'Total you have paid in so far; shown as \"contributions\" on your statement.';

  @override
  String get pensionGain => 'Return (profit)';

  @override
  String get pensionGainHint =>
      'The return on your statement. Use a minus sign for a loss.';

  @override
  String get pensionHistoryHint =>
      'The chart values today\'s fund units with your funds\' real price history; if your allocation was different in the past, older periods won\'t match exactly.';

  @override
  String get pensionGovPrincipal => 'Government contribution principal';

  @override
  String get pensionGovGain => 'Government contribution return';

  @override
  String get pensionErrorPrincipal => 'Enter the principal.';

  @override
  String get pensionSwitchFunds => 'Switch funds';

  @override
  String get pensionSwitchTitle => 'Change fund allocation';

  @override
  String get pensionSwitchHint =>
      'Your savings move to the new allocation at today\'s prices. Principal and profit stay the same; the chart follows the new funds from today.';

  @override
  String get pensionSwitchContributions =>
      'Send new contributions to this allocation too';

  @override
  String pensionSwitchCount(int n) {
    return '$n/12 fund switches this year';
  }

  @override
  String get pensionSwitchSaved => 'Fund allocation changed';

  @override
  String get pensionSwitchSame => 'That is already your allocation.';

  @override
  String get pensionSwitchNote => 'Fund switch';

  @override
  String get contractManagedNotice =>
      'This asset is managed by its contract. Use the contract card on the asset page to change it.';

  @override
  String raceMoneyReturn(String pct) {
    return 'Return on your money $pct';
  }

  @override
  String get raceMoneyReturnHint =>
      'Includes when money was added · same as Performance';

  @override
  String get kiyasBaslik => 'Had you put it elsewhere';

  @override
  String get kiyasAciklama =>
      'Had you invested the same amounts on the same days here.';

  @override
  String get kiyasSenin => 'Your portfolio';

  @override
  String get kiyasMevduat => 'In a TL deposit';

  @override
  String get kiyasBasaBas => 'Even';

  @override
  String get kiyasTemettuNotu =>
      'Cash dividends this period count as money paid out to you on both sides.';

  @override
  String get kiyasVeriYok =>
      'Price data for the comparison is unavailable right now.';

  @override
  String get pensionDayHint => 'e.g. 15';

  @override
  String get pensionDayNote =>
      'The day your monthly contribution is taken from your account. At most 28 because days 29-31 don\'t exist in every month; if it\'s taken at month-end, enter 28.';

  @override
  String get pensionDayError => 'Enter a day between 1 and 28.';

  @override
  String get pensionAuto => 'Add contribution automatically';

  @override
  String get pensionAutoNote =>
      'On the contribution day we add your monthly contribution at that day\'s fund price, then ask you to confirm the amount. If off, we only remind you.';

  @override
  String chartLastUpdated(String time) {
    return 'Last updated: $time · couldn\'t refresh right now';
  }

  @override
  String get pensionAutoNeedsPlan =>
      'Enter the monthly contribution and day to add it automatically.';

  @override
  String get pensionAutoLotNote => 'Automatic contribution';

  @override
  String pensionAutoAdded(String date, String amount) {
    return 'Your $date contribution was added automatically: $amount. Want to update the amount?';
  }

  @override
  String get pensionAutoConfirm => 'Amount is right';

  @override
  String get pensionAutoUpdate => 'Update amount';

  @override
  String get pensionAutoUpdateTitle => 'Update automatic contribution';

  @override
  String get pensionAutoUpdatePlan =>
      'Use this amount for the coming months too';

  @override
  String get pensionAutoUpdated => 'Contribution updated';

  @override
  String pensionAutoSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count monthly pension contributions were added.',
      one: 'Your pension contribution was added.',
    );
    return '$_temp0';
  }

  @override
  String get pensionAddExtraContribution => 'Add extra contribution';

  @override
  String pensionFundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count funds',
      one: '1 fund',
    );
    return '$_temp0';
  }

  @override
  String get pensionFundsNowHint =>
      'Shares use today\'s fund values; because prices move differently they can drift from your contribution instruction.';

  @override
  String pensionContributionPlan(String plan) {
    return 'New contributions: $plan';
  }

  @override
  String pensionFundRowSemantics(String code, String share, String amount) {
    return '$code, $share of the contract, $amount';
  }

  @override
  String get pensionPickCompany => 'Pick your pension company';

  @override
  String pensionCompanyUseTyped(String name) {
    return 'Use \"$name\"';
  }

  @override
  String get pensionCompanyListUnavailable =>
      'The company list couldn\'t load right now. You can type the company name and use it.';

  @override
  String pensionCompanyFunds(String company) {
    return '$company funds';
  }

  @override
  String get pensionAllFunds => 'All funds';

  @override
  String cpiSentenceMonth(String month, String change, String cpi) {
    return 'In $month your savings $change; monthly inflation was $cpi.';
  }

  @override
  String cpiSentenceRange(String start, String end, String change, String cpi) {
    return 'Between $start and $end your savings $change; inflation was $cpi.';
  }

  @override
  String cpiSentenceYear(String start, String end, String change, String cpi) {
    return 'Over the last year ($start - $end) your savings $change; inflation was $cpi.';
  }

  @override
  String cpiSentenceSinceFirstBuy(
      String date, String end, String change, String cpi) {
    return 'From your first purchase ($date) to the end of $end your savings $change; inflation was $cpi.';
  }

  @override
  String savingsRose(String pct) {
    return 'grew $pct';
  }

  @override
  String savingsFell(String pct) {
    return 'fell $pct';
  }

  @override
  String get savingsFlat => 'did not change';

  @override
  String get purchasingPowerUp => 'your purchasing power grew.';

  @override
  String get purchasingPowerDown => 'your purchasing power shrank.';

  @override
  String get purchasingPowerKept => 'your purchasing power held steady.';

  @override
  String cpiNextNote(String month, String date) {
    return 'Once $month CPI is published on $date, the comparison will cover $month too.';
  }

  @override
  String cpiNextNoteLate(String month) {
    return 'Once $month CPI is loaded, the comparison will cover $month too.';
  }

  @override
  String cpiShortenedNote(String month) {
    return 'CPI data does not go back that far; the comparison starts from $month.';
  }

  @override
  String get cpiHowComputed => 'How it was computed';

  @override
  String get compoundRealReturn => 'Compound real return';

  @override
  String get cpiSourceLabel => 'Source';

  @override
  String get cpiSourceValue => 'TurkStat CPI';

  @override
  String vsInflationIn(String window) {
    return 'Versus inflation ($window)';
  }

  @override
  String get investedRow => 'You put in';

  @override
  String get marketAddedRow => 'Price effect';

  @override
  String get dividendPocketRow => 'Dividends you pocketed';

  @override
  String flowBuyBalance(String flow, String change) {
    return 'Bought $flow · total $change';
  }

  @override
  String flowSellBalance(String flow, String change) {
    return 'Sold $flow · total $change';
  }

  @override
  String ofLastNMonths(String n) {
    return 'Of the last $n months';
  }

  @override
  String ofLastNWeeks(String n) {
    return 'Of the last $n weeks';
  }

  @override
  String ofLastNYears(String n) {
    return 'Of the last $n years';
  }

  @override
  String inMonthPhrase(String month) {
    return 'in $month';
  }

  @override
  String inWeekPhrase(String date) {
    return 'in the week of $date';
  }

  @override
  String inYearPhrase(String year) {
    return 'in $year';
  }

  @override
  String singleContribution(String period, String bucket, String amount) {
    return '$period, you put money in only once: $bucket, $amount.';
  }

  @override
  String singleWithdrawal(String bucket, String amount) {
    return '$bucket you took out $amount.';
  }

  @override
  String onlySalesInWindow(String bucket, String amount) {
    return 'No new money in this window; there were sales: $bucket $amount.';
  }

  @override
  String onlySalesInWindowTotal(String amount) {
    return 'No new money in this window; sales total $amount.';
  }

  @override
  String get marketPound => 'GBP';

  @override
  String get depositInterestAtMaturity => 'Net interest at maturity';

  @override
  String get depositInterestAdded => 'Net interest added';

  @override
  String get depositPaidAtMaturityNote =>
      'Interest is added at maturity; until then the value stays at the principal. If you update the rate during the term, the gain uses the latest rate you entered.';

  @override
  String get depositRateMidTermHint =>
      'The term and start date stay the same. The gain at maturity uses this new rate.';

  @override
  String depositRateSavedMidTerm(String rate) {
    return 'Rate is now $rate%. The gain at maturity will use this rate.';
  }

  @override
  String depositStripRate(String rate) {
    return '$rate% gross interest';
  }

  @override
  String get cihazOtpBaslik => 'Verify this device';

  @override
  String get cihazOtpAciklama =>
      'Your account is being opened on a device that isn\'t on your list. For your security, enter the code we emailed you.';

  @override
  String get cihazOtpIpucu =>
      'Not you? Cancel and change your password. Verifying this device signs out your other devices.';

  @override
  String get cihazOtpVazgec => 'Cancel and sign out';

  @override
  String get cihazKapisiHata =>
      'Couldn\'t verify this device. Check your connection and try again.';

  @override
  String get baskaCihazdaAcildi =>
      'Your account was opened on another device. You have been signed out here.';

  @override
  String get kayitliCihazlar => 'Registered devices';

  @override
  String get kayitliCihazlarAlt =>
      'Your account stays open on one device at a time';

  @override
  String get kayitliCihazlarAciklama =>
      'Signing in from a device that isn\'t listed sends a code to your email. Remove any device you don\'t recognize and change your password.';

  @override
  String get buCihaz => 'This device';

  @override
  String cihazSonKullanim(String tarih) {
    return 'Last used: $tarih';
  }

  @override
  String get cihazKaldir => 'Remove';

  @override
  String get cihazKaldirBaslik => 'Remove this device?';

  @override
  String cihazKaldirMesaj(String ad) {
    return '$ad will need to be verified with an email code the next time it signs in.';
  }

  @override
  String get cihazKaldirildi => 'Device removed';

  @override
  String get cihazListesiBos => 'No registered devices.';

  @override
  String get ePostaKesinHata => 'The domain has a typo, fix it below';

  @override
  String get ePostaOneriSoru => 'Did you mean: ';

  @override
  String get otpEpostayiDegistir => 'Change email';

  @override
  String otpAdresKontrol(String eposta) {
    return 'Still nothing? Check the address: $eposta';
  }

  @override
  String get otpSpamIpucu =>
      'Didn\'t get it? Check your Junk / Spam folder too.';

  @override
  String get welcomeSkip => 'Skip';

  @override
  String get welcomeNext => 'Continue';

  @override
  String get welcomeCreateAccount => 'Create account';

  @override
  String get welcomeTryDemo => 'Explore a sample portfolio';

  @override
  String get welcomeHaveAccount => 'I have an account, sign in';

  @override
  String welcomePageOf(int sayfa, int toplam) {
    return 'Introduction, page $sayfa of $toplam';
  }

  @override
  String get welcomeP1Title => 'All your savings on one screen';

  @override
  String get welcomeP1Body =>
      'Enter what you bought once and sandık keeps prices current. See your total, profit and allocation any time.';

  @override
  String get welcomeP2Title => 'Are you really earning?';

  @override
  String get welcomeP2Body =>
      'Compare your return with inflation, the dollar and gold. See what your money itself earned, not your new purchases.';

  @override
  String get welcomeP3Title => 'Follow without opening the app';

  @override
  String get welcomeP3Body =>
      'The home screen widget and morning brief bring your portfolio to you. On iPhone, follow it live on the lock screen.';

  @override
  String get welcomeP4Title => 'Set alerts, track together';

  @override
  String get welcomeP4Body =>
      'We\'ll let you know when a price hits your target. Track a shared portfolio with your partner or family.';

  @override
  String get welcomeTagStock => 'Stocks';

  @override
  String get welcomeTagFund => 'Funds';

  @override
  String get welcomeTagGold => 'Gold';

  @override
  String get welcomeTagFx => 'FX';

  @override
  String get welcomeTagCrypto => 'Crypto';

  @override
  String get welcomeTagPension => 'Pension';

  @override
  String get welcomeTagInflation => 'Inflation';

  @override
  String get welcomeTagUsd => 'Dollar';

  @override
  String get welcomeTagWidget => 'Widget';

  @override
  String get welcomeTagLock => 'Lock screen';

  @override
  String get welcomeTagBrief => 'Morning brief';

  @override
  String get welcomeTagAlarm => 'Price alert';

  @override
  String get welcomeTagPartner => 'Shared portfolio';

  @override
  String get levelBeginnerDescSade =>
      'Simple view: just the core numbers. Technical signals, chart tools and advanced metrics are hidden.';

  @override
  String get levelSurveyIntro =>
      'Three quick questions to tailor the screens to you.';

  @override
  String levelSurveyProgress(int no, int toplam) {
    return 'Question $no of $toplam';
  }

  @override
  String get levelSurveyQ1 => 'How long have you been investing?';

  @override
  String get levelSurveyQ1A0 => 'Just starting';

  @override
  String get levelSurveyQ1A1 => '1-3 years';

  @override
  String get levelSurveyQ1A2 => 'More than 3 years';

  @override
  String get levelSurveyQ2 => 'Where are most of your savings?';

  @override
  String get levelSurveyQ2A0 => 'Gold, FX, deposits';

  @override
  String get levelSurveyQ2A1 => 'Funds and stocks';

  @override
  String get levelSurveyQ2A2 => 'Active stock and crypto trading';

  @override
  String get levelSurveyQ3 => 'Which of these terms are familiar?';

  @override
  String get levelSurveyQ3A0 => 'Not really';

  @override
  String get levelSurveyQ3A1 => 'Inflation-adjusted return, allocation';

  @override
  String get levelSurveyQ3A2 => 'Volatility, XIRR, RSI';

  @override
  String levelSurveyResult(String seviye) {
    return 'The $seviye view suits you.';
  }

  @override
  String get levelSurveyResultNote =>
      'You can change it any time in Settings › Appearance.';

  @override
  String get levelSurveyRetake => 'Retake the survey';

  @override
  String get levelSurveyOpen => 'Find my level with 3 questions';

  @override
  String get levelSurveyBack => 'Back';

  @override
  String get todaysReturn => 'Today\'s return';

  @override
  String returnSince(String date) {
    return 'Return since $date';
  }

  @override
  String get balanceChangeInclBuys => 'Total change (incl. buys)';

  @override
  String get firstAssetGoldGram => 'Gram gold';

  @override
  String get firstAssetUsd => 'Dollar';

  @override
  String get firstAssetEur => 'Euro';

  @override
  String get addDetails => 'Add details (fee, note)';

  @override
  String get addByTyping => 'Add by typing';

  @override
  String get importFromStatement => 'Add from statement';

  @override
  String get orWithEmail => 'or with email';

  @override
  String get todayTopMoverLabel => 'Biggest mover';

  @override
  String get vitrinWelcome => 'Welcome';

  @override
  String get vitrinTitle => 'What do you own?';

  @override
  String get vitrinHint =>
      'Tap and type the amount. Prices are live; your sandık keeps itself up to date.';

  @override
  String get vitrinLive => 'Live prices';

  @override
  String get vitrinQuarterGold => 'Quarter gold';

  @override
  String get vitrinFundHint => 'Every fund on TEFAS';

  @override
  String get vitrinStockHint => 'Borsa Istanbul';

  @override
  String get vitrinOtherTypes =>
      'Crypto, commodities, deposits, pension and more';

  @override
  String get vitrinOtherTypesShort => 'Crypto, pension and more';

  @override
  String get vitrinStatementHint => 'Broker PDF, Excel or CSV, all in one go';

  @override
  String get vitrinStatementHintShort => 'PDF, Excel or CSV in one go';

  @override
  String get watchlistSuggestGold => 'Gram gold';

  @override
  String get watchlistSuggestUsd => 'US dollar';

  @override
  String get watchlistSuggestBist => 'BIST 100';

  @override
  String get watchlistSuggestGoldSemantics => 'Add gram gold to watchlist';

  @override
  String get watchlistSuggestUsdSemantics => 'Add US dollar to watchlist';

  @override
  String get watchlistSuggestBistSemantics => 'Add BIST 100 to watchlist';

  @override
  String get watchlistSuggestFailed =>
      'Couldn\'t add to watchlist. Check your connection.';

  @override
  String watchlistAlertSet(String price) {
    return 'alert set at $price';
  }

  @override
  String watchlistYuzdeAlarmSet(String etiket) {
    return '$etiket alert set';
  }

  @override
  String get watchlistYuzdeAlarmCaldi => 'went off today, re-arms tomorrow';

  @override
  String watchlistAlertMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and $count more alerts',
      one: 'and 1 more alert',
    );
    return '$_temp0';
  }

  @override
  String watchlistAlertExtra(int count) {
    return '+$count';
  }

  @override
  String get watchlistOpenAlerts => 'Open alerts';

  @override
  String get vitrinTapToAdd => 'Tap to add';

  @override
  String get vitrinPriceUnknown => 'No price yet';

  @override
  String get rankingTitle => 'Rankings';

  @override
  String get rankingTabPartners => 'My partners';

  @override
  String get rankingTabEveryone => 'Top portfolios';

  @override
  String get todaysPortfolioBadge => 'With today\'s portfolio';

  @override
  String get todaysPortfolioBadgeHint =>
      'You can turn this view off in Settings › Appearance.';

  @override
  String get todaysPortfolioSettingTitle => 'Show with today\'s portfolio';

  @override
  String get todaysPortfolioSettingSubtitle =>
      'Performance is drawn as if you had held today\'s holdings for the whole period. When off, your actual history is shown.';

  @override
  String get settingsGroupGeneral => 'General';

  @override
  String get settingsGroupPortfolioView => 'Portfolio view';

  @override
  String get settingsGroupData => 'Data';

  @override
  String get settingsGroupAbout => 'About the app';

  @override
  String get settingsAdvancedUpper => 'Advanced';

  @override
  String get settingsAdvancedSemantics => 'Advanced settings';

  @override
  String get settingsThemeLabel => 'Theme';

  @override
  String get settingsBaseCurrencyLabel => 'Base currency';

  @override
  String get tekOnayBaslik => 'Legal Terms';

  @override
  String tekOnayAciklama(String ulke) {
    return 'The app is not investment advice; prices and technical analysis are for information only. Your data is stored on Supabase ($ulke) and Firebase (USA/global); details are in the Privacy Policy and the KVKK Privacy Notice.';
  }

  @override
  String get tekOnayUlkeBilinmiyor => 'abroad';

  @override
  String tekOnayCumle(String kosullar, String gizlilik, String kvkk) {
    return 'I accept the $kosullar and I am over 18. I have been informed by the $gizlilik and the $kvkk.';
  }

  @override
  String get tekOnayKosullarBaglanti => 'Terms of Use';

  @override
  String get tekOnayKvkkBaglanti => 'KVKK Privacy Notice';

  @override
  String get tekOnayGerekli =>
      'To continue, tick the box to accept the Terms of Use.';

  @override
  String get arenaMeasuring => 'Measuring the gap…';

  @override
  String arenaBehind(String ad, String fark) {
    return '$ad leads by $fark pts · you can catch up';
  }

  @override
  String get arenaNoDataYet => 'No data yet';

  @override
  String get arenaWaiting => 'The duel starts once both returns are measured';

  @override
  String get arenaStripDaily => 'Leader day by day';

  @override
  String get arenaStripMonthly => 'Leader month by month';

  @override
  String arenaSwaps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lead changes',
      one: '1 lead change',
      zero: 'No lead changes',
    );
    return '$_temp0';
  }

  @override
  String get yasalKapiBaslikGuncel => 'Updated documents';

  @override
  String get yasalKapiBaslikIlk => 'Legal documents';

  @override
  String get yasalKapiAciklamaGuncel =>
      'We\'ve updated our legal documents. To continue, tick the boxes below.';

  @override
  String get yasalKapiAciklamaIlk =>
      'Before you start using the app, tick the boxes below.';

  @override
  String get yasalKapiNelerDegisti => 'What changed';

  @override
  String get yasalKapiDegisiklikNotu =>
      'Version 1.15: Explicit consent and the investment disclaimer are now given with their own separate checkboxes instead of at the end of the text; nothing changed in how your data is processed.';

  @override
  String get yasalBelgeKosullar => 'Terms of Use';

  @override
  String get yasalBelgeGizlilik => 'Privacy Policy';

  @override
  String get yasalBelgeKvkk => 'KVKK Privacy Notice';

  @override
  String get yasalBelgeKvkkKisa => 'KVKK Notice';

  @override
  String get yasalBelgelerTurkce => 'The documents are in Turkish.';

  @override
  String get yasalKapiOnayla => 'I have read and accept';

  @override
  String get yasalKapiOnaylaKisa => 'I accept';

  @override
  String get yasalKapiKayitHatasi =>
      'Your acceptance couldn\'t be saved. Check your connection and try again.';

  @override
  String get yasalKapiCikis => 'Sign out';

  @override
  String get yasalBelgeAcikRiza => 'Explicit Consent Notice';

  @override
  String get yasalBelgeAcikRizaAciklama => 'International data transfer';

  @override
  String get zorunluOkumaIpucu => 'Scroll to the end to accept';

  @override
  String get zorunluOkumaIpucuKisa => 'Read to the end';

  @override
  String get zorunluOkumaIlerleme => 'Reading progress';

  @override
  String get zorunluOkumaOnayla => 'I\'ve read it and I accept';

  @override
  String get zorunluOkumaOnaylaKisa => 'I accept';

  @override
  String get zorunluOkumaRizaVer => 'I\'ve read it and I give explicit consent';

  @override
  String get zorunluOkumaRizaVerKisa => 'I give consent';

  @override
  String zorunluOkumaEksik(String belgeler) {
    return 'To continue, accept: $belgeler';
  }

  @override
  String get yasalBelgeYatirimUyarisi => 'Investment Disclaimer';

  @override
  String get flowTitleUpper => 'Money flow';

  @override
  String flowRange(String from, String to) {
    return '$from - $to';
  }

  @override
  String get flowChartCaption => 'Weekly net flow · last 8 weeks';

  @override
  String flowChartSemantics(String amount) {
    return 'Weekly net money flow for the last 8 weeks. Latest week $amount.';
  }

  @override
  String get flowFundSize => 'Fund size';

  @override
  String get flowInvestors => 'Investors';

  @override
  String flowEventIn(String date) {
    return 'Large inflow · $date';
  }

  @override
  String flowEventOut(String date) {
    return 'Large outflow · $date';
  }

  @override
  String flowEventEvidence(String amount, String pct, String times) {
    return '$amount · $pct of fund size · $times× the usual daily move';
  }

  @override
  String flowEventInvestors(String delta) {
    return 'Investors that day $delta';
  }

  @override
  String get flowNoEvents =>
      'No unusually large inflow or outflow in the last 30 days.';

  @override
  String flowStreakIn(String count) {
    return 'Net inflow for $count weeks in a row';
  }

  @override
  String flowStreakOut(String count) {
    return 'Net outflow for $count weeks in a row';
  }

  @override
  String get flowPeriod1m => 'Last 1 month';

  @override
  String get flowPeriod3m => 'Last 3 months';

  @override
  String flowPeriodValue(String amount, String pct) {
    return '$amount · $pct';
  }

  @override
  String flowEventEvidenceMulti(String amount, String pct, String days) {
    return '$amount · $pct of fund size · $days trading days in a row';
  }

  @override
  String get weekTitle => 'This week';

  @override
  String get weekEmptyNoData =>
      'Nothing to show this week. Money flow in your funds and volume in your stocks or crypto show up here once data arrives.';

  @override
  String get weekLink => 'My funds this week';

  @override
  String get volTitleUpper => 'Volume radar';

  @override
  String volVsAverage(String times) {
    return '$times× the average of the previous 20 days';
  }

  @override
  String get volChartCaption => 'Daily traded value · last 20 trading days';

  @override
  String volChartSemantics(String amount) {
    return 'Daily traded value for the last 20 trading days. Latest day $amount.';
  }

  @override
  String volEventTitle(String date) {
    return 'Unusual volume · $date';
  }

  @override
  String volEventEvidence(String amount, String times, String pct) {
    return '$amount · $times× the average · price $pct';
  }

  @override
  String get volNoEvents => 'No unusual volume days in the last 30 days.';

  @override
  String get cryTitleUpper => 'Buyer pressure';

  @override
  String cryVolumeLabel(String amount) {
    return 'Volume $amount';
  }

  @override
  String cryEventEvidence(
      String amount, String times, String pct, String share) {
    return '$amount · $times× the average · price $pct · buyer share $share';
  }

  @override
  String get tekOnayGizlilikBaglanti => 'Privacy Policy';

  @override
  String get yasalBelgeAcildi => 'Opened';

  @override
  String yasalAdimKayitBaslik(int sayi) {
    String _temp0 = intl.Intl.pluralLogic(
      sayi,
      locale: localeName,
      other: '$sayi approvals to sign up',
      one: '1 approval to sign up',
    );
    return '$_temp0';
  }

  @override
  String yasalAdimKapiBaslik(int sayi) {
    String _temp0 = intl.Intl.pluralLogic(
      sayi,
      locale: localeName,
      other: '$sayi approvals',
      one: '1 approval',
    );
    return '$_temp0';
  }

  @override
  String get yasalAdimKutuBaslik => 'Accept the Terms of Use';

  @override
  String yasalAdimGuncellendi(String belgeler) {
    return '$belgeler updated';
  }

  @override
  String yasalAdimListeVe(String onceki, String son) {
    return '$onceki and $son';
  }

  @override
  String get yasalAdimKosulGuncelAciklama =>
      'You can read the changes in the document; reading it is optional. Tick the box to continue.';

  @override
  String get yasalAdimBilgiGuncelAciklama =>
      'This is for your information; reading it is optional. Tick the box to confirm you have been informed.';

  @override
  String yasalAdimDigerBelgeler(int sayi) {
    return 'Other documents (for information) · $sayi';
  }

  @override
  String yasalSadeUyariCumle(String belge) {
    return 'I have read and accept the $belge.';
  }

  @override
  String yasalSadeRizaCumle(String belge) {
    return 'I have read the $belge and give explicit consent to my data being transferred abroad.';
  }

  @override
  String yasalAdimSayac(int tamam, int toplam) {
    return '$tamam/$toplam approved';
  }

  @override
  String get yasalKapiBaslikGuncelTek => 'Updated document';

  @override
  String get streakTitle => 'Your saving streak';

  @override
  String streakMonths(String n) {
    return '$n months in a row';
  }

  @override
  String get streakRestarted => 'Streak started again';

  @override
  String get streakLongest => 'Longest streak';

  @override
  String streakMonthsValue(String n) {
    return '$n months';
  }

  @override
  String get streakPause => 'Pause';

  @override
  String get streakPauseAvailable => '1 month, available';

  @override
  String streakPauseUsed(String month) {
    return 'Used · available again in $month';
  }

  @override
  String get streakOpenMonth =>
      'No contribution yet this month; it stays open until month end.';

  @override
  String get streakExplain =>
      'Counts the months you added money to your portfolio. One empty month in any 12 does not break it.';

  @override
  String get streakBesIncluded => 'Automatic pension contributions included.';

  @override
  String get streakLegendSaving => 'saved';

  @override
  String get streakLegendPause => 'pause';

  @override
  String get streakLegendGap => 'gap';

  @override
  String get streakLegendOpen => 'this month';

  @override
  String streakStripSemantics(String total, String saved) {
    return 'Last $total months: $saved saving months';
  }

  @override
  String get savingReminderTitle => 'Payday reminder';

  @override
  String get savingReminderOff => 'Off';

  @override
  String savingReminderOn(String day) {
    return 'Day $day of the month, 10:30 · only if nothing added';
  }

  @override
  String get savingReminderSheetBody =>
      'If you haven\'t added anything that month, you get a reminder on the day you pick. If that day doesn\'t exist that month, it comes on the last day.';

  @override
  String savingReminderDay(String day) {
    return 'Day $day';
  }

  @override
  String get rdrKademeSakin => 'calm';

  @override
  String get rdrKademeHareketli => 'active';

  @override
  String get rdrKademeCok => 'very active';

  @override
  String get rdrHaftaSakin => 'Calm week';

  @override
  String get rdrHaftaHareketli => 'Active week';

  @override
  String get rdrHaftaCok => 'Very active week';

  @override
  String get rdrGunSakin => 'Calm day';

  @override
  String get rdrGunHareketli => 'Active day';

  @override
  String get rdrGunCok => 'Very active day';

  @override
  String rdrOlcekSemantics(String kademe) {
    return 'Compared with its own normal: $kademe';
  }

  @override
  String get rdrAyrinti => 'Details';

  @override
  String rdrKaynakSatiri(String kaynak, String tarih) {
    return '$kaynak · $tarih · not advice';
  }

  @override
  String rdrYasal(String kaynak) {
    return 'Data comes from $kaynak and does not show who bought or sold. Past movement does not indicate future returns; this is not investment advice.';
  }

  @override
  String get rdrNasilOkunur => 'How to read';

  @override
  String get rdrKoc1 =>
      'The sentence at the top tells you the latest in one line. The number under it is the evidence.';

  @override
  String get rdrKoc2 =>
      'The scale shows how big the number is compared with this asset\'s own normal: calm, active, very active.';

  @override
  String get rdrKoc3 => 'Tap any dotted-underlined word to see what it means.';

  @override
  String rdrKocAdim(String adim) {
    return '$adim / 3';
  }

  @override
  String get rdrIleri => 'Next';

  @override
  String get rdrAnladim => 'Got it';

  @override
  String get rdrTerimNetAkis => 'Net flow';

  @override
  String get rdrTerimNetAkisTanim =>
      'Money that came into the fund minus money that left. Changes in the fund\'s price are not included; only what investors put in and took out.';

  @override
  String get rdrTerimBuyukluk => 'Fund size';

  @override
  String get rdrTerimBuyuklukTanim =>
      'The current value of all money in the fund. It grows both when new money comes in and when its holdings gain value.';

  @override
  String get rdrTerimAyristirma => 'Price and new money';

  @override
  String get rdrTerimAyristirmaTanim =>
      'A change in fund size has two sources: the value of its holdings (price) and the money investors put in or took out (new money). Together they make up the size change.';

  @override
  String get rdrTerimYatirimci => 'Number of investors';

  @override
  String get rdrTerimYatirimciTanim =>
      'How many people hold units of the fund. The same amount can come from a few large investors or many small ones; this number shows which.';

  @override
  String get rdrTerimSira => 'Flow rank in category';

  @override
  String get rdrTerimSiraTanim =>
      'Funds in the same TEFAS category ranked from the largest net inflow to the largest net outflow in the same week. Only funds with data for every day of that week are ranked.';

  @override
  String get rdrTerimBuyukHareket => 'Big move';

  @override
  String get rdrTerimBuyukHareketTanim =>
      'A day when far more money than usual flows into or out of the fund. Threshold: at least 3% of fund size and at least 4 times the usual daily move.';

  @override
  String get rdrTerimOlcek => 'Scale';

  @override
  String get rdrTerimOlcekTanim =>
      'How big the number is against this asset\'s own history. For crypto, a buyer share 2 points from 50% is active, 5 points very active.';

  @override
  String get rdrTerimHacim => 'Trading value';

  @override
  String get rdrTerimHacimTanim =>
      'The total value of shares that changed hands that day. Every trade has a buyer and a seller; high volume alone does not mean money flowed in.';

  @override
  String get rdrTerimKat => 'Times the average';

  @override
  String get rdrTerimKatTanim =>
      'The last day\'s volume divided by the average of the previous 20 trading days. 1× is an ordinary day.';

  @override
  String get rdrTerimOlagandisi => 'Unusual volume';

  @override
  String get rdrTerimOlagandisiTanim =>
      'A day when volume is at least twice the 20-day average and the jump is far outside the asset\'s usual swings.';

  @override
  String get rdrTerimAliciPayi => 'Buyer share';

  @override
  String get rdrTerimAliciPayiTanim =>
      'The share of volume from people buying right away with market orders. Above 50% buyers are more eager, below 50% sellers.';

  @override
  String get rdrTerimNetAlim => 'Net buying';

  @override
  String get rdrTerimNetAlimTanim =>
      'Market-buy volume minus market-sell volume (USDT). Covers Binance trades only.';

  @override
  String rdrTerimOrnek(String deger) {
    return 'For this asset: $deger';
  }

  @override
  String get rdrFonGirisSakin =>
      'The fund had a normal amount of money come in last week.';

  @override
  String get rdrFonGirisHareketli =>
      'More money than usual came into the fund last week.';

  @override
  String get rdrFonGirisCok =>
      'Far more money than usual came into the fund last week.';

  @override
  String get rdrFonCikisSakin =>
      'A normal amount of money left the fund last week.';

  @override
  String get rdrFonCikisHareketli =>
      'More money than usual left the fund last week.';

  @override
  String get rdrFonCikisCok =>
      'Far more money than usual left the fund last week.';

  @override
  String get rdrFonGiris => 'Money came into the fund last week.';

  @override
  String get rdrFonCikis => 'Money left the fund last week.';

  @override
  String get rdrFonDenge =>
      'Money in and out of the fund balanced out last week.';

  @override
  String get rdrFonKarisik => 'The fund had a big money move last week.';

  @override
  String rdrFonNetAralik(String aralik) {
    return 'net flow · $aralik';
  }

  @override
  String get rdrSon8Hafta => 'last 8 weeks';

  @override
  String rdrBuyukHareketSayisi(String sayi) {
    return '$sayi big move(s)';
  }

  @override
  String get rdrBuyukHareketYok => 'no big moves';

  @override
  String rdrFonDetayBaslik(String kod) {
    return '$kod · Money flow';
  }

  @override
  String get rdrHaftayaDokun => 'Tap a week to see its number here.';

  @override
  String rdrSecilenHafta(String aralik) {
    return 'Week of $aralik';
  }

  @override
  String get rdrVeriYok => 'no data';

  @override
  String rdrAyristirmaCumle(String yuzde) {
    return 'Over the last month the fund size changed $yuzde.';
  }

  @override
  String rdrFiyat(String yuzde) {
    return 'price $yuzde';
  }

  @override
  String rdrYeniPara(String yuzde) {
    return 'new money $yuzde';
  }

  @override
  String rdrOlaganinKati(String kat) {
    return '$kat× a usual week';
  }

  @override
  String get rdrDonemUpper => 'Period';

  @override
  String get rdrBaglamUpper => 'Context';

  @override
  String get rdrSiraUpper => 'Flow rank in category';

  @override
  String rdrSiraAlt(String kategori) {
    return '$kategori · ranked by net flow the same week';
  }

  @override
  String get rdrSiraBuFon => 'this fund';

  @override
  String rdrSiraToplam(String sayi) {
    return 'out of $sayi funds';
  }

  @override
  String get rdrHareketlerUpper => 'Big moves · last 30 days';

  @override
  String rdrHisseSakin(String tarih) {
    return 'On $tarih this stock traded a normal amount.';
  }

  @override
  String rdrHisseHareketli(String tarih) {
    return 'On $tarih this stock traded more than usual.';
  }

  @override
  String rdrHisseCok(String tarih) {
    return 'On $tarih this stock traded far more than usual.';
  }

  @override
  String rdrHisseYalin(String tarih, String tutar) {
    return 'On $tarih this stock traded $tutar.';
  }

  @override
  String rdrHacimAlt(String yuzde) {
    return 'trading value · price $yuzde';
  }

  @override
  String get rdrHacimAltFiyatsiz => 'trading value';

  @override
  String get rdrOrtalamaCizgisi => 'dashed line: previous 20-day average';

  @override
  String rdrHacimDetayBaslik(String kod) {
    return '$kod · Volume radar';
  }

  @override
  String get rdrGuneDokun => 'Tap a day to see its volume and price here.';

  @override
  String rdrSecilenGun(String tarih, String tutar, String yuzde) {
    return '$tarih: $tutar · price $yuzde';
  }

  @override
  String rdrSecilenGunFiyatsiz(String tarih, String tutar) {
    return '$tarih: $tutar';
  }

  @override
  String get rdrOlagandisiUpper => 'Unusual volume days · last 30 days';

  @override
  String rdrKriptoAlici(String tarih) {
    return 'On $tarih buyers were more eager than sellers.';
  }

  @override
  String rdrKriptoAliciCok(String tarih) {
    return 'On $tarih buyers were clearly more eager than sellers.';
  }

  @override
  String rdrKriptoSatici(String tarih) {
    return 'On $tarih sellers were more eager than buyers.';
  }

  @override
  String rdrKriptoSaticiCok(String tarih) {
    return 'On $tarih sellers were clearly more eager than buyers.';
  }

  @override
  String rdrKriptoDenge(String tarih) {
    return 'On $tarih buyers and sellers were balanced.';
  }

  @override
  String rdrAlici(String yuzde) {
    return 'Buyers $yuzde';
  }

  @override
  String rdrSatici(String yuzde) {
    return 'Sellers $yuzde';
  }

  @override
  String rdrYediGunOrt(String yuzde) {
    return 'Buyer share over 7 days: $yuzde';
  }

  @override
  String get rdrSaatlikUpper => 'Last 24 hours · net buying by hour';

  @override
  String rdrEnIstekliSaat(String aralik, String tutar) {
    return '$aralik buyers were most eager · $tutar net buying';
  }

  @override
  String get rdrIstekliSaatYok =>
      'Buyers did not outweigh sellers in any hour of the last 24.';

  @override
  String rdrSonMum(String saat) {
    return 'last candle $saat';
  }

  @override
  String rdrKriptoDetayBaslik(String kod) {
    return '$kod · Buying pressure';
  }

  @override
  String get rdrIslemHacmiUpper => 'Trading volume · last 20 days';

  @override
  String rdrHaftaBaslikVar(String sayi) {
    return '$sayi of your assets had unusual moves in the last week.';
  }

  @override
  String get rdrHaftaBaslikYok =>
      'None of your assets had unusual moves in the last week.';

  @override
  String get rdrRozetBuyukGiris => 'Big inflow';

  @override
  String get rdrRozetBuyukCikis => 'Big outflow';

  @override
  String get rdrRozetHacim => 'Unusual volume';

  @override
  String get rdrRozetAlici => 'Buyers eager';

  @override
  String get rdrRozetSatici => 'Sellers eager';

  @override
  String get rdrRozetHareketli => 'Active';

  @override
  String get rdrRozetSakin => 'Calm';

  @override
  String rdrSatirFon(String tutar, String yuzde) {
    return 'Net $tutar · $yuzde of size';
  }

  @override
  String rdrSatirFonOransiz(String tutar) {
    return 'Net $tutar';
  }

  @override
  String rdrSatirHacim(String tarih, String kat, String yuzde) {
    return '$tarih · volume $kat× · price $yuzde';
  }

  @override
  String rdrSatirKripto(String ort, String yuzde) {
    return 'Buyer share over 7 days $ort · last day $yuzde';
  }

  @override
  String rdrYatirimciHafta(String sayi, String fark) {
    return '$sayi · last week $fark';
  }

  @override
  String rdrKartHaftaOlayi(String olay) {
    return 'Unusual day in the last 7 days: $olay';
  }

  @override
  String rdrDunAralik(String aralik) {
    return 'Yesterday $aralik';
  }

  @override
  String get rdrSaateDokun =>
      'Tap an hour to see its net buying and buyer share here.';

  @override
  String get anzYararli => 'Helpful';

  @override
  String get anzYararsiz => 'Not helpful';

  @override
  String rdrSatirKriptoOrtsuz(String yuzde) {
    return 'Buyer share on the last day $yuzde';
  }

  @override
  String rdrSatirNot(String metin) {
    return 'Note: $metin';
  }

  @override
  String get rdrHaftaKaynak =>
      'Fund flow TEFAS · volume Yahoo Finance · crypto Binance · not advice';

  @override
  String get rdrOku => 'Read';

  @override
  String get rdrOkuKilitliSemantics => 'Read, Premium';

  @override
  String rdrHaftaSakinGizli(int sayi) {
    String _temp0 = intl.Intl.pluralLogic(
      sayi,
      locale: localeName,
      other: '$sayi assets were calm this week',
      one: '1 asset was calm this week',
    );
    return '$_temp0';
  }

  @override
  String get rdrHaftaSakinGoster => 'Show';

  @override
  String rdrSeritSayi(String sayi) {
    return '$sayi of your assets had unusual moves in the last week';
  }

  @override
  String get rdrAyarHareketSatiri => 'Movement line in the Monday summary';

  @override
  String get rdrAyarHareketSatiriAlt =>
      'Include big fund flows and unusual volume in the weekly notification.';

  @override
  String get rdrAyarSakinGoster => 'Show calm assets in the summary';

  @override
  String get rdrAyarSakinGosterAlt => 'Also list assets that had a quiet week.';

  @override
  String get prmSinirsiz => 'unlimited';

  @override
  String get prmSinyalUcretsiz => '3 indicators, 1 alert a day';

  @override
  String prmYillikTasarruf(String oran) {
    return 'Save $oran%';
  }

  @override
  String get prmAkisUcretsiz => 'last week';

  @override
  String get prmAkisPremium => '8 weeks + events';

  @override
  String get prmHacimUcretsiz => 'last day';

  @override
  String get prmHacimPremium => '20 days';

  @override
  String get prmNotUcretsiz => 'first sentence';

  @override
  String get prmNotPremium => 'full note';

  @override
  String prmKilitAkis(String sayi) {
    return '8-week trend and $sayi big move(s) in Premium';
  }

  @override
  String get prmKilitAyrinti => 'Details in Premium';

  @override
  String get prmKilitNot => 'Full note in Premium';

  @override
  String prmKilitHacim(int gun, int n) {
    return '$gun-day volume chart and $n unusual days are in Premium';
  }

  @override
  String prmKilitHacimSayisiz(int gun) {
    return '$gun-day volume chart is in Premium';
  }

  @override
  String get prmKilitKriptoBaski => 'Hour-by-hour buyer pressure is in Premium';

  @override
  String prmKilitKriptoBaskiGunlu(int gun) {
    return '$gun-day buyer-seller chart and the last 24 hours hour by hour are in Premium';
  }

  @override
  String anzKilitMaddeli(int n) {
    return 'The full $n-point note is in Premium';
  }

  @override
  String get prmKilitEkstreAi => 'AI mapping is in Premium';

  @override
  String get prmHediyeBaslik => 'You\'re one of our first users';

  @override
  String prmHediyeGovde(String gun, String tarih) {
    return '$gun days of Premium are yours, no card needed. It ends on $tarih; none of your data is deleted when it does.';
  }

  @override
  String get prmTesekkurler => 'Thanks';

  @override
  String prmHediyeKalan(String tarih, int gun) {
    return 'Ends on $tarih · $gun days left';
  }

  @override
  String get prmHediyeDevam => 'Continue with Premium';

  @override
  String get prmBittiHediyeBaslik => 'Your gift period has ended';

  @override
  String prmBittiHediyeGovde(int sayi) {
    return 'None of your data was deleted; $sayi assets and the core features stay free. For reports, signals and unlimited assets you can pick up where you left off with Premium.';
  }

  @override
  String get prmBittiBaslik => 'Your Premium has ended';

  @override
  String prmBittiGovde(String tarih, int sayi) {
    return 'Your Premium ended on $tarih. None of your data was deleted; $sayi assets and the core features stay free.';
  }

  @override
  String get prmBittiGor => 'See Premium';

  @override
  String get prmBittiSonra => 'Not now';

  @override
  String prmKullanim(String liste) {
    return 'What you use with Premium: $liste';
  }

  @override
  String prmKullanimVarlik(int sayi) {
    String _temp0 = intl.Intl.pluralLogic(
      sayi,
      locale: localeName,
      other: '$sayi assets',
      one: '1 asset',
    );
    return '$_temp0';
  }

  @override
  String prmKullanimTakip(int sayi) {
    String _temp0 = intl.Intl.pluralLogic(
      sayi,
      locale: localeName,
      other: '$sayi watched items',
      one: '1 watched item',
    );
    return '$_temp0';
  }

  @override
  String prmKullanimFiyatAlarmi(int sayi) {
    String _temp0 = intl.Intl.pluralLogic(
      sayi,
      locale: localeName,
      other: '$sayi price alerts',
      one: '1 price alert',
    );
    return '$_temp0';
  }

  @override
  String prmKullanimGostergeAlarmi(int sayi) {
    String _temp0 = intl.Intl.pluralLogic(
      sayi,
      locale: localeName,
      other: '$sayi indicator alerts',
      one: '1 indicator alert',
    );
    return '$_temp0';
  }

  @override
  String prmKullanimCizgiAlarmi(int sayi) {
    String _temp0 = intl.Intl.pluralLogic(
      sayi,
      locale: localeName,
      other: '$sayi line alerts',
      one: '1 line alert',
    );
    return '$_temp0';
  }

  @override
  String prmKullanimPortfoy(int sayi) {
    String _temp0 = intl.Intl.pluralLogic(
      sayi,
      locale: localeName,
      other: '$sayi portfolios',
      one: '1 portfolio',
    );
    return '$_temp0';
  }

  @override
  String get denemeHatirlatmaBaslik => 'Free trial reminder';

  @override
  String denemeHatirlatmaGovde(String tarih, String tutar) {
    return 'Your free trial ends on $tarih; after that it\'s $tutar. If you don\'t want to continue, you can cancel on your store\'s subscriptions page.';
  }

  @override
  String denemeHatirlatmaGovdeTutarsiz(String tarih) {
    return 'Your free trial ends on $tarih; after that the subscription fee starts. If you don\'t want to continue, you can cancel on your store\'s subscriptions page.';
  }

  @override
  String denemeHatirlatmaKullandiklarin(String liste) {
    return 'Used during your trial: $liste.';
  }

  @override
  String prmYillikGecTasarruf(String tutar) {
    return 'Switch to yearly and pay $tutar less a year';
  }

  @override
  String get prmAbonelikAylik => 'Premium · monthly';

  @override
  String get prmAbonelikYillik => 'Premium · yearly';

  @override
  String get prmAbonelikHediye => 'Premium · early-user gift';

  @override
  String prmYenileme(String tarih, String magaza) {
    return 'Renews $tarih · $magaza';
  }

  @override
  String prmDenemeIlkOdeme(String tarih, String magaza) {
    return 'Free trial · first payment $tarih · $magaza';
  }

  @override
  String prmDenemeIlkOdemeTutar(String tarih, String tutar, String magaza) {
    return 'Free trial · first payment $tarih, $tutar · $magaza';
  }

  @override
  String prmBitis(String tarih) {
    return 'Ends on $tarih';
  }

  @override
  String get prmYonet => 'Manage';

  @override
  String get aboneligiYonet => 'Manage subscription';

  @override
  String get prmGeriYukle => 'Restore purchases';

  @override
  String get prmIptalIpucu =>
      'Cancel or change your plan on the store\'s subscription page.';

  @override
  String get prmIptalIpucuYeniden =>
      'Use the store\'s subscription page to restart your subscription too.';

  @override
  String get prmYonetAcilamadiIos =>
      'Couldn\'t open the store\'s subscription page. You can manage it in Settings › Apple ID › Subscriptions.';

  @override
  String get prmYonetAcilamadiAndroid =>
      'Couldn\'t open the store\'s subscription page. You can manage it in Play Store › Payments & subscriptions.';

  @override
  String get anzNotUpper => 'Weekly note · AI';

  @override
  String anzMeta(String sayi, String aralik) {
    return '$sayi points · $aralik';
  }

  @override
  String get anzNotuOku => 'Read note';

  @override
  String anzDetayBaslik(String kod) {
    return '$kod · weekly note';
  }

  @override
  String anzAylikDetayBaslik(String kod) {
    return '$kod · monthly note';
  }

  @override
  String anzAltSatir(String kaynak, String tarih) {
    return 'Written with AI · input $kaynak, $tarih · not investment advice';
  }

  @override
  String get anzIseYaradi => 'Was this useful?';

  @override
  String get anzYanlisSayi => 'I saw a wrong number';

  @override
  String get anzYanlisIpucu => 'Which number is wrong? (optional)';

  @override
  String get anzGonder => 'Send';

  @override
  String get anzTesekkur => 'Thanks, we\'ll review the note.';

  @override
  String get anzAylikUpper => 'Monthly report';

  @override
  String anzAylikBaslik(String ay) {
    return '$ay report';
  }

  @override
  String anzAylikOzetVar(String toplam, String sayi) {
    return '$sayi of the $toplam assets with a note had a notable month.';
  }

  @override
  String anzAylikEksik(String kodlar) {
    return 'No AI note this month for $kodlar.';
  }

  @override
  String get anzAylikPdfPaylas => 'Share report as PDF';

  @override
  String get anzAylikOzetYok => 'None of your assets had a notable month.';

  @override
  String get anzAylikBos => 'This month\'s report is not ready yet.';

  @override
  String raporKapsam(String aralik) {
    return 'Covers $aralik';
  }

  @override
  String raporKapsamSuren(String aralik) {
    return 'Covers $aralik, to date';
  }

  @override
  String raporFiyatTarihi(String tarih) {
    return 'Prices as of $tarih.';
  }

  @override
  String get anzAylikVarliklarBaslik => 'Your assets this month';

  @override
  String get anzAylikVarliklarDipnot =>
      'Change since the start of the month, net of buys and sells.';

  @override
  String anzAylikOlculemeyen(String adlar) {
    return 'No price series for $adlar, so no change is shown.';
  }

  @override
  String anzAylikSemVarlik(String ad, String yuzde, String tutar) {
    return '$ad: change this month $yuzde, market effect $tutar';
  }

  @override
  String get anzAylikAkisBaslik => 'Money in and out';

  @override
  String get anzAylikAkisAlim => 'Buys';

  @override
  String get anzAylikAkisSatis => 'Sells';

  @override
  String get anzAylikAkisTemettu => 'Dividends';

  @override
  String get anzAylikAkisNet => 'Your net contribution';

  @override
  String anzAylikAkisAdet(int sayi) {
    String _temp0 = intl.Intl.pluralLogic(
      sayi,
      locale: localeName,
      other: '$sayi transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get anzAylikAkisDipnot =>
      'Same calculation as the bridge in Performance: what you paid on buys, what you received on sells; dividends count as money taken out.';

  @override
  String get anzAylikGelismeBaslik => 'Events during the month';

  @override
  String anzAylikGelismeFonGiris(String tutar, String oran) {
    return 'Large inflow of $tutar, $oran of the fund\'s size';
  }

  @override
  String anzAylikGelismeFonCikis(String tutar, String oran) {
    return 'Large outflow of $tutar, $oran of the fund\'s size';
  }

  @override
  String anzAylikGelismeHacim(String tutar, String kat, String degisim) {
    return 'Unusual volume of $tutar, $kat× the average; price $degisim';
  }

  @override
  String anzAylikGelismeTemettu(String tutar) {
    return 'Dividend $tutar';
  }

  @override
  String get anzAylikGelismeDipnot =>
      'Fund flows from TEFAS, volume from Yahoo Finance and Binance; dividends from your own records.';

  @override
  String anzAylikNotlarAralik(String aralik) {
    return 'Notes are based on data from $aralik.';
  }

  @override
  String get anzAylikHaberYok =>
      'News and company announcements are not in this report: sandık has no licensed news source yet, so no news text is written.';

  @override
  String get anzAylikHaberDipnot =>
      'News is summarised by AI from public sources, in its own words and without figures; see the source for details.';

  @override
  String anzAylikHaberEtiket(String tarih) {
    return 'News · $tarih';
  }

  @override
  String anzAylikHaberKaynak(String kaynak) {
    return 'Source: $kaynak';
  }

  @override
  String anzAylikHaberSemKaynak(String kaynak) {
    return 'Open the $kaynak page in the browser';
  }

  @override
  String get anzAylikHaberAcilamadi =>
      'Couldn\'t open the news page. Check your internet connection.';

  @override
  String get anzAylikOnemliBaslik => 'Key developments';

  @override
  String get anzAylikTumBaslik => 'Your assets this month';

  @override
  String anzAylikNeOldu(String yuzde, String tutar) {
    return 'Change this month $yuzde, market effect $tutar';
  }

  @override
  String anzAylikNotVerisi(String aralik) {
    return 'Note based on $aralik';
  }

  @override
  String get anzAylikTumDipnot =>
      'The percentage is the change since the start of the month; the amount is the market\'s effect on your position. The line below is the AI note\'s headline; tap to open the full note.';

  @override
  String get anzAylikKaynak =>
      'Sources: fund flow TEFAS · stock, gold, FX and commodity prices Yahoo Finance · crypto Binance · eurobond Börse Frankfurt · not advice';

  @override
  String get hkyDevam => 'Continue';

  @override
  String get hkyAtla => 'Skip';

  @override
  String get hkyAylikAcilis => 'Your month';

  @override
  String get hkyAylikAcilisAlt => 'Your assets\' month, card by card.';

  @override
  String get hkyAylikSayiUst => 'Assets with a note this month';

  @override
  String hkyAylikHareketli(String sayi) {
    return '$sayi of them had a notable month.';
  }

  @override
  String get hkyAylikSakin => 'None had a notable move; a calm month.';

  @override
  String get hkyAylikOneCikan => 'Highlight of the month';

  @override
  String get hkyAylikRaporuAc => 'Open the report';

  @override
  String get hkyAylikTekrar => 'Watch as a story';

  @override
  String get anzOkunamadi => 'The note could not be opened right now.';

  @override
  String get sgnPremiumAktif => 'Premium signals on';

  @override
  String get sgnPremiumAktifGovde =>
      'All eight indicators, period settings and alerts are on.';

  @override
  String get cmpSinirPremium => 'Up to 5 series with Premium';

  @override
  String get cmpSinirDolu => 'At most 5 assets';

  @override
  String cmpKilitliOnizleme(String ad, String yuzde) {
    return '$ad is $yuzde this period. See its line and the ranking with Premium.';
  }

  @override
  String cmpSiraLider(String ad, String yuzde) {
    return '$ad leads: $yuzde.';
  }

  @override
  String cmpSiraLiderPortfoy(String yuzde) {
    return 'Your portfolio leads: $yuzde.';
  }

  @override
  String cmpSiraListe(String liste) {
    return 'Order: $liste.';
  }

  @override
  String cmpSiraPortfoy(int sira) {
    return 'Your portfolio ranks #$sira';
  }

  @override
  String cmpSiraOnde(String ad, String puan) {
    return '$puan points ahead of $ad';
  }

  @override
  String cmpSiraGeride(String ad, String puan) {
    return '$puan points behind $ad';
  }

  @override
  String cmpSiraBasabas(String ad) {
    return 'level with $ad';
  }

  @override
  String get cmpSiraTufeUstunde => 'Your portfolio is above CPI.';

  @override
  String get cmpSiraTufeAltinda => 'Your portfolio is below CPI.';

  @override
  String cmpCipKilitliSemantics(String ad) {
    return 'Add $ad to comparison, Premium';
  }

  @override
  String pwFiyatAylik(String fiyat) {
    return '$fiyat/mo';
  }

  @override
  String pwFiyatYillik(String fiyat) {
    return '$fiyat/yr';
  }

  @override
  String pwDenemeDugme(int gun) {
    return 'Try $gun days free';
  }

  @override
  String get pwKosulAndroid =>
      'Payment is charged to your Google Play account. The subscription renews automatically for the same period and price unless cancelled before the period ends. Manage or cancel it under Google Play › Payments & subscriptions › Subscriptions.';

  @override
  String pwDenemeKosul(int gun) {
    return 'Unless you cancel before the $gun-day free trial ends, you are charged when it ends.';
  }

  @override
  String get pwKullanilamaz =>
      'Purchases are not available right now. Please try again shortly.';

  @override
  String get pwBeklemede =>
      'Your payment is pending. Premium turns on by itself once it is approved.';

  @override
  String get pwHata =>
      'The purchase could not be completed. If you were not charged, you can try again.';

  @override
  String get pwGeriYuklendi => 'Your subscription has been restored.';

  @override
  String get pwGeriYukBulunamadi =>
      'No active subscription was found for this account. Make sure you\'re signed in with the same store account.';

  @override
  String get pwGeriYukHata =>
      'Restore is not possible right now. Please try again shortly.';

  @override
  String get assetTypeEurobond => 'Eurobond';

  @override
  String get tickerHintEurobond =>
      'Pick from the list or type an ISIN, e.g. US900123DF45';

  @override
  String get stockMarketBist => 'BIST';

  @override
  String get stockMarketUs => 'US';

  @override
  String get portfolioGroupBistStock => 'BIST stocks';

  @override
  String get portfolioGroupUsStock => 'US stocks';

  @override
  String stockMarketSemantics(String market) {
    return 'Stock market: $market';
  }

  @override
  String get usStocks => 'US stocks';

  @override
  String get pickUsStock => 'Pick a US stock';

  @override
  String get pickUsStockTap => 'Tap to pick a US stock...';

  @override
  String get usSymbolHint => 'Type a symbol (e.g. AAPL, BRK-B)';

  @override
  String selectedUsStockSemantics(String name) {
    return 'Selected US stock: $name. Double tap to change.';
  }

  @override
  String get usStockCurrencyLocked => 'US stocks are recorded in dollars';

  @override
  String get costsUpper => 'Costs';

  @override
  String get costsPaid => 'Paid';

  @override
  String get costsEstimatedOnSale => 'Estimated on sale';

  @override
  String get costTagPaid => 'Paid';

  @override
  String get costTagEstimated => 'Estimated';

  @override
  String get costTagInfo => 'Info';

  @override
  String costsShowAll(int count) {
    return 'Show all ($count)';
  }

  @override
  String get costsShowLess => 'Show less';

  @override
  String get identityEurobond => 'Bond';

  @override
  String get pickEurobondTap => 'Tap to pick a bond';

  @override
  String get pickEurobondPrompt => 'Pick a eurobond';

  @override
  String eurobondSelectedSemantics(String name) {
    return 'Selected bond: $name. Double tap to change.';
  }

  @override
  String get eurobondPickerTitle => 'Eurobonds';

  @override
  String get eurobondLoading => 'Loading bonds';

  @override
  String get eurobondLoadFailed => 'Couldn\'t load the bond list';

  @override
  String get eurobondSourceNote =>
      'USD bonds only for now. Prices are clean, as a percentage of nominal. Not investment advice.';

  @override
  String eurobondMaturityShort(String date) {
    return 'Matures $date';
  }

  @override
  String eurobondYieldShort(String pct) {
    return 'Yield $pct';
  }

  @override
  String bozdurAlSatiri(String alis, String satis, String fark) {
    return 'Sell $alis · Buy $satis · spread $fark';
  }

  @override
  String bozdurAlSatiriSemantik(String alis, String satis, String fark) {
    return 'If you sell, you get $alis; if you buy, you pay $satis. The spread is $fark.';
  }

  @override
  String get eurobondIsinInvalid =>
      'This ISIN is invalid: the check digit doesn\'t match. A digit may be mistyped.';

  @override
  String get eurobondIsinNotListed =>
      'This ISIN isn\'t in the list. For now you can only add the USD bonds listed here.';

  @override
  String get eurobondCleanPrice => 'Clean price (%)';

  @override
  String get eurobondCleanPriceRequired => 'Enter the clean price';

  @override
  String get eurobondCurrencyLocked => 'The bond\'s currency';

  @override
  String eurobondAccruedLine(String accrued, String paid) {
    return 'Accrued interest: $accrued · Paid: $paid';
  }

  @override
  String eurobondAccruedOnly(String accrued) {
    return 'Accrued interest: $accrued';
  }

  @override
  String eurobondTotalBreakdown(String nominal, String dirty) {
    return '$nominal nominal × dirty $dirty';
  }

  @override
  String get bondInfoUpper => 'Bond details';

  @override
  String get bondCleanPrice => 'Clean price';

  @override
  String get bondAccrued => 'Accrued interest';

  @override
  String get bondDirtyPrice => 'Dirty price';

  @override
  String get bondPerNominalNote => 'Prices per 100 nominal.';

  @override
  String get bondYtm => 'Yield to maturity';

  @override
  String get bondCoupon => 'Coupon';

  @override
  String bondCouponValue(String rate, String count) {
    return '$rate · $count× a year';
  }

  @override
  String get bondNextCoupon => 'Next coupon';

  @override
  String bondNextCouponValue(String date, String amount) {
    return '$date · $amount';
  }

  @override
  String bondWithholding(String rate) {
    return 'Withholding $rate';
  }

  @override
  String get bondMaturity => 'Maturity';

  @override
  String bondMaturityValue(String date, String days) {
    return '$date · $days days left';
  }

  @override
  String get bondIssuer => 'Issuer';

  @override
  String get bondIssuerTreasury => 'Turkish Treasury';

  @override
  String get bondIssuerCorporate => 'Corporate';

  @override
  String get bondBankSellUpper => 'If you sell to the bank';

  @override
  String get bondBankZiraat => 'Ziraat Bankası';

  @override
  String bondBankUpdated(String bank, String time) {
    return '$bank · $time';
  }

  @override
  String get bondBankBid => 'Bank bid';

  @override
  String get bondBankAsk => 'Bank ask';

  @override
  String get bondBankSpread => 'Spread';

  @override
  String get bondBankProceeds => 'What you\'d get selling today';

  @override
  String get bondBankNote =>
      'Bank prices are dirty prices (accrued interest included).';

  @override
  String typePickerSearchHint(String examples) {
    return 'Search: $examples…';
  }

  @override
  String get typePickerGroupMarkets => 'Stocks and funds';

  @override
  String get typePickerGroupFxPrecious => 'FX and precious';

  @override
  String get typePickerGroupSavings => 'Savings';

  @override
  String get typePickerUsStock => 'US stock';

  @override
  String get typePickerChange => 'Change';

  @override
  String get typePickerChangeSemantics => 'Change asset type';

  @override
  String get typePickerHintBistOpen => 'BIST open';

  @override
  String get typePickerHintBistClosed => 'BIST closed';

  @override
  String get typePickerHint247 => '24/7';

  @override
  String get s7VarliklarimUpper => 'My assets';

  @override
  String get s7PiyasaUpper => 'Market';

  @override
  String get s7EylemlerUpper => 'Actions';

  @override
  String get s7EylemFiyatAlarmlari => 'Price alerts';

  @override
  String get s7EylemSinyalAyarlari => 'Signal settings';

  @override
  String get s7EylemEkstreAktar => 'Add from statement';

  @override
  String get s7EylemTopluEkle => 'Bulk add';

  @override
  String get s7EylemTumHareketler => 'All transactions';

  @override
  String get s7EylemKarsilastir => 'Compare';

  @override
  String get s7EylemTakipListesi => 'Add to watchlist';

  @override
  String get s7EylemBildirimler => 'Notifications';

  @override
  String get s7EylemAyarlar => 'Settings';

  @override
  String get s4AnalysisUpper => 'Analysis';

  @override
  String get s4HistoryDocsUpper => 'History & documents';

  @override
  String get s4Details => 'Details';

  @override
  String get s4RowSignals => 'Technical signals';

  @override
  String get s4RowFundReport => 'Fund report card';

  @override
  String get s4RowFlow => 'Money flow';

  @override
  String get s4RowVolume => 'Volume radar';

  @override
  String get s4RowCrypto => 'Buyer pressure';

  @override
  String get s4RowNote => 'Analysis note';

  @override
  String get s3DagilimBaslik => 'Allocation';

  @override
  String get s3HalkayiAc => 'Open allocation as a large ring';

  @override
  String s3DigerKatlanan(int n) {
    return 'Other ($n)';
  }

  @override
  String get s5OnAyarSoru => 'How often should we notify you?';

  @override
  String get s5OnAyarAz => 'Less';

  @override
  String get s5OnAyarDengeli => 'Balanced';

  @override
  String get s5OnAyarCok => 'More';

  @override
  String get s5OnAyarOzel => 'Custom';

  @override
  String get s5OnAyarAzAciklama =>
      'Only strong signals (85% confidence), once a day, with RSI and MACD.';

  @override
  String get s5OnAyarDengeliAciklama =>
      'Recommended: 70% confidence, twice a day (11:00 and 15:00), all core indicators.';

  @override
  String get s5OnAyarCokAciklama =>
      'From 50% confidence, every 2 hours, all core indicators.';

  @override
  String get s5OnAyarOzelAciklama =>
      'Your categories have their own settings. Picking an option applies it to every category.';

  @override
  String get bildirimOnAyarSoru => 'How often should we notify you?';

  @override
  String get bildirimOnAyarAzAciklama =>
      'Only the price alerts you set and the daily brief. Signals, period summaries and partner activity stay quiet.';

  @override
  String get bildirimOnAyarDengeliAciklama =>
      'Recommended: your alerts, the daily brief, weekly and monthly summaries, strong signals twice a day.';

  @override
  String get bildirimOnAyarCokAciklama =>
      'Everything on; signals every 2 hours from 50% confidence.';

  @override
  String get bildirimOnAyarPremiumlaAcilir => 'Unlocks with Premium.';

  @override
  String get bildirimOnAyarPremiumlaAc => 'Unlock with Premium';

  @override
  String get bildirimOnAyarOzelAciklama =>
      'You\'ve set notifications one by one. Picking an option applies it to all of them.';

  @override
  String get bildirimAyrintiliUpper => 'Detailed';

  @override
  String get bildirimAyrintiliSemantik => 'Set notifications one by one';

  @override
  String get s5KategoriyeGoreOzellestir => 'Customise by category';

  @override
  String get s2Filtre => 'Filter';

  @override
  String s2FiltreSayili(int n) {
    return 'Filter · $n';
  }

  @override
  String s2FiltreEtkin(int n) {
    return 'Filter, $n active';
  }

  @override
  String get s2FiltreKisi => 'Person';

  @override
  String get s2FiltreKategori => 'Category';

  @override
  String get s2FiltreSifirla => 'Reset';

  @override
  String get s2FiltreUygula => 'Apply';

  @override
  String get s2FiltreYok => 'None';

  @override
  String get s2AkisYok => 'No buys or sells in this period.';

  @override
  String s2BakiyeArttiAlim(String tutar, String alim) {
    return 'Balance up $tutar; $alim of that is new buys.';
  }

  @override
  String s2BakiyeAzaldiAlim(String tutar, String alim) {
    return 'Balance down $tutar; you bought $alim in the period.';
  }

  @override
  String s2BakiyeArttiSatis(String tutar, String satis) {
    return 'Balance up $tutar; you sold $satis in the period.';
  }

  @override
  String s2BakiyeAzaldiSatis(String tutar, String satis) {
    return 'Balance down $tutar; $satis of that is sales.';
  }

  @override
  String get s6Raporlar => 'Reports';

  @override
  String get s6HaftaOzetiAlt =>
      'What happened in your funds and stocks this week';

  @override
  String get s6AylikRapor => 'Monthly report';

  @override
  String get s6YilOzeti => 'Year in review';

  @override
  String get s6Siralama => 'Leaderboard';

  @override
  String get s6SiralamaAlt => 'Top portfolios and the race with your partners';

  @override
  String get pwdSlogan => 'Open up your sandık.';

  @override
  String get pwdOnceki => 'Previous feature';

  @override
  String get pwdSonraki => 'Next feature';

  @override
  String get pwdIpucu =>
      'Swipe left or right to see the other Premium features';

  @override
  String pwdUcretsiz(String deger) {
    return 'Free: $deger';
  }

  @override
  String pwdPremium(String deger) {
    return 'Premium: $deger';
  }

  @override
  String get pwdVarlikEtiket => 'Asset limit';

  @override
  String get pwdTakipEtiket => 'Watchlist limit';

  @override
  String pwdTakipBaslik(int sayi) {
    return '$sayi watchlist items are free. The rest is Premium.';
  }

  @override
  String get pwdAlarmEtiket => 'Alert limit';

  @override
  String pwdAlarmBaslik(int sayi) {
    return '$sayi active alerts are free. The rest is Premium.';
  }

  @override
  String pwdAlarmUcretsiz(int sayi) {
    return '$sayi active alerts';
  }

  @override
  String pwdVarlikBaslik(int sayi) {
    return '$sayi assets are free. The rest is Premium.';
  }

  @override
  String get pwdVarlikCubuk => 'Free limit';

  @override
  String pwdVarlikUcretsiz(int varlik, int takip) {
    return '$varlik assets, $takip watchlist';
  }

  @override
  String get pwdSinyalEtiket => 'Signals';

  @override
  String get pwdSinyalBaslik =>
      'Eight indicators, your own periods and alerts on every asset in your portfolio.';

  @override
  String get pwdSinyalPremium => '8 indicators, hourly alerts';

  @override
  String get pwdKarsEtiket => 'Compare';

  @override
  String pwdKarsRozet(int ucretsiz, int premium) {
    return '$ucretsiz → $premium series';
  }

  @override
  String get pwdKarsBaslik =>
      'See your portfolio next to gold, the dollar and the index.';

  @override
  String pwdSeri(int sayi) {
    return '$sayi series';
  }

  @override
  String get pwdOrtakEtiket => 'Partners';

  @override
  String get pwdOrtakBaslik =>
      'Your spouse, family and partners, more than one.';

  @override
  String pwdOrtakSayi(int sayi) {
    String _temp0 = intl.Intl.pluralLogic(
      sayi,
      locale: localeName,
      other: '$sayi partners',
      one: '1 partner',
    );
    return '$_temp0';
  }

  @override
  String get pwdAkisEtiket => 'Fund flow';

  @override
  String get pwdAkisBaslik => 'Is money flowing into your fund? See 8 weeks.';

  @override
  String get pwdHacimEtiket => 'Volume radar';

  @override
  String get pwdHacimBaslik =>
      'Is today\'s volume unusual? Compare with 20 days.';

  @override
  String get pwdNotEtiket => 'Weekly note';

  @override
  String get pwdNotBaslik => 'The rest of your weekly note is Premium.';

  @override
  String get pwdNotIlk =>
      'Money kept flowing into the funds in your portfolio this week.';

  @override
  String get pwdNotDevam =>
      ' Which one stood out and what that tells you becomes readable in the rest of the note…';

  @override
  String get pwdEkstreEtiket => 'Statement';

  @override
  String get pwdEkstreBaslik =>
      'Upload your statement and let AI match the lines.';

  @override
  String get pwdEkstrePremium => 'AI matching';

  @override
  String get pwdEkstreGorselBaslik =>
      'Fill in costs in bulk from a screenshot of your portfolio screen.';

  @override
  String get pwdEkstreGorselPremium => 'bulk costs from a screenshot';

  @override
  String pwdYillikAlt(String aylik) {
    return 'Billed once a year · $aylik a month';
  }

  @override
  String get pwdYillikAltSade => 'Billed once a year';

  @override
  String pwdYillikDenemeAlt(int gun, String fiyat) {
    return '$gun days free, then $fiyat once a year';
  }

  @override
  String get pwdAylikAlt => 'Renews monthly, stop in any month';

  @override
  String pwdAylikDenemeAlt(int gun, String fiyat) {
    return '$gun days free, then $fiyat a month';
  }

  @override
  String get pwdBugun => 'Today';

  @override
  String get pwdHerSeyAcik => 'Everything unlocked';

  @override
  String pwdGun(int gun) {
    return 'Day $gun';
  }

  @override
  String get pwdHatirlatiriz => 'We remind you';

  @override
  String get pwdIlkOdeme => 'First payment';

  @override
  String pwdGuvenTakip(int sayi) {
    return '$sayi assets stay free to track; your data is never deleted';
  }

  @override
  String get pwdGuvenIptal => 'Cancel anytime, access until the period ends';

  @override
  String get pwdYillikAboneOl => 'Subscribe yearly';

  @override
  String get pwdAylikAboneOl => 'Subscribe monthly';

  @override
  String pwdYillikaGec(String oran) {
    return 'Pay $oran% less with yearly';
  }

  @override
  String get depositBankPick => 'Choose your bank';

  @override
  String get depositBankSearchHint => 'Search banks';

  @override
  String depositBankUseTyped(String ad) {
    return 'Use \"$ad\"';
  }

  @override
  String get depositBankSectionDeposit => 'Banks';

  @override
  String get depositBankSectionParticipation => 'Participation banks';

  @override
  String get depositBankListUnavailable =>
      'The list couldn\'t be loaded right now. Type your bank\'s name to use it.';

  @override
  String get depositRateAnnualGross => 'Annual gross (%)';

  @override
  String get depositRateMonthlyGross => 'Monthly gross (%)';

  @override
  String depositRateMarketAverage(String date) {
    return 'Market average (CBRT, week of $date), not bank-specific. Change it if you were offered a different rate.';
  }

  @override
  String get depositRateOwn =>
      'You entered this rate; changing the bank or term won\'t overwrite it.';

  @override
  String get depositRateParticipation =>
      'Participation banks don\'t fix the profit share in advance; enter the rate your bank quoted.';

  @override
  String get depositNote => 'Note';

  @override
  String get depositNoteHint => 'e.g. campaign rate, goal, branch';

  @override
  String get prmAylikKilitBaslik => 'Monthly report';

  @override
  String get prmAylikKilitGovde =>
      'Every asset\'s note for the month in one report: which assets moved, the month\'s story and the full notes. The weekly summary stays free.';

  @override
  String get prmAylikKilitSatir => 'The monthly report is part of Premium';

  @override
  String costsBreakdownLocked(int count) {
    return 'The $count-item breakdown is part of Premium';
  }

  @override
  String get yrBaslik => 'Annual report';

  @override
  String get yrSatirAlt =>
      'Gains, dividends, withholding and fees; PDF or Excel';

  @override
  String get yrKilitBaslik => 'Annual gains, dividends and fees report';

  @override
  String get yrKilitGovde =>
      'Realized gains from the year\'s sales, net and gross dividends, withholding tax and commissions in one report. Send it to your accountant as PDF or Excel.';

  @override
  String get yrKilitSatir => 'The annual report is part of Premium';

  @override
  String yrKilitSayim(String yil, String kayitlar) {
    return '$kayitlar recorded in $yil · your report is ready in Premium';
  }

  @override
  String yrKilitSatisParca(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sales',
      one: '1 sale',
    );
    return '$_temp0';
  }

  @override
  String yrKilitTemettuParca(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dividends',
      one: '1 dividend',
    );
    return '$_temp0';
  }

  @override
  String yrKilitVe(String a, String b) {
    return '$a and $b';
  }

  @override
  String get yrBos => 'Nothing to report yet';

  @override
  String get yrBosAlt =>
      'Once you record a sale, a dividend or a purchase with commission, that year\'s report appears here.';

  @override
  String get yrGerceklesen => 'Realized gain/loss';

  @override
  String get yrYurtDisi => 'Foreign (US) stocks part';

  @override
  String get yrYurtDisiEtiket => 'Foreign';

  @override
  String get yrTemettuNet => 'Dividends (net)';

  @override
  String get yrStopaj => 'Dividend withholding';

  @override
  String get yrStopajBilinmiyor => 'rate unknown';

  @override
  String yrStopajSatir(String tutar) {
    return 'withholding $tutar';
  }

  @override
  String get yrMasraf => 'Transaction fees';

  @override
  String get yrMusavireGonder => 'Send to my accountant';

  @override
  String get yrYurtDisiNot =>
      'You sold US shares. Ask your tax adviser whether you need to declare them; this report doesn\'t calculate tax.';

  @override
  String get yrYalnizPdf => 'PDF only';

  @override
  String get yrYalnizExcel => 'Excel only';

  @override
  String get yrSatislarUpper => 'Sales';

  @override
  String get yrTemettulerUpper => 'Dividends';

  @override
  String yrFiyatsiz(int count) {
    return '$count older sales without a recorded sale price are not included.';
  }

  @override
  String get yrDipnot =>
      'Prepared from your records; not a tax return or tax advice. Ask your accountant about filing. Your partner\'s transactions are not included.';

  @override
  String get dsBicimBaslik => 'Which format?';

  @override
  String get dsPdf => 'PDF';

  @override
  String get dsPdfAlt => 'To read and send';

  @override
  String get dsExcel => 'Excel';

  @override
  String get dsExcelAlt => 'Amounts as numbers; ready to sum and filter';

  @override
  String get dsPortfoyBaslik => 'Export portfolio';

  @override
  String get dsPortfoyAlt =>
      'Your assets and transaction history; PDF or Excel';

  @override
  String dsPortfoyAltKilitli(int varlik, int islem) {
    String _temp0 = intl.Intl.pluralLogic(
      varlik,
      locale: localeName,
      other: '$varlik assets',
      one: '1 asset',
    );
    String _temp1 = intl.Intl.pluralLogic(
      islem,
      locale: localeName,
      other: '$islem transactions',
      one: '1 transaction',
    );
    return '$_temp0, $_temp1; PDF or Excel';
  }

  @override
  String get ttBaslik => 'Dividend forecast';

  @override
  String get ttRaporAlt =>
      'Expected dividends over the next 12 months, month by month';

  @override
  String get ttKilitGovde =>
      'What your BIST stocks\' dividends from the last 12 months would add up to next year at today\'s holdings: monthly bars, per-asset list, net after withholding.';

  @override
  String get ttKilitSatir => 'The dividend forecast is part of Premium';

  @override
  String get ttBos => 'No dividends to forecast';

  @override
  String get ttBosAlt =>
      'The forecast appears once you hold a BIST stock that paid dividends in the last 12 months.';

  @override
  String get ttToplamEtiket => 'Next 12 months, estimated';

  @override
  String get ttBrutNot =>
      'Gross; net not calculated because the withholding rate is unknown.';

  @override
  String ttAyEtiket(String ay) {
    return '$ay, estimated';
  }

  @override
  String get ttAyNot =>
      'Gross; assets expected to pay this month are listed below. Tap the bar again to see all.';

  @override
  String ttAySemantik(String ay, String tutar) {
    return '$ay, $tutar';
  }

  @override
  String ttNetNot(String brut) {
    return 'Net after withholding · gross $brut';
  }

  @override
  String ttOzet(String aylik, String verim) {
    return 'About $aylik a month · $verim on cost';
  }

  @override
  String ttOzetAylik(String aylik) {
    return 'About $aylik a month';
  }

  @override
  String ttOzetSemantik(String aylik, String verim) {
    return 'The forecast averages $aylik a month. That is $verim a year of the cost of your dividend-paying stocks.';
  }

  @override
  String ttOzetAylikSemantik(String aylik) {
    return 'The forecast averages $aylik a month.';
  }

  @override
  String ttKiyas(String tutar, String fark) {
    return 'You received $tutar in the last 12 months · forecast $fark';
  }

  @override
  String ttKiyasTutar(String tutar) {
    return 'You received $tutar in the last 12 months';
  }

  @override
  String ttKiyasSemantik(String tutar, String fark) {
    return 'Net dividends you recorded in the last 12 months: $tutar. The forecast for the next 12 months is $fark compared with that.';
  }

  @override
  String ttKiyasTutarSemantik(String tutar) {
    return 'Net dividends you recorded in the last 12 months: $tutar.';
  }

  @override
  String get ttVarliklarUpper => 'Assets';

  @override
  String ttSatirAlt(String pay, String aylar) {
    return '$pay per share · $aylar';
  }

  @override
  String get ttKural =>
      'BIST stocks only. Assumes the last 12 months\' dividends repeat in the same months at today\'s holdings. Splits and bonus issues are not taken into account; not investment advice.';

  @override
  String get pwdRaporEtiket => 'Annual report';

  @override
  String get pwdRaporBaslik =>
      'Monthly and annual reports: gains, dividends and withholding in one document; send it to your accountant.';

  @override
  String get pwdRaporPremium => 'monthly, annual, PDF, Excel';

  @override
  String get pwdTemettuEtiket => 'Dividend forecast';

  @override
  String get pwdTemettuBaslik =>
      'See how much dividend income the next 12 months bring, month by month.';

  @override
  String get pwdTemettuPremium => '12-month forecast';

  @override
  String get pwdSinyalRozet => '8 indicators';

  @override
  String get xrKartBaslikUpper => 'What\'s inside the fund';

  @override
  String get xrSatirFonunIci => 'Inside the fund';

  @override
  String xrKaynakTefas(String tarih) {
    return 'TEFAS · $tarih';
  }

  @override
  String xrToplamSapiyor(String toplam) {
    return 'The source\'s classes add up to $toplam; the gap isn\'t assigned to any class.';
  }

  @override
  String get xrKilitBaslik => 'Fund X-Ray';

  @override
  String get xrKilitGovde =>
      'Where the fund\'s money sits: stocks, government bonds, deposits, gold, FX… From TEFAS\'s daily allocation, with date and source.';

  @override
  String get xrKilitSatir => 'What\'s inside the fund is in Premium';

  @override
  String xrKalemlerBaslik(int n) {
    return 'Top $n holdings';
  }

  @override
  String xrKaynakKap(String donem) {
    return 'KAP Portfolio Allocation Report · end of $donem';
  }

  @override
  String get xrKapAc => 'Open the report on KAP';

  @override
  String get xrKovaBistHisse => 'BIST stocks';

  @override
  String get xrKovaYabanciHisse => 'Foreign stocks';

  @override
  String get xrKovaDevlet => 'Government debt (TRY)';

  @override
  String get xrKovaOzel => 'Corporate debt';

  @override
  String get xrKovaDovizBorc => 'FX & external debt';

  @override
  String get xrKovaParaPiyasasi => 'Money market / repo';

  @override
  String get xrKovaMevduat => 'Deposits';

  @override
  String get xrKovaMaden => 'Precious metals';

  @override
  String get xrKovaFon => 'Fund / ETF units';

  @override
  String get xrKovaGayrimenkul => 'Real estate / venture';

  @override
  String get xrKovaDiger => 'Other';

  @override
  String get xrKovaEtiketsiz => 'Unlabelled class';

  @override
  String get xrKovaDoviz => 'Foreign currency';

  @override
  String get xrKovaKripto => 'Crypto';

  @override
  String get xrKovaEmtia => 'Commodities';

  @override
  String get xrEkranBaslik => 'Portfolio X-Ray';

  @override
  String get xrRaporAlt => 'Where your money really is, inside your funds too';

  @override
  String get xrToplamEtiket => 'Your portfolio today';

  @override
  String get xrDagilimUpper => 'Look-through allocation';

  @override
  String get xrDisi => 'Not covered';

  @override
  String get xrDisiAciklama =>
      'Funds with no allocation data, and the gap in funds whose source doesn\'t add up to 100%. Not spread over other classes.';

  @override
  String xrDisiFonlar(String fonlar) {
    return 'No allocation data: $fonlar';
  }

  @override
  String xrKaynakFonlar(String tarih) {
    return 'Funds: TEFAS daily allocation · $tarih';
  }

  @override
  String get xrKaynakDogrudan =>
      'Direct holdings at today\'s prices; partners\' holdings aren\'t included.';

  @override
  String get xrBos => 'Nothing to X-ray yet';

  @override
  String get xrBosAlt =>
      'Add a holding and your real allocation, inside funds too, shows up here.';

  @override
  String get xrEkranKilitGovde =>
      'The stocks, bonds, deposits and gold inside your funds, together with what you hold directly: where your money really is. From TEFAS\'s daily allocation, with date and source.';

  @override
  String get xrEkranKilitSatir => 'Portfolio X-Ray is in Premium';

  @override
  String get xrOrtusmeUpper => 'Held in more than one place';

  @override
  String get xrOrtusmeAciklama =>
      'If you hold the same stock through several funds (or a fund and directly), your total exposure.';

  @override
  String xrOrtusmeKaynak(int n) {
    return 'via $n holdings';
  }

  @override
  String get xrDogrudan => 'directly';

  @override
  String xrKaynakKalemler(String donem) {
    return 'Holdings: KAP Portfolio Allocation Reports · end of $donem';
  }

  @override
  String get pwdXrayEtiket => 'Fund X-Ray';

  @override
  String get pwdXrayBaslik =>
      'See what\'s inside your funds and where your money really is.';

  @override
  String get pwdXrayPremium => 'X-Ray and fee breakdown';

  @override
  String get pwdAnalizEtiket => 'Return analysis';

  @override
  String get pwdAnalizBaslik =>
      'Break-even point, month-by-month return, currency effect: see where your gain comes from.';

  @override
  String get pwdAnalizPremium => 'break-even, monthly return, currency share';

  @override
  String get pwdYorumEtiket => 'AI commentary';

  @override
  String get pwdYorumBaslik =>
      'AI explains in plain words what happened in your portfolio last week and last month.';

  @override
  String get pwdYorumPremium => 'portfolio and asset commentary';

  @override
  String get portfoyTumu => 'All';

  @override
  String get portfoyAna => 'Main';

  @override
  String get portfoyAnaUzun => 'Main portfolio';

  @override
  String get portfoyYeni => 'New portfolio';

  @override
  String get portfoyHedefKayitliPremium =>
      'Your goal is saved; it shows with Premium.';

  @override
  String get portfoyTekUcretsizNot =>
      'The free plan has one portfolio (Main). Premium has as many as you like.';

  @override
  String get portfoyYonet => 'Manage portfolios';

  @override
  String get portfoySeciciEtiketi => 'Portfolio';

  @override
  String get portfoyAdi => 'Portfolio name';

  @override
  String get portfoyAdiIpucu => 'e.g. Retirement, For my kid';

  @override
  String get portfoyAdiGecersiz => 'The name must be 1 to 40 characters.';

  @override
  String get portfoyAdiKullaniliyor =>
      'You already have a portfolio with this name.';

  @override
  String get portfoyOlustur => 'Create';

  @override
  String get portfoyYenidenAdlandir => 'Rename';

  @override
  String get portfoySil => 'Delete portfolio';

  @override
  String portfoySilBaslik(String ad) {
    return 'Delete $ad?';
  }

  @override
  String get portfoySilAciklama =>
      'The assets below are deleted with the portfolio and leave your total. This can\'t be undone.';

  @override
  String portfoySilindi(String ad) {
    return '$ad deleted with its assets.';
  }

  @override
  String get portfoyVarliklarlaSil => 'Delete portfolio and assets';

  @override
  String get portfoyAktarVeSil => 'Move assets, then delete';

  @override
  String get portfoyAktarHedefBaslik => 'Where should the assets go?';

  @override
  String portfoyAktarHedefAciklama(String ad) {
    return 'Before $ad is deleted, all its assets and history move to the portfolio you pick.';
  }

  @override
  String portfoyAktarilipSilindi(String ad, String hedef) {
    return '$ad deleted. Its assets are now in: $hedef.';
  }

  @override
  String get portfoySilBosAciklama => 'This portfolio has no assets.';

  @override
  String portfoySilGecmisAciklama(int sayi) {
    return '$sayi past records of closed positions are deleted too.';
  }

  @override
  String portfoySilVarliklar(int sayi) {
    return 'Assets inside · $sayi';
  }

  @override
  String portfoySilindiBos(String ad) {
    return '$ad deleted.';
  }

  @override
  String get portfoySilinemedi => 'Couldn\'t delete the portfolio';

  @override
  String get portfoyKaydedilemedi => 'Couldn\'t save the portfolio';

  @override
  String get portfoyYonetimiBaslik => 'Portfolios';

  @override
  String get portfoyYonetimiAciklama =>
      'Split your assets by goal: retirement, for your kid, experiments. The All view and the home total stay the same; the widget and lock screen also show the total.';

  @override
  String get portfoyAnaAciklama =>
      'Anything you add without choosing a portfolio lives here. It can\'t be deleted, but you can rename it.';

  @override
  String get portfoySiralaIpucu => 'Press and hold, then drag to reorder.';

  @override
  String get portfoyIslemSec => 'Which portfolio\'s position?';

  @override
  String get portfoyIslemSecAciklama =>
      'This asset is in more than one portfolio. The transaction goes to the position in the portfolio you pick, at its cost.';

  @override
  String get portfoyTasi => 'Move';

  @override
  String get portfoyTasiBaslik => 'Move to which portfolio?';

  @override
  String get portfoyTasiAciklama =>
      'It moves with its history: buys, sells and dividends. Your total stays the same.';

  @override
  String portfoyTasindi(String ad) {
    return 'Moved to $ad.';
  }

  @override
  String get portfoyTasinamadi => 'Couldn\'t move';

  @override
  String get portfoyKaynakSec => 'Move the position from which portfolio?';

  @override
  String get pwdPortfoyPremium => 'unlimited, partial transfer';

  @override
  String get pwdPortfoyEtiket => 'Portfolios';

  @override
  String get pwdPortfoyBaslik =>
      'A portfolio for every goal; your total stays in view.';

  @override
  String pwdPortfoySayi(int sayi) {
    String _temp0 = intl.Intl.pluralLogic(
      sayi,
      locale: localeName,
      other: '$sayi portfolios',
      one: '1 portfolio',
    );
    return '$_temp0';
  }

  @override
  String pwdPortfoyVeri(int varlik, int tur) {
    String _temp0 = intl.Intl.pluralLogic(
      varlik,
      locale: localeName,
      other: '$varlik assets',
      one: '1 asset',
    );
    String _temp1 = intl.Intl.pluralLogic(
      tur,
      locale: localeName,
      other: '$tur types',
      one: '1 type',
    );
    return '$_temp0 in one list · $_temp1';
  }

  @override
  String portfoyPay(String pay) {
    return '$pay of All';
  }

  @override
  String portfoyPayKar(String pay, String fark, String yuzde) {
    return '$pay of All · $fark ($yuzde)';
  }

  @override
  String ortakGorurBaslik(String ad) {
    return 'What can $ad see?';
  }

  @override
  String ortakGorurAciklama(String ad) {
    return '$ad sees what you pick as one list, without portfolio names. The rest never reaches their phone.';
  }

  @override
  String get ortakGorurHepsi => 'Everything';

  @override
  String get ortakGorurYeniAciklama =>
      'While all are on, portfolios you open later are visible too. Turn one off and new portfolios stay hidden until you turn them on.';

  @override
  String ortakGorurHicbiri(String ad) {
    return 'If you pick none, $ad sees none of your holdings; the partnership stays.';
  }

  @override
  String get ortakGorurKaydedilemedi => 'Couldn\'t save the selection';

  @override
  String get ortakGorurSatir => 'Portfolios they can see';

  @override
  String ortakGorurSayi(int n, int toplam) {
    return '$n of $toplam portfolios';
  }

  @override
  String portfoyOrtakGoruyor(String ad) {
    return '$ad can see this';
  }

  @override
  String portfoyOrtakGizli(String ad) {
    return 'Hidden from $ad';
  }

  @override
  String get portfoyOrtakBolum => 'What your partner sees';

  @override
  String get portfoyAktarBaslik => 'How much should move?';

  @override
  String portfoyAktarAciklama(String varlik, String hedef, String miktar) {
    return '$varlik · To $hedef. You hold $miktar here.';
  }

  @override
  String get portfoyAktarTamami => 'All';

  @override
  String get portfoyAktarBirKismi => 'Part';

  @override
  String get portfoyAktarMiktar => 'Amount to move';

  @override
  String get portfoyAktarNot =>
      'Buys, sells and dividends are split by the same ratio. Average cost and return stay the same in both portfolios; your total doesn\'t change.';

  @override
  String portfoyAktarGecersiz(String miktar) {
    return 'Enter an amount between 0 and $miktar.';
  }

  @override
  String get portfoyAktarDugme => 'Move';

  @override
  String get portfoyAktarTamaminiDugme => 'Move all';

  @override
  String portfoyAktarMiktarDugme(String miktar) {
    return 'Move $miktar';
  }

  @override
  String get portfoyAktarPremium => 'With Premium.';

  @override
  String portfoyAktarildi(String miktar, String hedef) {
    return '$miktar moved to $hedef.';
  }

  @override
  String ortakGorurOnizleme(String ad) {
    return '$ad will see';
  }

  @override
  String get ortakGorurHicbiriKisa => 'None';

  @override
  String compareRemoveSemantics(String name) {
    return 'Remove $name comparison';
  }

  @override
  String get chartPriceSemantics => 'Price chart';

  @override
  String get chartPortfolioSemantics => 'Portfolio value chart';

  @override
  String chartAssetSemantics(String name) {
    return '$name price chart';
  }

  @override
  String chartComparisonSemantics(int count, int days) {
    return '$count series, $days-day percent comparison';
  }

  @override
  String chartSummaryUp(String yuzde) {
    return 'Up $yuzde percent in the visible range';
  }

  @override
  String chartSummaryDown(String yuzde) {
    return 'Down $yuzde percent in the visible range';
  }

  @override
  String get chartSummaryFlat => 'Unchanged in the visible range';

  @override
  String chartSummaryRange(String enDusuk, String enYuksek) {
    return 'low $enDusuk, high $enYuksek';
  }

  @override
  String chartSummarySeries(String seri, String ozet) {
    return '$seri: $ozet';
  }

  @override
  String cihazHesapAcikKalir(String ad) {
    return '$ad stays signed in. Sign in or sign up with the new account; then switch between accounts from Profile.';
  }

  @override
  String get cihazHesaplari => 'Accounts on this device';

  @override
  String get cihazHesapGeriDon => 'Go back';

  @override
  String get cihazHesapDevamEt => 'Continue';

  @override
  String cihazHesapTekrarGiris(String eposta) {
    return 'Sign in again · $eposta';
  }

  @override
  String get cihazHesapBaskaHesapla => 'or sign in with another account';

  @override
  String get ozgCipSemantik => 'Your indicators';

  @override
  String get ozgBaslik => 'My indicators';

  @override
  String get ozgAciklama =>
      'Paste Pine Script code from TradingView as is, or write your own. It runs on the bars of the interval shown on the chart.';

  @override
  String get ozgBos =>
      'You have not written an indicator yet. Start from a template.';

  @override
  String get ozgYeni => 'New indicator';

  @override
  String get ozgSablondan => 'Start from a template';

  @override
  String get ozgFiyatUstunde => 'On the price';

  @override
  String get ozgAyriPanel => 'Separate pane';

  @override
  String get ozgHatali => 'Has an error, edit';

  @override
  String get ozgEditorYeni => 'Write an indicator';

  @override
  String get ozgEditorDuzenle => 'Edit indicator';

  @override
  String get ozgAdEtiket => 'Name';

  @override
  String get ozgAdIpucu => 'e.g. Fast EMA crossover';

  @override
  String get ozgKodEtiket => 'Pine Script code';

  @override
  String ozgGecerli(int sayi, String yer) {
    return 'Valid · $sayi lines · $yer';
  }

  @override
  String ozgHataSatir(int satir, String mesaj) {
    return 'Line $satir: $mesaj';
  }

  @override
  String get ozgEksikVeri =>
      'This chart has no high, low or volume data yet. Lines that use them stay empty.';

  @override
  String ozgOnizleme(String varlik, int sayi) {
    return 'Preview · $varlik · last $sayi bars';
  }

  @override
  String get ozgOnizlemeYok =>
      'Not enough bars in this range to preview. Pick a longer range on the chart.';

  @override
  String get ozgKilitliAciklama =>
      'Write, try templates, preview on your own chart. Saving and keeping it on the chart is Premium.';

  @override
  String get ozgFonksiyonlar => 'Functions';

  @override
  String get ozgGuvenlik =>
      'The code runs only on your phone, in a closed interpreter. It cannot reach the internet, your files or your account.';

  @override
  String get ozgSil => 'Delete indicator';

  @override
  String get ozgSilBaslik => 'Delete this indicator?';

  @override
  String ozgSilMesaj(String ad) {
    return '$ad will be deleted permanently.';
  }

  @override
  String get ozgVazgecBaslik => 'Changes not saved';

  @override
  String get ozgVazgecMesaj => 'If you leave, your changes are lost.';

  @override
  String get ozgVazgecOnay => 'Leave';

  @override
  String get ozgVazgecIptal => 'Keep editing';

  @override
  String ozgSinir(int sayi) {
    return 'You can save up to $sayi indicators.';
  }

  @override
  String get ozgAdGerekli => 'Enter a name (up to 40 characters).';

  @override
  String ozgGrafikteGoster(String ad) {
    return '$ad, show on chart';
  }

  @override
  String ozgPanelSemantik(String ad) {
    return '$ad indicator, separate pane';
  }

  @override
  String get ozgNotCizimNesnesi =>
      'label, line, box and table drawings are not shown; the rest of the code runs.';

  @override
  String get ozgNotBoyama => 'bgcolor and barcolor painting is not shown.';

  @override
  String get ozgNotStrateji =>
      'Strategy orders (strategy.entry …) are not executed; only the drawings are shown.';

  @override
  String ozgNotFazlaCizgi(int sayi) {
    return 'The first $sayi plots are shown.';
  }

  @override
  String get ozgNotPaneldeIsaret =>
      'Markers (plotshape) in a separate pane are not shown.';

  @override
  String ozgNotOzet(int sayi) {
    return '$sayi items are not shown · Details';
  }

  @override
  String get ozgCizilemedi => 'Can\'t be drawn on this chart';

  @override
  String get ozgCizilemediHacim =>
      'Can\'t be drawn on this chart: no volume data';

  @override
  String get ozgCizilemediOhlc =>
      'Can\'t be drawn on this chart: no high and low data';

  @override
  String get ozgCizilemediAgir =>
      'Can\'t be drawn on this chart: too heavy, shorten the range';

  @override
  String get ozgKaydetKilitli => 'Save and keep on chart';

  @override
  String get varlikGuncelleBaslik => 'Update asset';

  @override
  String get varlikGuncelleIpucu => 'Update asset';

  @override
  String get varlikGuncelleUyariBaslik => 'Rewritten as a single record';

  @override
  String varlikGuncelleUyariGovde(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n transactions are deleted and a single record takes their place. Same as deleting and re-adding the asset.',
      one:
          '1 transaction is deleted and a single record takes its place. Same as deleting and re-adding the asset.',
    );
    return '$_temp0';
  }

  @override
  String varlikGuncelleOnayBaslik(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Delete $n transactions?',
      one: 'Rewrite the record?',
    );
    return '$_temp0';
  }

  @override
  String get varlikGuncelleOnayGovde => 'This can\'t be undone.';

  @override
  String get sgnPremiumGostergeSatiri =>
      'EMA, Stochastic, Trend Strength, Williams %R, CCI and hourly alerts in Premium';

  @override
  String get sgnAyarAciklamaUcretsiz =>
      'Pick which indicators produce signals for each asset type. RSI, MACD and Bollinger are free, with one alert a day.';

  @override
  String get sgnOrnekBildirim => 'Send a sample notification';

  @override
  String get sgnIzinKapaliAyarlar => 'Notifications are off · Open Settings';

  @override
  String get sgnIzinSorulmadi => 'Notifications are off · Allow';

  @override
  String sgnParametreAciklama(String tur) {
    return 'For $tur. The value you set is used on screen and in alerts.';
  }

  @override
  String get sgnParametreSiraHatasi =>
      'The short/fast value must be smaller than the long/slow value.';

  @override
  String get sgnParametreVarsayilan => 'Reset to default';

  @override
  String sgnParametreVarsayilanDeger(int deger) {
    return 'Default $deger';
  }

  @override
  String get sgnParametreAzalt => 'Decrease';

  @override
  String get sgnParametreArtir => 'Increase';

  @override
  String get sgnParametreKilitli => 'Period settings are in Premium';

  @override
  String sgnParametreAyarla(String ad) {
    return '$ad settings';
  }

  @override
  String get pwdOzelEtiket => 'Your indicator';

  @override
  String get pwdOzelBaslik =>
      'Write your own indicator in Pine Script and run it on any asset, at the candle interval you pick.';

  @override
  String get pwdOzelPremium => '20 indicators, any interval';

  @override
  String alarmLimitReached(int n) {
    return 'You can have up to $n active alerts. Turn one off to add another.';
  }

  @override
  String alarmLimitFree(int n) {
    return 'On the free plan you can have up to $n active alerts. Turn one off to set a new one.';
  }

  @override
  String partnerLimitFree(int n) {
    return 'On the free plan you can add up to $n partners. End a current partnership to add a new one.';
  }

  @override
  String get watchlistLimitPremiumIpucu => 'Opens Premium';

  @override
  String varlikKotasiKalan(int kalan, int sinir) {
    return 'You have $kalan new assets left on the free plan ($sinir assets).';
  }

  @override
  String get varlikKotasiPremiumuGor => 'See Premium';

  @override
  String varlikKotasiDolu(int sinir) {
    return 'You\'ve used all $sinir assets on the free plan. You can still add to assets you hold; new assets need Premium.';
  }

  @override
  String get sgnSlotNotu =>
      'On the free plan RSI, MACD and Bollinger signals are sent once a day per type. Premium covers all eight indicators at the frequency you choose.';

  @override
  String sgnSlotKilitli(String secenek) {
    return '$secenek, Premium';
  }

  @override
  String get chartIntervalM5 => '5m';

  @override
  String get chartIntervalM15 => '15m';

  @override
  String get chartIntervalM5Long => '5-minute';

  @override
  String get chartIntervalM15Long => '15-minute';

  @override
  String cmpKatmanHedefi(String ad) {
    return 'Candles and averages: $ad. Tap another line to switch.';
  }

  @override
  String get pwdOzelUcretsiz => 'candles, 1m to 1M intervals, EMA';

  @override
  String get chartIntervalM30 => '30m';

  @override
  String get chartIntervalM30Long => '30-minute';

  @override
  String get feedbackTypeComplaint => 'Complaint';

  @override
  String get feedbackTypeSuggestion => 'Suggestion';

  @override
  String get feedbackTypeOther => 'Other';

  @override
  String get searchTabAssets => 'Assets';

  @override
  String get xrTuttuklarin => 'What you hold';

  @override
  String xrTurSayisi(int n) {
    return '$n types';
  }

  @override
  String get xrIcAcilinca => 'With your funds opened up';

  @override
  String xrSinifSayisi(int n) {
    return '$n classes';
  }

  @override
  String xrIcgoru(String ad, String gorunen, String gercek) {
    return 'Your $ad share looks like $gorunen; with your funds it is $gercek.';
  }

  @override
  String get xrIcgoruHisse => 'stock';

  @override
  String get xrIcgoruAltin => 'gold';

  @override
  String get xrIcgoruDoviz => 'FX';

  @override
  String get xrIcgoruFaiz => 'interest-bearing';

  @override
  String get xrKaynakBaslik => 'Where this money comes from';

  @override
  String get xrKaynakNot =>
      'Fund shares from TEFAS allocation. The total matches the amount above.';

  @override
  String xrSinifEtiket(String ad, String pay, String tutar) {
    return '$ad, $pay, $tutar. Show sources.';
  }

  @override
  String xrKilitKisisel(int n, String pay, String ek) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You hold $n funds',
      one: 'You hold 1 fund',
    );
    return '$_temp0, $pay of your portfolio. What\'s inside them is in Premium.';
  }

  @override
  String xrRaporAltKilitli(int n, String pay, String ek) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n funds',
      one: '1 fund',
    );
    return '$_temp0 · $pay of your portfolio';
  }

  @override
  String xrTlDisi(String fonlarla, String fonsuz) {
    return 'Non-TRY share $fonlarla · $fonsuz without your funds';
  }

  @override
  String xrTlDisiTek(String pay) {
    return 'Non-TRY share $pay';
  }

  @override
  String xrKaynakAcEtiket(String ad, String tutar) {
    return '$ad, $tutar. Open asset page.';
  }

  @override
  String get xrFonsuzNot =>
      'You have no funds, so your real allocation is the same as what you hold. Add a fund and its contents open up here.';

  @override
  String get xrRaporAltFonsuz => 'Your allocation by asset class';

  @override
  String get pyzBaslik => 'AI commentary';

  @override
  String get pyzGecenHafta => 'Last week';

  @override
  String get pyzGecenAy => 'Last month';

  @override
  String get pyzTamaminiOku => 'Read in full';

  @override
  String get pyzNotPortfoy => 'Portfolio commentary';

  @override
  String get pyzNotVarlik => 'Asset commentary';

  @override
  String get pyzNotDegerlendirme => 'Assessment';

  @override
  String get pyzPdfPaylas => 'Share as PDF';

  @override
  String get pyzNotAlt => 'Written with AI · Not investment advice';

  @override
  String pyzAciklama(String donem) {
    return 'Explains in a few points what happened in your portfolio during $donem, using your own data.';
  }

  @override
  String get pyzYorumla => 'Comment on this period';

  @override
  String get pyzYeniden => 'Comment again';

  @override
  String get pyzEskidi =>
      'Your portfolio for this period changed after this comment was written.';

  @override
  String get pyzVeriYok => 'Not enough data for this period yet.';

  @override
  String pyzMeta(String yazildi, String siradaki) {
    return 'Written on $yazildi · next comment $siradaki';
  }

  @override
  String get pyzUyari =>
      'Not investment advice. This comment is written automatically by AI, looking only at your past data. Numbers come from the app\'s calculations; mistakes are still possible.';

  @override
  String get pyzRizaBaslik => 'Turn on AI commentary';

  @override
  String get pyzRizaMetin =>
      'To write the comment, the percentages of your portfolio and assets (asset shares, returns, drawdowns, volatility, inflation and market comparisons) are sent via our server to Anthropic (USA). Amounts, quantities, your name and email are not sent. You can turn it off from this card at any time; turning it off deletes written comments.';

  @override
  String get pyzRizaUyari =>
      'The comment describes the past; it never suggests buying, selling or holding.';

  @override
  String get pyzKatiliyorum => 'I agree';

  @override
  String get pyzSimdiDegil => 'Not now';

  @override
  String get pyzKapat => 'Turn off AI commentary';

  @override
  String get pyzKapatOnay =>
      'Written comments are deleted and your portfolio percentages are no longer sent.';

  @override
  String get pyzHataKota =>
      'You\'ve used your daily comments, try again in a few hours.';

  @override
  String pyzHataKotaSaat(String saat) {
    return 'You\'ve used your daily comments, you can try again from $saat.';
  }

  @override
  String get pyzHataKotaAy =>
      'You\'ve used this month\'s comments, try again next month.';

  @override
  String pyzHataTavan(String tarih) {
    return 'Comments are paused for this month and reopen on $tarih.';
  }

  @override
  String get pyzHataRed =>
      'The comment couldn\'t be prepared right now. Try again a bit later.';

  @override
  String get pyzHataKapali => 'AI commentary is unavailable right now.';

  @override
  String get pyzHataGenel =>
      'Couldn\'t get the comment. Check your connection and try again.';

  @override
  String get pyzKilit => 'AI commentary on your portfolio is part of Premium.';

  @override
  String pyzKilitVarlik(String varlik) {
    return 'This period\'s comment for $varlik is in Premium.';
  }

  @override
  String pyzKilitOzet(String donem, String yuzde, String yon) {
    String _temp0 = intl.Intl.selectLogic(
      donem,
      {
        'hafta': 'Last week',
        'other': 'Last month',
      },
    );
    String _temp1 = intl.Intl.selectLogic(
      yon,
      {
        'artti': 'rose',
        'other': 'fell',
      },
    );
    return '$_temp0 your portfolio $_temp1 $yuzde · Premium\'s AI explains why.';
  }

  @override
  String pyzKilitOzetEtkili(
      String donem, String yuzde, String yon, String varlik) {
    String _temp0 = intl.Intl.selectLogic(
      donem,
      {
        'hafta': 'Last week',
        'other': 'Last month',
      },
    );
    String _temp1 = intl.Intl.selectLogic(
      yon,
      {
        'artti': 'rose',
        'other': 'fell',
      },
    );
    return '$_temp0 your portfolio $_temp1 $yuzde, moved most by $varlik · Premium\'s AI explains why.';
  }

  @override
  String get pyzDonemSecici => 'Comment period';

  @override
  String pyzSecili(String donem) {
    return 'Selected ($donem)';
  }

  @override
  String pyzSeciliAciklama(String aralik) {
    return 'Explains, like an economist, what happened in your portfolio in the selected period ($aralik), comparing it with inflation, the dollar, gold and BIST 100.';
  }

  @override
  String get seviyeDestek => 'Support';

  @override
  String get seviyeDirenc => 'Resistance';

  @override
  String get seviyeIcinde => 'Current zone';

  @override
  String seviyeTemas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'turned $n times in the period',
      one: 'turned once in the period',
    );
    return '$_temp0';
  }

  @override
  String seviyeSatiri(String ad, String aralik, int n) {
    return '$ad: $aralik, turned $n times in the period';
  }

  @override
  String pyzVarlikAciklama(String aralik) {
    return 'Explains what happened to this asset in the selected period ($aralik): its place in your portfolio and how it compares with inflation, the dollar, gold and BIST 100.';
  }

  @override
  String get pyzGunIci =>
      'Intraday periods aren\'t commented on. Pick a week or longer in the selector above.';

  @override
  String get pyzYilBasiErken =>
      'No year-to-date comment in the first week of the year. Pick 1Y above to read about last year.';

  @override
  String pyzSeciliMeta(String saat) {
    return 'Written today at $saat · can be rewritten tomorrow for the new window';
  }

  @override
  String get pyzVarlikEskidi =>
      'Your quantity in this asset changed after the comment was written.';

  @override
  String get pwdZirveEtiket => 'Top portfolios';

  @override
  String get pwdZirveBaslik =>
      'See what the top portfolios hold, asset by asset.';

  @override
  String get prmZirveUcretsiz => 'Your own rank';

  @override
  String get prmZirvePremium => 'No. 1\'s holdings + overlap';

  @override
  String vkSeritSayi(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Missing info on $count holdings',
      one: 'Missing info on 1 holding',
    );
    return '$_temp0';
  }

  @override
  String get vkSeritAlt => 'Tap to complete them one by one';

  @override
  String get vkSeritKapat => 'Dismiss the missing info row';

  @override
  String get vkAlisFiyatiEksik => 'Purchase price missing';

  @override
  String vkFiyatGunOnce(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Price entered $count days ago',
      one: 'Price entered 1 day ago',
    );
    return '$_temp0';
  }

  @override
  String vkFiyatAyOnce(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Price entered $count months ago',
      one: 'Price entered 1 month ago',
    );
    return '$_temp0';
  }

  @override
  String get vkFiyatYildanEski => 'Price over a year old';

  @override
  String fundPriceDate(String tarih) {
    return 'Price $tarih';
  }

  @override
  String get fundPriceYesterday => 'Yesterday\'s price';

  @override
  String fundPriceOfDay(String gun) {
    return '$gun price';
  }

  @override
  String get fonFiyatYarinKesinlesir => 'Price settles tomorrow';

  @override
  String fonAlimOneri(String adet) {
    return 'At the new price: $adet units';
  }

  @override
  String fonAlimOneriSemantik(String adet) {
    return 'At the new price: $adet units. Tap to update.';
  }

  @override
  String get fonAlimYokSay => 'Dismiss';

  @override
  String vkFiyatBaslik(String name) {
    return 'Current price of $name';
  }

  @override
  String vkFiyatAciklama(String date) {
    return 'You enter this holding\'s price yourself; your total uses this number. Your last price is from $date.';
  }

  @override
  String get vkHepsiTamam => 'All set, your total is up to date.';

  @override
  String vkFiyatGelmiyor(int gun) {
    return 'No price for $gun days';
  }

  @override
  String vkFiyatGelmiyorBaslik(String name) {
    return 'No price for $name';
  }

  @override
  String get vkFiyatGelmiyorAciklama =>
      'The fund may have closed or merged into another fund. You can enter a price yourself or record a sale.';

  @override
  String get onerAlarmBaslik => 'Set a price alert';

  @override
  String get onerAlarmAlt =>
      'We\'ll let you know when an asset reaches your price';

  @override
  String get onerTakipBaslik => 'Watch before you buy';

  @override
  String get onerTakipAlt =>
      'Follow stocks and funds without adding them to your portfolio';

  @override
  String get onerOrtakBaslik => 'Add a partner, track together';

  @override
  String get onerOrtakAlt =>
      'See your partner\'s or family\'s portfolio next to yours';

  @override
  String get onerZirveBaslik => 'What\'s in the top portfolios?';

  @override
  String get onerZirveAlt =>
      'See how the best-performing portfolios are allocated';

  @override
  String get onerKapat => 'Hide this suggestion';

  @override
  String get sigBugun => 'Today';

  @override
  String get sigYarin => 'Tomorrow';

  @override
  String sigTcmb(String gun) {
    return '$gun: CBRT rate decision';
  }

  @override
  String sigFomc(String gun) {
    return '$gun: Fed rate decision';
  }

  @override
  String sigTemettu(String gun, String kod) {
    return '$gun: $kod dividend day';
  }

  @override
  String get sigTcmbAlt =>
      'Central Bank of Türkiye, decision at 14:00 Türkiye time';

  @override
  String get sigFomcAlt =>
      'US Federal Reserve, decision in the evening Türkiye time';

  @override
  String get sigTemettuAlt =>
      'Paid on this day last year; this year\'s date may differ';

  @override
  String get sigSayfaBaslik => 'Upcoming days';

  @override
  String sigSayfaNot(int gun) {
    return 'Next $gun days. Rate decision days come from official calendars, dividend days from last year\'s ex-dates. No outcome is predicted.';
  }

  @override
  String get sigKapat => 'Hide this day';

  @override
  String get sigBos => 'Nothing left to show in the next two weeks.';

  @override
  String get ziBaslikUpper => 'What\'s inside the funds';

  @override
  String ziOzetHisse(String gorunen, String gercek) {
    return 'Stocks are $gorunen in the list, $gercek with what the funds hold.';
  }

  @override
  String get ziDogrudan => 'Bought directly';

  @override
  String get ziBilinmeyen => 'Funds with unknown contents';

  @override
  String get ziBilinmeyenAlt =>
      'These funds don\'t publish their contents or are under 1%';

  @override
  String ziKaynak(String tarih) {
    return 'Fund contents from TEFAS daily reports, $tarih. Shows what kind of assets the funds hold, not which individual stocks.';
  }

  @override
  String get ziKilitBaslik => 'Inside the funds';

  @override
  String get ziKilitGovde =>
      'Where a top portfolio\'s money really sits once its funds and pension funds are opened up: stocks, bonds, gold, currency, crypto… From TEFAS daily breakdowns.';

  @override
  String get ziKilitSatir => 'Inside the funds is Premium';

  @override
  String ziSatirEtiket(String ad, String pay, String kaynaklar) {
    return '$ad $pay. $kaynaklar';
  }

  @override
  String get ziAciklama =>
      'Whatever the funds and pension funds invest in is added to that share. Under each line: where the share comes from.';

  @override
  String get ziGrupBistHisse => 'Turkish stocks';

  @override
  String get ziGrupYabanciHisse => 'Foreign stocks';

  @override
  String get ziGrupTahvil => 'Bonds and bills (TRY)';

  @override
  String get ziGrupDovizTahvil => 'Foreign-currency bonds';

  @override
  String get ziGrupNakit => 'Deposits and cash';

  @override
  String get ziGrupAltin => 'Gold and silver';

  @override
  String get ziGrupFon => 'Other funds';

  @override
  String get ziGrupGayrimenkul => 'Real estate';

  @override
  String get ziGrupDiger => 'Other';

  @override
  String get ziGrupDoviz => 'Currency';

  @override
  String get ziGrupKripto => 'Crypto';

  @override
  String get ziGrupEmtia => 'Commodities';

  @override
  String get biKapaliBaslik => 'Notifications are off';

  @override
  String get biKapaliAlt => 'We can\'t tell you when an alert or signal fires.';

  @override
  String get biAyarlariAc => 'Open Settings';

  @override
  String get biAyarlariAcSemantics =>
      'Turn on Sandık notifications in phone settings';

  @override
  String get pwnBaslik => 'Why not Premium for now?';

  @override
  String get pwnAlt => 'One tap is enough; it changes nothing.';

  @override
  String get pwnFiyat => 'The price felt high';

  @override
  String get pwnGerekYok => 'I don\'t need it for now';

  @override
  String get pwnSonra => 'I\'ll look later';

  @override
  String get hsnSoru => 'If you like, tell us why you\'re leaving';

  @override
  String get hsnKullanmiyorum => 'I don\'t use it anymore';

  @override
  String get hsnEksikOzellik => 'A feature I need is missing';

  @override
  String get hsnFiyatSorunu => 'Prices are wrong or late';

  @override
  String get hsnBaskaUygulama => 'I switched to another app';

  @override
  String get tegKapat => 'Exit full screen';

  @override
  String get tegAracImlec => 'Cursor';

  @override
  String get tegAracTrend => 'Trend line';

  @override
  String get tegAracIsin => 'Ray';

  @override
  String get tegAracYatay => 'Horizontal line';

  @override
  String get tegAracYatayIsin => 'Horizontal ray';

  @override
  String get tegAracKutu => 'Rectangle';

  @override
  String get tegMiknatis =>
      'Magnet: snap the drawing to the candle\'s open, high, low or close';

  @override
  String get tegMiknatisAcik => 'Magnet on';

  @override
  String get tegMiknatisKapali => 'Magnet off';

  @override
  String get tegGeriAl => 'Undo';

  @override
  String get tegHepsiniSil => 'Delete all drawings on this chart';

  @override
  String get tegCizimiSil => 'Delete drawing';

  @override
  String get tegIpucuTek => 'Tap the chart';

  @override
  String get tegIpucuIki => 'Tap two points or drag';

  @override
  String get tegIpucuIkinci => 'Tap the second point';

  @override
  String get tegCizildi => 'Drawn. Select it to move or delete';

  @override
  String get tegSilindi => 'Drawing deleted';

  @override
  String get tegHepsiSilindi => 'Drawings deleted. Undo to bring them back';

  @override
  String get tegGeriYok => 'Nothing to undo';

  @override
  String get tegSilinecekYok => 'No drawings to delete';

  @override
  String get tegGorunumSifir => 'View reset';

  @override
  String get tegYuklenemedi => 'Couldn\'t load candles. Tap to try again.';

  @override
  String get tegMumaGec => 'Switch to candles';

  @override
  String get tegCizgiyeGec => 'Switch to line';

  @override
  String tegGrafikSemantik(String ad, String aralik, String fiyat, int sayi) {
    return '$ad, $aralik chart. Last $fiyat. $sayi drawings.';
  }

  @override
  String get periodNotEnoughData => 'Not enough data for this period';

  @override
  String periodCoverage(String sure) {
    return 'last $sure (all available data)';
  }

  @override
  String durationDaysN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String durationMonthsN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get softUpdateTitle => 'A new version is ready';

  @override
  String get softUpdateBody =>
      'Update from the store for the latest fixes and features.';

  @override
  String get softUpdateDismiss => 'Dismiss for now';

  @override
  String get alertCostBreakEven => 'My cost';

  @override
  String alertCostPct(String pct) {
    return 'Cost $pct';
  }

  @override
  String get alertCostBreakEvenSemantics => 'Set target to your cost';

  @override
  String alertCostPctSemantics(String sign, int pct) {
    return 'Target your cost $sign $pct percent';
  }

  @override
  String alertYil52Zirve(String fiyat) {
    return '52-week high $fiyat';
  }

  @override
  String alertYil52Dip(String fiyat) {
    return '52-week low $fiyat';
  }

  @override
  String alertYil52ZirveSemantics(String fiyat) {
    return 'Set target to the 52-week high: $fiyat';
  }

  @override
  String alertYil52DipSemantics(String fiyat) {
    return 'Set target to the 52-week low: $fiyat';
  }

  @override
  String get alarmModFiyat => 'Price';

  @override
  String get alarmModYuzde => 'Daily %';

  @override
  String get alarmYuzdeEsikBaslik => 'How big a move today?';

  @override
  String alarmYuzdeEsikSemantik(int n) {
    return 'Daily $n percent threshold';
  }

  @override
  String get alarmYuzdeYonBaslik => 'Which direction?';

  @override
  String get alarmYonDusus => 'If it falls';

  @override
  String get alarmYonYukselis => 'If it rises';

  @override
  String get alarmYonIkisi => 'Either way';

  @override
  String alarmYuzdeOzetDusus(String name, int pct) {
    return 'We\'ll let you know if $name falls $pct% today.';
  }

  @override
  String alarmYuzdeOzetYukselis(String name, int pct) {
    return 'We\'ll let you know if $name rises $pct% today.';
  }

  @override
  String alarmYuzdeOzetIkisi(String name, int pct) {
    return 'We\'ll let you know if $name moves $pct% either way today.';
  }

  @override
  String get alarmYuzdeGundeBir =>
      'Fires at most once a day and re-arms itself the next day.';

  @override
  String yuzdeAlarmEtiketDusus(String pct) {
    return 'Daily $pct% drop';
  }

  @override
  String yuzdeAlarmEtiketYukselis(String pct) {
    return 'Daily $pct% rise';
  }

  @override
  String yuzdeAlarmEtiketIkisi(String pct) {
    return 'Daily $pct% move';
  }

  @override
  String yuzdeAlarmKuruldu(String name, String etiket) {
    return 'Alert set for $name: $etiket';
  }

  @override
  String yuzdeAlarmSilSoru(String etiket) {
    return 'Delete the $etiket alert? It will stop re-arming every day.';
  }

  @override
  String yuzdeCipBugunCaldi(String etiket) {
    return '$etiket · went off today';
  }

  @override
  String yuzdeAlarmHerGun(String etiket) {
    return '$etiket · every day';
  }

  @override
  String yuzdeAlarmBugunCaldi(String pct) {
    return 'Fired today · $pct · re-arms tomorrow';
  }

  @override
  String get notifTypeAlarm => 'Alert';

  @override
  String get ortakPortfoySatirAlt => 'Combine portfolios with someone close';

  @override
  String get ortakPortfoyKartBaslik => 'Shared portfolio';

  @override
  String get notifOpenAction => 'Open';

  @override
  String get notifExpandHint => 'Show full text';

  @override
  String get notifCollapseHint => 'Collapse';

  @override
  String alarmTileBody(String price, String target) {
    return '$price · target $target';
  }

  @override
  String get alarmTileOneShot =>
      'This was a one-time alarm and is now off. Open the asset to set it again.';

  @override
  String get alarmModGosterge => 'Indicator';

  @override
  String get alarmDuzenlemekIcinPremium => 'Premium to edit';

  @override
  String get alarmPremiumGerekli => 'Requires Premium';

  @override
  String get gostergeBbUst => 'Bollinger upper';

  @override
  String get gostergeBbAlt => 'Bollinger lower';

  @override
  String get gostergeBaslik => 'Which indicator?';

  @override
  String get gostergeYonYukari => 'Crosses up';

  @override
  String get gostergeYonAsagi => 'Crosses down';

  @override
  String gostergeOzetYukari(String name, String gosterge) {
    return 'We\'ll notify you when $name crosses above $gosterge.';
  }

  @override
  String gostergeOzetAsagi(String name, String gosterge) {
    return 'We\'ll notify you when $name crosses below $gosterge.';
  }

  @override
  String gostergeOzetIkisi(String name, String gosterge) {
    return 'We\'ll notify you when $name crosses $gosterge in either direction.';
  }

  @override
  String get gostergeNot =>
      'Calculated from daily closes, with the live price for today (Bollinger 20 days, 2σ). One-time: it turns off after it fires.';

  @override
  String gostergeAlarmEtiketYukari(String gosterge) {
    return '$gosterge · crosses up';
  }

  @override
  String gostergeAlarmEtiketAsagi(String gosterge) {
    return '$gosterge · crosses down';
  }

  @override
  String gostergeAlarmEtiketIkisi(String gosterge) {
    return '$gosterge · crosses';
  }

  @override
  String gostergeAlarmKuruldu(String name, String etiket) {
    return 'Alert set for $name: $etiket';
  }

  @override
  String get cizimAlarmEtiketUst => 'Line alert · when above';

  @override
  String get cizimAlarmEtiketAlt => 'Line alert · when below';

  @override
  String get cizimAlarmEtiketIkisi => 'Line alert · when crossed';

  @override
  String get tegAlarmKur => 'Set an alert on this line';

  @override
  String get tegAlarmKurPremium => 'Set a line alert (Premium)';

  @override
  String get tegAlarmKaldir => 'Remove line alert';

  @override
  String get tegAlarmKaldirildi => 'Line alert removed';

  @override
  String get tegAlarmKurulduUst =>
      'Alert set: we\'ll notify you when the price rises above the line';

  @override
  String get tegAlarmKurulduAlt =>
      'Alert set: we\'ll notify you when the price falls below the line';

  @override
  String get tegAlarmKurulduIkisi =>
      'Alert set: we\'ll notify you when the price crosses the line';

  @override
  String get tegAlarmBitti =>
      'This line ends in the past. Draw a line or ray that reaches past today';

  @override
  String get tegAlarmYonsuz => 'This ray doesn\'t extend forward; no alert set';

  @override
  String get tegAlarmGecersiz => 'The line goes below zero; no alert set';

  @override
  String get tegAlarmSilindi =>
      'Drawing deleted; its line alert was removed too';

  @override
  String get tegAlarmGeriGeldi => 'The line\'s alert is back too';

  @override
  String get tegAlarmEskiYerde =>
      'Line moved; its alert still waits at the old level. Premium to move it';

  @override
  String get tegCizgiGeriAlEtiket => 'Undo removing line alert';

  @override
  String nActiveAlarmsAll(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n active alerts',
      one: '1 active alert',
    );
    return '$_temp0';
  }

  @override
  String seviyeAlarmOzetCipi(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n indicator/line alerts',
      one: '1 indicator/line alert',
    );
    return '$_temp0';
  }

  @override
  String seviyeAlarmOzetCipiEtiket(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n indicator and line alerts',
      one: '1 indicator or line alert',
    );
    return '$_temp0. View in My alerts';
  }

  @override
  String cizimAlarmSeviyesi(String fiyat) {
    return 'Line now at $fiyat';
  }

  @override
  String cizimAlarmSeviyesiBitisli(String fiyat, String tarih) {
    return 'Line now at $fiyat · until $tarih';
  }

  @override
  String get bolumAcik => 'expanded';

  @override
  String get bolumKapali => 'collapsed';

  @override
  String alarmCalanlar(int n) {
    return 'Fired ($n)';
  }

  @override
  String get alarmCalanlariTemizle => 'Clear fired';

  @override
  String alarmCalanlariTemizleSoru(int n) {
    return 'Delete $n fired alarms? Your waiting alarms stay.';
  }

  @override
  String get cizgiAdiEtiket => 'Line name (optional)';

  @override
  String get cizgiAdiIpucu => 'e.g. Support 245, Breakout';

  @override
  String get cizgiAdiAciklama =>
      'Shown with this name in the notification and My alarms.';

  @override
  String get cizgiAlarmiBaslik => 'Line alert';

  @override
  String get cizgiAlarmiAdlandir => 'Rename';

  @override
  String get cizgiAlarmiAdlandirBaslik => 'Line alert name';

  @override
  String get cizgiyiGrafikteAc => 'Open in chart';

  @override
  String tegAdliAlarmKurulduUst(String ad) {
    return '“$ad” alert set: we\'ll notify you when the price rises above the line';
  }

  @override
  String tegAdliAlarmKurulduAlt(String ad) {
    return '“$ad” alert set: we\'ll notify you when the price falls below the line';
  }

  @override
  String tegAdliAlarmKurulduIkisi(String ad) {
    return '“$ad” alert set: we\'ll notify you when the price crosses the line';
  }

  @override
  String tekDokunusYuzdeOneri(String name) {
    return '$name added. Notify you if it moves 2% today?';
  }

  @override
  String get tekDokunusYuzdeKur => 'Set';

  @override
  String tekDokunusYuzdeKuruldu(String name, String etiket) {
    return '$name: $etiket alarm set. You can change it in My alarms.';
  }

  @override
  String get alarmlarGuncellenemedi =>
      'Couldn\'t refresh; showing the last known state. Pull down to retry.';

  @override
  String get alarmHerGeciste => 'on every cross';

  @override
  String get alarmTekrarAnahtar => 'Notify on every cross';

  @override
  String get alarmTekrarAciklama => 'At most 3 times a day.';

  @override
  String alarmFiyatOzetYukselis(String name, String price) {
    return 'We\'ll notify you if $name rises to $price.';
  }

  @override
  String alarmFiyatOzetDusus(String name, String price) {
    return 'We\'ll notify you if $name falls to $price.';
  }

  @override
  String alarmMaliyetin(String price) {
    return 'Your cost $price';
  }

  @override
  String alarmSonCaldi(String zaman) {
    return 'Last fired: $zaman';
  }

  @override
  String get alarmTileTekrar =>
      'Every-cross alert: it stays on and notifies you again if the price comes back and crosses again.';

  @override
  String get todayShareTooltip => 'Share today';

  @override
  String get todayShareLabel => 'My portfolio today';

  @override
  String todayShareText(String pct, String tarih) {
    return 'My portfolio today $pct · $tarih';
  }

  @override
  String get notInvestmentAdvice => 'Not investment advice.';

  @override
  String get tekrarAlBaslik => 'Buy again';

  @override
  String tekrarAlSemantik(String ad, String miktar) {
    return 'Buy $ad again, last purchase $miktar';
  }

  @override
  String get baskaYoldanEkle => 'Other ways to add';

  @override
  String get yazarakEkleAlt => 'Type or say \"10 grams of gold 4500 lira\"';

  @override
  String get ekstredenAktarAlt => 'Broker statement: PDF, Excel or CSV';

  @override
  String get ekranGoruntusuAlt => 'Portfolio screen of your broker\'s app';

  @override
  String varlikEklendiBirDaha(String ad) {
    return '$ad added';
  }

  @override
  String get birTaneDahaEkle => 'Add another';

  @override
  String get altinTumTurler => 'All';

  @override
  String get altinTumTurlerSemantik => 'All gold types';

  @override
  String get varlikEklendiGenel => 'Added';

  @override
  String get veriBekleniyor => 'Waiting for data';

  @override
  String intradayMissingShort(String names) {
    return '$names: shown at last known price';
  }

  @override
  String get alarmSilindi => 'Alarm deleted';

  @override
  String get alarmiDuzenle => 'Edit alarm';

  @override
  String get alarmiSil => 'Delete alarm';

  @override
  String alarmKaldi(String pct) {
    return '$pct to go';
  }

  @override
  String alarmKaldiSemantik(String pct) {
    return '$pct to target';
  }

  @override
  String alarmKosulUst(String fiyat) {
    return 'Rises above · $fiyat';
  }

  @override
  String alarmKosulAlt(String fiyat) {
    return 'Falls below · $fiyat';
  }

  @override
  String alarmCaldiCikti(String fiyat, String ek) {
    return 'rose to $fiyat';
  }

  @override
  String alarmCaldiIndi(String fiyat, String ek) {
    return 'fell to $fiyat';
  }

  @override
  String seviyeAlarmCaldiYukari(String gosterge) {
    return 'crossed above $gosterge';
  }

  @override
  String seviyeAlarmCaldiAsagi(String gosterge) {
    return 'crossed below $gosterge';
  }

  @override
  String seviyeAlarmCaldiIkisi(String gosterge) {
    return 'crossed $gosterge';
  }

  @override
  String get cizimAlarmCaldiUst => 'rose above the line';

  @override
  String get cizimAlarmCaldiAlt => 'fell below the line';

  @override
  String get cizimAlarmCaldiIkisi => 'crossed the line';

  @override
  String alarmSinyalSatiri(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Signal notifications · $n assets',
      one: 'Signal notifications · 1 asset',
    );
    return '$_temp0';
  }

  @override
  String alarmGrupSimdi(String fiyat) {
    return 'Now $fiyat';
  }

  @override
  String get alarmOneriBaslik => 'Quick start';

  @override
  String get alarmOneriAciklama => 'We\'ll tell you if it moves 2% in a day';

  @override
  String get kilometreTaslariUpper => 'Your milestones';

  @override
  String get kilometreTaslariTumuEtiket => 'Show all milestones';

  @override
  String get kilometreTasiSiradaki => 'Next';

  @override
  String kilometreTasiSiradakiEtiket(String baslik) {
    return 'Next milestone: $baslik';
  }

  @override
  String kilometreTasiKalan(String tutar) {
    return '$tutar to go';
  }

  @override
  String get kilometreTasiPaylasAlt => 'Tracking my savings with sandık';

  @override
  String get kilometreTasiPaylasNot =>
      'No portfolio amount on the card; just the milestone.';

  @override
  String get kilometreTasiPaylasBaslik => 'Share your milestone';

  @override
  String kilometreTasiPaylasMetni(String baslik, String link) {
    return '$baslik. Tracking my savings with sandık: $link';
  }

  @override
  String kilometreTasiSiradakiIlerlemeEtiket(
      String baslik, int yuzde, String kalan) {
    return 'Next milestone: $baslik, $yuzde percent, $kalan to go';
  }

  @override
  String kilometreTasiSiradakiYuzdeEtiket(String baslik, int yuzde) {
    return 'Next milestone: $baslik, $yuzde percent';
  }

  @override
  String get kilometreTaslariBaslik => 'Your milestones';

  @override
  String get kilometreTaslariNot =>
      'A milestone you pass stays yours, even if the market drops.';

  @override
  String kilometreKarZirvesiBaslik(String tutar) {
    return 'Your total gain is at its highest: $tutar';
  }

  @override
  String get kilometreKarZirvesiGovde =>
      'Gain is your portfolio value minus the net amount you put in.';

  @override
  String get kilometreKarZirvesiPaylas => 'My total gain is at its highest';

  @override
  String get bosCanAciklama =>
      'Set a price alert and we will tell you here and in a notification when it hits.';

  @override
  String goalPreview(String deger, String yuzde, String kalan) {
    return 'Now $deger · $yuzde there · $kalan to go';
  }

  @override
  String goalPreviewHidden(String yuzde) {
    return '$yuzde there';
  }

  @override
  String goalPreviewDone(String deger) {
    return 'Now $deger · you have already passed this goal';
  }

  @override
  String get goalPreviewDoneHidden => 'You have already passed this goal';

  @override
  String get pricePreviewToday =>
      'Today\'s market price. This price will be saved';

  @override
  String fiyatBirimiyle(String fiyat, String birim) {
    return '$fiyat per $birim';
  }

  @override
  String get notInListAddBySymbol => 'Not in the list? Add by symbol';

  @override
  String get tlCurrencyLocked => 'Funds and BIST stocks are recorded in TRY';

  @override
  String get unitFundShare => 'units';

  @override
  String get fonGunlukTekFiyatNotu =>
      'Fund prices are published once a day; there is no intraday movement.';

  @override
  String get allChangeFromPrice =>
      'You did not add or withdraw money in this period; the whole change came from prices.';

  @override
  String alarmCaldiBandiUst(String fiyat) {
    return 'Your alert went off: above $fiyat';
  }

  @override
  String alarmCaldiBandiAlt(String fiyat) {
    return 'Your alert went off: below $fiyat';
  }

  @override
  String alarmSayaci(int sayi, int limit) {
    return 'Active alerts: $sayi/$limit';
  }

  @override
  String get alarmSayaciSinirsiz => 'Unlimited ›';

  @override
  String get todayPeriodNoData => 'No data for this period';

  @override
  String todayPeriodSemantics(String name, int i, int n) {
    return 'Period: $name, $i of $n';
  }

  @override
  String get todayOpenInPerformance => 'Open in Performance';

  @override
  String get todayGoalHideSuggestion => 'Hide goal suggestion';

  @override
  String get goalProfileRowTitle => 'Portfolio goal';

  @override
  String get goalProfileRowSubtitle =>
      'Pick an amount, see what\'s left on Home';

  @override
  String get goalDateTitle => 'When by?';

  @override
  String get goalDateNone => 'No date';

  @override
  String get goalDateOneYear => '1 year';

  @override
  String get goalDateYearEnd => 'Year end';

  @override
  String get goalDatePick => 'Pick a date';

  @override
  String get goalDateLocked => 'Set a date for your goal with Premium';

  @override
  String get goalDateLockedLabel => 'Locked';

  @override
  String get goalDateLockedSaved =>
      'Your target date is saved · visible with Premium';

  @override
  String goalDateLockedRemaining(String kalan) {
    return 'See how much a month you need for the remaining $kalan';
  }

  @override
  String get goalDateLockedHidden => 'See how much a month your goal needs';

  @override
  String get goalRemovedSnack => 'Goal removed';

  @override
  String goalDateMonthly(String tutar) {
    return 'Add about $tutar a month to make it (excluding returns)';
  }

  @override
  String goalDateBy(String tarih, String ek) {
    return 'By $tarih';
  }

  @override
  String goalDatePassed(String tarih, String pct, String ek) {
    return '$tarih has passed · you reached $pct · pick a new date';
  }

  @override
  String goalDatePassedShort(String tarih) {
    return '$tarih has passed · pick a new date';
  }

  @override
  String goalPaceOnTrack(String tutar) {
    return 'You added $tutar a month over the last 3 months · on track';
  }

  @override
  String goalPaceBehind(String tutar, String eksik) {
    return 'You added $tutar a month over the last 3 months · $eksik more a month needed';
  }

  @override
  String goalPaceNone(String eksik) {
    return 'No net additions in the last 3 months · $eksik a month needed';
  }

  @override
  String get goalPaceOnTrackShort => 'on track';

  @override
  String goalPaceBehindShort(String eksik) {
    return '$eksik more a month needed';
  }

  @override
  String goalPaceNoneShort(String eksik) {
    return '$eksik a month needed';
  }

  @override
  String get goalPaceOnTrackAlone => 'On track';

  @override
  String goalPaceBehindAlone(String eksik) {
    return '$eksik more a month needed';
  }

  @override
  String goalPaceNoneAlone(String eksik) {
    return '$eksik a month needed';
  }

  @override
  String get kiyasPaylasTooltip => 'Share comparison';

  @override
  String kiyasPaylasKartBaslik(String donem) {
    return '$donem comparison';
  }

  @override
  String get kiyasPaylasAlt => 'Compared with sandık';

  @override
  String get kiyasPaylasNot =>
      'No amounts on the card; only period percentages.';

  @override
  String kiyasPaylasMetni(String donem, String ozet, String link) {
    return '$donem comparison: $ozet. Compared with sandık: $link';
  }

  @override
  String get takipPaylasTooltip => 'Share watchlist';

  @override
  String get takipPaylasKartBaslik => 'My watchlist';

  @override
  String get takipPaylasAlt => 'Tracking with sandık';

  @override
  String get takipPaylasNot =>
      'No amounts or quantities on the card; only change since added.';

  @override
  String takipPaylasMetni(String ozet, String link) {
    return 'My watchlist since I added each: $ozet. Tracking with sandık: $link Not investment advice.';
  }

  @override
  String get yardimVeDestek => 'Help and support';

  @override
  String kilometreTasiSiradakiSatir(String baslik) {
    return 'Next: $baslik';
  }

  @override
  String get kilometreTasiHepsiGecildi =>
      'You\'ve passed every portfolio threshold';

  @override
  String kilometreTasiSayac(int gecilen, int toplam) {
    return '$gecilen / $toplam';
  }

  @override
  String kilometreTasiSayacEtiket(int gecilen, int toplam) {
    return '$gecilen of $toplam portfolio thresholds passed';
  }

  @override
  String get premiumDurum => 'Premium';

  @override
  String premiumDurumDetay(String plan, String detay) {
    return '$plan, $detay';
  }

  @override
  String premiumDurumYenilenir(String tarih) {
    return 'renews on $tarih';
  }

  @override
  String premiumDurumDenemeIlkOdeme(String tarih) {
    return 'trial, first payment $tarih';
  }

  @override
  String premiumDurumBiter(String tarih) {
    return 'ends on $tarih';
  }

  @override
  String premiumDurumHediyeKalan(String tarih, int gun) {
    return 'ends on $tarih, $gun days left';
  }

  @override
  String get premiumDurumGec => 'Go Premium';

  @override
  String premiumDurumAyrintiEtiket(String durum) {
    return '$durum. Tap to manage your subscription';
  }

  @override
  String premiumDurumGecSayac(String durum, String sayac) {
    return '$durum · $sayac';
  }

  @override
  String premiumSayacVarlik(int sayi, int sinir) {
    return '$sayi/$sinir assets';
  }

  @override
  String premiumSayacTakip(int sayi, int sinir) {
    return '$sayi/$sinir watchlist';
  }

  @override
  String premiumSayacAlarm(int sayi, int sinir) {
    return '$sayi/$sinir alerts';
  }

  @override
  String get premiumDurumYeniden => 'Restart Premium';

  @override
  String get prmPlanYillik => 'Yearly plan';

  @override
  String get prmPlanAylik => 'Monthly plan';

  @override
  String get prmPlanHediye => 'Gift';

  @override
  String get hesapEkleSatiri => 'Add account';

  @override
  String get hesapEkleSatiriAlt =>
      'Add a second account on this phone; your current one stays signed in';

  @override
  String get aralikBaslik => 'Range';

  @override
  String get aralikGun => 'Day';

  @override
  String get aralikDonem => 'Selected period';

  @override
  String get ya52Hafta => '52 weeks';

  @override
  String get yaBaslikYil => '52-week range';

  @override
  String yaBaslikAy(int ay) {
    String _temp0 = intl.Intl.pluralLogic(
      ay,
      locale: localeName,
      other: 'Last $ay months',
      one: 'Last month',
    );
    return '$_temp0';
  }

  @override
  String get yaDonemYil => '52-week';

  @override
  String yaDonemAy(int ay) {
    String _temp0 = intl.Intl.pluralLogic(
      ay,
      locale: localeName,
      other: '$ay-month',
      one: '1-month',
    );
    return '$_temp0';
  }

  @override
  String yaYuksekAlti(String donem, String pct) {
    return '$pct below the $donem high';
  }

  @override
  String yaDusukUstu(String donem, String pct) {
    return '$pct above the $donem low';
  }

  @override
  String yaYuksekte(String donem) {
    return 'At the $donem high';
  }

  @override
  String yaDusukte(String donem) {
    return 'At the $donem low';
  }

  @override
  String yaSemantik(
      String baslik, String dusuk, String yuksek, String bugun, String cumle) {
    return '$baslik: low $dusuk, high $yuksek, today $bugun. $cumle';
  }

  @override
  String get noChangeBridgeToday =>
      'You did not add or withdraw money today, and prices did not change.';

  @override
  String get noChangeBridgePeriod =>
      'You did not add or withdraw money in this period, and prices did not change.';

  @override
  String get disclaimerShort =>
      'Not investment advice. Past returns do not predict future results.';

  @override
  String get disclaimerDetails => 'Details';

  @override
  String get disclaimerDetailsHint => 'Opens the full legal notice';

  @override
  String get disclaimerSheetTitle => 'Legal notice';

  @override
  String get digerIslemler => 'More actions';

  @override
  String get bedelliBaslik => 'Rights issue';

  @override
  String get bedelliSatirAlt =>
      'Add the new shares if you used your subscription rights';

  @override
  String bedelliAciklama(String birim) {
    return 'New shares are added as a purchase at $birim each';
  }

  @override
  String get bedelliOran => 'Rights ratio';

  @override
  String get bedelliOranIpucu => 'e.g. 100';

  @override
  String get bedelliTarih => 'Date you used the rights';

  @override
  String bedelliOnizleme(
      String elde, String yeni, String birim, String toplam) {
    return '$yeni new shares on your $elde, $birim each, $toplam in total';
  }

  @override
  String bedelliYeniOrtalama(String tutar) {
    return 'Your new average cost will be $tutar.';
  }

  @override
  String bedelliYuvarlama(String hak, String yeni) {
    return '$yeni of your $hak rights become shares; the fraction is rounded down';
  }

  @override
  String get bedelliLotYok => 'You held no shares on this date';

  @override
  String get bedelliKaydet => 'Add shares';

  @override
  String bedelliKaydedildi(String yeni) {
    return '$yeni new shares added';
  }

  @override
  String get kapanisBaslik => 'Position closed';

  @override
  String kapanisTuttun(String ad, String adBelirtme, String sure) {
    return 'You held $ad for $sure';
  }

  @override
  String kapanisSureAy(int ay) {
    String _temp0 = intl.Intl.pluralLogic(
      ay,
      locale: localeName,
      other: '$ay months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String kapanisSureGun(int gun) {
    String _temp0 = intl.Intl.pluralLogic(
      gun,
      locale: localeName,
      other: '$gun days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get kapanisSureBirGundenKisa => 'less than a day';

  @override
  String get kapanisGerceklesenKar => 'Realised gain';

  @override
  String get kapanisGerceklesenZarar => 'Realised loss';

  @override
  String kapanisYillik(String pct) {
    return 'Average per year $pct';
  }

  @override
  String get kapanisZarar => 'This position closed at a loss.';

  @override
  String get kapanisMaliyetBilinmiyor =>
      'The cost is unknown, so gain and loss were not calculated.';

  @override
  String get kapanisYillikRapor => 'See in yearly report';

  @override
  String get kapanisYillikRaporKilitli =>
      'This sale\'s yearly report is in Premium';

  @override
  String sattiklarinSatir(int count) {
    return 'Closed positions ($count)';
  }

  @override
  String get sattiklarinBaslik => 'Closed positions';

  @override
  String get sattiklarinAltMetin => 'Positions you sold in full, latest first';

  @override
  String sattiklarinKilitli(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You closed $count positions · your realized gain is in Premium',
      one: 'You closed 1 position · your realized gain is in Premium',
    );
    return '$_temp0';
  }

  @override
  String sattiklarinToplam(String tutar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count positions',
      one: '1 position',
    );
    return 'Realized total $tutar · $_temp0';
  }

  @override
  String sattiklarinToplamA11y(String tutar, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Total realized gain or loss on $count closed positions with known cost: $tutar.',
      one:
          'Realized gain or loss on 1 closed position with known cost: $tutar.',
    );
    return '$_temp0';
  }

  @override
  String sattiklarinToplamGizliA11y(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Total realized gain or loss on $count closed positions with known cost is not read out because your balance is hidden.',
      one:
          'Realized gain or loss on 1 closed position with known cost is not read out because your balance is hidden.',
    );
    return '$_temp0';
  }

  @override
  String sattiklarinDipnot(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count positions have an unknown cost and are not in the total',
      one: '1 position has an unknown cost and is not in the total',
    );
    return '$_temp0';
  }

  @override
  String sattiklarinTuttun(String sure) {
    return 'Held for $sure';
  }

  @override
  String get sattiklarinMaliyetYok => 'Cost unknown';

  @override
  String get kapanisTamam => 'OK';

  @override
  String get kapanisPaylasEtiketi => 'Realised return';

  @override
  String kapanisPaylasMetni(String ad, String pct) {
    return 'Closed my $ad position at $pct';
  }

  @override
  String get aramaOneriBaslik => 'Did you mean?';

  @override
  String aramaOneriSemantik(String kod, String ad) {
    return 'Suggestion: $kod, $ad';
  }

  @override
  String get zirveGuvenKuresel =>
      'Rankings and allocations are anonymous; identity, quantity and TRY figures are never shared.';

  @override
  String get zirveGuvenOrtaklar => 'Nobody\'s asset list is visible.';

  @override
  String get zirveNasilOlculur => 'How is it measured?';

  @override
  String get bestToughestDayTitle => 'Best and toughest day of the period';

  @override
  String get bestDayTitle => 'Best day of the period';

  @override
  String get leastDownDayTitle => 'Smallest drop of the period';

  @override
  String get extremeDaysTitle => 'Standout days of the period';

  @override
  String get bestDayLockedHint => 'How much is in Premium';

  @override
  String get bestDayMoverLocked =>
      'How much, and the asset that moved you most that day, is in Premium';

  @override
  String bestDayRow(String tarih) {
    return 'Best day · $tarih';
  }

  @override
  String leastDownDayRow(String tarih) {
    return 'Smallest drop · $tarih';
  }

  @override
  String toughestDayRow(String tarih) {
    return 'Toughest day · $tarih';
  }

  @override
  String leastUpDayRow(String tarih) {
    return 'Smallest gain · $tarih';
  }

  @override
  String get bestDayFootnote =>
      'Market moves only; money you added or withdrew is excluded.';

  @override
  String toughestDaySince(String pct) {
    return 'Since that day $pct';
  }

  @override
  String toughestDaySinceA11y(String satir, String pct, String degisim) {
    return '$satir, $pct. Change since that day $degisim.';
  }

  @override
  String bestDayMover(String ad, String tutar) {
    return 'Biggest lift that day: $ad $tutar';
  }

  @override
  String toughestDayMover(String ad, String tutar) {
    return 'Biggest drag that day: $ad $tutar';
  }

  @override
  String dayRowA11y(String satir, String pct) {
    return '$satir, $pct.';
  }

  @override
  String get tarihCipiBugun => 'Today';

  @override
  String get tarihCipiDun => 'Yesterday';

  @override
  String get tarihCipiBaskaTarih => 'Other date';

  @override
  String tarihCipiSonIsGunuSemantik(String gun) {
    return '$gun, last trading day';
  }

  @override
  String tarihCipiSeciliTarihSemantik(String tarih) {
    return 'Transaction date $tarih, change';
  }

  @override
  String get klavyeSonraki => 'Next';

  @override
  String get klavyeBitti => 'Done';

  @override
  String get aylikGetiriBaslik => 'Monthly returns';

  @override
  String get aylikGetiriKilitli =>
      'See which months you gained and which you lost with Premium';

  @override
  String aylikGetiriKilitliKisisel(int ay) {
    String _temp0 = intl.Intl.pluralLogic(
      ay,
      locale: localeName,
      other:
          'You have $ay months of history. See which months you closed in the green with Premium.',
      one:
          'You have 1 month of history. See which months you closed in the green with Premium.',
    );
    return '$_temp0';
  }

  @override
  String get aylikGetiriYil => 'Year';

  @override
  String get aylikGetiriBuAy => 'this month';

  @override
  String aylikGetiriKazanc(String deger) {
    return '$deger% gain';
  }

  @override
  String aylikGetiriKayip(String deger) {
    return '$deger% loss';
  }

  @override
  String get aylikGetiriVeriYok => 'no data';

  @override
  String aylikGetiriHucre(String ay, String deger) {
    return '$ay: $deger';
  }

  @override
  String get aylikGetiriDipnot =>
      'Each month is measured the same way as the return in Summary: adding or withdrawing money during the month doesn\'t change the percentage. The year compounds the months.';

  @override
  String aylikGetiriIlerleme(int asgari, int olculen, String hazir) {
    String _temp0 = intl.Intl.pluralLogic(
      olculen,
      locale: localeName,
      other: '$olculen months',
      one: '1 month',
    );
    return 'The table opens here once $asgari months are measured. $_temp0 measured so far, ready in $hazir.';
  }

  @override
  String aylikGetiriIlerlemeOkunan(int asgari, String olculenEkli) {
    return '$olculenEkli of $asgari months measured';
  }

  @override
  String get aylikGetiriHata => 'Couldn\'t calculate the table.';

  @override
  String aylikGetiriYuzde(String deger) {
    return '$deger%';
  }

  @override
  String aylikGetiriHucreEnIyi(String ay, String deger) {
    return '$ay: $deger, best month in the table';
  }

  @override
  String aylikGetiriHucreEnZor(String ay, String deger) {
    return '$ay: $deger, toughest month in the table';
  }

  @override
  String aylikGetiriOzetArti(int n, String artiEkli) {
    return 'You closed $artiEkli of $n months in the green.';
  }

  @override
  String aylikGetiriOzetArtiYok(int n) {
    return 'No month closed in the green in $n months.';
  }

  @override
  String aylikGetiriOzetUclar(
      String iyiAy, String iyiDeger, String zorAy, String zorDeger) {
    return 'Best month $iyiAy $iyiDeger, toughest $zorAy $zorDeger.';
  }

  @override
  String aylikGetiriOzetEnIyi(String iyiAy, String iyiDeger) {
    return 'Best month $iyiAy $iyiDeger.';
  }

  @override
  String get aylikGetiriDipnotKisa =>
      'Adding or withdrawing money doesn\'t change the percentage.';

  @override
  String get aylikGetiriTufe => 'CPI';

  @override
  String get aylikGetiriReel => 'real';

  @override
  String aylikGetiriYilReelOkunan(
      String yil, String getiri, String tufe, String reel) {
    return '$yil: $getiri. CPI $tufe%, real return $reel.';
  }

  @override
  String get aylikGetiriKaynak =>
      'Inflation: TurkStat CPI. The year\'s CPI is chained over the same months as the table; if any month\'s CPI isn\'t published yet, no real return is shown.';

  @override
  String get zkSatirBaslik => 'Zakat calculator';

  @override
  String get zkSatirAlt =>
      'An estimate from your portfolio, using the Diyanet measure';

  @override
  String get zkAciklama =>
      'If you\'ve held at least the nisab for a lunar year (354 days), it\'s calculated from today\'s value of all your holdings, including those added during the year.';

  @override
  String get zkTabi => 'Held for a year';

  @override
  String get zkYeni => 'Added during the year';

  @override
  String get zkYeniAlt => 'Included';

  @override
  String get zkBorcEtiket => 'Debt to deduct (optional)';

  @override
  String get zkBorcIpucu => 'Not saved';

  @override
  String get zkBorcSatir => 'Debt deducted';

  @override
  String get zkMatrah => 'Amount counted';

  @override
  String get zkNisap => 'Nisab';

  @override
  String zkNisapAyrinti(String gram, String fiyat) {
    return '$gram g gold × $fiyat (24k gram)';
  }

  @override
  String get zkSonuc => 'Zakat due (2.5%)';

  @override
  String get zkNisapAlti =>
      'The amount counted is below the nisab; by this estimate no zakat is due.';

  @override
  String zkFiyatsiz(int sayi) {
    return '$sayi holdings had no price and weren\'t counted.';
  }

  @override
  String zkHaric(String turler) {
    return 'Types not counted: $turler';
  }

  @override
  String get zkKurYok => 'Gold price unavailable right now';

  @override
  String get zkKurYokAlt =>
      'The nisab is based on the gram gold price. The estimate appears here once the price arrives.';

  @override
  String get zkDipnot =>
      'This is an estimate using the measure published by Diyanet; for a religious ruling, consult the mufti\'s office.';

  @override
  String get zkHavlBekliyor => 'Calculated once a year has passed.';

  @override
  String zkHavlTarihi(String tarih) {
    return 'If your portfolio stays as it is, the year completes on $tarih.';
  }

  @override
  String secimSayisi(int n) {
    return '$n selected';
  }

  @override
  String hareketlerSilindi(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n transactions deleted',
      one: '1 transaction deleted',
    );
    return '$_temp0';
  }

  @override
  String get hareketSecimIpucu => 'Long press to select';

  @override
  String ttKancaVar(int n, String adlar) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n stocks in your portfolio paid dividends in the last 12 months: $adlar',
      one:
          '1 stock in your portfolio paid a dividend in the last 12 months: $adlar',
    );
    return '$_temp0';
  }

  @override
  String get ttKancaYok =>
      'No BIST stock in your portfolio pays dividends right now';

  @override
  String ttKancaFazla(String adlar, int n) {
    return '$adlar +$n';
  }

  @override
  String prmAylikKancaAlim(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n buys',
      one: '1 buy',
    );
    return '$_temp0';
  }

  @override
  String prmAylikKancaSatis(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sales',
      one: '1 sale',
    );
    return '$_temp0';
  }

  @override
  String prmAylikKancaTemettu(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dividends',
      one: '1 dividend',
    );
    return '$_temp0';
  }

  @override
  String prmAylikKancaVe(String bas, String son) {
    return '$bas and $son';
  }

  @override
  String prmAylikKancaHareket(String ay, String liste) {
    return 'In $ay you have $liste.';
  }

  @override
  String prmAylikKancaNot(String ay, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n of your assets have their $ay note ready.',
      one: '1 of your assets has its $ay note ready.',
    );
    return '$_temp0';
  }

  @override
  String prmAylikKancaIkisi(String ay, String liste, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n assets have their monthly note ready.',
      one: '1 asset has its monthly note ready.',
    );
    return 'In $ay you have $liste; $_temp0';
  }

  @override
  String prmKiyasEnIyi(int arti, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      arti,
      locale: localeName,
      other:
          'This month was the best of the last $n; you were up in $arti of $n months.',
      zero: 'This month was the best of the last $n.',
    );
    return '$_temp0';
  }

  @override
  String prmKiyasEnZayif(int arti, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      arti,
      locale: localeName,
      other:
          'This month was the weakest of the last $n; you were up in $arti of $n months.',
      zero: 'This month was the weakest of the last $n.',
    );
    return '$_temp0';
  }

  @override
  String prmKiyasOrta(int arti, int n, int sira) {
    String _temp0 = intl.Intl.pluralLogic(
      arti,
      locale: localeName,
      other:
          'You were up in $arti of the last $n months; this month ranks $sira of $n.',
      zero:
          'None of the last $n months closed up; this month ranks $sira of $n.',
    );
    return '$_temp0';
  }

  @override
  String get kilitli => 'Locked';

  @override
  String kilitDenemeSatiri(int gun) {
    return 'Try free for $gun days';
  }

  @override
  String xrKilitFonKisisel(String pay, String ek) {
    return 'This fund is $pay of your portfolio.';
  }

  @override
  String ziKilitKisisel(String pay, String ek) {
    return '$pay of this portfolio is in funds and pension funds.';
  }

  @override
  String get todayGoalDateSaved => 'Your target date is saved';

  @override
  String get portfolioLimitFree =>
      'The free plan has one portfolio. You can keep your assets in the Main portfolio.';

  @override
  String get zirveKatilimPremiumNotu =>
      'Joining Zirve takes Premium. Once you read and accept the text, the Premium page opens.';

  @override
  String get ziOkunamadi => 'The funds\' holdings can\'t be read right now';

  @override
  String get ziYayimlanmadi =>
      'These funds haven\'t published their breakdown yet';

  @override
  String get saatliBaslik => 'Scheduled prices';

  @override
  String get saatliTekil => 'Scheduled price';

  @override
  String get saatliEkle => 'Add scheduled price';

  @override
  String get saatliAciklama =>
      'We send the asset\'s current price as a notification at the times you pick.';

  @override
  String get saatliKilitSatiri => 'Price at your chosen time is in Premium';

  @override
  String get saatliYenidenGonderilir => 'Sent again with Premium';

  @override
  String get saatliSaatEkle => 'Add time';

  @override
  String get saatliSaatlerEtiket => 'Times';

  @override
  String saatliEnFazlaSaat(int n) {
    return 'Up to $n times per asset';
  }

  @override
  String saatliSessizUyari(String saat) {
    return '$saat falls in your quiet hours; it is still sent because you chose it.';
  }

  @override
  String saatliSinir(int varlik, int saat) {
    return 'You can pick up to $varlik assets and $saat times per asset.';
  }

  @override
  String get saatliVarlikSec => 'Choose an asset';

  @override
  String get saatliAra => 'Search assets';

  @override
  String get saatliSonucYok => 'No matching asset';

  @override
  String saatliSaatSayisi(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times',
      one: '1 time',
    );
    return '$_temp0';
  }

  @override
  String saatliKuruluEtiket(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Notification set for $n times',
      one: 'Notification set for 1 time',
    );
    return '$_temp0';
  }

  @override
  String get saatliAyarAlt => 'Price at the time you pick';

  @override
  String saatliAktifSayi(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n assets',
      one: '1 asset',
    );
    return '$_temp0';
  }

  @override
  String saatliSaatSil(String saat) {
    return 'Remove $saat';
  }

  @override
  String saatliSayac(int n, int enFazla) {
    return '$n/$enFazla';
  }

  @override
  String saatliZatenEkli(String saat) {
    return '$saat is already in the list';
  }

  @override
  String get saatliDolu => 'Remove one to add another time.';

  @override
  String get saatliSaatYok => 'No times picked yet.';

  @override
  String saatliEkleVeKaydet(String saat) {
    return 'Add $saat and save';
  }

  @override
  String get saatliSilindi => 'Scheduled price deleted';

  @override
  String get pwdSaatliEtiket => 'Scheduled price';

  @override
  String get pwdSaatliBaslik =>
      'The price of the asset you pick, on your phone at the time you pick.';

  @override
  String get pwdSaatliUcretsiz => 'Morning and evening brief';

  @override
  String pwdSaatliPremium(int varlik, int saat) {
    return '$varlik assets, $saat times a day';
  }

  @override
  String get yenilemeBaslik => 'Refresh rate';

  @override
  String get canliEtkinlikYenilemeBaslik => 'Refresh while the app is closed';

  @override
  String get yenilemeHerDakika => 'Every minute';

  @override
  String yenilemeDakika(int dk) {
    return '$dk min';
  }

  @override
  String get yenilemeBirSaat => '1 hour';

  @override
  String yenilemeSemantik(String secenek) {
    return 'Refresh rate: $secenek';
  }

  @override
  String get widgetYenilemeDipnot =>
      'While the app is closed, the gold, currency and crypto widget refreshes its price at this rate. The portfolio widget updates when you open the app. Frequent refreshes can use more battery. Your phone may delay refreshes depending on battery.';

  @override
  String get canliEtkinlikYenilemeDipnot =>
      'While the app is open, figures update instantly. Frequent refreshes can use more battery. iOS may delay updates depending on battery and connection.';

  @override
  String kosulBaslik(String ad) {
    return 'Indicator alert for $ad';
  }

  @override
  String get kosulGosterge => 'Indicator';

  @override
  String get kosulKendi => 'Your indicators';

  @override
  String get kosulKosul => 'Condition';

  @override
  String get kosulEsik => 'Your own threshold';

  @override
  String get kosulEsikIpucu => 'Leave empty to use the selected value';

  @override
  String kosulAltinaIner(String deger) {
    return 'Falls below $deger';
  }

  @override
  String kosulUstuneCikar(String deger) {
    return 'Rises above $deger';
  }

  @override
  String get kosulYukariKeser => 'Crosses above signal';

  @override
  String get kosulAsagiKeser => 'Crosses below signal';

  @override
  String get kosulEmaKesisim => 'EMA cross';

  @override
  String kosulBetikKosulu(String ad) {
    return 'Condition: $ad';
  }

  @override
  String kosulFiyatYukari(String ad) {
    return 'Price rises above $ad';
  }

  @override
  String kosulFiyatAsagi(String ad) {
    return 'Price falls below $ad';
  }

  @override
  String kosulSimdi(String ad, String deger) {
    return '$ad now: $deger';
  }

  @override
  String kosulOAn(String ad, String deger) {
    return '$ad at trigger: $deger';
  }

  @override
  String get kosulGrafigiAc => 'Open chart';

  @override
  String gostergeAlarmKur(String ad) {
    return 'Set an alert for $ad';
  }

  @override
  String get bszTumu => 'All';

  @override
  String get bszAlarmlar => 'Alerts';

  @override
  String get bszSinyaller => 'Signals';

  @override
  String get bszOzetler => 'Summaries';

  @override
  String kosulGecis(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'This condition happened $n times in the last year.',
      one: 'This condition happened once in the last year.',
      zero: 'This condition did not happen in the last year.',
    );
    return '$_temp0';
  }

  @override
  String get kosulNot =>
      'Checked against daily closes and the live price. The notification only tells you that your condition happened; it is not investment advice.';

  @override
  String get kosulUcretsizTekAlarm =>
      'One condition alarm is set on the free plan. A second one is in Premium.';

  @override
  String get kosulPineYok =>
      'You have no indicators yet. Add one with the ƒx button on the chart.';

  @override
  String get kosulPineSecenekYok =>
      'No line or condition to alert on was found in this indicator.';

  @override
  String get kosulPineSinir =>
      'You can set up to 20 alerts on your own indicators.';

  @override
  String get kosulTekrarAciklama => 'Every time it happens, at most once a day';

  @override
  String get kosulGir => 'Use an indicator';

  @override
  String get kosulGirAlt => 'RSI, MACD or your own Pine code';

  @override
  String kosulCumleEsikAlti(String ad, String esik) {
    return '$ad falls below $esik';
  }

  @override
  String kosulCumleEsikUstu(String ad, String esik) {
    return '$ad rises above $esik';
  }

  @override
  String kosulCumleCizgiYukari(String ad, String karsi) {
    return '$ad crosses above $karsi';
  }

  @override
  String kosulCumleCizgiAsagi(String ad, String karsi) {
    return '$ad crosses below $karsi';
  }

  @override
  String kosulCumleFiyatYukari(String ad) {
    return 'Price rises above $ad';
  }

  @override
  String kosulCumleFiyatAsagi(String ad) {
    return 'Price falls below $ad';
  }

  @override
  String kosulCumleBetik(String ad) {
    return 'When $ad happens';
  }

  @override
  String get kosulBildirimKur => 'Set alert';

  @override
  String get kosulCaldi => 'Condition met';

  @override
  String get pwdAlarmKartEtiket => 'Alerts';

  @override
  String get pwdAlarmKartBaslik => 'Your own rule, on every asset.';

  @override
  String get pwdAlarmKartUcretsiz =>
      'Price and percent alerts, 1 indicator alert';

  @override
  String get pwdAlarmKartPremium =>
      'Every indicator, trendline alerts and your own Pine code';
}
