import 'policy_content.dart' show PolicySection;

/// ملخص قواعد حماية القاصرين بثلاث لغات — ليس نصاً رسمياً ولا استشارة قانونية.
/// المصدر: لوائح أوضاع وانتقالات اللاعبين (RSTP) إصدار يناير 2027، المواد 19 و19 مكرر و19 ثالثاً،
/// ولوائح وكلاء كرة القدم (FFAR) المادة 13. راجعه مع كل إصدار جديد ثم غيّر [fifaVersion]
/// ليُطلب الإقرار من جديد.
const fifaPolicy = 'fifa_minors';
const fifaVersion = '2027-01';

/// (مفتاح العنوان، الرابط)
const fifaLinks = [
  ('ff_src1', 'https://inside.fifa.com/news/comprehensive-explanatory-notes-2027-amendments-rstp'),
  ('ff_src2', 'https://inside.fifa.com/legal/news/new-edition-guide-submitting-minor-application'),
  ('ff_src3', 'https://inside.fifa.com/transfer-system/agents/education/representation-of-minors'),
];

List<PolicySection> fifaSections(String lang) => _content[lang] ?? _content['ar']!;

typedef _S = PolicySection;

const Map<String, List<PolicySection>> _content = {
  'ar': [
    _S("1. المادة 19 — الانتقال الدولي", "القاعدة: لا انتقال دولي للاعب قبل 18 سنة. وينطبق ذلك أيضاً على أول تسجيل لطفل في بلد لا يحمل جنسيته ولم يُقم فيه خمس سنوات متواصلة. الاستثناءات محصورة:", [
      "انتقل والدا اللاعب إلى بلد النادي لأسباب لا علاقة لها بكرة القدم.",
      "عمر اللاعب بين 16 و18 سنة، والانتقال داخل الاتحاد الأوروبي أو المنطقة الاقتصادية الأوروبية، أو بين اتحادين في البلد نفسه، مع التزام النادي بالتعليم والسكن والرعاية.",
      "يسكن اللاعب قرب الحدود: بيته والنادي كلاهما على بعد 50 كم أو أقل من الحدود، والمسافة بينهما 100 كم أو أقل، ويبقى في بيته، ويوافق الاتحادان.",
      "حالات إنسانية مثل اللجوء، بشروط خاصة على نوع النادي.",
      "طالب تبادل دراسي دون والديه، لمدة لا تتجاوز سنة وفي نادٍ هاوٍ فقط.",
      "من عمر 10 سنوات تلزم موافقة غرفة أوضاع اللاعبين في FIFA قبل التسجيل. موافقة الأسرة والنادي وحدها لا تكفي.",
    ]),
    _S("2. المادة 19 مكرر — الأكاديميات", "الأكاديمية مسؤولة عن الإبلاغ عن كل قاصر لديها.", [
      "يُبلغ النادي اتحاده الوطني بكل قاصر في أكاديميته، سواء كان مسجلاً أم لا.",
      "النادي المتعاون مع أكاديمية خاصة يتأكد أنها تحمي القاصرين، ويبلّغ عن أي مخالفة.",
      "يُبلغ الاتحاد الوطني FIFA بالقاصر الأجنبي الذي لم يُقم في البلد خمس سنوات متواصلة.",
      "اسأل أي أكاديمية: هل أنتم مسجلون لدى الاتحاد الوطني؟",
    ]),
    _S("3. المادة 19 ثالثاً — التجارب", "معظم لاعبي هذه المنصة أصغر من العمر المسموح لتجارب الأندية.", [
      "لا تبدأ تجربة القاصر قبل الموسم الذي يبلغ فيه 16 سنة، أو 15 سنة إذا كان اللاعب والنادي كلاهما في أوروبا.",
      "موافقة الوالدين المكتوبة شرط، مع شخص مسؤول محدد في النادي وتغطية السكن والمصاريف.",
      "شروط التجربة تُكتب في نموذج FIFA الرسمي، ويودعه النادي في نظام FIFA قبل البداية بعشرة أيام على الأقل.",
      "الحد الأعلى ثمانية أسابيع مع النادي الواحد في الموسم، وتجربتان للقاصر في السنة.",
      "لا يجوز دفع أي مبلغ مقابل التجربة. من يطلب منك رسوماً يخالف القواعد.",
    ]),
    _S("4. وكلاء كرة القدم — المادة 13", "الكشّاف ليس وكيلاً. من يعرض تمثيل طفلك يجب أن يحمل رخصة FIFA.", [
      "لا يتواصل الوكيل مع القاصر أو ولي أمره بشأن التمثيل إلا خلال الأشهر الستة السابقة للعمر الذي يسمح فيه القانون بأول عقد احترافي.",
      "تلزم موافقة ولي الأمر المكتوبة قبل ذلك التواصل، ويوقّع ولي الأمر عقد التمثيل مع اللاعب.",
      "على الوكيل إكمال دورة FIFA الخاصة بالقاصرين أولاً.",
      "لا يأخذ الوكيل عمولة عن قاصر إلا إذا كان يوقّع عقداً احترافياً.",
    ]),
    _S("5. قواعد هذه المنصة", "أشد من الحد الأدنى، ومخالفتها توقف الحساب.", [
      "لا حسابات للأطفال. ولي الأمر وحده يسجّل ويوافق ويرد.",
      "لا يظهر رقم ولي الأمر أو بريده إلا لكشّاف موثّق وبعد قبول ولي الأمر لطلبه.",
      "ممنوع الوعد بانتقال أو تأشيرة أو إقامة أو دراسة، وممنوع طلب المال.",
      "توثيق الكشّاف يُراجع كل سنة، وله 10 طلبات تواصل يومياً كحد أعلى.",
      "لولي الأمر أن يبلّغ أو يحظر أو يسحب موافقته في أي وقت، ويسري ذلك فوراً.",
    ]),
  ],
  'en': [
    _S("1. Article 19 — international transfers", "The rule: no international transfer before 18. It also covers a child's first registration in a country where they are not a national and have not lived for five years in a row. Exceptions are limited:", [
      "The player's parents moved to the club's country for reasons unrelated to football.",
      "The player is 16 to 18 and moves within the EU/EEA, or between two associations in one country, and the club provides education, housing and care.",
      "The player lives near a border: home and club are each within 50 km of it and at most 100 km apart, the player stays at home, and both associations agree.",
      "Humanitarian cases such as asylum, with limits on the type of club.",
      "An exchange student without parents, for up to one year and only at an amateur club.",
      "From age 10, FIFA's Players' Status Chamber must approve before registration. Family and club agreement alone is not enough.",
    ]),
    _S("2. Article 19bis — academies", "An academy must report every minor it hosts.", [
      "A club reports every minor in its academy to its national association, registered or not.",
      "A club working with a private academy checks that it protects minors and reports any wrongdoing.",
      "The association tells FIFA about foreign minors who have not lived in the country for five years in a row.",
      "Ask any academy: are you registered with the national association?",
    ]),
    _S("3. Article 19ter — trials", "Most players on this platform are below the age allowed for club trials.", [
      "A minor's trial cannot start before the season they turn 16, or 15 if both player and club are in Europe.",
      "Written parental permission is required, plus a named contact at the club and covered housing and expenses.",
      "Trial terms go on FIFA's official form, which the club files in FIFA's system at least ten days before the start.",
      "The limit is eight weeks per club per season, and two trials a year for a minor.",
      "No payment may be made for a trial. Anyone asking you for a fee is breaking the rules.",
    ]),
    _S("4. Football agents — Article 13", "A scout is not an agent. Anyone offering to represent your child needs a FIFA licence.", [
      "An agent may approach a minor or guardian about representation only in the six months before the legal age for a first professional contract.",
      "The guardian's written consent must come before that approach, and the guardian signs the agreement with the player.",
      "The agent must first complete FIFA's course on minors.",
      "An agent takes no fee for a minor unless a professional contract is being signed.",
    ]),
    _S("5. This platform's rules", "Stricter than the minimum. Breaking them suspends the account.", [
      "No accounts for children. Only the guardian registers, consents and replies.",
      "A guardian's phone and email are shown only to a verified scout, and only after the guardian accepts.",
      "Promising a transfer, visa, residence or schooling is forbidden, and so is asking for money.",
      "Scout verification is reviewed every year, with at most 10 contact requests a day.",
      "Guardians can report, block or withdraw consent at any time, with immediate effect.",
    ]),
  ],
  'fr': [
    _S("1. Article 19 — transferts internationaux", "La règle : aucun transfert international avant 18 ans. Elle vise aussi le premier enregistrement d'un enfant dans un pays dont il n'a pas la nationalité et où il n'a pas vécu cinq ans sans interruption. Exceptions limitées :", [
      "Les parents se sont installés dans le pays du club pour des raisons étrangères au football.",
      "Le joueur a entre 16 et 18 ans et se déplace dans l'UE/EEE, ou entre deux associations d'un même pays ; le club assure études, logement et suivi.",
      "Le joueur vit près d'une frontière : domicile et club à 50 km au plus de celle-ci et à 100 km au plus l'un de l'autre, il reste chez lui et les deux associations acceptent.",
      "Cas humanitaires, comme l'asile, avec des limites sur le type de club.",
      "Élève en échange sans ses parents, un an au plus et uniquement dans un club amateur.",
      "Dès 10 ans, la Chambre du Statut du Joueur de la FIFA doit approuver avant l'enregistrement. L'accord de la famille et du club ne suffit pas.",
    ]),
    _S("2. Article 19bis — académies", "Une académie doit déclarer chaque mineur qu'elle accueille.", [
      "Le club déclare à son association tous les mineurs de son académie, enregistrés ou non.",
      "Un club partenaire d'une académie privée vérifie qu'elle protège les mineurs et signale tout manquement.",
      "L'association informe la FIFA des mineurs étrangers n'ayant pas vécu cinq ans de suite dans le pays.",
      "Demandez à toute académie : êtes-vous déclarée auprès de l'association nationale ?",
    ]),
    _S("3. Article 19ter — essais", "La plupart des joueurs de cette plateforme n'ont pas l'âge requis pour un essai en club.", [
      "L'essai d'un mineur ne peut commencer avant la saison de ses 16 ans, ou de ses 15 ans si le joueur et le club sont en Europe.",
      "L'autorisation écrite des parents est exigée, avec un responsable désigné au club et des frais pris en charge.",
      "Les conditions figurent sur le formulaire officiel de la FIFA, déposé par le club au moins dix jours avant le début.",
      "Maximum huit semaines par club et par saison, et deux essais par an pour un mineur.",
      "Aucun paiement n'est permis pour un essai. Quiconque vous réclame des frais enfreint les règles.",
    ]),
    _S("4. Agents de football — article 13", "Un recruteur n'est pas un agent. Représenter votre enfant exige une licence FIFA.", [
      "Un agent ne peut aborder un mineur ou son responsable que dans les six mois précédant l'âge légal du premier contrat professionnel.",
      "L'accord écrit du responsable doit précéder ce contact, et il signe le mandat avec le joueur.",
      "L'agent doit d'abord suivre la formation de la FIFA sur les mineurs.",
      "Aucune commission pour un mineur, sauf signature d'un contrat professionnel.",
    ]),
    _S("5. Règles de cette plateforme", "Plus strictes que le minimum. Tout manquement suspend le compte.", [
      "Aucun compte pour les enfants. Seul le responsable inscrit, consent et répond.",
      "Téléphone et e-mail du responsable ne sont visibles que par un recruteur vérifié, après son accord.",
      "Interdiction de promettre transfert, visa, résidence ou études, et de demander de l'argent.",
      "La vérification du recruteur est revue chaque année, avec 10 demandes de contact par jour au plus.",
      "Le responsable peut signaler, bloquer ou retirer son consentement à tout moment, avec effet immédiat.",
    ]),
  ],
};
