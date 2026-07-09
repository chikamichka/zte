import 'package:flutter/material.dart';

// ─── Language Notifier ────────────────────────────────────────────────────────
// Global notifier — wrap your MaterialApp with ValueListenableBuilder on this.
final languageNotifier = _LanguageNotifier();

class _LanguageNotifier extends ValueNotifier<String> {
  _LanguageNotifier() : super('fr');

  bool get isAr => value == 'ar';
  bool get isFr => value == 'fr';

  TextDirection get textDirection =>
      isAr ? TextDirection.rtl : TextDirection.ltr;

  void setFrench() => value = 'fr';
  void setArabic() => value = 'ar';
  void toggle() => value = isAr ? 'fr' : 'ar';
}

// ─── Strings ─────────────────────────────────────────────────────────────────
class S {
  final String _lang;
  const S._(this._lang);

  /// Usage: `S.of(context).signIn`
  static S of(BuildContext context) => S._(languageNotifier.value);

  bool get isAr => _lang == 'ar';

  // ── Auth ──────────────────────────────────────────────────────────────────
  String get welcomeBack =>
      isAr ? 'أهلاً\nبعودتك.' : 'Bon retour\nparmi nous.';
  String get signInSubtitle => isAr
      ? 'سجّل دخولك إلى حساب البائع'
      : 'Connectez-vous à votre compte vendeur';
  String get usernameLabel => isAr ? 'اسم المستخدم' : "Nom d'utilisateur";
  String get usernameHint => isAr ? 'اسم_المستخدم' : 'votre_identifiant';
  String get passwordLabel => isAr ? 'كلمة المرور' : 'Mot de passe';
  String get signIn => isAr ? 'تسجيل الدخول' : 'Se connecter';
  String get fillAllFields =>
      isAr ? 'يرجى ملء جميع الحقول.' : 'Veuillez remplir tous les champs.';
  String get footer => 'ZTE Vendeur · Algérie';

  // ── Bottom Nav ────────────────────────────────────────────────────────────
  String get navHome => isAr ? 'الرئيسية' : 'Accueil';
  String get navImeis => 'IMEIs';
  String get navRedeem => isAr ? 'رصيدي' : 'Recharger';
  String get navProfile => isAr ? 'الملف' : 'Profil';

  // ── Home ─────────────────────────────────────────────────────────────────
  String get greeting => isAr ? 'صباح الخير،' : 'Bonjour,';
  String get availableCredit => isAr ? 'الرصيد المتاح' : 'Crédit disponible';
  String get active => isAr ? 'نشط' : 'Actif';
  String get useCredit => isAr ? 'استخدام' : 'Utiliser';
  String get confirmedLabel => isAr ? 'مؤكدة' : 'Confirmés';
  String get pendingLabel => isAr ? 'معلقة' : 'En attente';
  String get totalLabel => isAr ? 'المجموع' : 'Total';
  String get recentActivity => isAr ? 'النشاط الأخير' : 'Activité récente';
  String get seeAll => isAr ? 'رؤية الكل' : 'Tout voir';

  // ── IMEIs ─────────────────────────────────────────────────────────────────
  String get myImeis => isAr ? 'IMEIs الخاصة بي' : 'Mes IMEIs';
  String get searchImei =>
      isAr ? 'البحث عن IMEI أو الموديل...' : 'Rechercher IMEI ou modèle...';
  String get allFilter => isAr ? 'الكل' : 'Tous';
  String get noImeis => isAr ? 'لم يتم العثور على IMEI' : 'Aucun IMEI trouvé';
  String get addImei => isAr ? 'إضافة IMEI' : 'Ajouter IMEI';
  String get addImeiTitle => isAr ? 'إضافة IMEI' : 'Ajouter un IMEI';
  String get addImeiSubtitle => isAr
      ? 'أدخل أو امسح رمز IMEI المكون من 15 رقماً'
      : 'Entrez ou scannez le numéro IMEI à 15 chiffres';
  String get imeiInvalid =>
      isAr ? 'يجب أن يتكون IMEI من 15 رقماً.' : "L'IMEI doit contenir exactement 15 chiffres.";
  String get imeiSuccess =>
      isAr ? '!تم إرسال IMEI بنجاح' : 'IMEI soumis avec succès !';
  String get scanBarcode => isAr ? 'مسح الباركود' : 'Scanner le code-barres';
  String get submitImei => isAr ? 'إرسال IMEI' : "Soumettre l'IMEI";
  String get cameraSoon =>
      isAr ? 'الكاميرا قادمة قريباً' : 'Scanner caméra bientôt disponible';

