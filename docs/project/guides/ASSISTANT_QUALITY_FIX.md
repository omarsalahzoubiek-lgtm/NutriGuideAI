# Assistant quality follow-up

The live trial showed repeated unsupported text and empty search cards. The assistant
now handles narrow, high-confidence app questions directly in Arabic/English; other
questions still use the selected provider and approved RAG data. The catalog reader
checks all existing slot filters when no slot was specified, uses normalized names
and translations, and distinguishes no matches from no active catalog. The plan reader
uses the stored local date and current-plan selection; focus reads existing meal windows
and ignores logged items. All proposed swaps still use list_alternatives and require
the existing confirmation action.

No changes to plan generation, calorie calculation, health classification, nutrition
limits or evaluate_meal. The pre-existing fixed 2000 kcal input in find_meals is
deliberately left unchanged pending approval to use the user's actual target. Search
results are not represented as guaranteed personally suitable plans.

The model's provisional text is buffered until a tool round is resolved to prevent
unsupported intermediate claims. Provider-only responses can appear later than before.
Tool calls/results are deduplicated within each turn. Old chat history stays on device;
start a new chat to verify the new behavior without prior erroneous model messages.

Test with:
    uv run pytest tests/ai/test_local_answers.py tests/ai/test_assistant.py tests/ai/test_groq_gateway.py -q

Integration test tests/api/test_assistant.py needs the configured throwaway PostgreSQL
test database, not the development database. Live Groq quality and actual catalog
availability must be tested on the user's device.

## تشغيل مرشد التطبيق على Render — 2026-12-19

يحتاج المرشد إلى اتصال بخادم التطبيق وحساب بالغ بملف مكتمل. عند تعطيل الذكاء الاصطناعي أو غياب المفتاح، تعرض الواجهة «مرشد التطبيق». يرسل Flutter السؤال الحالي وحده إلى خادم التطبيق مع الترويسة `X-Assistant-Mode: local`. لا يطلب هذا المسار موافقة على مشاركة البيانات مع جهة خارجية، ولا يمنحها أو يستهلك حصة المزوّد. عند تفعيل المزوّد يمكن اختيار مرشد التطبيق من شاشة الموافقة أو بعد تعذّر الإجابة.

تبقى الأسئلة المفتوحة والإملاء الصوتي معتمدة على إعدادات المزوّد وموافقة المستخدم. يحافظ المرشد على تنبيهات الطوارئ وعلى تأكيد المستخدم قبل الاستبدال. يتطلب عرض الطاقة المتبقية وجود هدف يومي وبيانات تغذية كافية. الأسئلة التي لا يدعمها مرشد التطبيق تعرض خيارات محددة يمكن تجربتها.

1. انشر خدمة الويب من الفرع `feature/custom-nutrition-plans` عبر **Manual Deploy → Deploy latest commit**. يمكن إبقاء `AI_ENABLED=false`. لا حاجة إلى قاعدة جديدة أو مفتاح لاختبار مرشد التطبيق.
2. بعد ظهور **Live**، أعد تحميل الموقع وافتح المرشد بحساب تجريبي بالغ. تأكد من نجاح سؤالين متتاليين مثل «كم باقي من سعراتي؟» و«كم الملح المسموح في اليوم؟». يرفق الرد الثاني مصدرًا.
3. حدّث تطبيق Android من الفرع نفسه مع الاحتفاظ بمفتاح التوقيع الحالي. يتطلب الوضع الجديد تحديث الخادم والعميل معًا.
4. إذا فشل التحقق من الحالة، أعد المحاولة أو سجّل الدخول مجددًا بحسب الرسالة. لفحص الخدمة راقب حالة `GET /api/v1/ai/status` ورمز الخطأ في `POST /api/v1/assistant/chat`. تجنّب تسجيل الرسائل ومفاتيح الوصول.

### التحقق المنفذ

- نجح 122 اختبارًا في `tests/ai` واختبارات API للمرشد والخطط المخصصة والعقد، و16 اختبارًا في `tests/services/test_ai_access.py`. اجتاز الخادم Ruff وmypy وفحص OpenAPI.
- نجح 145 اختبار Flutter للمرشد وشاشة اليوم والصور والعقد والبنية. شمل ذلك واجهة عربية وإنجليزية على شاشة 320×640 في المظهرين. نجح التحليل وبناء نسخة الويب.
- نجحت 12 محادثة اختبارية على تطبيق الاستضافة محليًا مع PostgreSQL وكتالوج التطبيق وتعطيل المزوّد. شملت المحاكاة إخفاق المزوّد وتدفّقًا فارغًا. ما زال اختبار الاتصال بحساب المزوّد الحقيقي وجهاز Android والنشر الفعلي منفصلًا عن هذه النتائج.

