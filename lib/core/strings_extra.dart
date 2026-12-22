// نصوص الصفحات الجديدة بثلاث لغات: [العربية, English, Français]
// لوحة الكشّاف • الأندية (قريباً) • السياسات القانونية • سياسات المستخدمين

const Map<String, List<String>> kStringsExtra = {
  // ---------- روابط التنقل ----------
  'nav_scout_dashboard': ["لوحة الكشّاف", "Scout dashboard", "Espace recruteur"],
  'nav_clubs': ["للأندية — قريباً", "For clubs — soon", "Clubs — bientôt"],
  'nav_legal': ["السياسات القانونية", "Legal policies", "Mentions légales"],
  'nav_user_policies': ["سياسات المستخدمين", "User policies", "Politiques utilisateurs"],

  // ---------- لوحة الكشّاف ----------
  'sd_demo_only': ["نسخة تجريبية فقط", "Demo only", "Démo uniquement"],
  'sd_search_hint': ["ابحث عن لاعبين ومراكز ومدن…", "Search players, positions, cities…", "Rechercher joueurs, postes, villes…"],
  'sd_main_menu': ["القائمة الرئيسية", "Main menu", "Menu principal"],
  'sd_overview': ["نظرة عامة", "Overview", "Vue d'ensemble"],
  'sd_search_players': ["البحث عن لاعبين", "Find players", "Rechercher des joueurs"],
  'sd_saved_players': ["اللاعبون المحفوظون", "Saved players", "Joueurs enregistrés"],
  'sd_contact_requests': ["طلبات التواصل", "Contact requests", "Demandes de contact"],
  'sd_sent_requests': ["الطلبات المرسلة", "Sent requests", "Demandes envoyées"],
  'sd_communication': ["التواصل", "Communication", "Communication"],
  'sd_mail': ["البريد", "Mail", "Messagerie"],
  'sd_inbox': ["الوارد", "Inbox", "Reçus"],
  'sd_outbox': ["الصادر", "Sent", "Envoyés"],
  'sd_notifications': ["الإشعارات", "Notifications", "Notifications"],
  'sd_settings': ["الإعدادات", "Settings", "Paramètres"],
  'sd_privacy': ["حماية الخصوصية", "Privacy protection", "Protection de la vie privée"],
  'sd_privacy_note': [
    "لا يظهر التواصل إلا بعد قبول ولي الأمر.",
    "Contact is shown only after the parent accepts.",
    "Le contact n'apparaît qu'après l'accord du parent."
  ],
  'sd_north_africa': ["شمال أفريقيا", "North Africa", "Afrique du Nord"],
  'sd_welcome': [
    "مرحباً بعودتك، {name} — إليك ما يحتاج انتباهك اليوم.",
    "Welcome back, {name} — here's what needs your attention today.",
    "Bon retour, {name} — voici ce qui demande votre attention aujourd'hui."
  ],
  'sd_my_activity': ["نشاطي", "My activity", "Mon activité"],
  'sd_activity_glance': ["نشاطك في لمحة", "Your activity at a glance", "Votre activité en bref"],
  'sd_stat_saved': ["لاعبون محفوظون", "Saved players", "Joueurs enregistrés"],
  'sd_stat_sent': ["طلبات مرسلة", "Requests sent", "Demandes envoyées"],
  'sd_stat_accepted': ["مقبولة", "Accepted", "Acceptées"],
  'sd_stat_views': ["مشاهدات الملف", "Profile views", "Vues du profil"],
  'sd_req_status': ["حالة طلبات التواصل", "Contact request status", "Statut des demandes"],
  'sd_accept_rate': ["معدل القبول", "Acceptance rate", "Taux d'acceptation"],
  'sd_accepted': ["مقبولة", "Accepted", "Acceptée"],
  'sd_pending': ["قيد الانتظار", "Pending", "En attente"],
  'sd_rejected': ["مرفوضة", "Declined", "Refusée"],
  'sd_this_week': ["نشاطي هذا الأسبوع", "My activity this week", "Mon activité cette semaine"],
  'sd_searches': ["عمليات بحث", "Searches", "Recherches"],
  'sd_views': ["مشاهدات", "Views", "Vues"],
  'sd_saves': ["حفظ", "Saves", "Enregistrements"],
  'sd_more_active': [
    "أنت أكثر نشاطاً بنسبة {n}% من الأسبوع الماضي.",
    "You're {n}% more active than last week.",
    "Vous êtes {n}% plus actif que la semaine dernière."
  ],
  'sd_suggested': ["لاعبون مقترحون لك", "Suggested players", "Joueurs suggérés"],
  'sd_view_all': ["عرض الكل", "View all", "Tout voir"],
  'sd_saved': ["محفوظ", "Saved", "Enregistré"],
  'sd_latest_alerts': ["أحدث الإشعارات", "Latest notifications", "Dernières notifications"],
  'sd_alerts_today': ["لديك {n} إشعارات جديدة اليوم.", "You have {n} new notifications today.", "Vous avez {n} nouvelles notifications aujourd'hui."],
  'sd_tasks_done': ["المهام المنجزة", "Tasks completed", "Tâches terminées"],
  'sd_al_accepted_t': ["تم قبول طلب من ولي أمر", "A parent accepted your request", "Un parent a accepté votre demande"],
  'sd_al_accepted_b': ["وافق ولي الأمر على طلب التواصل.", "A parent accepted your contact request.", "Un parent a accepté votre demande de contact."],
  'sd_al_rejected_t': ["تم رفض طلب", "A request was declined", "Une demande a été refusée"],
  'sd_al_rejected_b': ["لم تتم مشاركة أي بيانات تواصل.", "No contact details were shared.", "Aucune coordonnée n'a été partagée."],
  'sd_al_match_t': ["لاعب جديد في مركزك", "New player in your position", "Nouveau joueur à votre poste"],
  'sd_al_match_b': ["ملف لاعب وسط يطابق بحثك المحفوظ.", "A midfielder profile matches your saved search.", "Un profil de milieu correspond à votre recherche enregistrée."],
  'sd_time_2h': ["قبل ساعتين", "2h ago", "il y a 2 h"],
  'sd_time_5h': ["قبل 5 ساعات", "5h ago", "il y a 5 h"],
  'sd_time_yesterday': ["أمس", "Yesterday", "Hier"],
  'sd_no_saved': [
    "لا يوجد لاعبون محفوظون بعد. احفظ لاعبين من البحث أو من ملفاتهم.",
    "No saved players yet. Save players from search or from their profiles.",
    "Aucun joueur enregistré. Enregistrez des joueurs depuis la recherche ou leur profil."
  ],
  'sd_no_sent': [
    "لم ترسل أي طلب تواصل بعد. أرسل الطلب من ملف اللاعب.",
    "You haven't sent any contact request yet. Send one from a player's profile.",
    "Aucune demande envoyée. Envoyez-en une depuis le profil d'un joueur."
  ],
  'sd_mail_note': [
    "رسائل تجريبية — لا توجد رسائل مباشرة مع اللاعبين على هذه المنصة.",
    "Demo messages — there is no direct messaging with players on this platform.",
    "Messages de démo — aucune messagerie directe avec les joueurs sur cette plateforme."
  ],
  'sd_from_admin': ["من: إدارة المنصة", "From: Platform team", "De : Équipe de la plateforme"],
  'sd_from_platform': ["من: إشعارات المنصة", "From: Platform notifications", "De : Notifications"],
  'sd_to_admin': ["إلى: إدارة المنصة", "To: Platform team", "À : Équipe de la plateforme"],
  'sd_m1_s': ["تم تفعيل حسابك ككشّاف", "Your scout account is active", "Votre compte recruteur est actif"],
  'sd_m1_b': [
    "اكتملت مراجعة حسابك. تذكّر: كل تواصل يمر عبر ولي الأمر.",
    "Your account review is complete. Remember: all contact goes through the parent.",
    "La vérification de votre compte est terminée. Rappel : tout contact passe par le parent."
  ],
  'sd_m2_s': ["تم قبول طلب تواصل", "A contact request was accepted", "Une demande de contact a été acceptée"],
  'sd_m2_b': [
    "شارك ولي الأمر بيانات التواصل (عنصر نائب في النسخة التجريبية).",
    "The parent shared contact details (placeholder in the demo).",
    "Le parent a partagé ses coordonnées (exemple dans la démo)."
  ],
  'sd_m3_s': ["استفسار عن آلية التحقق", "Question about verification", "Question sur la vérification"],
  'sd_m3_b': [
    "أرغب في معرفة المستندات المطلوبة لتجديد التحقق السنوي.",
    "I'd like to know which documents are needed for the annual verification renewal.",
    "Je souhaite savoir quels documents sont nécessaires pour le renouvellement annuel."
  ],
  'sd_set_email': ["تنبيهات البريد الإلكتروني", "Email alerts", "Alertes par e-mail"],
  'sd_set_match': ["تنبيه عند ظهور لاعب يطابق بحثي", "Alert me when a player matches my search", "M'alerter quand un joueur correspond à ma recherche"],
  'sd_footer_demo': [
    "نموذج تجريبي — لا توجد بيانات حقيقية لأطفال ولا حسابات حقيقية.",
    "Demo prototype — no real children's data and no real accounts.",
    "Prototype de démo — aucune donnée réelle d'enfant ni compte réel."
  ],
  'sd_first_names': ["أسماء أولى فقط في العرض التجريبي", "First names only in the demo", "Prénoms uniquement dans la démo"],

  // ---------- الأندية — قريباً ----------
  'cl_brand': ["مواهب الشباب", "Youth Talent", "Jeunes Talents"],
  'cl_coming_soon': ["قريباً", "Coming Soon", "Bientôt"],
  'cl_nav_home': ["الرئيسية", "Home", "Accueil"],
  'cl_for_parents': ["لأولياء الأمور", "For Parents", "Pour les parents"],
  'cl_for_scouts': ["للكشّافين", "For Scouts", "Pour les recruteurs"],
  'cl_for_clubs': ["للأندية", "For Clubs", "Pour les clubs"],
  'cl_for_clubs_soon': ["للأندية — قريباً", "For Clubs — Coming Soon", "Pour les clubs — Bientôt"],
  'cl_not_account': ["ليس حساباً", "NOT AN ACCOUNT", "PAS UN COMPTE"],
  'cl_hero_title': ["للأندية — قريباً", "For Clubs — Coming Soon", "Pour les clubs — Bientôt"],
  'cl_hero_body': [
    "نبني أكبر قاعدة موثّقة لمواهب الناشئين في الدول العربية والأفريقية. لن تُفتح شراكات الأندية إلا بعد الوصول إلى العدد المستهدف من اللاعبين الموثّقين.",
    "We are building the largest verified youth talent base in Arab & African countries. Club partnerships will open only after we reach our target number of verified players.",
    "Nous construisons la plus grande base vérifiée de jeunes talents des pays arabes et africains. Les partenariats clubs n'ouvriront qu'une fois notre objectif de joueurs vérifiés atteint."
  ],
  'cl_chip_verified': ["اللاعبون الموثّقون أولاً", "Verified players first", "Joueurs vérifiés d'abord"],
  'cl_chip_ages': ["الأعمار 11–16", "Ages 11–16", "11–16 ans"],
  'cl_chip_parent': ["التواصل بموافقة ولي الأمر فقط", "Parent-approved contact only", "Contact approuvé par le parent uniquement"],
  'cl_notify_cta': ["أبلغني عند فتح الشراكات", "Notify Me When Partnerships Open", "Me prévenir à l'ouverture des partenariats"],
  'cl_band_1': ["11–16 • الدول العربية والأفريقية", "11–16 • ARAB & AFRICAN COUNTRIES", "11–16 • PAYS ARABES ET AFRICAINS"],
  'cl_band_2': ["الموثّقون أولاً • الأندية لاحقاً", "VERIFIED FIRST • CLUBS LATER", "VÉRIFIÉS D'ABORD • CLUBS ENSUITE"],
  'cl_msg_parents': ["رسالة لأولياء الأمور", "Message for parents", "Message aux parents"],
  'cl_parents_title': ["لأولياء الأمور: لماذا يهمّ هذا طفلك", "For Parents: Why this matters for your child", "Parents : pourquoi c'est important pour votre enfant"],
  'cl_p1_t': ["اللاعبون الموثّقون أولاً", "Verified players first", "Joueurs vérifiés d'abord"],
  'cl_p1_b': [
    "يُتحقق من كل لاعب ناشئ عبر ولي أمره قبل أن يصبح جزءاً من قاعدة المواهب.",
    "Every young player is verified through a parent before they can be part of the talent base.",
    "Chaque jeune joueur est vérifié via un parent avant de rejoindre la base de talents."
  ],
  'cl_p2_t': ["الأندية بعد الوصول إلى العدد الكافي", "Clubs come after critical mass", "Les clubs viennent après la masse critique"],
  'cl_p2_b': [
    "لن يُفتح وصول الأندية إلا عند وجود عدد كافٍ من اللاعبين الموثّقين لتكون المنصة عادلة ومفيدة.",
    "Club access opens only when enough verified players are present to make the platform fair and useful.",
    "L'accès des clubs n'ouvrira que lorsque suffisamment de joueurs vérifiés seront présents."
  ],
  'cl_p3_t': ["لن تُقبل إلا الأندية الموثّقة", "Only verified clubs will be accepted", "Seuls les clubs vérifiés seront acceptés"],
  'cl_p3_b': [
    "عند فتح الشراكات ستُراجَع الأندية ويُتحقق منها قبل أي تعارف.",
    "When partnerships open, clubs will be reviewed and verified before any introduction is made.",
    "À l'ouverture, les clubs seront examinés et vérifiés avant toute mise en relation."
  ],
  'cl_parents_note': [
    "لا يمكن لأي نادٍ التواصل مع طفلك مباشرة — فقط عبر موافقة ولي الأمر.",
    "No club can contact your child directly — only via parent approval.",
    "Aucun club ne peut contacter votre enfant directement — uniquement avec l'accord du parent."
  ],
  'cl_msg_clubs': ["رسالة للأندية", "Message for clubs", "Message aux clubs"],
  'cl_clubs_title': ["للأندية: لم نفتح الشراكات بعد", "For Clubs: We are not opening partnerships yet", "Clubs : les partenariats ne sont pas encore ouverts"],
  'cl_c1_t': ["نركّز أولاً على بناء لاعبين موثّقين", "We focus first on building verified players", "Nous construisons d'abord une base de joueurs vérifiés"],
  'cl_c1_b': [
    "الجودة والثقة قبل الحجم. يجب أن تكون قاعدة المواهب حقيقية وموثّقة وبموافقة أولياء الأمور.",
    "Quality and trust come before scale. The talent base must be real, verified, and parent-approved.",
    "La qualité et la confiance avant le volume. La base doit être réelle, vérifiée et approuvée par les parents."
  ],
  'cl_c2_t': ["لا نقبل تسجيلاً مفتوحاً للأندية", "We do not accept open club registration", "Pas d'inscription ouverte pour les clubs"],
  'cl_c2_b': [
    "لا يوجد حساب للأندية ولا لوحة تحكم ولا تسجيل مفتوح في هذه المرحلة.",
    "There is no club account, dashboard, or open registration at this stage.",
    "Il n'y a ni compte club, ni tableau de bord, ni inscription ouverte à ce stade."
  ],
  'cl_c3_t': ["سنتواصل مع أندية مختارة عند فتح الشراكات", "We will contact selected clubs when partnerships open", "Nous contacterons des clubs sélectionnés à l'ouverture"],
  'cl_c3_b': [
    "عندما يحين الوقت سنتواصل مع أندية مختارة تناسب المرحلة التجريبية.",
    "When the time is right, we will reach out to selected clubs that fit the pilot.",
    "Le moment venu, nous contacterons des clubs sélectionnés adaptés au pilote."
  ],
  'cl_c4_t': ["لا رسوم ولا التزام خلال المرحلة التجريبية", "No fees, no obligation during pilot", "Ni frais ni engagement pendant le pilote"],
  'cl_c4_b': [
    "تسجيل الاهتمام لا يترتب عليه أي دفع أو عقد أو التزام.",
    "Leaving your interest creates no payment, contract, or commitment.",
    "Manifester votre intérêt n'entraîne aucun paiement, contrat ni engagement."
  ],
  'cl_interest_only': [
    "اهتمام فقط · بلا حساب · بلا رسوم · بلا التزام",
    "Interest only · No account · No fees · No obligation",
    "Intérêt uniquement · Sans compte · Sans frais · Sans engagement"
  ],
  'cl_how_kicker': ["كيف سيعمل لاحقاً", "How it will work later", "Comment cela fonctionnera"],
  'cl_how_title': ["ترتيب مدروس مبني على الثقة", "A careful order, built on trust", "Un ordre réfléchi, fondé sur la confiance"],
  'cl_s1_t': ["لاعبون يوثّقهم أولياء الأمور", "Players verified by parents", "Joueurs vérifiés par les parents"],
  'cl_s1_b': [
    "يؤكد أولياء الأمور الهوية والفئة العمرية والموافقة لكل لاعب ناشئ.",
    "Parents confirm identity, age group, and consent for each young player.",
    "Les parents confirment l'identité, la tranche d'âge et le consentement de chaque joueur."
  ],
  'cl_s2_t': ["الوصول إلى حضور واسع", "High presence reached", "Forte présence atteinte"],
  'cl_s2_b': [
    "تنمو قاعدة المواهب الموثّقة في الدول العربية والأفريقية.",
    "The verified talent base grows across Arab & African countries.",
    "La base de talents vérifiés grandit dans les pays arabes et africains."
  ],
  'cl_s3_t': ["دعوة أندية موثّقة مختارة", "Selected verified clubs invited", "Invitation de clubs vérifiés sélectionnés"],
  'cl_s3_b': [
    "تُدعى أندية مختارة ويُتحقق منها قبل بدء أي تعارف.",
    "Selected clubs are invited and verified before any introductions begin.",
    "Des clubs sélectionnés sont invités et vérifiés avant toute mise en relation."
  ],
  'cl_next': ["التالي", "NEXT", "SUITE"],
  'cl_form_kicker': ["نموذج اهتمام — ليس تسجيلاً", "Interest form — not registration", "Formulaire d'intérêt — pas une inscription"],
  'cl_form_title': [
    "سجّل اهتمامك — سنُبلغك عند فتح الشراكات",
    "Leave your interest — We will notify you when partnerships open",
    "Manifestez votre intérêt — nous vous préviendrons à l'ouverture"
  ],
  'cl_form_body': [
    "هذا النموذج لا يُنشئ حساباً. يسجّل اهتمامك فقط لنُبلغك عند فتح الشراكات.",
    "This form does not create an account. It only records your interest so we can notify you when partnerships open.",
    "Ce formulaire ne crée pas de compte. Il enregistre seulement votre intérêt pour vous prévenir."
  ],
  'cl_f_club': ["اسم النادي", "Club Name", "Nom du club"],
  'cl_f_contact': ["اسم الشخص المسؤول", "Contact Person Name", "Nom de la personne à contacter"],
  'cl_f_email': ["البريد الإلكتروني للعمل", "Work Email", "E-mail professionnel"],
  'cl_f_message': ["رسالة", "Message", "Message"],
  'cl_optional': ["(اختياري)", "(Optional)", "(Facultatif)"],
  'cl_f_message_hint': [
    "أخبرنا عن ناديك أو الفئات العمرية أو المنطقة…",
    "Tell us about your club, age groups, or region…",
    "Parlez-nous de votre club, des catégories d'âge ou de la région…"
  ],
  'cl_required': ["هذا الحقل مطلوب", "This field is required", "Ce champ est obligatoire"],
  'cl_bad_email': ["أدخل بريداً إلكترونياً صحيحاً", "Enter a valid email", "Saisissez un e-mail valide"],
  'cl_done_t': ["تم تسجيل اهتمامك", "Your interest is recorded", "Votre intérêt est enregistré"],
  'cl_done_b': [
    "شكراً لك. لم يُنشأ أي حساب. سنتواصل معك عند فتح الشراكات للأندية الموثّقة.",
    "Thank you. No account was created. We will contact you when partnerships open to verified clubs.",
    "Merci. Aucun compte n'a été créé. Nous vous contacterons à l'ouverture des partenariats."
  ],
  'cl_send_another': ["إرسال اهتمام آخر", "Send another", "Envoyer un autre"],
  'cl_footer_about': [
    "منصة لمواهب كرة القدم للناشئين من 11 إلى 16 سنة.",
    "A youth football talent platform for ages 11–16.",
    "Une plateforme de jeunes talents du football pour les 11–16 ans."
  ],
  'cl_admin_title': ["اهتمامات الأندية", "Club interests", "Intérêts des clubs"],
  'cl_admin_empty': ["لا توجد اهتمامات أندية بعد.", "No club interests yet.", "Aucun intérêt de club pour l'instant."],

  // ---------- السياسات القانونية ----------
  'lg_brand': ["منصة المواهب", "Talent platform", "Plateforme de talents"],
  'lg_brand_sub': ["السياسات القانونية", "Legal policies", "Mentions légales"],
  'lg_nav_home': ["الرئيسية", "Home", "Accueil"],
  'lg_kicker': [
    "منصة مواهب كرة القدم للشباب · 11–16 سنة",
    "Youth football talent platform · Ages 11–16",
    "Plateforme de jeunes talents du football · 11–16 ans"
  ],
  'lg_title': ["سياسات تحمي اللاعب أولاً", "Policies that protect the player first", "Des politiques qui protègent d'abord le joueur"],
  'lg_body': [
    "وثائق واضحة لعائلات اللاعبين والكشافين في الدول العربية والأفريقية. التسجيل بيد ولي الأمر فقط، ولا تظهر أي بيانات تعرّف الطفل علناً.",
    "Clear documents for players' families and scouts in Arab and African countries. Registration is by the parent only, and no data identifying the child is shown publicly.",
    "Des documents clairs pour les familles et les recruteurs des pays arabes et africains. L'inscription se fait uniquement par le parent et aucune donnée identifiant l'enfant n'est publique."
  ],
  'lg_read': ["قراءة الوثيقة", "Read document", "Lire le document"],
  'lg_for_parents': ["مصممة لأولياء الأمور", "Designed for parents", "Conçu pour les parents"],
  'lg_aside_body': [
    "كل حق من حقوق البيانات يمارسه ولي الأمر نيابة عن اللاعب القاصر. لا يمكن للطفل التسجيل أو الموافقة أو التواصل مباشرة.",
    "Every data right is exercised by the parent on behalf of the minor player. A child cannot register, consent or communicate directly.",
    "Chaque droit sur les données est exercé par le parent au nom du joueur mineur. L'enfant ne peut ni s'inscrire, ni consentir, ni communiquer directement."
  ],
  'lg_draft': ["مسودة تجريبية", "Demo draft", "Brouillon de démo"],
  'lg_disclaimer': [
    "هذه مسودة عرض تجريبية وليست استشارة قانونية. يجب مراجعتها واعتمادها من محامٍ قبل النشر أو الاستخدام.",
    "This is a demo draft, not legal advice. It must be reviewed and approved by a lawyer before publishing or use.",
    "Ceci est un brouillon de démo et non un avis juridique. Il doit être revu et validé par un avocat avant toute publication ou utilisation."
  ],
  'lg_choose': ["اختر وثيقة لقراءتها كاملة", "Choose a document to read in full", "Choisissez un document à lire en entier"],
  'lg_legal_doc': ["وثيقة قانونية", "Legal document", "Document juridique"],
  'lg_doc_n': ["الوثيقة {n}", "Document {n}", "Document {n}"],
  'lg_updated': ["آخر تحديث: 1 يناير 2026", "Last updated: 1 January 2026", "Dernière mise à jour : 1er janvier 2026"],
  'lg_n_sections': ["{n} قسماً", "{n} sections", "{n} sections"],
  'lg_guarantees': ["أهم الضمانات باختصار", "Key safeguards at a glance", "Les garanties essentielles"],
  'lg_g1': ["الاسم الأول فقط للاعب", "Player's first name only", "Prénom du joueur uniquement"],
  'lg_g2': ["لا يتواصل أحد مباشرة مع الطفل", "No one contacts the child directly", "Personne ne contacte l'enfant directement"],
  'lg_g3': ["لا إعلانات موجّهة للقاصرين", "No ads targeted at minors", "Aucune publicité ciblant les mineurs"],
  'lg_g4': ["حذف كامل عند الطلب", "Full deletion on request", "Suppression complète sur demande"],
  'lg_contact_t': ["للاستفسار عن السياسات", "Questions about the policies", "Questions sur les politiques"],
  'lg_contact_b': [
    "يُرسل ولي الأمر أي طلب متعلق ببيانات اللاعب عبر القناة الرسمية المعتمدة للمنصة، مع ذكر الاسم الأول للاعب وتاريخ التسجيل فقط.",
    "The parent sends any request about the player's data through the platform's official channel, giving only the player's first name and registration date.",
    "Le parent envoie toute demande concernant les données du joueur via le canal officiel de la plateforme, en indiquant seulement le prénom et la date d'inscription."
  ],
  'lg_footer': ["السياسات القانونية · حماية القاصرين أولاً", "Legal policies · Protecting minors first", "Mentions légales · La protection des mineurs d'abord"],
  'lg_all_docs': ["كل الوثائق", "All documents", "Tous les documents"],
  'lg_next_doc': ["الوثيقة التالية", "Next document", "Document suivant"],
  'lg_privacy_short': ["سياسة الخصوصية", "Privacy policy", "Confidentialité"],
  'lg_terms_short': ["شروط الاستخدام", "Terms of use", "Conditions d'utilisation"],
  'lg_ahkam_short': ["الأحكام والشروط", "General provisions", "Dispositions générales"],

  // ---------- سياسات المستخدمين ----------
  'upol_brand': ["مواهب كرة القدم للناشئين", "Youth Football Talent", "Jeunes talents du football"],
  'upol_title': ["سياسات المستخدمين", "User policies", "Politiques utilisateurs"],
  'upol_draft': ["مسودة تجريبية —", "Demo draft —", "Brouillon de démo —"],
  'upol_body': [
    "قواعد واضحة لأولياء الأمور والكشّافين واللاعبين الناشئين. معيار واحد مشترك للسلامة والصدق والتقييم العادل على المنصة.",
    "Clear rules for parents, scouts and young players. One shared standard for safety, honesty and fair evaluation on the platform.",
    "Des règles claires pour les parents, les recruteurs et les jeunes joueurs. Une norme commune de sécurité, d'honnêteté et d'évaluation équitable."
  ],
  'upol_updated_label': ["آخر تحديث", "Last updated", "Dernière mise à jour"],
  'upol_date': ["12 مايو 2026", "12 May 2026", "12 mai 2026"],
  'upol_ages': ["الأعمار 11–16", "Ages 11–16", "11–16 ans"],
  'upol_region': ["الدول العربية والأفريقية", "Arab & African countries", "Pays arabes et africains"],
  'upol_draft_body': [
    "هذه مسودة تجريبية للعرض فقط. وهي ليست استشارة قانونية، ولا تُغني عن المراجعة القانونية المتخصصة قبل الإطلاق.",
    "This is a demo draft for presentation only. It is not legal advice and does not replace specialised legal review before launch.",
    "Ce brouillon sert uniquement à la démonstration. Ce n'est pas un avis juridique et il ne remplace pas une revue juridique avant le lancement."
  ],
  'upol_applies': ["تنطبق على:", "Applies to:", "S'applique à :"],
  'upol_contents': ["المحتويات", "Contents", "Sommaire"],
  'upol_in_policy': ["في هذه السياسة", "In this policy", "Dans cette politique"],
  'upol_how_t': ["كيفية استخدام هذه الصفحة", "How to use this page", "Comment utiliser cette page"],
  'upol_how_1': ["اختر سياسة واحدة في كل مرة.", "Choose one policy at a time.", "Choisissez une politique à la fois."],
  'upol_how_2': ["استخدم المحتويات للتنقل داخل السياسة.", "Use the contents to move within the policy.", "Utilisez le sommaire pour naviguer."],
  'upol_how_3': [
    "يوافق ولي الأمر على كل خطوة للاعب دون سن 18 عامًا.",
    "The parent approves every step for a player under 18.",
    "Le parent approuve chaque étape pour un joueur de moins de 18 ans."
  ],
  'upol_scope': ["الأعمار 11–16 · الدول العربية والأفريقية", "Ages 11–16 · Arab & African countries", "11–16 ans · Pays arabes et africains"],
  'upol_footer_l': ["معيار مشترك لكرة قدم آمنة للناشئين.", "A shared standard for safe youth football.", "Une norme commune pour un football des jeunes sûr."],
  'upol_footer_note': [
    "إذا تعارض أي بند في هذه الصفحة مع القانون المحلي، يُطبَّق القانون المحلي. ويبقى ولي الأمر مسؤولًا عن مشاركة الطفل.",
    "If any clause on this page conflicts with local law, local law applies. The parent remains responsible for the child's participation.",
    "Si une clause de cette page contredit la loi locale, la loi locale s'applique. Le parent reste responsable de la participation de l'enfant."
  ],
  'upol_parent_link': ["اقرأ سياسة ولي الأمر", "Read the parent policy", "Lire la politique parent"],

  // ---------- إضافة موهبة وصلة القرابة ----------
  'rel_grandfather': ["الجد", "Grandfather", "Grand-père"],
  'rel_grandmother': ["الجدة", "Grandmother", "Grand-mère"],
  'rel_uncle_paternal': ["العم", "Paternal uncle", "Oncle paternel"],
  'rel_aunt_paternal': ["العمة", "Paternal aunt", "Tante paternelle"],
  'rel_uncle_maternal': ["الخال", "Maternal uncle", "Oncle maternel"],
  'rel_aunt_maternal': ["الخالة", "Maternal aunt", "Tante maternelle"],
  'rel_brother': ["الأخ (بالغ)", "Brother (adult)", "Frère (majeur)"],
  'rel_sister': ["الأخت (بالغة)", "Sister (adult)", "Sœur (majeure)"],
  'rel_guardian': ["وصي قانوني", "Legal guardian", "Tuteur légal"],
  'rel_other': ["أخرى", "Other", "Autre"],
  'at_title': ["إضافة موهبة", "Add a talent", "Ajouter un talent"],
  'at_sub': [
    "حدّد علاقتك بالموهبة ثم أدخل بياناتها الرياضية. يظهر الاسم الأول فقط.",
    "Choose your relationship to the talent, then enter their football details. Only the first name is shown.",
    "Indiquez votre lien avec le talent, puis ses informations sportives. Seul le prénom est affiché."
  ],
  'at_relation_q': ["ما علاقتك بالموهبة؟", "What is your relationship to the talent?", "Quel est votre lien avec le talent ?"],
  'at_relation_sub': [
    "أب، أم، جد، عم، خال… اختر صلة القرابة الصحيحة.",
    "Father, mother, grandfather, uncle… choose the correct relationship.",
    "Père, mère, grand-père, oncle… choisissez le bon lien."
  ],
  'at_other_relation': ["حدّد صلة القرابة", "Specify the relationship", "Précisez le lien"],
  'at_other_hint': ["مثال: ابن العم، زوج الأم…", "e.g. cousin, stepfather…", "ex. : cousin, beau-père…"],
  'at_proof_note': [
    "لغير الأب والأم: يُطلب إثبات وصاية أو موافقة مكتوبة من الأب أو الأم قبل نشر الملف.",
    "For anyone other than the father or mother: proof of guardianship or written consent from a parent is required before the profile is published.",
    "Hors père et mère : une preuve de tutelle ou l'accord écrit d'un parent est requis avant la publication du profil."
  ],
  'at_talent_info': ["بيانات الموهبة", "Talent details", "Informations du talent"],
  'at_consent_guardian': [
    "أؤكد أنني الأب أو الأم، أو أن لدي وصاية قانونية أو موافقة أحدهما",
    "I confirm I am the father or mother, or have legal guardianship or a parent's consent",
    "Je confirme être le père ou la mère, ou avoir la tutelle légale ou l'accord d'un parent"
  ],
  'at_submit': ["إضافة الموهبة", "Add talent", "Ajouter le talent"],
  'at_added': ["تمت إضافة {name} إلى مواهبك.", "{name} was added to your talents.", "{name} a été ajouté à vos talents."],
  'at_your_relation': ["علاقتك", "Your relation", "Votre lien"],
  'at_proof_pending': ["بانتظار إثبات الوصاية", "Guardianship proof pending", "Preuve de tutelle en attente"],

  // ---------- رفع فيديو حقيقي ----------
  'vu_minutes': ["2–3 دقائق", "2–3 minutes", "2–3 minutes"],
  'vu_all_formats': ["كل الصيغ", "All formats", "Tous formats"],
  'vu_reading': ["جارٍ قراءة الفيديو…", "Reading the video…", "Lecture de la vidéo…"],
  'vu_read_failed': [
    "هذا الجهاز أو المتصفح لا يستطيع تشغيل صيغة هذا الفيديو. حوّله إلى MP4 أو اختر مقطعاً آخر.",
    "This device or browser cannot play this video's format. Convert it to MP4 or choose another clip.",
    "Cet appareil ou navigateur ne peut pas lire ce format. Convertissez la vidéo en MP4 ou choisissez-en une autre."
  ],
  'vu_save_failed': [
    "تعذّر حفظ الفيديو على هذا الجهاز. تأكد من وجود مساحة كافية ثم أعد المحاولة.",
    "The video could not be saved on this device. Check free space and try again.",
    "La vidéo n'a pas pu être enregistrée. Vérifiez l'espace libre et réessayez."
  ],
  'vu_play_failed': [
    "تعذّر تشغيل الفيديو. قد يكون الملف حُذف من هذا الجهاز.",
    "The video could not be played. The file may have been removed from this device.",
    "Lecture impossible. Le fichier a peut-être été supprimé de cet appareil."
  ],
  'vu_bad_size': ["الحجم أكبر من 100 ميجابايت", "The file is larger than 100 MB", "Le fichier dépasse 100 Mo"],
  'vu_bad_duration': ["المدة ليست بين دقيقتين و3 دقائق", "Length is not between 2 and 3 minutes", "La durée n'est pas entre 2 et 3 minutes"],
};
