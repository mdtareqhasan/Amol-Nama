# আমলনামা (Flutter অ্যাপ)

এটি আমলনামা প্রকল্পের Flutter অ্যাপ অংশ (`app/` ফোল্ডার)।

**বিস্তারিত ডকুমেন্টেশন** — ফিচার, স্থাপত্য, ডেটা মডেল, Google সিঙ্ক,
চালানোর নির্দেশ, টেস্ট ও সীমাবদ্ধতা — রিপোজিটরির root-এর
[`README.md`](../README.md)-তে আছে।

## দ্রুত শুরু

```powershell
cd app
flutter pub get
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8080
```

```powershell
flutter analyze
flutter test
flutter build web --release
flutter build apk --debug
```

Web-এ Google OAuth client id দিতে:

```powershell
flutter run -d web-server --dart-define=GOOGLE_CLIENT_ID=<web-client-id>.apps.googleusercontent.com
```

সংক্ষেপে: অ্যাপটি offline-first; ডেটা থাকে আপনার নিজের Google Sheet ও
Drive-এ (কেন্দ্রীয় ডেটাবেস নেই), স্থানীয় Drift/SQLite cache ও sync queue
সহ। Completion event append-only, invite token শুধু SHA-256 hash হিসেবে
সংরক্ষিত হয়।
