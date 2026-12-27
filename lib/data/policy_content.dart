// نصوص الوثائق القانونية وسياسات المستخدمين بثلاث لغات.
// مسودة تجريبية للعرض فقط — ليست استشارة قانونية.

class PolicySection {
  const PolicySection(this.title, this.intro, this.bullets);

  final String title;
  final String intro;
  final List<String> bullets;
}

class PolicyDoc {
  const PolicyDoc({
    required this.id,
    required this.title,
    required this.summary,
    required this.sections,
    this.appliesTo = '',
  });

  final String id;
  final String title;
  final String summary;
  final String appliesTo;
  final List<PolicySection> sections;
}

typedef _S = PolicySection;

String _pick(String lang) => (lang == 'en' || lang == 'fr') ? lang : 'ar';

/// الوثائق القانونية: سياسة الخصوصية، شروط الاستخدام، الأحكام والشروط
List<PolicyDoc> legalDocs(String lang) => _legal[_pick(lang)]!;

/// سياسات المستخدمين: ولي الأمر، الكشّاف، مدونة سلوك اللاعب
List<PolicyDoc> userPolicies(String lang) => _users[_pick(lang)]!;

// =====================================================================
// الوثائق القانونية
// =====================================================================
const Map<String, List<PolicyDoc>> _legal = {
  'ar': [
    PolicyDoc(
      id: 'privacy',
      title: "سياسة الخصوصية",
      summary:
          "توضح هذه السياسة البيانات التي نجمعها ولماذا، والبيانات التي لا نجمعها أبداً، وكيف نحمي اللاعبين الذين تتراوح أعمارهم بين 11 و16 سنة. عند وجود أي تعارض، تكون حماية القاصر ومصلحته الفضلى هي الأساس.",
      sections: [
        _S("1. من نحن ونطاق السياسة", "منصة لعرض مواهب كرة القدم للناشئين في الدول العربية والأفريقية، يديرها ولي الأمر نيابة عن اللاعب.", [
          "تنطبق هذه السياسة على التطبيق والموقع وكل الخدمات المرتبطة بهما.",
          "المستخدمون هم: أولياء الأمور، والكشّافون الموثّقون، وإدارة المنصة.",
          "لا يُسمح بأي حساب مباشر لطفل.",
        ]),
        _S("2. البيانات التي نجمعها", "نجمع الحد الأدنى اللازم لتشغيل الخدمة فقط.", [
          "عن ولي الأمر: الاسم، صلة القرابة، الدولة، رقم الجوال، البريد الإلكتروني، لغة الحساب.",
          "عن اللاعب: الاسم الأول، العمر، المركز، القدم المفضلة، والمدينة والنادي اختيارياً.",
          "فيديوهات وصور كرة القدم التي يوافق عليها ولي الأمر قبل الرفع. تُحذف بيانات الموقع المخفية من الصور قبل رفعها.",
        ]),
        _S("3. البيانات التي لا نجمعها أبداً", "بعض البيانات ممنوعة تماماً لحماية الطفل.", [
          "اسم العائلة أو الاسم الكامل للاعب.",
          "اسم المدرسة أو عنوان المنزل أو الموقع الدقيق.",
          "رقم جوال الطفل أو بريده أو حساباته على وسائل التواصل.",
        ]),
        _S("4. لماذا نستخدم البيانات", "نستخدم البيانات لأغراض محددة وواضحة.", [
          "عرض ملف رياضي آمن للاعب.",
          "مراجعة الفيديوهات قبل نشرها.",
          "توجيه طلبات الكشّافين إلى ولي الأمر ليقرر.",
        ]),
        _S("5. الموافقة", "كل معالجة لبيانات القاصر تتم بموافقة ولي الأمر.", [
          "يوافق ولي الأمر عند التسجيل وعند رفع كل فيديو.",
          "يمكن سحب الموافقة في أي وقت من لوحة ولي الأمر.",
          "سحب الموافقة يؤدي إلى إيقاف عرض الملف.",
        ]),
        _S("6. من يرى البيانات", "الظهور العام محدود جداً.", [
          "لا يظهر الملف للعامة إلا إذا فعّل ولي الأمر ذلك بنفسه، ويمكنه إيقافه في أي وقت.",
          "يظهر للعامة عند التفعيل: الاسم الأول، العمر، المركز، القدم المفضلة، والدولة فقط.",
          "المدينة والنادي والفيديوهات والصور المعتمدة تظهر للكشافين المعتمدين فقط.",
          "لا تظهر بيانات التواصل لأي كشّاف إلا بعد قبول ولي الأمر.",
          "تطّلع الإدارة على البيانات لأغراض المراجعة والأمان فقط.",
        ]),
        _S("7. مراجعة الفيديوهات", "لا يُنشر أي فيديو قبل مراجعته.", [
          "يُرفض الفيديو إذا ظهر فيه اسم مدرسة أو عنوان أو لوحة سيارة أو بيانات تواصل.",
          "يُرفض المحتوى غير المتعلق بكرة القدم.",
          "يُبلَّغ ولي الأمر بنتيجة المراجعة.",
        ]),
        _S("8. المشاركة مع أطراف أخرى", "لا نبيع بيانات أي مستخدم.", [
          "لا نشارك البيانات لأغراض إعلانية.",
          "قد نستعين بمزودي خدمات تقنية ملتزمين بالسرية.",
          "نفصح عن البيانات فقط إذا طلبتها جهة رسمية مختصة وفق القانون.",
        ]),
        _S("9. الحفظ والحذف", "نحتفظ بالبيانات طالما كان الحساب نشطاً.", [
          "يمكن لولي الأمر طلب الحذف الكامل في أي وقت.",
          "يُحذف الملف والفيديوهات خلال 30 يوماً من الطلب.",
          "لا نحتفظ بنسخة من ملف اللاعب بعد الحذف.",
        ]),
        _S("10. الأمان", "نطبق إجراءات معقولة لحماية البيانات.", [
          "تشفير الاتصال وتقييد الصلاحيات.",
          "مراجعة دورية لحسابات الكشّافين.",
          "الإبلاغ الفوري لولي الأمر عند أي حادث يمس بيانات طفله.",
        ]),
        _S("11. حقوق ولي الأمر", "يمارس ولي الأمر كل الحقوق نيابة عن اللاعب.", [
          "الاطلاع على البيانات وتصحيحها.",
          "تحميل نسخة من البيانات عند الطلب.",
          "الاعتراض على أي استخدام والحذف الكامل.",
        ]),
        _S("12. التحديثات والتواصل", "قد نحدّث هذه السياسة عند الحاجة.", [
          "نُبلغ أولياء الأمور بأي تغيير جوهري قبل تطبيقه.",
          "تُرسل الاستفسارات عبر القناة الرسمية للمنصة.",
          "يُذكر الاسم الأول للاعب وتاريخ التسجيل فقط عند المراسلة.",
        ]),
      ],
    ),
    PolicyDoc(
      id: 'terms',
      title: "شروط الاستخدام",
      summary:
          "تحدد هذه الشروط قواعد استخدام المنصة. باستخدام الخدمة، يقرّ ولي الأمر بأنه قرأ هذه الشروط ووافق عليها نيابة عن اللاعب القاصر.",
      sections: [
        _S("1. قبول الشروط", "استخدام المنصة يعني قبول هذه الشروط.", [
          "يوافق ولي الأمر نيابة عن اللاعب.",
          "يوافق الكشّاف على شروطه وسياسة الكشّاف.",
          "إذا لم توافق، يجب التوقف عن استخدام الخدمة.",
        ]),
        _S("2. الأهلية", "المنصة مخصصة لفئة عمرية محددة.", [
          "اللاعب من 11 إلى 16 سنة.",
          "ولي الأمر بالغ ومسؤول قانونياً عن اللاعب.",
          "لا يحق للطفل إنشاء حساب أو استخدامه بنفسه.",
        ]),
        _S("3. الحسابات", "كل حساب شخصي وغير قابل للنقل.", [
          "يجب أن تكون بيانات التسجيل صحيحة.",
          "حسابات الكشّافين لا تُفعّل إلا بعد مراجعة الإدارة.",
          "صاحب الحساب مسؤول عن سرية الدخول إليه.",
        ]),
        _S("4. الاستخدام المسموح", "المنصة لعرض المواهب الرياضية فقط.", [
          "عرض ملف رياضي وفيديوهات كرة قدم.",
          "البحث عن لاعبين وحفظهم للكشّافين الموثّقين.",
          "إرسال طلبات التواصل عبر المنصة.",
        ]),
        _S("5. الاستخدام المحظور", "يُمنع أي استخدام يعرّض الطفل للخطر.", [
          "محاولة التواصل المباشر مع أي لاعب.",
          "نسخ الفيديوهات أو نشرها خارج المنصة.",
          "إدخال بيانات كاذبة أو انتحال صفة شخص آخر.",
        ]),
        _S("6. المحتوى والفيديوهات", "تبقى ملكية المحتوى لولي الأمر.", [
          "يمنح ولي الأمر المنصة إذناً محدوداً بعرض المحتوى المعتمد.",
          "ينتهي هذا الإذن عند حذف المحتوى.",
          "يحق للمنصة رفض أي محتوى مخالف.",
        ]),
        _S("7. التواصل", "كل تواصل يمر عبر المنصة.", [
          "يصل طلب الكشّاف إلى ولي الأمر أولاً.",
          "تُشارك بيانات التواصل فقط بعد قبول ولي الأمر.",
          "يحق لولي الأمر الرفض دون إبداء سبب.",
        ]),
        _S("8. الكشّافون", "للكشّافين التزامات إضافية.", [
          "التحقق المهني شرط للاستخدام.",
          "يُمنع طلب أي مبالغ من العائلات أو تقديم وعود.",
          "تخضع حساباتهم لمراجعة دورية.",
        ]),
        _S("9. التعليق والإنهاء", "يحق للمنصة تعليق أي حساب مخالف.", [
          "يُطبَّق التحذير ثم التعليق ثم الحذف حسب جسامة المخالفة.",
          "الاشتباه بإيذاء طفل يؤدي إلى إيقاف فوري.",
          "يمكن للمستخدم إغلاق حسابه في أي وقت.",
        ]),
        _S("10. حدود المسؤولية", "تُقدَّم الخدمة كما هي خلال المرحلة التجريبية.", [
          "لا نضمن نتائج رياضية أو مهنية.",
          "لسنا طرفاً في أي اتفاق بين العائلة وأي جهة أخرى.",
          "نبذل جهداً معقولاً لاستمرار الخدمة دون انقطاع.",
        ]),
        _S("11. التعديلات والقانون", "قد تُعدَّل هذه الشروط مع الإشعار المسبق.", [
          "يُعلَن عن التعديلات الجوهرية داخل المنصة.",
          "يُطبَّق القانون المحلي حيث يقيم ولي الأمر عند التعارض.",
          "تبقى حماية القاصر أولوية في تفسير أي بند.",
        ]),
      ],
    ),
    PolicyDoc(
      id: 'ahkam',
      title: "الأحكام والشروط (Ahkam)",
      summary:
          "توضح هذه الأحكام طبيعة الخدمة ونموذجها وشروط استمرارها. وهي جزء واحد مع سياسة الخصوصية وشروط الاستخدام.",
      sections: [
        _S("1. طبيعة الخدمة", "المنصة مساحة عرض رياضي وليست وكيل لاعبين.", [
          "لا نمثّل أي لاعب في مفاوضات.",
          "لا نتقاضى عمولات على انتقال أي لاعب.",
          "دورنا تنظيم التعارف الآمن فقط.",
        ]),
        _S("2. لا ضمانات بالنتائج", "التسجيل لا يعني الحصول على فرصة.", [
          "لا نضمن تجارب أداء أو عقوداً.",
          "تعتمد الفرص على تقدير الكشّافين المستقل.",
          "لا يُقدَّم أي وعد للعائلات باسم المنصة.",
        ]),
        _S("3. النموذج المرحلي", "تُبنى الخدمة على مراحل.", [
          "المرحلة الأولى: لاعبون موثّقون من أولياء الأمور.",
          "المرحلة الثانية: كشّافون موثّقون.",
          "المرحلة اللاحقة: أندية موثّقة مختارة.",
        ]),
        _S("4. الرسوم", "الخدمة مجانية خلال المرحلة التجريبية.", [
          "لا تُفرض رسوم على العائلات مقابل طلبات التواصل.",
          "أي رسوم مستقبلية تُعلن مسبقاً وبوضوح.",
          "لا يُلزم أحد بالدفع دون موافقة صريحة.",
        ]),
        _S("5. التحقق والمراجعة", "الثقة أساس الخدمة.", [
          "يُتحقق من ولي الأمر قبل نشر الملف.",
          "يُراجَع كل كشّاف قبل التفعيل.",
          "يُراجَع كل فيديو قبل النشر.",
        ]),
        _S("6. الأندية", "شراكات الأندية لم تُفتح بعد.", [
          "لا يوجد تسجيل مفتوح للأندية حالياً.",
          "نموذج الاهتمام لا يُنشئ حساباً ولا التزاماً.",
          "تُدعى الأندية المختارة لاحقاً بعد التحقق.",
        ]),
        _S("7. الاتفاقات الخارجية", "أي اتفاق يتم خارج المنصة.", [
          "المنصة ليست طرفاً في أي اتفاق.",
          "يجب أن تحترم أي خطوة الأنظمة الرياضية والقانونية الخاصة بالقاصرين.",
          "يبقى قرار ولي الأمر هو الحاسم.",
        ]),
        _S("8. البلاغات", "نتعامل مع كل بلاغ بجدية.", [
          "يمكن الإبلاغ عن أي سلوك مريب من داخل المنصة.",
          "تُعطى بلاغات سلامة الأطفال الأولوية القصوى.",
          "يُحاط المُبلِّغ بالنتيجة متى أمكن.",
        ]),
        _S("9. استمرار الخدمة", "المرحلة التجريبية قابلة للتغيير.", [
          "قد نعدّل الخدمة أو نوقفها مع إشعار مسبق.",
          "عند الإيقاف تُحذف بيانات اللاعبين.",
          "لا يترتب على الإيقاف أي التزام مالي على العائلات.",
        ]),
        _S("10. العلاقة مع الوثائق الأخرى", "هذه الأحكام جزء من حزمة واحدة.", [
          "تُقرأ مع سياسة الخصوصية وشروط الاستخدام.",
          "عند التعارض يُقدَّم ما يحمي القاصر أكثر.",
          "يُطبَّق القانون المحلي إذا تعارض مع أي بند.",
        ]),
      ],
    ),
  ],
  'en': [
    PolicyDoc(
      id: 'privacy',
      title: "Privacy Policy",
      summary:
          "This policy explains what data we collect and why, the data we never collect, and how we protect players aged 11 to 16. In any conflict, the protection and best interest of the minor come first.",
      sections: [
        _S("1. Who we are and scope", "A youth football talent showcase for Arab and African countries, managed by the parent on the player's behalf.", [
          "This policy covers the app, the website and all related services.",
          "Users are parents, verified scouts and the platform team.",
          "Direct child accounts are not allowed.",
        ]),
        _S("2. Data we collect", "We collect only the minimum needed to run the service.", [
          "Parent: name, relationship, country, phone, email, account language.",
          "Player: first name, age, position, preferred foot, and optionally city and club.",
          "Football videos and photos approved by the parent before upload. Hidden location data is removed from photos before upload.",
        ]),
        _S("3. Data we never collect", "Some data is fully prohibited to protect the child.", [
          "The player's surname or full name.",
          "School name, home address or precise location.",
          "The child's phone, email or social media accounts.",
        ]),
        _S("4. Why we use data", "We use data for specific, clear purposes.", [
          "Showing a safe sports profile for the player.",
          "Reviewing videos before publishing.",
          "Routing scout requests to the parent for a decision.",
        ]),
        _S("5. Consent", "All processing of a minor's data relies on parental consent.", [
          "The parent consents at registration and for each video upload.",
          "Consent can be withdrawn at any time from the parent dashboard.",
          "Withdrawing consent stops the profile from being shown.",
        ]),
        _S("6. Who sees the data", "Public visibility is very limited.", [
          "The profile is not public unless the parent turns it on, and they can turn it off at any time.",
          "When turned on, the public sees only: first name, age, position, preferred foot and country.",
          "City, club and approved videos and photos are shown to approved scouts only.",
          "No scout sees contact details before the parent accepts.",
          "The platform team accesses data for review and safety only.",
        ]),
        _S("7. Video review", "No video is published before review.", [
          "Videos showing a school name, address, plate number or contact details are rejected.",
          "Non-football content is rejected.",
          "The parent is notified of every review result.",
        ]),
        _S("8. Sharing with third parties", "We never sell user data.", [
          "We do not share data for advertising.",
          "We may use technical service providers bound by confidentiality.",
          "We disclose data only when legally required by a competent authority.",
        ]),
        _S("9. Retention and deletion", "We keep data while the account is active.", [
          "The parent can request full deletion at any time.",
          "The profile and videos are deleted within 30 days of the request.",
          "We keep no copy of the player profile after deletion.",
        ]),
        _S("10. Security", "We apply reasonable measures to protect data.", [
          "Encrypted connections and restricted access.",
          "Regular review of scout accounts.",
          "Immediate notice to the parent of any incident affecting their child's data.",
        ]),
        _S("11. Parent rights", "The parent exercises every right on the player's behalf.", [
          "Access and correct the data.",
          "Receive a copy of the data on request.",
          "Object to any use and request full deletion.",
        ]),
        _S("12. Updates and contact", "We may update this policy when needed.", [
          "Parents are notified of material changes before they apply.",
          "Questions go through the platform's official channel.",
          "Only the player's first name and registration date are needed when writing to us.",
        ]),
      ],
    ),
    PolicyDoc(
      id: 'terms',
      title: "Terms of Use",
      summary:
          "These terms set the rules for using the platform. By using the service, the parent confirms they have read and accepted these terms on behalf of the minor player.",
      sections: [
        _S("1. Acceptance", "Using the platform means accepting these terms.", [
          "The parent accepts on the player's behalf.",
          "Scouts accept these terms and the scout policy.",
          "If you do not agree, stop using the service.",
        ]),
        _S("2. Eligibility", "The platform serves a specific age group.", [
          "Players are 11 to 16 years old.",
          "The parent is an adult legally responsible for the player.",
          "A child may not create or use an account alone.",
        ]),
        _S("3. Accounts", "Each account is personal and non-transferable.", [
          "Registration details must be accurate.",
          "Scout accounts are activated only after admin review.",
          "Account holders keep their access confidential.",
        ]),
        _S("4. Permitted use", "The platform is for showcasing sports talent only.", [
          "Showing a sports profile and football videos.",
          "Searching and saving players for verified scouts.",
          "Sending contact requests through the platform.",
        ]),
        _S("5. Prohibited use", "Any use that puts a child at risk is forbidden.", [
          "Trying to contact a player directly.",
          "Copying or publishing videos outside the platform.",
          "Entering false data or impersonating someone else.",
        ]),
        _S("6. Content and videos", "Content remains owned by the parent.", [
          "The parent grants the platform a limited licence to show approved content.",
          "This licence ends when the content is deleted.",
          "The platform may reject any non-compliant content.",
        ]),
        _S("7. Communication", "All contact goes through the platform.", [
          "A scout request reaches the parent first.",
          "Contact details are shared only after the parent accepts.",
          "The parent may decline without giving a reason.",
        ]),
        _S("8. Scouts", "Scouts have additional obligations.", [
          "Professional verification is required.",
          "Asking families for money or making promises is forbidden.",
          "Scout accounts are reviewed regularly.",
        ]),
        _S("9. Suspension and termination", "The platform may suspend any account that breaks the rules.", [
          "Warning, then suspension, then deletion depending on severity.",
          "Any suspected harm to a child leads to immediate suspension.",
          "Users can close their account at any time.",
        ]),
        _S("10. Limitation of liability", "The service is provided as is during the pilot.", [
          "We do not guarantee sporting or professional results.",
          "We are not a party to any agreement between a family and a third party.",
          "We make reasonable efforts to keep the service available.",
        ]),
        _S("11. Changes and governing law", "These terms may change with prior notice.", [
          "Material changes are announced inside the platform.",
          "Local law where the parent lives applies in case of conflict.",
          "Protecting the minor guides the reading of every clause.",
        ]),
      ],
    ),
    PolicyDoc(
      id: 'ahkam',
      title: "General Provisions (Ahkam)",
      summary:
          "These provisions describe the nature of the service, its model and the conditions for its continuity. They form a single set with the Privacy Policy and the Terms of Use.",
      sections: [
        _S("1. Nature of the service", "The platform is a sports showcase, not a player agent.", [
          "We do not represent any player in negotiations.",
          "We take no commission on any player move.",
          "Our role is to organise safe introductions only.",
        ]),
        _S("2. No guaranteed outcomes", "Registering does not mean getting an opportunity.", [
          "We do not guarantee trials or contracts.",
          "Opportunities depend on scouts' independent judgement.",
          "No promise is made to families in the platform's name.",
        ]),
        _S("3. Phased model", "The service is built in stages.", [
          "Stage one: players verified by parents.",
          "Stage two: verified scouts.",
          "Later stage: selected verified clubs.",
        ]),
        _S("4. Fees", "The service is free during the pilot.", [
          "Families are never charged for contact requests.",
          "Any future fees will be announced clearly in advance.",
          "No one is charged without explicit consent.",
        ]),
        _S("5. Verification and review", "Trust is the foundation of the service.", [
          "Parents are verified before a profile is published.",
          "Every scout is reviewed before activation.",
          "Every video is reviewed before publishing.",
        ]),
        _S("6. Clubs", "Club partnerships are not open yet.", [
          "There is no open club registration at this stage.",
          "The interest form creates no account and no obligation.",
          "Selected clubs will be invited later after verification.",
        ]),
        _S("7. External agreements", "Any agreement happens outside the platform.", [
          "The platform is not a party to any agreement.",
          "Every step must respect sports and legal rules for minors.",
          "The parent's decision is final.",
        ]),
        _S("8. Reports", "We take every report seriously.", [
          "Any suspicious behaviour can be reported in the platform.",
          "Child-safety reports get top priority.",
          "The reporter is informed of the outcome where possible.",
        ]),
        _S("9. Service continuity", "The pilot may change.", [
          "We may change or stop the service with prior notice.",
          "If the service stops, player data is deleted.",
          "Stopping the service creates no financial obligation for families.",
        ]),
        _S("10. Relation to other documents", "These provisions are part of one set.", [
          "Read them together with the Privacy Policy and Terms of Use.",
          "In any conflict, the most protective option for the minor applies.",
          "Local law applies if it conflicts with any clause.",
        ]),
      ],
    ),
  ],
  'fr': [
    PolicyDoc(
      id: 'privacy',
      title: "Politique de confidentialité",
      summary:
          "Cette politique explique quelles données nous collectons et pourquoi, celles que nous ne collectons jamais, et comment nous protégeons les joueurs de 11 à 16 ans. En cas de conflit, la protection et l'intérêt supérieur du mineur priment.",
      sections: [
        _S("1. Qui sommes-nous et champ d'application", "Une vitrine de jeunes talents du football pour les pays arabes et africains, gérée par le parent au nom du joueur.", [
          "Cette politique couvre l'application, le site et tous les services associés.",
          "Les utilisateurs sont les parents, les recruteurs vérifiés et l'équipe de la plateforme.",
          "Les comptes directs d'enfants sont interdits.",
        ]),
        _S("2. Données collectées", "Nous collectons uniquement le minimum nécessaire.", [
          "Parent : nom, lien de parenté, pays, téléphone, e-mail, langue du compte.",
          "Joueur : prénom, âge, poste, pied préféré, et en option ville et club.",
          "Vidéos et photos de football approuvées par le parent avant l'envoi. La localisation cachée est retirée des photos avant l'envoi.",
        ]),
        _S("3. Données jamais collectées", "Certaines données sont strictement interdites pour protéger l'enfant.", [
          "Le nom de famille ou le nom complet du joueur.",
          "Le nom de l'école, l'adresse du domicile ou la localisation précise.",
          "Le téléphone, l'e-mail ou les réseaux sociaux de l'enfant.",
        ]),
        _S("4. Pourquoi nous utilisons les données", "Nous utilisons les données à des fins précises et claires.", [
          "Afficher un profil sportif sécurisé du joueur.",
          "Vérifier les vidéos avant publication.",
          "Transmettre les demandes des recruteurs au parent pour décision.",
        ]),
        _S("5. Consentement", "Tout traitement des données d'un mineur repose sur le consentement parental.", [
          "Le parent consent à l'inscription et pour chaque vidéo.",
          "Le consentement peut être retiré à tout moment depuis l'espace parent.",
          "Le retrait du consentement arrête l'affichage du profil.",
        ]),
        _S("6. Qui voit les données", "La visibilité publique est très limitée.", [
          "Le profil n'est public que si le parent l'active, et il peut le désactiver à tout moment.",
          "Une fois activé, le public voit uniquement : prénom, âge, poste, pied préféré et pays.",
          "La ville, le club, les vidéos et les photos approuvées sont réservés aux recruteurs validés.",
          "Aucun recruteur ne voit les coordonnées avant l'accord du parent.",
          "L'équipe accède aux données uniquement pour la vérification et la sécurité.",
        ]),
        _S("7. Vérification des vidéos", "Aucune vidéo n'est publiée sans vérification.", [
          "Les vidéos montrant une école, une adresse, une plaque ou des coordonnées sont refusées.",
          "Le contenu sans rapport avec le football est refusé.",
          "Le parent est informé de chaque résultat.",
        ]),
        _S("8. Partage avec des tiers", "Nous ne vendons jamais les données.", [
          "Aucun partage à des fins publicitaires.",
          "Nous pouvons recourir à des prestataires techniques tenus à la confidentialité.",
          "Divulgation uniquement sur demande légale d'une autorité compétente.",
        ]),
        _S("9. Conservation et suppression", "Les données sont conservées tant que le compte est actif.", [
          "Le parent peut demander la suppression complète à tout moment.",
          "Le profil et les vidéos sont supprimés sous 30 jours.",
          "Aucune copie du profil n'est conservée après suppression.",
        ]),
        _S("10. Sécurité", "Nous appliquons des mesures raisonnables de protection.", [
          "Connexions chiffrées et accès restreints.",
          "Révision régulière des comptes recruteurs.",
          "Information immédiate du parent en cas d'incident.",
        ]),
        _S("11. Droits du parent", "Le parent exerce tous les droits au nom du joueur.", [
          "Accéder aux données et les corriger.",
          "Recevoir une copie des données sur demande.",
          "S'opposer à tout usage et demander la suppression complète.",
        ]),
        _S("12. Mises à jour et contact", "Cette politique peut être mise à jour si nécessaire.", [
          "Les parents sont prévenus avant tout changement important.",
          "Les questions passent par le canal officiel de la plateforme.",
          "Seuls le prénom du joueur et la date d'inscription sont nécessaires.",
        ]),
      ],
    ),
    PolicyDoc(
      id: 'terms',
      title: "Conditions d'utilisation",
      summary:
          "Ces conditions fixent les règles d'utilisation de la plateforme. En utilisant le service, le parent confirme les avoir lues et acceptées au nom du joueur mineur.",
      sections: [
        _S("1. Acceptation", "Utiliser la plateforme vaut acceptation de ces conditions.", [
          "Le parent accepte au nom du joueur.",
          "Les recruteurs acceptent ces conditions et la politique recruteur.",
          "En cas de désaccord, cessez d'utiliser le service.",
        ]),
        _S("2. Éligibilité", "La plateforme s'adresse à une tranche d'âge précise.", [
          "Les joueurs ont de 11 à 16 ans.",
          "Le parent est un adulte légalement responsable du joueur.",
          "Un enfant ne peut ni créer ni utiliser seul un compte.",
        ]),
        _S("3. Comptes", "Chaque compte est personnel et non transférable.", [
          "Les informations d'inscription doivent être exactes.",
          "Les comptes recruteurs sont activés après vérification.",
          "Le titulaire garde ses accès confidentiels.",
        ]),
        _S("4. Usage autorisé", "La plateforme sert uniquement à présenter des talents sportifs.", [
          "Afficher un profil sportif et des vidéos de football.",
          "Rechercher et enregistrer des joueurs pour les recruteurs vérifiés.",
          "Envoyer des demandes de contact via la plateforme.",
        ]),
        _S("5. Usage interdit", "Tout usage mettant un enfant en danger est interdit.", [
          "Tenter de contacter directement un joueur.",
          "Copier ou publier les vidéos hors de la plateforme.",
          "Saisir de fausses données ou usurper une identité.",
        ]),
        _S("6. Contenus et vidéos", "Le contenu reste la propriété du parent.", [
          "Le parent accorde une licence limitée d'affichage du contenu approuvé.",
          "Cette licence prend fin à la suppression du contenu.",
          "La plateforme peut refuser tout contenu non conforme.",
        ]),
        _S("7. Communication", "Tout contact passe par la plateforme.", [
          "La demande d'un recruteur arrive d'abord au parent.",
          "Les coordonnées ne sont partagées qu'après accord du parent.",
          "Le parent peut refuser sans justification.",
        ]),
        _S("8. Recruteurs", "Les recruteurs ont des obligations supplémentaires.", [
          "La vérification professionnelle est obligatoire.",
          "Demander de l'argent aux familles ou faire des promesses est interdit.",
          "Les comptes recruteurs sont révisés régulièrement.",
        ]),
        _S("9. Suspension et résiliation", "La plateforme peut suspendre tout compte en infraction.", [
          "Avertissement, puis suspension, puis suppression selon la gravité.",
          "Tout soupçon de tort causé à un enfant entraîne une suspension immédiate.",
          "L'utilisateur peut fermer son compte à tout moment.",
        ]),
        _S("10. Limitation de responsabilité", "Le service est fourni en l'état pendant le pilote.", [
          "Aucun résultat sportif ou professionnel n'est garanti.",
          "Nous ne sommes partie à aucun accord entre une famille et un tiers.",
          "Nous faisons des efforts raisonnables pour assurer la disponibilité.",
        ]),
        _S("11. Modifications et droit applicable", "Ces conditions peuvent évoluer avec préavis.", [
          "Les changements importants sont annoncés dans la plateforme.",
          "La loi locale du lieu de résidence du parent s'applique en cas de conflit.",
          "La protection du mineur guide l'interprétation de chaque clause.",
        ]),
      ],
    ),
    PolicyDoc(
      id: 'ahkam',
      title: "Dispositions générales (Ahkam)",
      summary:
          "Ces dispositions décrivent la nature du service, son modèle et les conditions de sa continuité. Elles forment un ensemble avec la Politique de confidentialité et les Conditions d'utilisation.",
      sections: [
        _S("1. Nature du service", "La plateforme est une vitrine sportive, pas un agent de joueurs.", [
          "Nous ne représentons aucun joueur dans une négociation.",
          "Nous ne prenons aucune commission sur un transfert.",
          "Notre rôle est d'organiser des mises en relation sûres.",
        ]),
        _S("2. Aucun résultat garanti", "S'inscrire ne garantit aucune opportunité.", [
          "Aucun essai ni contrat n'est garanti.",
          "Les opportunités dépendent du jugement indépendant des recruteurs.",
          "Aucune promesse n'est faite aux familles au nom de la plateforme.",
        ]),
        _S("3. Modèle par étapes", "Le service se construit par étapes.", [
          "Étape 1 : joueurs vérifiés par les parents.",
          "Étape 2 : recruteurs vérifiés.",
          "Étape ultérieure : clubs vérifiés sélectionnés.",
        ]),
        _S("4. Frais", "Le service est gratuit pendant le pilote.", [
          "Les familles ne paient jamais pour les demandes de contact.",
          "Tout frais futur sera annoncé clairement à l'avance.",
          "Aucun paiement sans consentement explicite.",
        ]),
        _S("5. Vérification", "La confiance est le fondement du service.", [
          "Les parents sont vérifiés avant publication du profil.",
          "Chaque recruteur est vérifié avant activation.",
          "Chaque vidéo est vérifiée avant publication.",
        ]),
        _S("6. Clubs", "Les partenariats clubs ne sont pas encore ouverts.", [
          "Pas d'inscription ouverte pour les clubs à ce stade.",
          "Le formulaire d'intérêt ne crée ni compte ni engagement.",
          "Des clubs sélectionnés seront invités plus tard après vérification.",
        ]),
        _S("7. Accords externes", "Tout accord se conclut hors de la plateforme.", [
          "La plateforme n'est partie à aucun accord.",
          "Chaque étape doit respecter les règles sportives et légales pour les mineurs.",
          "La décision du parent est finale.",
        ]),
        _S("8. Signalements", "Chaque signalement est pris au sérieux.", [
          "Tout comportement suspect peut être signalé dans la plateforme.",
          "Les signalements liés à la sécurité des enfants sont prioritaires.",
          "L'auteur du signalement est informé du résultat si possible.",
        ]),
        _S("9. Continuité du service", "Le pilote peut évoluer.", [
          "Nous pouvons modifier ou arrêter le service avec préavis.",
          "En cas d'arrêt, les données des joueurs sont supprimées.",
          "L'arrêt n'entraîne aucune obligation financière pour les familles.",
        ]),
        _S("10. Lien avec les autres documents", "Ces dispositions font partie d'un même ensemble.", [
          "À lire avec la Politique de confidentialité et les Conditions d'utilisation.",
          "En cas de conflit, l'option la plus protectrice pour le mineur s'applique.",
          "La loi locale prévaut en cas de conflit avec une clause.",
        ]),
      ],
    ),
  ],
};

