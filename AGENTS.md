# AGENTS.md — EchoMind (MD5TO)

- Life-story recorder: one guided question a day, answered in your own voice; on-device transcription; Time Capsules that stay sealed until a chosen date. App Store name "EchoMind: Life Story Recorder", bundle `com.md5to.echomind`, ASC app 6843231477.
- Repo md5to/echomind-ios, branch `main`. **Own code only** — never copy Evergreen, StillMe or any other MD5TO app.
- Design: night studio — midnight ink gradient, amber tape light, cream paper cards, serif (New York) titles, spinning tape reels, wax seals for capsules. Dark mode only.
- Content (Core/Prompts.swift): 8 chapters × 15 original questions = 120. Free: Roots, Family, Lessons, first 4 questions each (12) + 1 Time Capsule. Pro: everything, unlimited capsules, "The Book" PDF, no ads.
- Unique feature — Time Capsules: pick stories + a person + an open date; sealed with a countdown and a local notification at 9:00 on the day; once open, share as PDF.
- Sign-up first: Sign in with Apple or first name; guest allowed. All data on device (Documents/echomind-vault.json + Documents/Echoes/*.m4a, complete file protection). Delete everything in You tab + md5to.com/apps/echomind/delete.html.
- Money: StoreKit 2 `com.md5to.echomind.pro.monthly` ($5.99), `.yearly` ($39.99, 3-day free trial), `.lifetime` ($119.99). AdMob: one banner at the bottom of Library only (TEST ids until the EchoMind AdMob app exists).
- CI: build-check (Core tests + simulator build), screenshots (`-em-shot <screen>` → branch echomind-shots), testflight (key 7G52QHMDBK, secret ASC_KEY_P8). Never submit for review without Yulian's OK.
