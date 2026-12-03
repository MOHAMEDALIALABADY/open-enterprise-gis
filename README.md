# Open Enterprise GIS (نظام GIS مؤسسي مفتوح المصدر)

<div dir="rtl">

## ما هذا المشروع؟

مجموعة خدمات خرائط وبيانات مكانية مفتوحة المصدر، تعمل عبر Docker Compose، ومرتبة بطريقة تشبه بنية ArcGIS Enterprise: بوابة، وخادم خرائط، وقاعدة بيانات مكانية، وبوابة وصول (Web Adaptor)، وطبقة للتخزين المؤقت للبلاطات.

هذا ليس نسخة من ArcGIS ولا يحتوي على أي منتج من Esri. هو بديل مفتوح يغطي الجزء الأكبر من الوظائف الأساسية، مع فروقات واضحة موضحة أدناه.

## المكونات

| مكون ArcGIS Enterprise | المكافئ المفتوح هنا | الإصدار المثبت | ملاحظات |
|---|---|---|---|
| Portal for ArcGIS (البوابة والفهرس) | صفحة بوابة ثابتة في مجلد `portal/` تقدمها nginx | — | بوابة خفيفة فقط. GeoNode خيار أكمل لاحقا، لكنه غير مضمن |
| ArcGIS Server / GIS Server (خدمات الخرائط) | GeoServer (`kartoza/geoserver`) | `2.28.6` | خدمات WMS و WFS و WMTS |
| تخزين البلاطات المؤقت (Server cache) | GeoWebCache داخل GeoServer | مع GeoServer | على المسار `/geoserver/gwc` |
| بلاطات متجهة (Vector tiles) | pg_tileserv (`pramsey/pg_tileserv`) | `20250131` | يقرأ من PostGIS مباشرة عبر `/tiles/` |
| خادم خرائط ثان (اختياري) | QGIS Server (`qgis/qgis-server`) | `3.44.16` | يعمل بالأمر `make qgis-up` فقط |
| Data Store (قاعدة البيانات المكانية) | PostgreSQL مع PostGIS (`postgis/postgis`) | `17-3.6` | تخزين البيانات، ودور قراءة فقط للخدمات |
| Web Adaptor (نقطة الدخول) | nginx (`nginx`) | `1.30.8-alpine` | نقطة دخول واحدة لكل الخدمات |
| الهوية والأدوار (Identity and roles) | مستخدمو GeoServer وأدواره المدمجة، ودور قاعدة بيانات للقراءة فقط | — | لا يوجد Keycloak في هذه النسخة |

## التشغيل

المتطلبات: Docker مع Docker Compose الإصدار 2، وأداة `make` (اختيارية، ويمكن تشغيل السكربتات يدويا)، وOpenSSL لتوليد كلمات المرور.

1. `make env` ينشئ ملف `.env` بكلمات مرور عشوائية (لا يستبدل ملفا موجودا).
2. `make up` يشغل الخدمات وينتظر حتى تصبح سليمة.
3. `make load-sample` يحمّل 11 عاصمة عربية كبيانات تجريبية، وينشرها في GeoServer باسم `demo:sample_capitals`.
4. `make check` يختبر نقاط الوصول الأساسية.
5. افتح `http://localhost:8080` في المتصفح.

ملف `.env.example` يحتوي على قيم نائبة باسم `CHANGE_ME`، وليست كلمات مرور حقيقية. غيّرها قبل أي استخدام فعلي. الأمر `make env` يملأها بقيم عشوائية في ملف `.env` الذي يستبعده Git.

## الحالة: ما الذي تم التحقق منه وما الذي لم يتم

- **لم يتم تشغيل الحزمة فعليا.** Docker غير متوفر في البيئة التي كُتبت فيها، لذلك لم يُنفذ `docker compose config` ولم تُختبر الخدمات ولا نقاط الوصول ولا التحميل.
- تم التحقق من أن ملف `docker-compose.yml` يُقرأ كـ YAML صالح، وأن كل وسم (tag) للصور المثبتة موجود فعلا في Docker Hub وقت الكتابة.
- السكربتات تم فحص بناء جملتها فقط، ولم تُشغّل ضد خدمات حية.
- ما يحتاج تجربة فعلية: ترتيب بدء الخدمات والفحوص الصحية (healthchecks، وخدمة pg_tileserv بلا فحص صحي لأن صورتها لا تحوي أداة فحص معروفة)، ومسارات nginx، وأوامر REST في GeoServer لإنشاء مساحة العمل والمخزن والطبقة، وتشغيل QGIS Server بالملف الافتراضي.
- بعد أول تشغيل، تحقق من إعداد GeoServer: في الإعدادات العامة (Global settings) ضع "Proxy base URL" على عنوان الموقع مع `/geoserver`، حتى تعيد الروابط في الخدمات العنوان الصحيح.