// =====================================================================
// سياسات المستخدمين
// =====================================================================
const Map<String, List<PolicyDoc>> _users = {
  'ar': [
    PolicyDoc(
      id: 'parent',
      title: "سياسة ولي الأمر",
      summary: "يتحكم ولي الأمر في ملف الطفل والموافقة وكل طلب تواصل. لا يُنشر أي محتوى أو يُشارك دون موافقة ولي الأمر.",
      appliesTo: "الأب أو الأم أو الوصي القانوني للاعب عمره 11–16 عامًا",
      sections: [
        _S("1. من هو ولي الأمر؟", "ولي الأمر هو الأب أو الأم أو الوصي القانوني فقط.", [
          "يحدّد ولي الأمر صلة قرابته بكل موهبة عند إضافتها.",
          "يُطلب من الوصي القانوني إثبات الوصاية قبل نشر الملف.",
          "يمكن لحساب ولي الأمر إدارة أكثر من موهبة.",
          "يجب أن يكون ولي الأمر بالغًا ومسؤولًا عن نشاط الحساب.",
        ]),
        _S("2. مسؤوليات ولي الأمر", "ولي الأمر مسؤول عن ما يُشارك وكيفية استخدام الحساب.", [
          "الإقرار بأن جميع بيانات الملف صحيحة ومحدّثة.",
          "الموافقة على كل فيديو قبل رفعه.",
          "الإشراف على الحساب ومراجعة الرسائل والطلبات والنشاط.",
          "الحفاظ على سرية الوصول إلى الحساب والإبلاغ فورًا عن أي إساءة مشتبه بها.",
        ]),
        _S("3. حقوق ولي الأمر", "الموافقة ملك لولي الأمر، ويمكن سحبها في أي وقت.", [
          "عرض الملف الكامل للطفل ونشاطه.",
          "تعديل ملف الطفل والمعلومات المنشورة.",
          "حذف ملف الطفل بالكامل.",
          "سحب الموافقة في أي وقت.",
          "رفض أي طلب كشّاف دون إبداء سبب.",
        ]),
        _S("4. ما الذي يجب ألا يفعله ولي الأمر؟", "هذه الحدود تحمي الأطفال والأسر الأخرى والتقييم العادل.", [
          "عدم إدخال عمر أو تاريخ ميلاد غير صحيح.",
          "عدم إدخال مركز لعب غير صحيح.",
          "عدم رفع فيديوهات لطفل آخر دون موافقة ولي أمره.",
          "عدم تضمين معلومات تواصل في الفيديوهات أو التعليقات أو حقول الملف.",
          "عدم نشر أسماء المدارس أو العناوين أو أي بيانات تعريفية أخرى.",
        ]),
        _S("5. الحذف", "الحذف كامل، وليس إخفاءً مؤقتًا.", [
          "يمكن لولي الأمر طلب الحذف الكامل في أي وقت.",
          "يُحذف الملف والفيديوهات وبيانات اللاعب المرتبطة خلال 30 يومًا.",
          "لا يُحتفظ بملف اللاعب بعد إتمام الحذف.",
          "يتلقى ولي الأمر تأكيدًا عند اكتمال الحذف.",
        ]),
        _S("6. المخالفات", "تُطبَّق الإجراءات بشكل متناسب وموثّق، مع التركيز على سلامة الطفل.", [
          "الخطوة الأولى: تحذير رسمي وتصحيح مطلوب.",
          "الخطوة التالية: تعليق مؤقت للحساب.",
          "المخالفات الجسيمة أو المتكررة: حذف دائم للحساب.",
          "أي اشتباه بإلحاق ضرر بطفل يُحال فورًا إلى إدارة المنصة.",
        ]),
      ],
    ),
    PolicyDoc(
      id: 'scout',
      title: "سياسة الكشّاف",
      summary: "يعمل الكشّاف عبر المنصة فقط، ولا يتواصل مع أي لاعب مباشرة. كل طلب يمر على ولي الأمر أولًا.",
      appliesTo: "كشّاف مستقل أو كشّاف أكاديمية أو كشّاف نادٍ بعد التحقق",
      sections: [
        _S("1. من هو الكشّاف؟", "الكشّاف شخص مهني تحققت منه إدارة المنصة.", [
          "يُفعَّل الحساب فقط بعد مراجعة الهوية والخبرة.",
          "يُذكر نوع الكشّاف وجهة العمل بصدق.",
          "الحساب شخصي ولا يجوز مشاركته.",
        ]),
        _S("2. مسؤوليات الكشّاف", "الكشّاف مسؤول عن سلوك مهني يحمي اللاعبين.", [
          "تقييم اللاعبين بموضوعية واحترام.",
          "استخدام البيانات لأغراض الاكتشاف الرياضي فقط.",
          "الإبلاغ عن أي محتوى أو سلوك مريب.",
        ]),
        _S("3. قواعد التواصل", "التواصل يمر عبر المنصة وبموافقة ولي الأمر.", [
          "يُرسل طلب التواصل من داخل المنصة فقط.",
          "لا تظهر بيانات التواصل إلا بعد قبول ولي الأمر.",
          "يكون أي تواصل لاحق مع ولي الأمر وليس مع الطفل.",
          "أي لقاء أو تجربة أداء يكون بحضور ولي الأمر أو بموافقته الكتابية.",
        ]),
        _S("4. ما الذي يجب ألا يفعله الكشّاف؟", "هذه الحدود غير قابلة للتفاوض.", [
          "عدم التواصل المباشر مع أي لاعب بأي وسيلة.",
          "عدم طلب أي مبالغ مالية من العائلات.",
          "عدم تقديم وعود بعقود أو انتقالات.",
          "عدم تحميل الفيديوهات أو نشرها خارج المنصة.",
        ]),
        _S("5. البيانات والسرية", "بيانات اللاعبين أمانة.", [
          "لا تُحفظ بيانات اللاعبين خارج المنصة.",
          "لا تُشارك أي بيانات مع أطراف أخرى.",
          "تُحذف بيانات التواصل عند انتهاء الغرض منها.",
        ]),
        _S("6. المخالفات", "يُطبَّق إجراء متدرج مع أولوية لسلامة الطفل.", [
          "تحذير رسمي في المخالفة البسيطة.",
          "تعليق الحساب عند التكرار.",
          "إيقاف دائم عند أي تواصل مباشر مع طفل أو طلب مال.",
        ]),
      ],
    ),
    PolicyDoc(
      id: 'player',
      title: "مدونة سلوك اللاعب",
      summary: "قواعد بسيطة للاعب الناشئ: الصدق، والأمان، والاحترام. يشرحها ولي الأمر للاعب ويتابع الالتزام بها.",
      appliesTo: "لاعب عمره 11–16 عامًا بإشراف ولي الأمر",
      sections: [
        _S("1. لمن هذه المدونة؟", "للاعبين الذين سجّلهم أولياء أمورهم.", [
          "لا تنشئ حسابًا بنفسك؛ ولي أمرك يدير ملفك.",
          "اسأل ولي أمرك عن أي شيء لا تفهمه.",
          "التزامك بالمدونة يحميك ويحمي زملاءك.",
        ]),
        _S("2. الصدق واللعب النظيف", "التقييم العادل يبدأ بالصدق.", [
          "عمرك ومركزك الحقيقيان فقط.",
          "الفيديوهات لك أنت وليست للاعب آخر.",
          "لا تعديل للفيديو يغيّر مستواك الحقيقي.",
        ]),
        _S("3. الأمان أولًا", "لا تشارك أي معلومة شخصية.", [
          "لا تذكر اسم مدرستك أو عنوانك أو رقم هاتفك.",
          "إذا تواصل معك أي شخص من خارج المنصة أخبر ولي أمرك فورًا.",
          "لا تقبل هدايا أو عروضًا دون علم ولي أمرك.",
        ]),
        _S("4. الفيديوهات", "صوّر كرة القدم فقط.", [
          "لا تظهر لافتات المدرسة أو لوحات السيارات أو المنزل.",
          "تجنّب الشعارات الواضحة التي قد تكشف مكانك.",
          "ولي أمرك يوافق على كل فيديو قبل رفعه.",
        ]),
        _S("5. الاحترام", "اللاعب الجيد محترم داخل الملعب وخارجه.", [
          "احترم زملاءك ومدربيك والحكام.",
          "لا تنشر أي محتوى مسيء أو ساخر من الآخرين.",
          "شجّع زملاءك وتعلّم من الأخطاء.",
        ]),
        _S("6. عند المخالفة", "الهدف هو التصحيح والتعلّم.", [
          "يُبلَّغ ولي الأمر بأي مخالفة.",
          "قد يُخفى الفيديو أو الملف حتى التصحيح.",
          "تكرار المخالفة قد يؤدي إلى حذف الملف.",
        ]),
      ],
    ),
  ],
  'en': [
    PolicyDoc(
      id: 'parent',
      title: "Parent Policy",
      summary: "The parent controls the child's profile, consent and every contact request. Nothing is published or shared without parental approval.",
      appliesTo: "The father, mother or legal guardian of a player aged 11–16",
      sections: [
        _S("1. Who is the parent?", "The parent is the father, the mother or the legal guardian only.", [
          "The parent states their relationship to each talent when adding them.",
          "A legal guardian must provide proof of guardianship before the profile is published.",
          "One parent account can manage more than one talent.",
          "The parent must be an adult responsible for account activity.",
        ]),
        _S("2. Parent responsibilities", "The parent is responsible for what is shared and how the account is used.", [
          "Confirm that all profile details are accurate and up to date.",
          "Approve every video before it is uploaded.",
          "Supervise the account and review messages, requests and activity.",
          "Keep account access private and report any suspected abuse immediately.",
        ]),
        _S("3. Parent rights", "Consent belongs to the parent and can be withdrawn at any time.", [
          "View the child's full profile and activity.",
          "Edit the child's profile and published information.",
          "Delete the child's profile completely.",
          "Withdraw consent at any time.",
          "Decline any scout request without giving a reason.",
        ]),
        _S("4. What the parent must not do", "These limits protect children, other families and fair evaluation.", [
          "Do not enter a false age or date of birth.",
          "Do not enter a false playing position.",
          "Do not upload videos of another child without their parent's consent.",
          "Do not include contact details in videos, comments or profile fields.",
          "Do not publish school names, addresses or other identifying details.",
        ]),
        _S("5. Deletion", "Deletion is complete, not a temporary hide.", [
          "The parent can request full deletion at any time.",
          "The profile, videos and related player data are deleted within 30 days.",
          "The player profile is not kept after deletion is complete.",
          "The parent receives a confirmation once deletion is complete.",
        ]),
        _S("6. Violations", "Measures are proportionate and documented, focused on child safety.", [
          "First step: a formal warning and a required correction.",
          "Next step: temporary account suspension.",
          "Serious or repeated violations: permanent account deletion.",
          "Any suspected harm to a child is escalated to the platform team immediately.",
        ]),
      ],
    ),
    PolicyDoc(
      id: 'scout',
      title: "Scout Policy",
      summary: "Scouts work only through the platform and never contact a player directly. Every request goes to the parent first.",
      appliesTo: "Independent, academy or club scouts after verification",
      sections: [
        _S("1. Who is a scout?", "A scout is a professional verified by the platform team.", [
          "The account is activated only after identity and experience review.",
          "Scout type and organisation must be stated honestly.",
          "The account is personal and may not be shared.",
        ]),
        _S("2. Scout responsibilities", "Scouts are responsible for professional conduct that protects players.", [
          "Evaluate players objectively and respectfully.",
          "Use data for sports scouting purposes only.",
          "Report any suspicious content or behaviour.",
        ]),
        _S("3. Contact rules", "Contact goes through the platform with parental consent.", [
          "Contact requests are sent from inside the platform only.",
          "Contact details appear only after the parent accepts.",
          "Any later contact is with the parent, not the child.",
          "Any meeting or trial happens with the parent present or with written consent.",
        ]),
        _S("4. What a scout must not do", "These limits are non-negotiable.", [
          "Never contact a player directly by any means.",
          "Never ask families for money.",
          "Never promise contracts or transfers.",
          "Never download or publish videos outside the platform.",
        ]),
        _S("5. Data and confidentiality", "Player data is held in trust.", [
          "Player data is not stored outside the platform.",
          "No data is shared with third parties.",
          "Contact details are deleted once their purpose ends.",
        ]),
        _S("6. Violations", "A graduated process applies, with child safety first.", [
          "A formal warning for a minor breach.",
          "Account suspension on repetition.",
          "Permanent ban for any direct contact with a child or request for money.",
        ]),
      ],
    ),
    PolicyDoc(
      id: 'player',
      title: "Player Code of Conduct",
      summary: "Simple rules for young players: honesty, safety and respect. The parent explains them and follows up.",
      appliesTo: "Players aged 11–16 under parental supervision",
      sections: [
        _S("1. Who is this code for?", "For players registered by their parents.", [
          "Do not create an account yourself; your parent manages your profile.",
          "Ask your parent about anything you do not understand.",
          "Following the code protects you and your teammates.",
        ]),
        _S("2. Honesty and fair play", "Fair evaluation starts with honesty.", [
          "Only your real age and position.",
          "The videos show you, not another player.",
          "No edits that change your real level.",
        ]),
        _S("3. Safety first", "Never share personal information.", [
          "Do not mention your school, address or phone number.",
          "If anyone contacts you outside the platform, tell your parent immediately.",
          "Do not accept gifts or offers without your parent knowing.",
        ]),
        _S("4. Videos", "Film football only.", [
          "No school signs, car plates or your home in view.",
          "Avoid clear logos that could reveal where you are.",
          "Your parent approves every video before upload.",
        ]),
        _S("5. Respect", "A good player is respectful on and off the pitch.", [
          "Respect teammates, coaches and referees.",
          "Do not post offensive content or mock others.",
          "Encourage teammates and learn from mistakes.",
        ]),
        _S("6. If a rule is broken", "The goal is to correct and learn.", [
          "The parent is informed of any breach.",
          "A video or profile may be hidden until corrected.",
          "Repeated breaches may lead to profile deletion.",
        ]),
      ],
    ),
  ],
  'fr': [
    PolicyDoc(
      id: 'parent',
      title: "Politique parent",
      summary: "Le parent contrôle le profil de l'enfant, le consentement et chaque demande de contact. Rien n'est publié ni partagé sans son accord.",
      appliesTo: "Le père, la mère ou le tuteur légal d'un joueur de 11 à 16 ans",
      sections: [
        _S("1. Qui est le parent ?", "Le parent est uniquement le père, la mère ou le tuteur légal.", [
          "Le parent indique son lien avec chaque talent lors de l'ajout.",
          "Le tuteur légal doit fournir une preuve de tutelle avant la publication du profil.",
          "Un compte parent peut gérer plusieurs talents.",
          "Le parent doit être majeur et responsable de l'activité du compte.",
        ]),
        _S("2. Responsabilités du parent", "Le parent est responsable de ce qui est partagé et de l'usage du compte.", [
          "Confirmer que toutes les informations du profil sont exactes et à jour.",
          "Approuver chaque vidéo avant son envoi.",
          "Superviser le compte et vérifier messages, demandes et activité.",
          "Garder l'accès confidentiel et signaler immédiatement tout abus suspecté.",
        ]),
        _S("3. Droits du parent", "Le consentement appartient au parent et peut être retiré à tout moment.", [
          "Voir le profil complet de l'enfant et son activité.",
          "Modifier le profil et les informations publiées.",
          "Supprimer complètement le profil de l'enfant.",
          "Retirer le consentement à tout moment.",
          "Refuser toute demande de recruteur sans justification.",
        ]),
        _S("4. Ce que le parent ne doit pas faire", "Ces limites protègent les enfants, les autres familles et une évaluation équitable.", [
          "Ne pas saisir un âge ou une date de naissance inexacts.",
          "Ne pas saisir un poste inexact.",
          "Ne pas envoyer de vidéos d'un autre enfant sans l'accord de son parent.",
          "Ne pas inclure de coordonnées dans les vidéos, commentaires ou champs du profil.",
          "Ne pas publier de noms d'école, d'adresses ou d'autres données identifiantes.",
        ]),
        _S("5. Suppression", "La suppression est complète, pas un masquage temporaire.", [
          "Le parent peut demander la suppression complète à tout moment.",
          "Le profil, les vidéos et les données liées sont supprimés sous 30 jours.",
          "Le profil n'est pas conservé après la suppression.",
          "Le parent reçoit une confirmation une fois la suppression terminée.",
        ]),
        _S("6. Infractions", "Les mesures sont proportionnées et documentées, centrées sur la sécurité de l'enfant.", [
          "Première étape : avertissement officiel et correction demandée.",
          "Étape suivante : suspension temporaire du compte.",
          "Infractions graves ou répétées : suppression définitive du compte.",
          "Tout soupçon de tort causé à un enfant est transmis immédiatement à l'équipe.",
        ]),
      ],
    ),
    PolicyDoc(
      id: 'scout',
      title: "Politique recruteur",
      summary: "Le recruteur passe uniquement par la plateforme et ne contacte jamais un joueur directement. Chaque demande va d'abord au parent.",
      appliesTo: "Recruteurs indépendants, d'académie ou de club après vérification",
      sections: [
        _S("1. Qui est le recruteur ?", "Un professionnel vérifié par l'équipe de la plateforme.", [
          "Le compte est activé après vérification de l'identité et de l'expérience.",
          "Le type de recruteur et l'organisation sont déclarés honnêtement.",
          "Le compte est personnel et ne peut être partagé.",
        ]),
        _S("2. Responsabilités du recruteur", "Le recruteur adopte une conduite professionnelle qui protège les joueurs.", [
          "Évaluer les joueurs avec objectivité et respect.",
          "Utiliser les données uniquement pour le recrutement sportif.",
          "Signaler tout contenu ou comportement suspect.",
        ]),
        _S("3. Règles de contact", "Le contact passe par la plateforme avec l'accord du parent.", [
          "Les demandes de contact sont envoyées uniquement depuis la plateforme.",
          "Les coordonnées n'apparaissent qu'après l'accord du parent.",
          "Tout contact ultérieur se fait avec le parent, pas avec l'enfant.",
          "Toute rencontre ou essai se fait en présence du parent ou avec son accord écrit.",
        ]),
        _S("4. Ce que le recruteur ne doit pas faire", "Ces limites ne sont pas négociables.", [
          "Ne jamais contacter un joueur directement, par aucun moyen.",
          "Ne jamais demander d'argent aux familles.",
          "Ne jamais promettre de contrat ou de transfert.",
          "Ne jamais télécharger ni publier les vidéos hors de la plateforme.",
        ]),
        _S("5. Données et confidentialité", "Les données des joueurs sont confiées en confiance.", [
          "Aucune donnée de joueur n'est stockée hors de la plateforme.",
          "Aucune donnée n'est partagée avec des tiers.",
          "Les coordonnées sont supprimées une fois leur objectif atteint.",
        ]),
        _S("6. Infractions", "Un processus gradué s'applique, la sécurité de l'enfant d'abord.", [
          "Avertissement officiel pour une infraction mineure.",
          "Suspension du compte en cas de récidive.",
          "Exclusion définitive pour tout contact direct avec un enfant ou demande d'argent.",
        ]),
      ],
    ),
    PolicyDoc(
      id: 'player',
      title: "Code de conduite du joueur",
      summary: "Des règles simples pour les jeunes joueurs : honnêteté, sécurité et respect. Le parent les explique et en assure le suivi.",
      appliesTo: "Joueurs de 11 à 16 ans sous supervision parentale",
      sections: [
        _S("1. Pour qui est ce code ?", "Pour les joueurs inscrits par leurs parents.", [
          "Ne crée pas de compte toi-même ; ton parent gère ton profil.",
          "Demande à ton parent tout ce que tu ne comprends pas.",
          "Respecter ce code te protège, toi et tes coéquipiers.",
        ]),
        _S("2. Honnêteté et fair-play", "Une évaluation juste commence par l'honnêteté.", [
          "Uniquement ton vrai âge et ton vrai poste.",
          "Les vidéos te montrent toi, pas un autre joueur.",
          "Aucun montage qui change ton vrai niveau.",
        ]),
        _S("3. La sécurité d'abord", "Ne partage aucune information personnelle.", [
          "Ne mentionne pas ton école, ton adresse ni ton numéro.",
          "Si quelqu'un te contacte hors de la plateforme, préviens ton parent immédiatement.",
          "N'accepte ni cadeau ni offre sans que ton parent le sache.",
        ]),
        _S("4. Vidéos", "Filme uniquement du football.", [
          "Pas de panneau d'école, de plaque de voiture ni ta maison à l'image.",
          "Évite les logos visibles qui pourraient révéler où tu es.",
          "Ton parent approuve chaque vidéo avant l'envoi.",
        ]),
        _S("5. Respect", "Un bon joueur est respectueux sur et en dehors du terrain.", [
          "Respecte tes coéquipiers, tes entraîneurs et les arbitres.",
          "Ne publie aucun contenu offensant ni moqueur.",
          "Encourage tes coéquipiers et apprends de tes erreurs.",
        ]),
        _S("6. En cas d'infraction", "Le but est de corriger et d'apprendre.", [
          "Le parent est informé de toute infraction.",
          "Une vidéo ou le profil peut être masqué jusqu'à correction.",
          "Des infractions répétées peuvent entraîner la suppression du profil.",
        ]),
      ],
    ),
  ],
};