  // ── Status labels ─────────────────────────────────────────────────────────
  String statusLabel(String s) => switch (s) {
        'confirmed' => isAr ? 'مؤكد' : 'Confirmé',
        'pending' => isAr ? 'قيد الانتظار' : 'En attente',
        'rejected' => isAr ? 'مرفوض' : 'Rejeté',
        _ => s,
      };

  // ── Redeem ────────────────────────────────────────────────────────────────
  String get redeemTitle => isAr ? 'استخدام الرصيد' : 'Utiliser mon crédit';
  String get redeemSubtitle => isAr
      ? 'اختر مشغلاً لاستخدام رصيدك'
      : 'Choisissez un opérateur pour utiliser votre crédit';
  String get phoneNumber => isAr ? 'رقم الهاتف' : 'Numéro de téléphone';
  String get phoneHint => '07XXXXXXXX';
  String get invalidPhone =>
      isAr ? 'رقم هاتف غير صالح' : 'Numéro de téléphone invalide';
  String get selectAmount => isAr ? 'اختر مبلغاً' : 'Choisir un montant';
  String get customAmount => isAr ? 'مبلغ حر' : 'Montant libre';
  String get confirmTopUp => isAr ? 'تأكيد الشحن' : 'Confirmer la recharge';
  String get rechargeSuccess =>
      isAr ? 'تمت عملية الشحن بنجاح !' : 'Recharge effectuée avec succès !';
  String get insufficientCredit =>
      isAr ? 'رصيد غير كافٍ' : 'Crédit insuffisant';
  String get selectAmountFirst =>
      isAr ? 'يرجى اختيار مبلغ' : 'Veuillez sélectionner un montant';
  String get willDeduct => isAr ? 'سيتم خصمه من رصيدك' : 'Sera déduit de votre crédit';
  String get adsl => isAr ? 'ADSL / الألياف' : 'ADSL / Fibre';
  String get mobile4g => isAr ? 'الجوال 4G / ما بعد الدفع' : 'Mobile 4G / Postpayé';
  String get serviceType => isAr ? 'نوع الخدمة' : 'Type de service';

// ── Profile ───────────────────────────────────────────────────────────────
  String get sellerName => isAr ? 'اسم البائع' : 'Nom du vendeur';
  String get phonesSold => isAr ? 'هواتف مبيعة' : 'Téléphones vendus';
  String get creditDzd => isAr ? 'رصيد بالدينار' : 'Crédit DZD';
  String get boutique => isAr ? 'المحل' : 'Boutique';
  String get phone => isAr ? 'الهاتف' : 'Téléphone';
  String get memberSince => isAr ? 'عضو منذ' : 'Membre depuis';
  String get signOut => isAr ? 'تسجيل الخروج' : 'Se déconnecter';
  String get redeemInfo => isAr
      ? 'يتم خصم الرصيد فوراً. عمليات الشحن غير قابلة للاسترداد.'
      : 'Le crédit est débité immédiatement. Les recharges sont non remboursables.';
  String get activeSeller => isAr ? 'بائع نشط' : 'Vendeur actif';
  String get language => isAr ? 'اللغة / Langue' : 'Langue / اللغة';
  String get french => 'Français';
  String get arabic => 'العربية';

  // ── Added for dynamic profile (real user data) ────────────────────────────
  String get wilayaLabel => isAr ? 'الولاية' : 'Wilaya';
  String get notSpecified => isAr ? 'غير محدد' : 'Non renseigné';

  // ── Mock / shared data labels ─────────────────────────────────────────────
  String get sellerDisplayName => isAr ? 'اسم البائع' : 'Nom du vendeur';
  String get sellerCity => isAr ? 'الجزائر العاصمة' : 'Alger Centre';
  String get sellerShop =>
      isAr ? 'متجر الهواتف — الجزائر العاصمة' : 'Phone Shop — Alger Centre';
  String get sellerUsernameValue => 'seller_name';
  String get sellerPhoneValue => '+213 555 123 456';
  String get memberSinceValue => isAr ? 'يناير 2025' : 'Janvier 2025';
  String get usernameField => isAr ? 'اسم المستخدم' : "Nom d'utilisateur";

  // ── Splash ────────────────────────────────────────────────────────────────
  String get splashTagline => isAr ? 'بائع · الجزائر' : 'Vendeur · Algeria';

  // ── Operator taglines ─────────────────────────────────────────────────────
  String get rechargeMobile => isAr ? 'شحن رصيد الهاتف' : 'Recharge mobile';
  String get adslTagline =>
      isAr ? 'ADSL / 4G / ما بعد الدفع' : 'ADSL / 4G / Postpayé';

  // ── Misc UI ───────────────────────────────────────────────────────────────
  String get customAmountHint => isAr ? 'مثال: 750' : 'Ex : 750';