## الفروقات والنواقص مقارنة بـ ArcGIS Enterprise

- **لا يوجد مكافئ لـ ArcGIS Pro.** QGIS سطح مكتب مفتوح يمكنه الاتصال بـ PostGIS وGeoServer، لكنه ليس جزءا من هذه الحزمة ولا يعمل مثل ArcGIS Pro بالكامل.
- **لا يوجد مكافئ لـ Experience Builder أو Web AppBuilder.** التطبيقات تُبنى على خدمات WMS وWMTS والبلاطات المتجهة، أو يُستخدم تطبيق جاهز مثل MapStore أو GeoNode.
- **نموذج المشاركة مختلف.** ArcGIS Portal يشارك "عناصر" (Items) مع مجموعات وأدوار للمؤسسة. هنا الصلاحيات في GeoServer تكون على مستوى مساحة العمل والطبقة والمستخدم والدور، ولا توجد عناصر ومجموعات بالشكل نفسه.
- **الهوية.** المستخدمون وأدوارهم مدمجون في GeoServer فقط. لا يوجد SSO جاهز (Keycloak أو LDAP أو SAML أو OIDC). إضافتها خطوة لاحقة.
- **لا يوجد ArcGIS REST API.** الخدمات بصيغة Esri (مثل FeatureServer وMapServer) غير متوفرة، فالتطبيقات المبنية على واجهات Esri لن تعمل دون طبقة توافق.
- **لا يوجد ArcGIS Geoprocessing.** الأدوات المكانية على الخادم غير مضمنة. GeoServer لديه WPS كإضافة، لكنها غير مفعّلة هنا.
- **لا توجد عمليات تحرير بخدمات ArcGIS الكاملة.** GeoServer يدعم WFS-T، لكن إعداده للتحرير وصلاحياته غير مضبوطين هنا.
- **لا يوجد توفر عال.** كل الخدمات تعمل على جهاز واحد، بلا تجميع (Clustering) ولا نسخ احتياطي تلقائي. الحجوم (volumes) تحتاج نسخا احتياطية منفصلة.
- **لا يوجد HTTPS.** الحزمة تعمل على HTTP فقط. ضعها خلف شهادة TLS قبل أي استخدام حقيقي.
- **لا توجد عقود دعم.** المشروع يعتمد على مجتمعات المصدر المفتوح بدلا من دعم تجاري من Esri.

## الأمان

- غيّر كل كلمة مرور قبل التشغيل الفعلي. لا تنشر منفذ قاعدة البيانات، ولا تعرض لوحة إدارة GeoServer للإنترنت العام.
- ملف `.env` يحتوي على الأسرار، ولا يُرفع إلى Git أبدا.
- في الإنتاج، قيّد المسار `/geoserver/web/` على شبكات موثوقة (تعليق موجود في `nginx/default.conf`).

</div>

## English (short)

Open-source GIS stack in Docker Compose, laid out like ArcGIS Enterprise: a simple portal page, GeoServer (with GeoWebCache) as the GIS server, pg_tileserv for vector tiles, optional QGIS Server, PostgreSQL/PostGIS as the data store, and nginx as the Web Adaptor. Versions are pinned in `docker-compose.yml`.

Quick start: `make env`, `make up`, `make load-sample`, `make check`, then open `http://localhost:8080`.

**Not tested.** Docker was not available where this was written, so the stack has not been run. Only the YAML structure and the image tags (checked on Docker Hub) were verified. Please run `make config` and `make up` before relying on it.

Gaps against ArcGIS Enterprise: no ArcGIS Pro or Experience Builder equivalent, a different sharing model (GeoServer workspace and layer permissions, not Portal items and groups), no Keycloak or other SSO, no ArcGIS REST API compatibility, no geoprocessing server, no high availability, no HTTPS configured, and no commercial support.

## Files

- `docker-compose.yml`: the services, pinned versions, healthchecks
- `.env.example`: settings and placeholder passwords (`make env` creates `.env`)
- `nginx/default.conf`: the public entry point and routes
- `db/init/01-readonly-role.sh`: creates the read-only database role on first start
- `data/sample/sample_capitals.sql`: sample data (11 Arab capitals)
- `scripts/`: `gen-env.sh`, `load-sample.sh`, `geoserver-setup.sh` (runs inside GeoServer), `check.sh`
- `portal/index.html`: the landing page
- `Makefile`: shortcuts (`make help`)
