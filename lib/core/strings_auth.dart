/// نصوص الدخول والحسابات: عربي / English / Français
const Map<String, List<String>> kStringsAuth = {
  'login': ["تسجيل الدخول", "Log in", "Connexion"],
  'logout': ["تسجيل الخروج", "Log out", "Déconnexion"],
  'login_title': ["أهلاً بعودتك", "Welcome back", "Bon retour"],
  'login_sub': [
    "ادخل بالبريد وكلمة المرور اللذين سجّلت بهما.",
    "Use the email and password you registered with.",
    "Utilisez l'e-mail et le mot de passe de votre inscription."
  ],
  'login_no_account': ["ليس لديك حساب؟ سجّل معنا", "No account yet? Register", "Pas de compte ? Inscrivez-vous"],
  'login_have_account': ["لديك حساب؟ سجّل الدخول", "Already have an account? Log in", "Déjà un compte ? Connectez-vous"],
  'login_needed': [
    "هذه الصفحة تحتاج إلى تسجيل الدخول.",
    "You need to log in to open this page.",
    "Connectez-vous pour ouvrir cette page."
  ],
  'my_dashboard': ["لوحتي", "My dashboard", "Mon espace"],
  'role_parent': ["ولي أمر", "Parent", "Parent"],
  'role_scout': ["كشّاف", "Scout", "Recruteur"],
  'role_admin': ["الإدارة", "Admin", "Administration"],
  'denied_t': ["هذه الصفحة ليست لحسابك", "This page is not for your account", "Page non accessible avec ce compte"],
  'denied_b': [
    "أنت داخل بحساب: {role}. افتح لوحتك، أو سجّل الخروج وادخل بالحساب المناسب.",
    "You are logged in as: {role}. Open your dashboard, or log out and use the right account.",
    "Vous êtes connecté en tant que : {role}. Ouvrez votre espace ou changez de compte."
  ],
  'admin_only_b': [
    "هذا التطبيق للإدارة فقط، وحسابك مسجّل بصفة: {role}. سجّل الخروج وادخل بحساب المدير.",
    "This app is for admins only and your account is: {role}. Log out and use an admin account.",
    "Application réservée aux administrateurs. Votre compte : {role}. Déconnectez-vous et utilisez un compte admin."
  ],
  'already_t': ["أنت مسجّل الدخول", "You are already logged in", "Vous êtes déjà connecté"],
  'already_b': [
    "لإنشاء حساب جديد سجّل الخروج أولاً.",
    "Log out first to create a new account.",
    "Déconnectez-vous d'abord pour créer un nouveau compte."
  ],
  'scout_wait_t': ["طلبك قيد المراجعة", "Your application is under review", "Votre demande est en cours d'examen"],
  'scout_wait_b': [
    "تظهر لك ملفات اللاعبين بعد أن تعتمد الإدارة حسابك.",
    "Player profiles appear once the admin team approves your account.",
    "Les profils s'afficheront après validation de votre compte."
  ],
  'scout_no_t': ["لم يُعتمد طلبك", "Your application was not approved", "Votre demande n'a pas été approuvée"],
  'scout_no_b': [
    "تواصل مع إدارة المنصة لمعرفة السبب.",
    "Contact the platform team to find out why.",
    "Contactez l'équipe de la plateforme pour en savoir plus."
  ],
  'refresh': ["تحديث", "Refresh", "Actualiser"],
  'confirm_t': ["أكّد بريدك الإلكتروني", "Confirm your email", "Confirmez votre e-mail"],
  'confirm_parent_b': [
    "أرسلنا رابط التأكيد إلى {email}. افتحه ثم سجّل الدخول من هذا الجهاز ليُضاف ملف الطفل تلقائياً.",
    "We sent a confirmation link to {email}. Open it, then log in on this device and the child's profile will be added.",
    "Un lien a été envoyé à {email}. Ouvrez-le puis connectez-vous sur cet appareil : le profil de l'enfant sera ajouté."
  ],
  'confirm_scout_b': [
    "أرسلنا رابط التأكيد إلى {email}. افتحه ثم سجّل الدخول لمتابعة حالة طلبك.",
    "We sent a confirmation link to {email}. Open it, then log in to follow your application.",
    "Un lien a été envoyé à {email}. Ouvrez-le puis connectez-vous pour suivre votre demande."
  ],
  'auth_bad_login': ["البريد أو كلمة المرور غير صحيحة.", "Wrong email or password.", "E-mail ou mot de passe incorrect."],
  'auth_not_confirmed': [
    "لم تؤكّد بريدك بعد. افتح رابط التأكيد الذي وصلك.",
    "Your email is not confirmed yet. Open the link we sent you.",
    "E-mail non confirmé. Ouvrez le lien reçu."
  ],
  'auth_exists': [
    "هذا البريد مسجّل من قبل. سجّل الدخول به.",
    "This email is already registered. Log in instead.",
    "Cet e-mail est déjà inscrit. Connectez-vous."
  ],
  'auth_weak': ["كلمة المرور ضعيفة. اختر كلمة أطول.", "Weak password. Choose a longer one.", "Mot de passe trop faible."],
  'auth_rate': [
    "محاولات كثيرة. انتظر قليلاً ثم حاول مرة أخرى.",
    "Too many attempts. Wait a little and try again.",
    "Trop de tentatives. Réessayez plus tard."
  ],
  'auth_failed': [
    "تعذّر إكمال العملية. تحقق من الاتصال وحاول مرة أخرى.",
    "That didn't work. Check your connection and try again.",
    "Échec de l'opération. Vérifiez la connexion et réessayez."
  ],
  'auth_denied': [
    "لم يُحفظ التغيير: لا تملك الصلاحية أو تغيّر السجل.",
    "Not saved: no permission, or the record has changed.",
    "Non enregistré : accès refusé ou donnée modifiée."
  ],
  'auth_child_failed': [
    "أُنشئ حسابك لكن تعذّر حفظ ملف الطفل. أضفه من لوحة ولي الأمر.",
    "Your account was created but the child's profile was not saved. Add it from the parent dashboard.",
    "Compte créé, mais le profil de l'enfant n'a pas été enregistré. Ajoutez-le depuis l'espace parent."
  ],
  'vu_cloud_size': [
    "حجم الفيديو أكبر من 50 ميجابايت. قلّل الجودة ثم أعد المحاولة.",
    "The video is larger than 50 MB. Lower its quality and try again.",
    "La vidéo dépasse 50 Mo. Réduisez sa qualité et réessayez."
  ],
  'no_alerts': ["لا توجد تنبيهات حالياً.", "No alerts right now.", "Aucune alerte pour le moment."],
};
