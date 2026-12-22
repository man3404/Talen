// نصوص تحقق ولي الأمر ومراجعة الإدارة بثلاث لغات: [العربية, English, Français]

const Map<String, List<String>> kStringsVerify = {
  // ---------- عام ----------
  'gv_nav': ["توثيق ولي الأمر", "Guardian verification", "Vérification du parent"],
  'gv_header': ["منصة كرة القدم للشباب • 11–16 سنة", "Youth football platform • ages 11–16", "Plateforme de football jeunes • 11–16 ans"],
  'gv_demo_warn': [
    "هذا نموذج تجريبي للعرض فقط — لا تُدخل أي بيانات حقيقية. لا يُسجَّل ولا يُرسل أي فيديو أو وثيقة.",
    "Demo only — do not enter real data. No video or document is recorded or sent.",
    "Démo uniquement — ne saisissez aucune donnée réelle. Aucune vidéo ni aucun document n'est enregistré ou envoyé."
  ],
  'gv_s1': ["التسجيل الأولي", "Initial sign-up", "Inscription initiale"],
  'gv_s2': ["بيانات ولي الأمر والطفل", "Guardian and child details", "Informations parent et enfant"],
  'gv_s3': ["فيديو الإقرار", "Consent video", "Vidéo de consentement"],

  // ---------- الخطوة 1 ----------
  'gv_s1_note': [
    "حساب ولي الأمر — التواصل يكون مع ولي الأمر فقط، لا مع الطفل مباشرة.",
    "Guardian account — contact is only ever with the guardian, never with the child directly.",
    "Compte parent — les échanges se font uniquement avec le parent, jamais avec l'enfant."
  ],
  'gv_otp_t': ["رمز التحقق (OTP)", "Verification code (OTP)", "Code de vérification (OTP)"],
  'gv_otp_sub': ["أدخل الرمز المكوّن من 4 أرقام", "Enter the 4-digit code", "Saisissez le code à 4 chiffres"],
  'gv_otp_send': ["إرسال الرمز", "Send code", "Envoyer le code"],
  'gv_otp_resend': ["إعادة الإرسال", "Resend", "Renvoyer"],
  'gv_continue': ["متابعة", "Continue", "Continuer"],

  // ---------- الخطوة 2 ----------
  'gv_child_q': ["الطفل المراد توثيقه", "Child to verify", "Enfant à vérifier"],
  'gv_new_child': ["طفل جديد", "New child", "Nouvel enfant"],
  'gv_guardian': ["بيانات ولي الأمر", "Guardian details", "Informations du parent"],
  'gv_child': ["بيانات الطفل", "Child details", "Informations de l'enfant"],
  'gv_doc_type': ["نوع الوثيقة", "Document type", "Type de document"],
  'doc_national_id': ["بطاقة الهوية الوطنية", "National ID card", "Carte d'identité nationale"],
  'doc_passport': ["جواز السفر", "Passport", "Passeport"],
  'doc_residence': ["بطاقة الإقامة", "Residence permit", "Titre de séjour"],
  'gv_name_on_doc': ["الاسم كما في الوثيقة", "Name as on the document", "Nom figurant sur le document"],
  'gv_name_differs': [
    "الاسم هنا يختلف عن الاسم أعلاه. يمكنك المتابعة، وسيظهر تنبيه للمراجع.",
    "This differs from the name above. You can continue, but the reviewer will see an alert.",
    "Ce nom diffère du nom ci-dessus. Vous pouvez continuer, mais le vérificateur verra une alerte."
  ],
  'gv_doc_pick': ["إرفاق صورة الوثيقة (تجريبي)", "Attach document photo (demo)", "Joindre la photo du document (démo)"],
  'gv_doc_hint': [
    "غطِّ رقم الوثيقة قبل التصوير. نحتاج الاسم والصورة فقط.",
    "Cover the document number before taking the photo. Only the name and photo are needed.",
    "Masquez le numéro du document avant la photo. Seuls le nom et la photo sont nécessaires."
  ],
  'gv_doc_done': ["أُرفقت الوثيقة", "Document attached", "Document joint"],
  'gv_proof_pick': ["إرفاق إثبات الوصاية أو موافقة أحد الوالدين", "Attach proof of guardianship or a parent's consent", "Joindre la preuve de tutelle ou l'accord d'un parent"],
  'gv_proof_done': ["أُرفق إثبات الوصاية", "Proof of guardianship attached", "Preuve de tutelle jointe"],

  // ---------- الخطوة 3 ----------
  'gv_video_sub': [
    "انظر إلى الكاميرا واقرأ النص بصوت واضح. يظهر ولي الأمر وحده في الفيديو، لا الطفل.",
    "Look at the camera and read the text clearly. Only the guardian appears, not the child.",
    "Regardez la caméra et lisez le texte clairement. Seul le parent apparaît, pas l'enfant."
  ],
  'gv_read_this': ["اقرأ هذا النص", "Read this text", "Lisez ce texte"],
  'gv_statement': [
    "أنا {guardian}، وصلة قرابتي باللاعب {child} ({age} سنة) هي: {relation}. أقرّ بأنني مسؤول عنه ولي صلاحية تسجيله في منصة مواهب كرة القدم. أوافق على عرض فيديوهاته الرياضية بعد مراجعتها، وعلى أن يكون أي تواصل عن طريقي فقط. وأقرّ بأن جميع البيانات التي قدّمتها صحيحة.",
    "I am {guardian}, and my relationship to the player {child} (age {age}) is: {relation}. I confirm that I am responsible for this child and have the authority to register them on the football talent platform. I agree to their football videos being shown after review, and that any contact goes only through me. I confirm that all the information I have given is correct.",
    "Je suis {guardian} et mon lien avec le joueur {child} ({age} ans) est : {relation}. Je confirme être responsable de cet enfant et avoir le droit de l'inscrire sur la plateforme de talents du football. J'accepte que ses vidéos sportives soient montrées après vérification et que tout contact passe uniquement par moi. Je confirme que toutes les informations fournies sont exactes."
  ],
  'gv_tip_light': ["إضاءة جيدة ومكان هادئ", "Good light and a quiet place", "Bonne lumière et endroit calme"],
  'gv_tip_face': ["الوجه كاملاً داخل الإطار", "Whole face inside the frame", "Visage entier dans le cadre"],
  'gv_tip_alone': ["ولي الأمر فقط أمام الكاميرا", "Guardian alone on camera", "Parent seul devant la caméra"],
  'gv_cam_ready': ["الكاميرا جاهزة (محاكاة)", "Camera ready (simulated)", "Caméra prête (simulation)"],
  'gv_cam_review': ["راجع التسجيل قبل الإرسال", "Check the recording before sending", "Vérifiez l'enregistrement avant l'envoi"],
  'gv_rec': ["تسجيل", "REC", "REC"],
  'gv_rec_start': ["ابدأ التسجيل", "Start recording", "Démarrer l'enregistrement"],
  'gv_rec_stop': ["إيقاف التسجيل", "Stop recording", "Arrêter l'enregistrement"],
  'gv_rec_min': ["أكمل {n} ثوانٍ على الأقل", "Record at least {n} seconds", "Enregistrez au moins {n} secondes"],
  'gv_rec_again': ["إعادة التسجيل", "Record again", "Recommencer"],
  'gv_consent_use': [
    "أوافق على استخدام الفيديو والوثيقة للتحقق من هويتي وصلتي بالطفل فقط، ولا يظهران للكشافين.",
    "I agree that the video and document are used only to verify my identity and relationship to the child, and are never shown to scouts.",
    "J'accepte que la vidéo et le document servent uniquement à vérifier mon identité et mon lien avec l'enfant, et ne soient jamais montrés aux recruteurs."
  ],
  'gv_submit': ["إرسال طلب التحقق", "Submit for verification", "Envoyer la demande"],
  'gv_done_t': ["تم إرسال طلب التحقق", "Verification request sent", "Demande de vérification envoyée"],
  'gv_done_b': [
    "رقم الطلب {id}. لن يظهر ملف {name} للكشافين حتى تعتمد الإدارة الطلب.",
    "Request {id}. {name}'s profile stays hidden from scouts until the admin approves it.",
    "Demande {id}. Le profil de {name} reste invisible pour les recruteurs jusqu'à validation."
  ],
  'gv_all_done': [
    "كل أطفالك موثّقون أو طلباتهم قيد المراجعة. يمكنك توثيق طفل جديد.",
    "All your children are verified or under review. You can verify a new child.",
    "Tous vos enfants sont vérifiés ou en cours d'examen. Vous pouvez vérifier un nouvel enfant."
  ],

  // ---------- حالة التحقق في لوحة ولي الأمر ----------
  'gv_st_ok': ["ولي الأمر موثّق", "Guardian verified", "Parent vérifié"],
  'gv_st_pending': ["التحقق قيد المراجعة", "Verification under review", "Vérification en cours"],
  'gv_st_rejected': ["رُفض التحقق", "Verification declined", "Vérification refusée"],
  'gv_st_none': ["غير موثّق — مخفي عن الكشافين", "Not verified — hidden from scouts", "Non vérifié — invisible pour les recruteurs"],
  'gv_cta': ["وثّق حسابك الآن", "Verify now", "Vérifier maintenant"],
  'gv_cta_again': ["إعادة إرسال التحقق", "Resubmit verification", "Renvoyer la vérification"],
  'gv_edit_relation': [
    "تغيير صلة القرابة يخفي الملف حتى إعادة التحقق.",
    "Changing the relationship hides the profile until it is verified again.",
    "Modifier le lien masque le profil jusqu'à une nouvelle vérification."
  ],
  'gv_reg_done_b': [
    "أُنشئ ملف اللاعب في وضع تجريبي. وثّق حسابك ليظهر الملف للكشافين بعد موافقة الإدارة.",
    "The player profile was created in demo mode. Verify your account so it can be shown to scouts once approved.",
    "Le profil a été créé en mode démo. Vérifiez votre compte pour qu'il soit visible après validation."
  ],
  'n_verify_ok_t': ["تم اعتماد التحقق", "Verification approved", "Vérification approuvée"],
  'n_verify_ok_b': ["ملف {name} أصبح ظاهراً للكشافين.", "{name}'s profile is now visible to scouts.", "Le profil de {name} est maintenant visible."],
  'n_verify_bad_t': ["تم رفض طلب التحقق", "Verification declined", "Vérification refusée"],
  'n_verify_bad_b': ["راجع سبب الرفض في بطاقة {name} ثم أعد الإرسال.", "See the reason on {name}'s card, then resubmit.", "Consultez le motif sur la fiche de {name}, puis renvoyez."],

  // ---------- الإدارة ----------
  'av_title': ["منصة كرة القدم للشباب — الإدارة", "Youth football platform — Admin", "Plateforme football jeunes — Admin"],
  'av_queue': ["قائمة التحقق", "Verification queue", "File de vérification"],
  'av_audit': ["سجل التدقيق", "Audit log", "Journal d'audit"],
  'av_reviewer': ["المُراجِعة", "Reviewer", "Vérificatrice"],
  'av_reviewer_name': ["سارة م. (تجريبي)", "Sara M. (demo)", "Sara M. (démo)"],
  'av_on_duty': ["في الخدمة الآن", "On duty now", "En service"],
  'av_demo_warn': [
    "نموذج تجريبي فقط — جميع الأسماء والبيانات خيالية. لا تُدخل أي بيانات حقيقية أو مستندات فعلية.",
    "Demo only — all names and data are fictional. Do not enter real data or documents.",
    "Démo uniquement — noms et données fictifs. Ne saisissez aucune donnée ni aucun document réel."
  ],
  'av_h1': ["طلبات تحقق أولياء الأمور", "Guardian verification requests", "Demandes de vérification des parents"],
  'av_waiting': ["بانتظار التحقق", "Awaiting verification", "En attente"],
  'av_ok_today': ["تمت الموافقة اليوم", "Approved today", "Approuvées aujourd'hui"],
  'av_bad_today': ["تم الرفض اليوم", "Declined today", "Refusées aujourd'hui"],
  'av_avg': ["متوسط وقت المراجعة", "Average review time", "Temps moyen d'examen"],
  'av_min_sec': ["{m} د {s} ث", "{m}m {s}s", "{m} min {s} s"],
  'av_all': ["الكل", "All", "Toutes"],
  'av_pending': ["قيد الانتظار", "Pending", "En attente"],
  'av_approved': ["تمت الموافقة", "Approved", "Approuvée"],
  'av_rejected': ["مرفوض", "Declined", "Refusée"],
  'av_search': ["ابحث بالاسم أو المدينة…", "Search by name or city…", "Rechercher par nom ou ville…"],
  'av_col_guardian': ["ولي الأمر", "Guardian", "Parent"],
  'av_col_child': ["الطفل", "Child", "Enfant"],
  'av_col_place': ["المدينة / البلد", "City / country", "Ville / pays"],
  'av_col_sent': ["تاريخ الإرسال", "Sent", "Envoyée le"],
  'av_mismatch': ["تنبيه: عدم تطابق", "Alert: mismatch", "Alerte : non-concordance"],
  'av_empty': ["لا توجد طلبات مطابقة.", "No matching requests.", "Aucune demande correspondante."],
  'av_audit_empty': ["لا توجد قرارات مسجّلة بعد.", "No decisions recorded yet.", "Aucune décision enregistrée."],
  'av_deleted_request': ["طلب محذوف", "Deleted request", "Demande supprimée"],
  'av_request': ["طلب التحقق", "Verification request", "Demande de vérification"],
  'av_video': ["فيديو الإقرار", "Consent video", "Vidéo de consentement"],
  'av_video_sim': ["عرض محاكاة — لا يوجد فيديو حقيقي", "Simulated playback — no real video", "Lecture simulée — aucune vidéo réelle"],
  'av_statement': ["النص المطلوب قراءته", "Text to be read", "Texte à lire"],
  'av_doc': ["الوثيقة", "Document", "Document"],
  'av_doc_reveal': ["إظهار التفاصيل", "Show details", "Afficher les détails"],
  'av_doc_hide': ["إخفاء التفاصيل", "Hide details", "Masquer les détails"],
  'av_compare': ["مطابقة البيانات", "Data check", "Contrôle des données"],
  'av_form_name': ["الاسم في النموذج", "Name on the form", "Nom du formulaire"],
  'av_doc_name': ["الاسم في الوثيقة", "Name on the document", "Nom du document"],
  'av_proof': ["إثبات الوصاية", "Proof of guardianship", "Preuve de tutelle"],
  'av_proof_yes': ["مرفق", "Attached", "Jointe"],
  'av_proof_no': ["غير مرفق", "Not attached", "Non jointe"],
  'av_proof_na': ["غير مطلوب (أحد الوالدين)", "Not required (parent)", "Non requise (parent)"],
  'av_check_t': ["قائمة التحقق قبل الاعتماد", "Checks before approval", "Contrôles avant validation"],
  'av_ck_name': ["الاسم في النموذج يخص صاحب الوثيقة نفسه", "The form name belongs to the document holder", "Le nom du formulaire correspond au titulaire du document"],
  'av_ck_face': ["وجه ولي الأمر في الفيديو يطابق صورة الوثيقة", "The face in the video matches the document photo", "Le visage de la vidéo correspond à la photo du document"],
  'av_ck_read': ["قرأ النص كاملاً وبوضوح", "The text was read fully and clearly", "Le texte a été lu entièrement et clairement"],
  'av_ck_alone': ["لا يظهر الطفل ولا بيانات خاصة في الفيديو", "No child or private information appears in the video", "Ni enfant ni donnée privée dans la vidéo"],
  'av_note': ["ملاحظة (اختياري)", "Note (optional)", "Note (facultatif)"],
  'av_approve': ["اعتماد الطلب", "Approve request", "Approuver la demande"],
  'av_reject': ["رفض الطلب", "Decline request", "Refuser la demande"],
  'av_need_checks': ["أكمل قائمة التحقق لتفعيل الاعتماد.", "Complete the checks to enable approval.", "Terminez les contrôles pour activer la validation."],
  'av_reason_q': ["سبب الرفض", "Reason for declining", "Motif du refus"],
  'av_reason_sub': ["يظهر السبب والملاحظة لولي الأمر.", "The guardian will see the reason and the note.", "Le parent verra le motif et la note."],
  'rr_mismatch': ["عدم تطابق الاسم", "Name mismatch", "Nom non concordant"],
  'rr_doc_unclear': ["الوثيقة غير واضحة", "Document is unclear", "Document illisible"],
  'rr_video_unclear': ["الفيديو أو الصوت غير واضح", "Video or audio is unclear", "Vidéo ou son peu clair"],
  'rr_statement': ["لم يُقرأ النص كاملاً", "Text was not read in full", "Texte non lu en entier"],
  'rr_no_proof': ["ينقص إثبات الوصاية", "Proof of guardianship is missing", "Preuve de tutelle manquante"],
  'rr_other': ["سبب آخر", "Other reason", "Autre motif"],
  'av_done_ok': ["تم اعتماد الطلب {id}.", "Request {id} approved.", "Demande {id} approuvée."],
  'av_done_bad': ["تم رفض الطلب {id}.", "Request {id} declined.", "Demande {id} refusée."],
  'av_reviewed_at': ["تاريخ القرار", "Decision date", "Date de décision"],

  // ---------- بيانات تجريبية (أسماء خيالية) ----------
  'c_fr': ["فرنسا", "France", "France"],
  'city_tunis': ["تونس", "Tunis", "Tunis"],
  'city_lyon': ["ليون", "Lyon", "Lyon"],
  'city_algiers': ["الجزائر", "Algiers", "Alger"],
  'city_oran': ["وهران", "Oran", "Oran"],
  'vn_karim': ["كريم بنعلي", "Karim Benali", "Karim Benali"],
  'vn_karim_doc': ["كريم بن علال", "Karim Ben Allal", "Karim Ben Allal"],
  'vn_salma': ["سلمى حداد", "Salma Haddad", "Salma Haddad"],
  'vn_omar': ["عمر فاروق", "Omar Farouk", "Omar Farouk"],
  'vn_marie': ["ماري دوبون", "Marie Dupont", "Marie Dupont"],
  'vn_nadia': ["نادية الشريف", "Nadia Cherif", "Nadia Cherif"],
  'vn_nadia_doc': ["نادية شرفي", "Nadia Charfi", "Nadia Charfi"],
  'vn_youssef': ["يوسف العمراني", "Youssef El Amrani", "Youssef El Amrani"],
  'vn_fatima': ["فاطمة الزهراء بن عمر", "Fatima Zahra Benomar", "Fatima Zahra Benomar"],
  'vn_hassan': ["حسن ندياي", "Hassan Ndiaye", "Hassan Ndiaye"],
  'vc_yassine': ["ياسين", "Yassine", "Yassine"],
  'vc_adam': ["آدم", "Adam", "Adam"],
  'vc_nour': ["نور", "Nour", "Nour"],
  'vc_luca': ["لوكا", "Luca", "Luca"],
  'vc_rayan': ["ريان", "Rayan", "Rayan"],
  'vc_elias': ["إلياس", "Elias", "Elias"],
  'vc_sofia': ["صوفيا", "Sofia", "Sofia"],
  'vc_moussa': ["موسى", "Moussa", "Moussa"],
};