  // ── ZTE Registration ─────────────────────────────────────────────────────
  String get zteRegisterTitle =>
      isAr ? 'التسجيل في خدمة ZTE' : 'Inscription au service ZTE';
  String get zteRegisterSubtitle => isAr
      ? 'أكمل معلوماتك لتصبح نقطة بيع ZTE معتمدة'
      : 'Complétez vos informations pour devenir point de vente ZTE';
  String get storeNameLabel => isAr ? 'اسم المتجر' : 'Nom du magasin';
  String get storeNameHint =>
      isAr ? 'مثال: متجر الهواتف الذهبي' : 'Ex: Phone Shop Alger';
  String get wilayaSelectLabel => isAr ? 'اختر الولاية' : 'Sélectionnez la wilaya';
  String get addressLabel => isAr ? 'العنوان (اختياري)' : 'Adresse (optionnel)';
  String get addressHint =>
      isAr ? 'رقم الشارع، الحي...' : 'Numéro, rue, quartier...';
  String get submitRegistration => isAr ? 'إرسال الطلب' : 'Envoyer la demande';
  String get registrationRequired => isAr
      ? 'يرجى ملء جميع الحقول المطلوبة.'
      : 'Veuillez remplir tous les champs requis.';
  String get registrationSuccess => isAr
      ? '! تم إرسال طلبك بنجاح. في انتظار موافقة الإدارة'
      : 'Votre demande a été envoyée ! En attente de validation.';

  // ── ZTE Pending Approval ──────────────────────────────────────────────────
  String get pendingTitle =>
      isAr ? 'طلبك قيد المراجعة' : 'Demande en cours de validation';
  String get pendingSubtitle => isAr
      ? 'سيقوم فريقنا بمراجعة معلوماتك، وستحصل على صلاحية الوصول الكاملة كنقطة بيع ZTE فور الموافقة.'
      : "Notre équipe examine votre demande. Vous aurez accès dès qu'un administrateur aura validé votre compte comme point de vente ZTE.";
  String get checkStatus => isAr ? 'تحقق من الحالة' : 'Vérifier le statut';
  String get stillPending => isAr
      ? 'لا يزال الطلب قيد الانتظار. حاول مرة أخرى لاحقاً.'
      : 'Toujours en attente de validation. Réessayez plus tard.';

  // ── Main Nav (ServicesScreen shell) ────────────────────────────────────────
  String get navServices => isAr ? 'الخدمات' : 'Services';
  String get navDashboard => isAr ? 'لوحة القيادة' : 'Dashboard';
  String get navAccount => isAr ? 'الحساب' : 'Compte';

  // ── Services Tab ──────────────────────────────────────────────────────────
  String get yourServices => isAr ? 'خدماتك' : 'Vos services';
  String get selectServiceSubtitle => isAr
      ? 'اختر خدمة للمتابعة.'
      : 'Sélectionnez un service pour continuer.';
  String get comingSoon => isAr ? 'قريباً' : 'Bientôt disponible';

  // ── Dashboard Tab ─────────────────────────────────────────────────────────
  String get dashboardTitle => isAr ? 'لوحة القيادة' : 'Dashboard';

  // ── Account Tab ───────────────────────────────────────────────────────────
  String get myAccount => isAr ? 'حسابي' : 'Mon compte';
  String get informationsSection => isAr ? 'معلومات' : 'INFORMATIONS';
  String get nameLabel => isAr ? 'الاسم' : 'Nom';
  String get myServicesSection => isAr ? 'خدماتي' : 'MES SERVICES';
  String get preferencesSection => isAr ? 'التفضيلات' : 'PRÉFÉRENCES';
  String get languageLabel => isAr ? 'اللغة' : 'Langue';
  String get logoutButton => isAr ? 'تسجيل الخروج' : 'Déconnexion';

  // ── Service status (account tab rows) ──────────────────────────────────────
  String get statusNotActivated => isAr ? 'غير مفعّل' : 'Non activé';
  String get statusPending => isAr ? 'قيد الانتظار' : 'En attente';
  String get statusActive => isAr ? 'نشط' : 'Actif';

  // ── Mock dates (translate French month names to Arabic) ───────────────────
  String formatMockDate(String frDate) {
    if (!isAr) return frDate;
    return frDate
        .replaceAll('janvier', 'يناير')
        .replaceAll('février', 'فبراير')
        .replaceAll('mars', 'مارس')
        .replaceAll('avril', 'أبريل')
        .replaceAll('mai', 'مايو')
        .replaceAll('juin', 'يونيو')
        .replaceAll('juillet', 'يوليو')
        .replaceAll('août', 'أغسطس')
        .replaceAll('septembre', 'سبتمبر')
        .replaceAll('octobre', 'أكتوبر')
        .replaceAll('novembre', 'نوفمبر')
        .replaceAll('décembre', 'ديسمبر');
  }
}