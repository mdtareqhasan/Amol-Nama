# আমলনামা (AmolNama)

> প্রতিদিনের আমল ট্র্যাক করুন, আরও ভালো জীবন গড়ুন।

কাগজের মাসিক আমল-চেকলিস্টের ডিজিটাল সংস্করণ — প্রতিদিনের আমল লিখুন, ইতিহাস
দেখুন, বিশ্লেষণ করুন, সাপ্তাহিক/মাসিক/বার্ষিক PDF প্রতিবেদন বানান এবং চাইলে
একটি দল হিসেবে একসাথে আমল করুন। অ্যাপটি **offline-first**: ইন্টারনেট ছাড়াই
সব কাজ হয়, সংযোগ ফিরলে ডেটা আপনার নিজের Google Sheet ও Drive-এ সিঙ্ক হয় —
কোনো কেন্দ্রীয় ডেটাবেস নেই।

| | |
|---|---|
| সংস্করণ | `1.0.0+1` |
| প্ল্যাটফর্ম | Web, Android, iOS |
| ভাষা | বাংলা (ডিফল্ট) ও English — অ্যাপের ভিতর থেকে বদলানো যায় |
| ব্যাকএন্ড | আপনার নিজের Google Sheet + Drive (কোনো সার্ভার নেই) |

## অ্যাপ ডাউনলোড (Android)

সর্বশেষ release থেকে APK ডাউনলোড করে install করুন:

- **সরাসরি ডাউনলোড:** [`app-release.apk` (v1.0.0)](https://github.com/mdtareqhasan/Amol-Nama/releases/download/v1.0.0/app-release.apk)
- **সব release:** <https://github.com/mdtareqhasan/Amol-Nama/releases>

APK-টি open করলেই install হবে (অজানা উৎস থেকে install-এর অনুমতি চাইতে পারে)।
Google-এর সাথে সংযোগ ঐচ্ছিক — অ্যাপটি ইন্টারনেট ছাড়াই পুরোপুরি ব্যবহার করা যায়।

---

## সূচিপত্র

- [ফিচার](#ফিচার)
- [স্ক্রিনসমূহ](#স্ক্রিনসমূহ)
- [প্রযুক্তি](#প্রযুক্তি)
- [স্থাপত্য](#স্থাপত্য)
- [ডেটা মডেল](#ডেটা-মডেল)
- [শুরু করা আমলের ক্যাটালগ ও দলিল](#শুরু-করা-আমলের-ক্যাটালগ-ও-দলিল)
- [বিশ্লেষণ ও পরামর্শ কীভাবে কাজ করে](#বিশ্লেষণ-ও-পরামর্শ-কীভাবে-কাজ-করে)
- [প্রতিবেদন (PDF)](#প্রতিবেদন-pdf)
- [Google সংযোগ ও সিঙ্ক](#google-সংযোগ-ও-সিঙ্ক)
- [দলগত ব্যবহার](#দলগত-ব্যবহার)
- [চালানো ও বিল্ড](#চালানো-ও-বিল্ড)
- [টেস্ট](#টেস্ট)
- [প্রজেক্ট কাঠামো](#প্রজেক্ট-কাঠামো)
- [গোপনীয়তা ও সীমাবদ্ধতা](#গোপনীয়তা-ও-সীমাবদ্ধতা)
- [ডেভেলপমেন্ট নোট](#ডেভেলপমেন্ট-নোট)

---

## ফিচার

- **আজকের চেকলিস্ট** — প্রতিটি আমল `সম্পন্ন / আংশিক / বিরতি / হয়নি` হিসেবে
  লগ করুন, নোট ও মুড লিখুন; আগের/পরের দিনেও একইভাবে লিখতে পারবেন (backlog)।
- **নিজের আমল যোগ করা** — নাম (বাংলা + ঐচ্ছিক English), লক্ষ্য, বিভাগ,
  `করা` (positive) নাকি `এড়িয়ে চলা` (negative), দৈনিক নাকি সাপ্তাহিক।
- **ইতিহাস** — সব raw লগ এন্ট্রি তারিখ অনুযায়ী দেখুন।
- **বিশ্লেষণ** — সম্পন্নের হার, ধারাবাহিকতা, ৭/৩০ দিনের গড়, উন্নতির ধারা,
  আমলভিত্তিক ও বিভাগভিত্তিক হার, current/best streak।
- **পরামর্শ (Insights)** — নিয়ম-ভিত্তিক, ব্যাখ্যাযুক্ত পরামর্শ। প্রতিটি
  কার্ডে কারণ, কোন data window থেকে এসেছে, confidence এবং সীমাবদ্ধতা লেখা
  থাকে। কোনো বাহ্যিক AI বা সার্ভার ব্যবহৃত হয় না।
- **PDF প্রতিবেদন** — সাপ্তাহিক (রবিবার–শনিবার), মাসিক (ক্যালেন্ডার মাস)
  অথবা বার্ষিক পরিসর; নিজের অথবা দলগত aggregate। সাথে হাতে পূরণের জন্য
  **ফাঁকা চার্ট** PDF-ও তৈরি হয়।
- **আমলের দলিল** — প্রতিটি ক্যাটালগ আমলের জন্য কুরআন আয়াত ও হাদিসের
  উদ্ধৃতি, বাংলা ও English অনুবাদসহ।
- **দল** — admin আমন্ত্রণ পাঠান, সদস্য যোগ দেওয়ার অনুরোধ করেন, admin
  অনুমোদন করলে Sheet-এ Drive permission দেওয়া হয়। সবার অগ্রগতি একসাথে
  দেখা ও তুলনা করা যায়।
- **Offline-first** — সব পরিবর্তন স্থানীয় SQLite-তে জমা হয় এবং sync
  queue থেকে ইন্টারনেট পেলেই Sheet-এ যায়।
- **দুই ভাষা** — বাংলা সংখ্যা, মাস ও সপ্তাহের নামসহ সম্পূর্ণ বাংলা UI;
  English-এও পুরোপুরি ব্যবহারযোগ্য।

## স্ক্রিনসমূহ

ফোনে ভাসমান (floating) bottom bar থাকে — **হোম, আজ, ইতিহাস, বিশ্লেষণ, আরও**;
"আরও" মেনু থেকে প্রতিবেদন, পরামর্শ, দলিল, দল ও সেটিংসে যাওয়া যায়।
ট্যাবলেট/ডেস্কটপে (`>= 720px`) সব ডেস্টিনেশন navigation rail-এ দেখায়।
স্টার্টআপে প্রিমিয়াম splash দেখায়, প্রথমবার খুললে onboarding দেখায় এবং
এরপর হোম ড্যাশবোর্ডে নিয়ে যায়। ডিজাইন সিস্টেম: emerald/deep-forest/sage
প্যালেট, antique-gold accent, paper-white background, ২০px card radius
(`lib/core/theme/paper_theme.dart`, `lib/features/common/islamic_art.dart`)।

| রুট | স্ক্রিন | কাজ |
|---|---|---|
| `/home` | হোম (`HomeScreen`) | greeting, hero, আজকের অগ্রগতি, quick action, সাপ্তাহিক ধারা, দৈনিক দলিল, সাম্প্রতিক কার্যকলাপ |
| `/` | আজ (`TodayScreen`) | দিনের আমল, অগ্রগতি, নোট/মুড |
| `/history` | ইতিহাস (`HistoryScreen`) | সাম্প্রতিক সব লগ এন্ট্রি |
| `/analytics` | বিশ্লেষণ (`AnalyticsScreen`) | হার, ধারা, বিভাগ ও সদস্যভিত্তিক পরিসংখ্যান |
| `/reports` | প্রতিবেদন (`ReportsScreen`) | সাপ্তাহিক/মাসিক/বার্ষিক PDF ডাউনলোড |
| `/suggestions` | পরামর্শ (`SuggestionsScreen`) | ব্যাখ্যাযুক্ত rule-based পরামর্শ কার্ড |
| `/group` | দল (`GroupScreen`) | সদস্য, আমন্ত্রণ, অনুমোদন, ভূমিকা |
| `/settings` | সেটিংস (`SettingsScreen`) | ভাষা, Google সংযোগ, সিঙ্ক, গোপনীয়তা |
| `/onboarding` | স্বাগতম (`OnboardingScreen`) | প্রথমবারের পরিচিতি ও প্রাথমিক পছন্দ |
| `/references` | আমলের দলিল (`ReferencesScreen`) | প্রতিটি আমলের কুরআন ও হাদিস উদ্ধৃতি |

> রিপোজিটরির root-এ রাখা ছবিগুলো (WhatsApp Image ...) অ্যাপের স্ক্রিনশট নয় —
> এগুলো মূল কাগজের মাসিক চেকলিস্টের ছবি, যেগুলো থেকে আমলের ক্যাটালগ তৈরি
> করা হয়েছে।

## প্রযুক্তি

Flutter প্রকল্পটি `app/` ফোল্ডারে আছে।

| অংশ | প্রযুক্তি |
|---|---|
| Framework | Flutter 3.44.9 / Dart 3.12.2 (SDK `^3.12.2`) |
| State management | Riverpod (`flutter_riverpod` 3.5) |
| Routing | `go_router` 18 — `StatefulShellRoute` দিয়ে branch অনুযায়ী state ধরে রাখে |
| স্থানীয় ডেটাবেস | Drift 2.36 (SQLite) — native-এ সরাসরি, web-এ WASM |
| ব্যাকএন্ড API | `googleapis` 19 (Sheets v4 + Drive v3), `google_sign_in` 7.2 |
| চার্ট | `fl_chart` 1.3 |
| PDF | `pdf` 3.14 + `printing` 5.16 — বাংলা ফন্ট (Noto Sans Bengali) embed করা |
| অন্যান্য | `intl`, `uuid`, `crypto` (SHA-256), `flutter_secure_storage`, `shared_preferences` |

## স্থাপত্য

```mermaid
flowchart TB
    UI["features/ — Today, History, Analytics,<br/>Reports, Suggestions, Group, Settings"]
    P["app/providers.dart<br/>Riverpod providers"]
    R["AmolRepository<br/>স্থানীয় source of truth + sync queue"]
    DB[("Drift / SQLite<br/>11টি টেবিল")]
    ENG["AnalyticsEngine + SuggestionEngine<br/>domain/"]
    SYNC["SyncService<br/>push → pull, conflict resolution"]
    API["WorkbookApi<br/>GoogleWorkbookApi / FakeWorkbookApi (demo)"]
    G["Google Sheets + Drive<br/>আপনার নিজের Drive-এ একটি ফোল্ডার ও স্প্রেডশিট"]

    UI --> P --> R
    R --> DB
    P --> ENG
    R -->|"প্রতিটি পরিবর্তন queue-তে"| SYNC --> API --> G
    G -->|"remote rows pull"| SYNC --> R
```

মূল নীতিগুলো:

1. **UI-এর source of truth স্থানীয় ডেটাবেস।** Repository-র সব mutation
   প্রথমে Drift-এ লেখে এবং একই সাথে sync queue-তে একটি operation জমা করে।
2. **Completion event append-only।** পুরনো এন্ট্রি কখনো update হয় না;
   undo করলে নতুন একটি `undone` compensating event লেখা হয়। কোনো দিনের
   কার্যকর অবস্থা = `clientTime` অনুযায়ী সবচেয়ে নতুন event।
3. **Idempotent sync।** প্রতিটি event/version-এর স্থির id থাকায় retry /
   rate-limit হলেও Sheet-এ duplicate row হয় না।
4. **Conflict resolution:** version-যুক্ত entity-তে দূরের (remote) নতুন
   সংস্করণ জিতলে স্থানীয় পরিবর্তন বাতিল বলে চিহ্নিত হয়; স্থানীয় নতুন
   হলে row update করা হয়।

## ডেটা মডেল

### স্থানীয় টেবিল (Drift, schema v2)

| টেবিল | কাজ |
|---|---|
| `HabitRows` | আমলের সংজ্ঞা: শিরোনাম (বাংলা/English), বিভাগ, polarity, লক্ষ্য, frequency, active, version |
| `HabitLogRows` | append-only completion event |
| `DailyNoteRows` | প্রতিদিনের নোট ও মুড |
| `MemberRows` | সদস্য: role (`admin`/`member`), status (`active`/`pending`/`rejected`/`removed`) |
| `InviteRows` | আমন্ত্রণ — plaintext token নয়, শুধু SHA-256 hash |
| `GoalRows` | সদস্যভিত্তিক লক্ষ্য (target rate) |
| `SettingRows` | ভাষা, spreadsheet/folder id, mode ইত্যাদি key-value |
| `SyncQueueRows` | পাঠানো বাকি operation (payload, attempts, last error) |
| `ReportSnapshotRows` | তৈরি প্রতিবেদনের snapshot |
| `SyncCursorRows` | সিঙ্ক অবস্থা |
| `AuditRows` | admin কাজের audit trail |

### মূল ধারণা

- **Status:** `done` (সম্পন্ন), `partial` (আংশিক), `skipped` (বিরতি),
  `missed` (হয়নি), `undone` (ফিরিয়ে নেওয়া)।
- **Polarity:** `positive` হলে `done` মানে কাজটি করা হয়েছে; `negative`
  (avoid-habit) হলে `done` মানে আচরণটি এড়িয়ে চলা হয়েছে।
- **Frequency:** `daily` প্রতিদিন প্রত্যাশিত; `weekly` শুধু সপ্তাহের
  anchor দিনে (রবিবার) প্রত্যাশিত হিসেবে গণনা করা হয়।
- **দিনের হার:** `(সম্পন্ন + আংশিক × ০.৫) / প্রত্যাশিত`।

### Google Sheet-এর ট্যাব (Workbook schema v1)

নতুন workbook তৈরি হলে Drive-এ "আমলনামা" ফোল্ডারে একটি spreadsheet তৈরি
হয় এবং নিচের ৯টি ট্যাব header row সহ seed করা হয়। কলামের ক্রম contract —
নতুন কলাম সবসময় শেষে append করতে হবে, মাঝখানে নয়।

| ট্যাব | উদ্দেশ্য |
|---|---|
| `Meta` | schema/app version, locale, owner email, mode, created/updated |
| `Members` | সদস্য তালিকা |
| `Invites` | আমন্ত্রণ (token hash) |
| `Habits` | আমলের সংজ্ঞা |
| `HabitLogs` | সব completion event |
| `DailyNotes` | প্রতিদিনের নোট |
| `Goals` | লক্ষ্য |
| `Settings` | সদস্যভিত্তিক সেটিংস |
| `AuditLog` | audit trail |

## শুরু করা আমলের ক্যাটালগ ও দলিল

- **`assets/content/habit_catalog.json`** — ৬৯টি যাচাইকৃত প্রারম্ভিক আমল,
  ১৬টি বিভাগে (ফজর, যোহর বাদ, আসর বাদ, মাগরিব বাদ, ইশা বাদ, অন্যান্য,
  দুআ ও যিকির, ঘুম ও সকাল, শরীর ও স্বাস্থ্য, পরিবার ও সম্পর্ক, কাজ ও
  উৎপাদনশীলতা, শেখা ও বই, মানসিক প্রশান্তি, দান/সেবা/কৃতজ্ঞতা, স্ক্রিন
  ভারসাম্য, ব্যক্তিগত পর্যালোচনা)। এর মধ্যে ৬৩টি positive ও ৬টি
  avoid-habit; ৬৫টি দৈনিক ও ৪টি সাপ্তাহিক।
- প্রথম চালুতে সরবরাহকৃত শীটের আমলগুলো (সালাহ + দুআ গ্রুপ) seed হয়;
  অতিরিক্ত starter আমলগুলো ব্যবহারকারীর পছন্দ অনুযায়ী যোগ হয়। আধ্যাত্মিক
  আমল ও avoid-habit আলাদা করে opt-out করা যায় (Settings / onboarding)।
- ক্যাটালগ থেকে তৈরি আমলের id হয় `cat:<catalog-id>` — ফলে re-import
  করলে duplicate হয় না। একই বাংলা শিরোনামের হাতে-তৈরি আমল থাকলে সেটি
  untouched থাকে।
- **`assets/content/amol_references.json`** — ৬৯টি আমলের প্রতিটির জন্য
  মোট ১৩৮টি উদ্ধৃতি (৬৪টি কুরআন, ৭৪টি হাদিস), বাংলা ও English
  অনুবাদ এবং সূত্র (সূরাহ:আয়াত / গ্রন্থ ও হাদিস নম্বর) সহ।

## বিশ্লেষণ ও পরামর্শ কীভাবে কাজ করে

`AnalyticsEngine` (domain/analytics) একই event stream থেকে সব হিসাব করে,
তাই chart, স্ক্রিন ও PDF কখনো পরস্পরবিরোধী হয় না:

- সম্পন্নের হার, ধারাবাহিকতা (active দিন / মোট দিন)
- rolling ৭ দিন ও ৩০ দিনের গড় (logged দিন দিয়ে weighted)
- উন্নতি = শেষ তৃতীয়াংশের হার − প্রথম তৃতীয়াংশের হার
- positive আমলের হার বনাম negative (এড়িয়ে চলা) আমলের হার আলাদা করে
- আমলভিত্তিক: expected, successes, partials, current streak, best streak
- বিভাগভিত্তিক ও সদস্যভিত্তিক হার

`SuggestionEngine` (domain/suggestions) rule-based ও explainable:

| নিয়ম | কখন দেখায় |
|---|---|
| তথ্য নেই | পরিসরে কোনো প্রত্যাশিত আমল নেই |
| ছোট সংস্করণ দিয়ে শুরু | দুর্বলতম আমলের হার < ৪০% এবং ধারাবাহিকতা < ৬০% |
| সময়/পরিবেশ বদলান | ≥ ৪ দিন প্রত্যাশিত, একদিনও সম্পন্ন হয়নি |
| যা ভালো চলছে ধরে রাখুন | সেরা আমলের হার ≥ ৮০% |
| তালিকা ছোট করুন | একসাথে ≥ ১০টি সক্রিয় আমল |
| ইতিবাচক বিকল্প দিন | avoid-habit এড়িয়ে চলার হার < ৫০% |
| উন্নতি/ধীরগতির ধারা | শেষ বনাম শুরুর তৃতীয়াংশে ≥ ৫% পার্থক্য |
| দলগত চ্যালেঞ্জ | বিভাগভিত্তিক হারে সর্বোচ্চ–সর্বনিম্ন পার্থক্য ≥ ৩০% |

## প্রতিবেদন (PDF)

- পরিসর: **সাপ্তাহিক** (রবিবার–শনিবার), **মাসিক** (ক্যালেন্ডার মাস),
  **বার্ষিক** (জানুয়ারি–ডিসেম্বর); নিজের অথবা দলগত aggregate।
- PDF-এ থাকে: সারাংশ কার্ড (সম্পন্নের হার, ধারাবাহিকতা, ৭ দিনের গড়,
  উন্নতি), দৈনিক ধারার line chart, বিভাগভিত্তিক bar chart, আমলভিত্তিক
  টেবিল এবং পরামর্শ থাকলে সেগুলোও।
- বাংলা গ্লিফের জন্য Noto Sans Bengali font PDF-তে embed করা হয়, তাই
  কোনো প্ল্যাটফরমেই "box" অক্ষর দেখায় না। ফাইলের নাম:
  `AmolNama_Report_<yyyy-MM-dd>.pdf`।
- **ফাঁকা চার্ট** (`AmolNama_BlankChart_<date>.pdf`) একই ছকসহ ছাপার জন্য —
  হাতে পূরণ করা যায়।

## Google সংযোগ ও সিঙ্ক

1. Settings → **Google দিয়ে সংযোগ** → Sheets, Drive (`drive.file` scope)
   ও profile অনুমতি দেওয়া হয়।
2. **নতুন আমলনামা তৈরি** চাপলে Drive-এ ফোল্ডার + spreadsheet তৈরি হয়
   এবং id দুটি স্থানীয় সেটিংসে সংরক্ষিত হয়।
3. প্রতিটি পরিবর্তন queue-তে জমে; **এখন সিঙ্ক করুন** চাপলে (বা সংযোগের
   সময়) push হয়, তারপর remote rows pull হয়ে স্থানীয় cache আপডেট হয়।

সিঙ্কের বিবরণ:

- OAuth scope গুলো সীমিত রাখা হয়েছে: `spreadsheets`, `drive.file`,
  `userinfo.email`, `userinfo.profile`। টোকেন এই কোডে সংরক্ষণ করা হয় না —
  প্ল্যাটফর্ম SDK-ই token-এর মালিক।
- `401` পেলে একবার পুনঃঅনুমতি নেওয়া হয়; ব্যর্থ হলে "needs reconnect"
  অবস্থা দেখায়। `429`/quota error-এ queue অক্ষত থেকে retry হয়
  (backoff: `2^attempts` সেকেন্ড, সর্বোচ্চ ৫ মিনিট)।
- Google সংযোগ না থাকলে অ্যাপ **demo mode**-এ চলে — পুরো অ্যাপটি
  `FakeWorkbookApi` (in-memory) দিয়ে স্থানীয় cache-এর উপরেই কাজ করে।

## দলগত ব্যবহার

1. Admin নিজের Google অ্যাকাউন্ট দিয়ে workbook তৈরি করেন — সেটিই দলের
   source of truth।
2. Group স্ক্রিন থেকে আমন্ত্রণ তৈরি হয়: plaintext token শুধু একবার
   দেখানো হয়, সংরক্ষণ হয় শুধু তার SHA-256 hash (ডিফল্ট মেয়াদ ১৪ দিন,
   সর্বোচ্চ ২৫ বার ব্যবহারযোগ্য)।
3. সদস্য লিংক খুলে join request পাঠালে তার status হয় `pending`।
4. Admin অনুমোদন করলে (`active`) তবেই তার Gmail-এ Sheet-এর Drive
   permission (`writer`) দেওয়া হয়। Reject / remove / revoke করা যায়;
   সদস্য remove হলে তার queued operation গুলো ফেলে দেওয়া হয়।
5. Admin role বদলাতে, আমন্ত্রণ বাতিল করতে এবং member-দের role পরিবর্তন
   করতে পারেন — সবকিছুই AuditLog-এ লেখা হয়।

## চালানো ও বিল্ড

### প্রয়োজনীয়তা

- Flutter **3.44.9** / Dart **3.12.2** (পরীক্ষিত সংস্করণ;
  `environment.sdk: ^3.12.2`)
- Android build-এর জন্য Android SDK; iOS build-এর জন্য Xcode + macOS;

### শুরু

```powershell
git clone https://github.com/mdtareqhasan/Amol-Nama.git
cd Amol-Nama\app
flutter pub get
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8080
```

অ্যাপটি `http://127.0.0.1:8080`-এ চলবে। Android: `flutter run -d <device>`।

Drift-এর generated কোড (`lib/data/local/app_database.g.dart`) রিপোতেই আছে;
schema বদলালে পুনরায় generate করুন:

```powershell
dart run build_runner build
```

### Google OAuth সেটআপ (আসন্ন প্রোডাকশনের জন্য)

- **Web:** Google Cloud-এ Web OAuth client তৈরি করে build-time-এ দিন:

  ```powershell
  flutter run -d web-server --dart-define=GOOGLE_CLIENT_ID=<web-client-id>.apps.googleusercontent.com
  ```

- **Android:** নিজস্ব `android/app/google-services.json` দিন (রিপোতে নেই),
  অথবা `--dart-define=GOOGLE_SERVER_CLIENT_ID=<web-client-id>` দিন (কোডে একটি
  ডিফল্ট web client id আছে) **এবং** একই Google Cloud প্রজেক্টে Android OAuth
  client তৈরি করুন: package `com.amolnama.amolnama`, debug SHA-1
  `83:85:BD:E6:B4:1F:1E:FC:EB:72:5E:67:0C:BA:35:3D:DB:5E:CB:45`
  (release build-এর জন্য upload key-এর SHA-1 আলাদা করে যোগ করুন)।
  এটি না থাকলে সাইন-ইনে `DEVELOPER_ERROR [28444]` আসবে এবং Settings-এ
  অ্যাকাউন্ট সংযুক্ত দেখাবে না।
- **iOS:** নিজস্ব `ios/Runner/GoogleService-Info.plist` দিন (রিপোতে নেই)।
- Google Cloud-এ Sheets API ও Drive API চালু করে OAuth consent screen
  সম্পন্ন করুন; প্রয়োজনে verificationও করুন।

### Release build

```powershell
flutter build web --release
flutter build apk --debug
```

> সতর্কতা: `android/app/build.gradle.kts`-এ release build বর্তমানে debug
> key দিয়ে sign হয় (TODO চিহ্নিত)। প্রোডাকশন রিলিজের আগে নিজস্ব
> signing config যোগ করুন।

## টেস্ট

```powershell
cd app
flutter analyze        # স্ট্যাটিক বিশ্লেষণ
flutter test           # একমাত্র টেস্ট এন্ট্রি পয়েন্ট
```

মোট ৩৯টি টেস্ট, ৭টি ফাইলে:

| ফাইল | যা যাচাই করে |
|---|---|
| `test/app_widget_test.dart` | onboarding, আজকের স্ক্রিনে লগ করা, empty state |
| `test/default_amol_test.dart` | ক্যাটালগের bilingual শিরোনাম, idempotent import, spiritual/negative opt-out |
| `test/repository_and_analytics_test.dart` | newest-event resolution, undo, negative polarity, streak, invite hash, member removal |
| `test/sync_test.dart` | workbook provision, offline queue → ঠিক একবার push, rate-limit retry, pull ও version conflict |
| `test/report_pdf_test.dart` | PDF validity, ফাঁকা চার্ট, খালি পরিসর, বার্ষিক পরিসর |
| `test/pdf_export_artifacts_test.dart` | দুটি PDF `build/pdf-samples/`-এ লেখে (inspect করার জন্য) |
| `test/amol_reference_test.dart` | প্রতিটি আমলে ≥ ১টি দলিল, সূত্র ও দ্বিভাষিক অনুবাদ, বাংলা script পবিত্রতা |

PDF artifact দেখতে:

```powershell
python tool/inspect_pdf.py <pdf> <png>
```

## প্রজেক্ট কাঠামো

```
Amol-Nama/
├── README.md                  <- এই ফাইল
├── app/                       <- Flutter অ্যাপ
│   ├── lib/
│   │   ├── main.dart          <- bootstrap: ভাষা লোড, default আমল seed, onboarding gate
│   │   ├── app/providers.dart <- Riverpod providers (repository, sync, session, ...)
│   │   ├── core/              <- localization (bn/en), strings, paper theme
│   │   ├── domain/
│   │   │   ├── models.dart          <- Habit, Member, Invite, Suggestion, ...
│   │   │   ├── analytics/           <- AnalyticsEngine
│   │   │   ├── suggestions/         <- SuggestionEngine (rule-based)
│   │   │   └── catalog/             <- habit catalog ও আমলের দলিল loader
│   │   ├── data/
│   │   │   ├── local/         <- Drift schema + platform connection (native/WASM)
│   │   │   ├── remote/        <- Google auth, WorkbookApi, sheet schema, SyncService
│   │   │   └── repository/    <- AmolRepository: স্থানীয় উৎস + sync queue
│   │   └── features/          <- splash, home, today, history, analytics,
│   │                            reports, suggestions, group, settings,
│   │                            onboarding, references, navigation
│   │                            (shell + go_router), common (premium widgets
│   │                            ও Islamic art painters)
│   ├── assets/content/        <- habit_catalog.json, amol_references.json
│   ├── assets/images/         <- mosque/arch/pattern/lantern/botanical/
│   │                            paper-texture ও onboarding PNG illustration
│   ├── assets/fonts/          <- Noto Sans Bengali (Regular + Bold)
│   ├── android/  ios/  web/
│   ├── test/                  <- ৭টি টেস্ট ফাইল, ৩৯টি টেস্ট
│   └── tool/                  <- build_references.py, inspect_pdf.py,
│                                generate_ui_assets.py (UI ছবি তৈরি), cdp_smoke.py
└── *.jpeg                     <- মূল কাগজের চেকলিস্টের রেফারেন্স ছবি
```

## গোপনীয়তা ও সীমাবদ্ধতা

- **কেন্দ্রীয় ডেটাবেস নেই।** ব্যক্তিগত মোডে আপনার নিজের Sheet, দলগত মোডে
  admin-এর Sheet-ই source of truth।
- Google Sheet-এ **row-level security নেই**: সম্পাদনার অনুমতি পাওয়া সদস্য
  কাঁচা সারি দেখতে পারেন। অ্যাপের "নিজের প্রোফাইল" ফিল্টার নিরাপত্তা
  সীমানা হিসেবে গণ্য করবেন না — আসল সীমানা Drive permission।
- **ব্যক্তিগত নোট** দলের Sheet-এ লেখা হয় না (Settings থেকে চালু করা
  যায়)।
- আমন্ত্রণ টোকেন plaintext-এ কোথাও সংরক্ষিত হয় না; এক-ক্লিকে স্বয়ংক্রিয়
  join এই সংস্করণে নেই — admin অনুমোদন আবশ্যক।
- পরামর্শগুলো নিয়ম-ভিত্তিক এবং কারণ ও সীমাবদ্ধতা সহ দেখানো হয়; এগুলো
  চিকিৎসা বা ধর্মীয় নিশ্চয়তা নয়।
- Sheet-এ English শিরোনাম/লক্ষ্য কলাম নেই (schema v1) — দ্বিভাষিক
  শিরোনাম স্থানীয়ভাবে ও ক্যাটালগ থেকে আসে।
- হোমে Hijri তারিখ দেখানো হয় না (অ্যাপে নির্ভরযোগ্য Hijri ডেটা সোর্স নেই);
  notification/reminder ও theme সেটিংসের কোনো ব্যাকএন্ড ফিচার এখনো নেই,
  তাই সেগুলোর জন্য নিষ্ক্রিয় toggle যোগ করা হয়নি।

## ডেভেলপমেন্ট নোট

- Drift schema বদলালে `schemaVersion` বাড়ান, migration লিখুন এবং
  `dart run build_runner build` চালান (`app_database.g.dart` পুনঃgenerate
  হবে)।
- Workbook schema-তে নতুন কলাম যোগ করলে **সবসময় শেষে** append করুন —
  row positional ভাবে লেখা হয়, header নাম দিয়ে পড়া হয়।
- কোনো mutation যোগ করলে Repository-তে লিখুন এবং `_enqueue(...)` দিয়ে
  sync queue-তে দিন, তবে UI সরাসরি Drift-এ লিখবেন না।
- UI-এর লেখা `lib/core/localization.dart`-এর `L10n` map-এ যোগ করুন
  (বাংলা ও English দুটোই) — স্ক্রিনে হার্ডকোডেড বাংলা এড়িয়ে চলুন
  (`group_screen`-এর মতো পুরনো জায়গা ব্যতীত, সেগুলো ধীরে ধীরে migrate হচ্ছে)।
- টেস্টে `FakeWorkbookApi` ব্যবহার করুন; আসল Google API কখনো টেস্ট থেকে
  ডাকা হয় না।
