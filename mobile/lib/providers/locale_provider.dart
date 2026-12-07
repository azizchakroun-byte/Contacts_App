import 'package:flutter/foundation.dart'; // Fournit ChangeNotifier pour notifier les widgets lors d'un changement de langue

class LocaleProvider extends ChangeNotifier { // Provider gérant la langue active (français ou arabe) et les traductions
  // Prise en charge bilingue FR-AR (français 'fr' et arabe 'ar')
  String _languageCode = 'fr'; // Langue par défaut : français ('fr')

  String get languageCode => _languageCode; // Retourne le code de langue actuel ('fr' ou 'ar')
  bool get isArabic => _languageCode == 'ar'; // Indique si la langue active est l'arabe (utile pour la direction RTL)
  bool get isFrench => _languageCode == 'fr'; // Indique si la langue active est le français

  static const Map<String, Map<String, String>> _strings = { // Dictionnaire des textes traduits en français et en arabe
    'fr': { // Traductions en français
      'appTitle': 'Gestionnaire de Contacts', // Titre principal de l'application
      'loginTitle': 'Connexion', // Titre de l'écran de connexion
      'signupTitle': 'Créer un compte', // Titre de l'écran d'inscription
      'email': 'E-mail', // Libellé du champ e-mail
      'password': 'Mot de passe', // Libellé du champ mot de passe
      'loginButton': 'Se connecter', // Texte du bouton de connexion
      'signupButton': "S'inscrire", // Texte du bouton d'inscription
      'pleaseWait': 'Veuillez patienter...', // Message affiché pendant une requête réseau
      'switchToSignup': "Pas de compte ? S'inscrire", // Lien pour passer en mode inscription
      'switchToLogin': 'Déjà un compte ? Se connecter', // Lien pour revenir en mode connexion
      'emptyCredentials': "Veuillez saisir l'e-mail et le mot de passe.", // Erreur si l'e-mail ou le mot de passe est vide
      'invalidEmail': 'Veuillez saisir un e-mail valide.', // Erreur si le format de l'e-mail est invalide
      'shortPassword': 'Le mot de passe doit contenir au moins 4 caractères.', // Erreur si le mot de passe est trop court
      'signupFailed': "Échec de l'inscription (e-mail déjà utilisé).", // Message d'échec d'inscription
      'loginFailed': 'E-mail ou mot de passe invalide.', // Message d'échec de connexion
      'connectionError': 'Erreur de connexion', // Préfixe en cas d'erreur réseau ou serveur
      'myContacts': 'Mes contacts', // Titre de la liste des contacts
      'searchHint': 'Rechercher par nom, téléphone ou e-mail...', // Texte indicatif de la barre de recherche
      'refresh': 'Actualiser', // Infobulle du bouton actualiser
      'logout': 'Déconnexion', // Infobulle du bouton déconnexion
      'noContacts': 'Aucun contact pour le moment. Appuyez sur + pour ajouter.', // Message quand la liste est vide
      'noSearchMatch': 'Aucun contact ne correspond à votre recherche.', // Message quand la recherche ne trouve rien
      'addContactTitle': 'Ajouter un contact', // Titre de l'écran d'ajout
      'editContactTitle': 'Modifier le contact', // Titre de l'écran de modification
      'detailTitle': 'Détails du contact', // Titre de l'écran de détail
      'name': 'Nom complet', // Libellé du champ nom
      'phone': 'Téléphone', // Libellé du champ téléphone
      'emailOptional': 'E-mail (optionnel)', // Libellé du champ e-mail facultatif
      'saveContact': 'Enregistrer', // Bouton pour créer un contact
      'updateContact': 'Mettre à jour', // Bouton pour modifier un contact
      'saving': 'Enregistrement...', // Texte affiché pendant l'enregistrement
      'nameRequired': 'Le nom est obligatoire.', // Validation si le nom est vide
      'phoneRequired': 'Le téléphone est obligatoire.', // Validation si le téléphone est vide
      'failedSaveContact': "Impossible d'enregistrer le contact.", // Message d'erreur si la sauvegarde échoue
      'edit': 'Modifier', // Infobulle du bouton modifier
      'delete': 'Supprimer', // Infobulle du bouton supprimer
      'contactDeleted': 'Contact supprimé.', // Confirmation après suppression d'un contact
      'toggleLang': 'AR', // Texte du bouton pour passer vers l'arabe
    },
    'ar': { // Traductions en arabe
      'appTitle': 'مدير جهات الاتصال', // العنوان الرئيسي للتطبيق
      'loginTitle': 'تسجيل الدخول', // عنوان شاشة تسجيل الدخول
      'signupTitle': 'إنشاء حساب', // عنوان شاشة إنشاء الحساب
      'email': 'البريد الإلكتروني', // تسمية حقل البريد الإلكتروني
      'password': 'كلمة المرور', // تسمية حقل كلمة المرور
      'loginButton': 'دخول', // نص زر تسجيل الدخول
      'signupButton': 'إنشاء حساب', // نص زر إنشاء الحساب
      'pleaseWait': 'يرجى الانتظار...', // رسالة أثناء انتظار الاستجابة
      'switchToSignup': 'ليس لديك حساب؟ إنشاء حساب', // التبديل إلى وضع إنشاء الحساب
      'switchToLogin': 'لديك حساب بالفعل؟ تسجيل الدخول', // التبديل إلى وضع تسجيل الدخول
      'emptyCredentials': 'يرجى إدخال البريد الإلكتروني وكلمة المرور.', // تنبيه عند ترك الحقول فارغة
      'invalidEmail': 'يرجى إدخال بريد إلكتروني صحيح.', // تنبيه عند إدخال بريد غير صالح
      'shortPassword': 'يجب أن تتكون كلمة المرور من 4 أحرف على الأقل.', // تنبيه لقصر كلمة المرور
      'signupFailed': 'فشل إنشاء الحساب (قد يكون البريد مستخدماً مسبقاً).', // رسالة فشل التسجيل
      'loginFailed': 'البريد الإلكتروني أو كلمة المرور غير صحيحة.', // رسالة فشل الدخول
      'connectionError': 'خطأ في الاتصال', // رسالة خطأ الشبكة أو الخادم
      'myContacts': 'جهات الاتصال', // عنوان قائمة جهات الاتصال
      'searchHint': 'ابحث بالاسم أو الهاتف أو البريد...', // تلميح شريط البحث
      'refresh': 'تحديث', // زر تحديث القائمة
      'logout': 'تسجيل الخروج', // زر تسجيل الخروج
      'noContacts': 'لا توجد جهات اتصال بعد. اضغط على + للإضافة.', // رسالة القائمة الفارغة
      'noSearchMatch': 'لا توجد نتائج مطابقة للبحث.', // رسالة عدم وجود نتائج بحث
      'addContactTitle': 'إضافة جهة اتصال', // عنوان شاشة الإضافة
      'editContactTitle': 'تعديل جهة الاتصال', // عنوان شاشة التعديل
      'detailTitle': 'تفاصيل جهة الاتصال', // عنوان شاشة التفاصيل
      'name': 'الاسم الكامل', // تسمية حقل الاسم
      'phone': 'رقم الهاتف', // تسمية حقل الهاتف
      'emailOptional': 'البريد الإلكتروني (اختياري)', // تسمية حقل البريد الاختياري
      'saveContact': 'حفظ', // زر حفظ جهة الاتصال
      'updateContact': 'تحديث', // زر تحديث جهة الاتصال
      'saving': 'جارٍ الحفظ...', // نص أثناء عملية الحفظ
      'nameRequired': 'الاسم مطلوب.', // التحقق من إلزامية الاسم
      'phoneRequired': 'رقم الهاتف مطلوب.', // التحقق من إلزامية الهاتف
      'failedSaveContact': 'تعذر حفظ جهة الاتصال.', // رسالة فشل الحفظ
      'edit': 'تعديل', // زر التعديل
      'delete': 'حذف', // زر الحذف
      'contactDeleted': 'تم حذف جهة الاتصال.', // رسالة تأكيد الحذف
      'toggleLang': 'FR', // نص زر التبديل إلى الفرنسية
    },
  };

  String tr(String key) { // Récupère la traduction d'une clé selon la langue active (avec repli sur le français)
    return _strings[_languageCode]?[key] ?? _strings['fr']![key] ?? key;
  }

  void toggleLanguage() { // Bascule entre le français ('fr') et l'arabe ('ar') puis met à jour l'interface
    _languageCode = _languageCode == 'fr' ? 'ar' : 'fr';
    notifyListeners();
  }

  void setLanguage(String code) { // Définit explicitement la langue ('fr' ou 'ar') si elle est supportée
    if (code == 'fr' || code == 'ar') {
      _languageCode = code;
      notifyListeners();
    }
  }
}