### فحص الصور والصوت في 19 ديسمبر 2026

- يفتح زر الصورة شاشة تحليل الوجبة لمراجعة النتيجة قبل التسجيل. يتطلب تحليل الصور والإملاء الصوتي تفعيل المزوّد على الخادم ومفتاحًا صالحًا وموافقة المستخدم. لا يتيح وضع مرشد التطبيق هاتين الوظيفتين. يدعم تطبيق Android التسجيل وقراءة الرد. يدعم الويب التسجيل في المتصفحات المتوافقة عبر HTTPS. تتطلب قراءة الرد بصوت مسموع تطبيق Android.
- يتحقق الخادم من تفعيل المزوّد والموافقة قبل معالجة التسجيل، ويرفض ملفًا فارغًا أو أكبر من 1,000,000 بايت أو مدة مُعلنة غير رقمية أو خارج النطاق من أكثر من صفر حتى 60 ثانية. إذا فشل التفريغ أو كان النص فارغًا تُستعاد المحاولة. يبقى النص للمراجعة قبل إرسال السؤال.
- نجحت 54 حالة محلية تشمل 41 حالة من المستودع و13 فحص تكامل مؤقتًا. استُخدمت ملفات WAV وM4A وJPEG تجريبية وردود مزوّد محاكية. لا تقيس هذه الاختبارات دقة التعرف على الأطعمة أو تفريغ اللهجة أو أداء الميكروفون على جهاز المستخدم.
- لإعادة اختبارات المستودع استخدم قاعدة بيانات الاختبار المؤقتة وشغّل الأمر التالي من مجلد الخادم.

```bash
uv run pytest -q tests/api/test_assistant_voice.py tests/api/test_assistant.py tests/api/test_vision.py tests/ai/test_groq_gateway.py
```

### تشخيص اتصال Groq على Render

في اختبار النشر يوم 19 ديسمبر 2026 أُعيدت إجابة محلية، وتعطّلت طلبات المزوّد الثلاثة. تسجيل HTTP 200 لمسار المحادثة وحده لا يثبت نجاح الإجابة. تحقّق من انتهاء البث بإطار `done` مع نص أو بطاقة وعدم وجود إطار `error`.

تزيل بوابة Groq المسافات الطرفية وعلامتي الاقتباس المحيطتين بالمفتاح وبادئة Bearer المكررة قبل إنشاء الترويسة. ترفض القيم غير الصالحة دون إرسالها. تعرض سجلات `nutriguide.ai.groq` حالة HTTP أو فئة خطأ النقل فقط. لا تسجّل نص الطلب أو تفاصيل الاستثناء أو قيمة المفتاح. تشمل اختبارات التحقق حالات المفاتيح المنسوخة والأعطال ونصوص الأخطاء التي قد تحتوي على معلومات خاصة.


### تفريغ السؤال بالعربية والتسجيل من المتصفح

نجح الرد النصي وتحليل صورة الوجبة بعد تصحيح تنسيق المفتاح على الخادم. أعاد الاختبار الصوتي الأول بعد الإصلاح كلمات عربية بحروف لاتينية. يمرّر الخادم الآن لغة التطبيق من `Accept-Language` إلى [Groq Speech to Text](https://console.groq.com/docs/speech-to-text) ويستخدم العربية افتراضيًا. يظل الإرسال خطوة منفصلة بعد المراجعة.

- افتح المرشد من «اليوم»، واختر الميكروفون ووافق على طلب الإذن. ينشئ المتصفح تسجيل WebM أو MP4 مؤقتًا بحسب دعمه. يحرّر التطبيق الرابط بعد التفريغ أو عند الإلغاء. لا يبدأ التسجيل بمجرد زيارة رابط المرشد على الويب.
- راجع النص، ثم اضغط «إرسال». لا يتطلب تصحيح اللغة على الخادم إعادة بناء تطبيق قديم يرسل ترويسة اللغة. للحصول على تغييرات واجهة الويب حدّث الصفحة.
- نجح 126 اختبارًا للخادم و44 اختبارًا لتطبيق Flutter وفحص التحليل. اختُبر الالتقاط والإلغاء والتحرير في Chrome بمدخل صوتي اصطناعي ووجهة رفع محلية. يلزم فحص إذن الميكروفون والتسجيل على هواتف فعلية أيضًا.
