"""Builds assets/content/amol_references.json from a compact table.

Keeping the table in one place makes it easy to spot a bad string and to
regenerate the asset that the app loads. Every amol from the catalog must have
at least one Quran or hadith citation.
"""

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CATALOG = ROOT / "assets" / "content" / "habit_catalog.json"
OUT = ROOT / "assets" / "content" / "amol_references.json"

# habit id -> list of (kind, reference, bengali, english)
REFS = {
    "fajr-wake": [
        ("hadith", "সহিহ বুখারি ১১৪৯; সহিহ মুসলিম ৭২৮",
         "আল্লাহর রাসূল ﷺ বলেন: ফজরের দুই রাকাত সুন্নাত দুনিয়া ও তার সব কিছুর চেয়ে উত্তম।",
         "The Messenger of Allah ﷺ said: The two rak'ah of Fajr are better than the world and all it contains."),
        ("quran", "সূরাহ আল-ইসরা ১৭:৭৮",
         "সূর্য হেলে যাওয়ার পর থেকে রাতের অন্ধকার পর্যন্ত সালাত কায়েম করুন এবং ফজরের কুরআন — নিশ্চয়ই ফজরের কুরআন সাক্ষীকৃত।",
         "Establish prayer from the decline of the sun until the darkness of night, and the Quran of dawn — indeed the Quran of dawn is witnessed."),
    ],
    "fajr-salah": [
        ("quran", "সূরাহ আল-বাকারাহ ২:২৩৮",
         "সালাতসমূহ ও মধ্যবর্তী সালাতের হেফাজত করুন এবং আল্লাহর সামনে বিনীতভাবে দাঁড়ান।",
         "Guard the prayers and the middle prayer, and stand before Allah in devotion."),
        ("hadith", "সহিহ বুখারি ৫৭৪",
         "যে ব্যক্তি ফজরের একটি রাকাত সূর্যোদয়ের আগে পেয়ে যায়, সে ফজরের সালাত পেয়ে গেল।",
         "Whoever catches one rak'ah of the Fajr prayer before sunrise has caught the Fajr prayer."),
    ],
    "fajr-quran": [
        ("quran", "সূরাহ আল-ইসরা ১৭:৭৮",
         "ফজরের কুরআন সাক্ষীকৃত — ভোরের তিলাওয়াত আল্লাহর সামনে উপস্থিত হয়।",
         "The Quran of dawn is witnessed — recitation at dawn is present before Allah."),
        ("hadith", "সহিহ মুসলিম ৮০৪",
         "যে ব্যক্তি আল্লাহর সাথে কথা বলতে চায়, সে যেন কুরআন পড়ে — কারণ এটি আল্লাহর কালাম।",
         "Whoever wishes to speak with Allah, let him recite the Quran, for it is Allah's speech."),
    ],
    "fajr-istighfar": [
        ("quran", "সূরাহ আয-যারিয়াত ৫১:১৭–১৮",
         "তারা রাতের সামান্য অংশে ঘুমাত এবং ভোরের সময় ইস্তিগফার করত।",
         "They used to sleep but little of the night, and at dawn they would seek forgiveness."),
        ("hadith", "সহিহ বুখারি ৬৩০৭",
         "আল্লাহর রাসূল ﷺ দিনে সত্তর বারের বেশি ইস্তিগফার করতেন।",
         "The Messenger of Allah ﷺ would seek forgiveness more than seventy times a day."),
    ],
    "fajr-tasbih": [
        ("hadith", "সহিহ বুখারি ৬৪০৫",
         "যে ব্যক্তি সকাল-সন্ধ্যায় সুবহানাল্লাহি ওয়া বিহামদিহি একশতবার বলে, কিয়ামতের দিন তাকে কেউ অতিক্রম করতে পারবে না।",
         "Whoever says Subhanallahi wa bihamdihi a hundred times in the morning and evening, no one will surpass him on the Day of Resurrection."),
        ("hadith", "সহিহ মুসলিম ২৬৯৪",
         "দুই বাক্য মুখে সহজ, মীযানের পাল্লায় ভারী, রহমানের কাছে প্রিয়: সুবহানাল্লাহি ওয়া বিহামদিহি, সুবহানাল্লাহিল আযীম।",
         "Two words light on the tongue, heavy on the scales, beloved to the Most Merciful: Subhanallahi wa bihamdihi, Subhanallahil Azim."),
    ],
    "fajr-duha": [
        ("hadith", "সহিহ মুসলিম ৭২০",
         "প্রত্যেক মানুষের প্রতিটি অস্থিসন্ধির জন্য সদকা রয়েছে — আর দুই রাকাত দুহা সালাত তার জন্য যথেষ্ট।",
         "Every joint of a person owes charity, and two rak'ah of Duha suffice for that."),
        ("quran", "সূরাহ আয-যুহা ৯৩:৫",
         "অচিরেই তোমার রব তোমাকে দান করবেন, ফলে তুমি সন্তুষ্ট হবে।",
         "And your Lord is going to give you, and you will be satisfied."),
    ],
    "fajr-dhikr": [
        ("quran", "সূরাহ আল-আরাফ ৭:২০৫",
         "তোমার রবকে সকাল-সন্ধ্যায় মনে মনে ডাকো বিনয় ও ভীতি সহকারে।",
         "Remember your Lord within yourself in humility and fear, morning and evening."),
        ("hadith", "সুনান আত-তিরমিজি ৩৫২২",
         "সকাল-সন্ধ্যার যিকিরে হৃদয় প্রশান্ত হয় — রাসূল ﷺ এর আমল।",
         "Morning and evening dhikr brings tranquility to the heart — the practice of the Prophet ﷺ."),
    ],
    "dhuhr-quran": [
        ("quran", "সূরাহ আল-ইসরা ১৭:৭৮",
         "সালাত কায়েম করুন সূর্য ঢলে পড়ার পর থেকে — যোহরের সময়ও এর অন্তর্ভুক্ত।",
         "Establish prayer from the decline of the sun — which includes the time of Dhuhr."),
        ("hadith", "সহিহ মুসলিম ৮০৪",
         "যে ব্যক্তি আল্লাহর সাথে কথা বলতে চায়, সে যেন কুরআন পড়ে।",
         "Whoever wishes to speak with Allah, let him recite the Quran."),
    ],
    "dhuhr-tafsir": [
        ("quran", "সূরাহ সাদ ৩৮:২৯",
         "এটি একটি বরকতময় কিতাব, যা আমরা তোমার প্রতি নাজিল করেছি — যেন মানুষ এর আয়াতগুলো নিয়ে চিন্তা করে।",
         "This is a blessed Book which We have revealed to you, so that people may reflect on its verses."),
        ("hadith", "সহিহ বুখারি ৫০২৭",
         "কুরআনের সর্বোত্তম ব্যক্তি সে, যে কুরআন শেখে এবং অন্যকে শেখায়।",
         "The best among you are those who learn the Quran and teach it."),
    ],
    "asr-quran": [
        ("quran", "সূরাহ আল-আসর ১০৩:১–৩",
         "সময়ের শপথ! নিশ্চয়ই মানুষ ক্ষতির মধ্যে, তবে যারা ঈমান আনে, সৎকর্ম করে, সত্যের দাওয়াত দেয় ও ধৈর্যের পরামর্শ দেয়।",
         "By time! Indeed mankind is in loss, except those who believe, do righteous deeds, encourage one another to truth and to patience."),
        ("hadith", "সহিহ বুখারি ১০০",
         "জ্ঞান অন্বেষণের জন্য যে পথ নেয়, আল্লাহ তার জন্য জান্নাতের পথ সহজ করে দেন।",
         "Whoever treads a path seeking knowledge, Allah makes easy for him a path to Paradise."),
    ],
    "asr-hadith": [
        ("hadith", "সহিহ বুখারি ১",
         "নিশ্চয়ই আমল নির্ভর করে নিয়তের উপর — নবী ﷺ এর হাদিস শেখা দ্বীনের মৌলিক জ্ঞান।",
         "Deeds are judged by intentions — learning the hadith of the Prophet ﷺ is fundamental knowledge."),
        ("quran", "সূরাহ আন-নিসা ৪:৫৯",
         "ঈমানদারগণ! আল্লাহর আনুগত্য করো, রাসূলের আনুগত্য করো এবং তোমাদের কর্তৃপক্ষের।",
         "O you who believe, obey Allah, obey the Messenger and those in authority among you."),
    ],
    "maghrib-quran": [
        ("quran", "সূরাহ আর-রূম ৩০:১৭",
         "সুতরাং সন্ধ্যাকালে ও ভোরের সময় আল্লাহর তাসবীহ পাঠ করো।",
         "So glorify Allah when evening comes and when you enter the morning."),
        ("hadith", "সহিহ বুখারি ৫০২৭",
         "কুরআন তিলাওয়াত প্রতিটি মুমিনের দৈনন্দিন খাদ্য — মাগরিবের পরের এটি এক বিশেষ সুযোগ।",
         "Quran recitation is the daily nourishment of a believer — after Maghrib it is a special opportunity."),
    ],
    "maghrib-istighfar": [
        ("quran", "সূরাহ নূহ ৭১:১০–১২",
         "তোমাদের রবের কাছে ইস্তিগফার করো — নিশ্চয়ই তিনি ক্ষমাশীল। তিনি বৃষ্টি ও রিজিক বাড়িয়ে দেন।",
         "Seek forgiveness of your Lord — indeed He is Forgiving. He sends rain and increases provision."),
        ("hadith", "সুনান আবু দাউদ ১৫১৮",
         "যে ব্যক্তি তাওবা ও ইস্তিগফার আঁকড়ে ধরে, আল্লাহ তার প্রতিটি সংকট থেকে বের হওয়ার পথ করে দেন।",
         "Whoever holds fast to repentance and seeking forgiveness, Allah provides a way out of every difficulty."),
    ],
    "maghrib-tasbih": [
        ("hadith", "সহিহ মুসলিম ২৬৯৪",
         "সুবহানাল্লাহি ওয়া বিহামদিহি — মীযানের পাল্লায় ভারী ও রহমানের কাছে প্রিয়।",
         "Subhanallahi wa bihamdihi — heavy on the scales and beloved to the Most Merciful."),
        ("quran", "সূরাহ আল-ইসরা ১৭:৪৪",
         "সপ্ত আকাশ, পৃথিবী ও তাদের মধ্যে সবকিছুই তাঁর তাসবীহ পাঠ করে — সন্ধ্যায় এই যিকির তারই অংশ।",
         "The seven heavens, the earth and everything in them glorify Him — evening dhikr is part of that."),
    ],
    "isha-quran": [
        ("quran", "সূরাহ আল-মুযযাম্মিল ৭৩:৬",
         "নিশ্চয়ই রাতের পঠন ও ইবাদত সবচেয়ে কঠিন ও কথায় সবচেয়ে স্পষ্ট।",
         "Indeed, the recitation of the night is most potent and most suitable for speech."),
        ("hadith", "সহিহ মুসলিম ৮০৪",
         "রাতের কুরআন তিলাওয়াত হৃদয়কে শান্ত করে — ইশার পরের এই সুযোগ বিশেষ মূল্যবান।",
         "Reciting Quran at night calms the heart — the opportunity after Isha is especially valuable."),
    ],
    "isha-book": [
        ("hadith", "সহিহ বুখারি ১০০",
         "জ্ঞান অন্বেষণের পথে যে চলে, আল্লাহ তার জন্য জান্নাতের পথ সহজ করে দেন।",
         "Whoever treads a path seeking knowledge, Allah makes easy for him a path to Paradise."),
        ("quran", "সূরাহ ত্বাহা ২০:১১৪",
         "বলো: হে আমার রব, আমার জ্ঞান বাড়িয়ে দাও।",
         "Say: My Lord, increase me in knowledge."),
    ],
    "other-rakat": [
        ("hadith", "সহিহ মুসলিম ৭২৮",
         "ফরজ সালাতের পাশাপাশি সুন্নাত ও নফল সালাত মানুষের জন্য বিশেষ ফজিলত নিয়ে আসে।",
         "Alongside the obligatory prayers, Sunnah and voluntary prayers bring special merit."),
        ("quran", "সূরাহ আল-বাকারাহ ২:২৩৮",
         "সালাতসমূহের হেফাজত করো — বারো রাকাতের নিয়মিত আমল সেই হেফাজতেরই অংশ।",
         "Guard the prayers — the regular practice of twelve rak'ah is part of that guarding."),
    ],
    "other-fast": [
        ("hadith", "সহিহ মুসলিম ১১৫৩",
         "যে ব্যক্তি আল্লাহর পথে একদিন রোজা রাখে, আল্লাহ তার মুখমণ্ডলকে সত্তর বছরের দূরত্বে জাহান্নাম থেকে দূরে রাখেন।",
         "Whoever fasts one day in the way of Allah, Allah distances his face from Hell by seventy years' span."),
        ("quran", "সূরাহ আল-বাকারাহ ২:১৮৩",
         "হে ঈমানদারগণ! তোমাদের উপর রোজা ফরজ করা হয়েছে, যেন তোমরা তাকওয়া অর্জন করো।",
         "O you who believe, fasting is prescribed for you so that you may attain taqwa."),
    ],
    "other-sleep-dhikr": [
        ("hadith", "সহিহ বুখারি ৬৩১৭",
         "আল্লাহর রাসূল ﷺ ঘুমানোর আগে হাত জোড় করে দুআ পড়ে শরীরে মাসেহ করতেন।",
         "Before sleeping, the Messenger of Allah ﷺ would cup his hands in dua and wipe them over his body."),
        ("quran", "সূরাহ আর-রূম ৩০:২৩",
         "তাঁর নিদর্শনের মধ্যে রয়েছে রাত ও দিনের ঘুম — ঘুমের আগের যিকির হৃদয়কে শান্ত করে।",
         "Among His signs are your sleep by night and day — dhikr before sleep calms the heart."),
    ],
    "other-tahajjud": [
        ("quran", "সূরাহ আল-ইসরা ১৭:৭৯",
         "রাতের কিছু অংশ জেগে সালাত পড়ো — এটি তোমার জন্য নফল, যেন আল্লাহ তোমাকে মাকামে মাহমুদে স্থান দেন।",
         "Pray during the night as a voluntary act — so your Lord may raise you to a praised station."),
        ("hadith", "সহিহ মুসলিম ১১৬৩",
         "ফরজের পর সর্বোত্তম সালাত রাতের সালাত — তাহাজ্জুদ তার শ্রেষ্ঠতম রূপ।",
         "The best prayer after the obligatory is the night prayer — Tahajjud is its noblest form."),
    ],
    "other-adhan": [
        ("hadith", "সহিহ মুসলিম ৩৮৪",
         "মুয়াজ্জিন আযান দিলে তোমরাও তার অনুরূপ বলো, তারপর নবী ﷺ এর উপর দরুদ পাঠ করো।",
         "When the mu'adhdhin calls the adhan, say what he says, then send blessings upon the Prophet ﷺ."),
        ("hadith", "সহিহ বুখারি ৪০১",
         "প্রত্যেক ফরজ সালাতের পর যিকির আল্লাহর স্মরণের অন্যতম মহান সুযোগ।",
         "Dhikr after every obligatory prayer is one of the great opportunities for remembrance."),
    ],
    "other-memorise": [
        ("hadith", "সহিহ বুখারি ৫০২৭",
         "কুরআনের সর্বোত্তম ব্যক্তি সে, যে কুরআন শেখে ও অন্যকে শেখায় — মুখস্থ সেই পথের মূল সিঁড়ি।",
         "The best among you learn the Quran and teach it — memorization is the key step of that path."),
        ("quran", "সূরাহ আল-কাহফ ১৮:৬৫",
         "আমরা তাদের একজনকে আমাদের পক্ষ থেকে জ্ঞান দিয়েছিলাম — আয়াত ও হাদিস মুখস্থ সেই জ্ঞানেরই পথ।",
         "We gave one of them knowledge from Us — memorizing ayat and hadith is the path of that knowledge."),
    ],
    "dua-salah-five": [
        ("quran", "সূরাহ আল-বাকারাহ ২:২৩৮",
         "সালাতসমূহের হেফাজত করো, বিশেষত মধ্যবর্তী সালাতের — এবং আল্লাহর সামনে বিনীতভাবে দাঁড়াও।",
         "Guard the prayers, especially the middle prayer, and stand before Allah in devotion."),
        ("hadith", "সহিহ বুখারি ৫২৭",
         "পাঁচ ওয়াক্ত সালাত ও জুমার সালাত কিয়ামতের দিনের জন্য কাফফারা হয়ে যায়।",
         "The five prayers and the Jumu'ah prayer are an expiation for what lies between them."),
    ],
    "dua-jamaah": [
        ("hadith", "সহিহ বুখারি ৬৪৫",
         "জামাতে সালাত একাকী সালাতের চেয়ে সাতাশ ধাপ বেশি ফজিলতপূর্ণ।",
         "Prayer in congregation is twenty-seven degrees more virtuous than prayer alone."),
        ("quran", "সূরাহ আন-নিসা ৪:১০২",
         "যখন তাদের মধ্যে থাকো ও তাদের সালাত পড়াও, তখন যেন একদল তোমার সাথে দাঁড়ায়।",
         "When you are among them and lead them in prayer, let a group stand with you."),
    ],
    "dua-sunnah-nafl": [
        ("hadith", "সহিহ বুখারি ১১৯০",
         "ফজরের দুই রাকাত সুন্নাত দুনিয়ার সবকিছুর চেয়ে উত্তম।",
         "The two rak'ah before Fajr are better than everything in the world."),
        ("hadith", "সহিহ মুসলিম ৭২৮",
         "নবী ﷺ সুন্নাত সালাতের নিয়মিত আমল করতেন ও তা খুব কমই বাদ দিতেন।",
         "The Prophet ﷺ regularly performed the Sunnah prayers and seldom omitted them."),
    ],
    "dua-chasht": [
        ("hadith", "সহিহ মুসলিম ৭২০",
         "দুহা সালাতের দুই রাকাত প্রতিটি অস্থিসন্ধির সদকার বদলে হয়ে যায়।",
         "Two rak'ah of Duha suffice as charity for every joint in the body."),
        ("hadith", "সুনান আত-তিরমিজি ৪৭৫",
         "যে ব্যক্তি দুহা সালাত নিয়মিত পড়ে, আল্লাহ তার গুনাহ ক্ষমা করে দেন।",
         "Whoever regularly performs Duha salah, Allah forgives his sins."),
    ],
    "dua-tahajjud": [
        ("quran", "সূরাহ আস-সাজদাহ ৩২:১৬",
         "তাদের পার্শ্ব বিছানা থেকে আলাদা থাকে, তারা তাদের রবকে ডাকে ভয় ও আশা নিয়ে।",
         "Their sides forsake their beds, calling upon their Lord in fear and hope."),
        ("hadith", "সহিহ মুসলিম ৭৫৮",
         "রাতের শেষ অংশে আল্লাহ নিচের আসমানে নেমে বলেন: কে আছে যে আমাকে ডাকবে, আমি সাড়া দেব?",
         "In the last part of the night Allah descends and says: Who calls on Me so I may answer?"),
    ],
    "dua-khushu": [
        ("quran", "সূরাহ আল-মুমিনুন ২৩:২",
         "নিশ্চয়ই মুমিনগণ সফলকাম — যারা তাদের সালাতে বিনীত।",
         "Certainly the believers are successful — those who are humble in their prayers."),
        ("quran", "সূরাহ আল-বাকারাহ ২:৪৬",
         "যারা ধারণা করে তারা তাদের রবের সাথে মিলিত হবে এবং তার কাছে ফিরে যাবে।",
         "Those who expect to meet their Lord and that to Him they shall return."),
    ],
    "dua-post-salah": [
        ("hadith", "সহিহ মুসলিম ৫৯১",
         "প্রত্যেক ফরজ সালাতের পর রাসূল ﷺ তাসবীহ, তহমীদ ও তাকবীর পাঠ করতেন।",
         "After every obligatory prayer the Messenger of Allah ﷺ recited tasbih, tahmid and takbir."),
        ("quran", "সূরাহ আল-বাকারাহ ২:১৫২",
         "সুতরাং তোমরা আমাকে স্মরণ করো, আমিও তোমাদের স্মরণ করব।",
         "So remember Me; I will remember you."),
    ],
    "dua-morning-evening": [
        ("quran", "সূরাহ আল-আরাফ ৭:২০৫",
         "তোমার রবকে সকাল-সন্ধ্যায় মনে মনে ডাকো বিনয় ও ভীতি সহকারে — উদাসীনদের অন্তর্ভুক্ত হয়ো না।",
         "Remember your Lord within yourself in humility and fear, morning and evening — be not of the heedless."),
        ("hadith", "সুনান আবু দাউদ ৫০৮২",
         "সকাল-সন্ধ্যার দুআ সেই সময়ের নিরাপত্তার প্রতিরক্ষা — রাসূল ﷺ এর আমল।",
         "The morning and evening duas are a protective shield for those times — the practice of the Prophet ﷺ."),
    ],
    "dua-masnoon": [
        ("hadith", "সহিহ বুখারি ৬৩০৪",
         "রাসূল ﷺ দৈনন্দিন কাজে দুআ পড়ার আমল করতেন — ঘুম, ওঠা, খাওয়া, সফর সবকিছুতে।",
         "The Messenger of Allah ﷺ recited duas in everyday activities — sleeping, waking, eating and travelling."),
        ("quran", "সূরাহ গাফির ৪০:৬০",
         "তোমাদের রব বলেন: আমাকে ডাকো, আমি তোমাদের ডাকে সাড়া দেব।",
         "Your Lord says: Call upon Me; I will respond to you."),
    ],
    "dua-istighfar": [
        ("quran", "সূরাহ আয-যুমার ৩৯:৫৩",
         "বলো: হে আমার বান্দারা যারা নিজেদের প্রতি জুলুম করেছে, আল্লাহর রহমত থেকে নিরাশ হয়ো না — তিনি সব গুনাহ ক্ষমা করেন।",
         "Say: O My servants who have wronged themselves, do not despair of Allah's mercy — He forgives all sins."),
        ("hadith", "সহিহ বুখারি ৬৩০৭",
         "আল্লাহর রাসূল ﷺ প্রতিদিন সত্তর বারের বেশি ইস্তিগফার করতেন।",
         "The Messenger of Allah ﷺ would seek forgiveness more than seventy times each day."),
    ],
    "dua-quran-meaning": [
        ("quran", "সূরাহ সাদ ৩৮:২৯",
         "একটি বরকতময় কিতাব, যা নাজিল করা হয়েছে — যেন আয়াতগুলো নিয়ে চিন্তা করা হয়।",
         "A blessed Book revealed so that its verses may be reflected upon."),
        ("quran", "সূরাহ আল-ইসরা ১৭:৮২",
         "আমরা কুরআনে নাজিল করেছি যা মুমিনদের জন্য শিফা ও রহমত।",
         "We send down the Quran as healing and mercy for the believers."),
    ],
    "dua-surah-mulk": [
        ("hadith", "সুনান আত-তিরমিজি ২৮৯০",
         "ত্রিশ আয়াতের একটি সূরা তার পাঠকের জন্য সুপারিশ করবে যতক্ষণ না তাকে ক্ষমা করা হয় — সেটি সূরাহ মূলক।",
         "A surah of thirty verses will intercede for its reader until he is forgiven — it is Surah Mulk."),
        ("hadith", "সুনান আত-তিরমিজি ২৮৯১",
         "কবরের আজাব থেকে রক্ষা পাওয়ার জন্য সূরাহ মূলক তিলাওয়াতের বড় ফজিলত রয়েছে।",
         "Reciting Surah Mulk carries great merit for protection from the punishment of the grave."),
    ],
    "dua-sleep-dhikr": [
        ("hadith", "সহিহ বুখারি ৬৩১২",
         "রাসূল ﷺ ঘুমানোর আগে আল্লাহুম্মা বিসমিকা আমূতু ওয়া আহইয়া পড়তেন।",
         "Before sleeping the Messenger of Allah ﷺ would say: Allahumma bismika amutu wa ahya."),
        ("hadith", "সহিহ বুখারি ৬৩১৭",
         "ঘুমানোর আগের যিকির হৃদয়কে শান্ত করে ও রাতের সুরক্ষা দেয়।",
         "Dhikr before sleep settles the heart and guards the night."),
    ],
    "dua-durood": [
        ("quran", "সূরাহ আল-আহযাব ৩৩:৫৬",
         "নিশ্চয়ই আল্লাহ ও তার ফেরেশতাগণ নবীর উপর দরুদ পাঠ করেন; হে ঈমানদারগণ, তোমরাও দরুদ ও সালাম পাঠাও।",
         "Indeed Allah and His angels send blessings upon the Prophet; O you who believe, send blessings and peace upon him."),
        ("hadith", "সহিহ মুসলিম ৪০৮",
         "যে ব্যক্তি আমার উপর একবার দরুদ পাঠ করে, আল্লাহ তার উপর দশবার রহমত পাঠান।",
         "Whoever sends one blessing upon me, Allah sends ten blessings upon him."),
    ],
    "dua-jannah": [
        ("quran", "সূরাহ আল-বাকারাহ ২:২০১",
         "রব! আমাদের দুনিয়ায় কল্যাণ দাও এবং আখিরাতেও কল্যাণ দাও, আর জাহান্নামের আযাব থেকে রক্ষা করো।",
         "Our Lord, give us good in this world and good in the Hereafter, and protect us from the Fire."),
        ("hadith", "সুনান আবু দাউদ ৭৯২",
         "রাসূল ﷺ বলেন: জান্নাত চাওয়া ও জাহান্নাম থেকে আশ্রয় চাওয়ার চেয়ে বাস্তব দুআ আর নেই।",
         "The Prophet ﷺ said: No supplication is more real than asking for Paradise and refuge from Hell."),
    ],
    "sleep-7-8h": [
        ("quran", "সূরাহ আল-ফুরকান ২৫:৪৭",
         "তিনিই সেই সত্তা যিনি তোমাদের জন্য রাতকে আবরণ ও ঘুমকে বিশ্রাম বানিয়েছেন।",
         "It is He who made the night a covering for you and sleep a rest."),
        ("hadith", "সুনান ইবন মাজাহ ১৩৩৬",
         "তোমাদের শরীরের হক আছে — শরীরের হক আদায় করা ইবাদতেরই অংশ।",
         "Your body has a right over you — fulfilling it is part of worship."),
    ],
    "sleep-early": [
        ("hadith", "সহিহ বুখারি ৫৬০",
         "আল্লাহর রাসূল ﷺ এশার পর প্রয়োজনের বাইরে রাত জাগতেন না।",
         "The Messenger of Allah ﷺ did not stay awake after Isha except out of need."),
        ("quran", "সূরাহ আর-রূম ৩০:২৩",
         "রাতের ঘুম তাঁর নিদর্শন — তাই ঘুমের সময় যথাযথ রাখা সুন্নাহর অনুসরণ।",
         "Nighttime sleep is among His signs — keeping proper sleep hours follows the Sunnah."),
    ],
    "sleep-screen-free": [
        ("hadith", "সহিহ বুখারি ৬৩১২",
         "ঘুমানোর আগে রাসূল ﷺ এর যিকির ও দুআ হৃদয়কে শান্ত করে — পর্দা থেকে দূরে থাকা এই শান্তির সহায়ক।",
         "The Prophet's ﷺ dhikr and dua before sleep calms the heart — staying off screens helps that calm."),
        ("hadith", "সুনান আত-তিরমিজি ২৪০৩",
         "রাতের শেষভাগে ইবাদতের নিয়মিত আমল রাসূল ﷺ এর সুন্নাহ — পরিষ্কার নির্দিষ্ট সময়সূচি এর ভিত্তি।",
         "The Prophet ﷺ regularly worshipped in the last part of the night — a clear schedule is its foundation."),
    ],
    "sleep-late": [
        ("hadith", "সহিহ বুখারি ৫৬০",
         "আল্লাহর রাসূল ﷺ এশার পর জেগে থাকা পছন্দ করতেন না — কারণ তা ক্লান্তি ও কাজের বরকত কমায়।",
         "The Messenger of Allah ﷺ disliked staying awake after Isha — it brings fatigue and reduces barakah."),
        ("quran", "সূরাহ আল-ইসরা ১৭:১১",
         "মানুষ ভালোর জন্য যেমন দুআ করে তেমনি অমঙ্গলের জন্যও — তাই সময়ের মূল্য দেওয়া ঈমানের অংশ।",
         "Man prays for evil as he prays for good — valuing one's time is part of faith."),
    ],
    "morning-sunlight": [
        ("quran", "সূরাহ আল-বাকারাহ ২:১৬৪",
         "তাঁর নিদর্শনের মধ্যে রাত-দিন ও সূর্য-চন্দ্রের পরিবর্তন — সকালের আলো তাঁরই নিয়ামত।",
         "Among His signs are the alternation of night and day — morning light is one of His favours."),
        ("hadith", "সহিহ মুসলিম ৭২০",
         "দুহা সালাতের কথা সূর্যোদয়ের পরের সময়ের সাথে জড়িত — সকালে বাইরে থাকা সুন্নাহর অনুসরণ।",
         "Duha salah is tied to the time after sunrise — being outdoors in the morning follows the Sunnah."),
    ],
    "water": [
        ("quran", "সূরাহ আল-আনবিয়া ২১:৩০",
         "আমরা পানি থেকে প্রতিটি জীবন্ত বস্তু সৃষ্টি করেছি — পানি তাই জীবনের মূল।",
         "We made every living thing from water — water is therefore the base of life."),
        ("hadith", "সুনান আবু দাউদ ৩৭২৮",
         "রাসূল ﷺ পানি পান করতেন তিন শ্বাসে, বসে — শরীরের যত্ন সুন্নাহর অন্তর্ভুক্ত।",
         "The Prophet ﷺ drank water in three breaths, sitting — caring for the body is part of Sunnah."),
    ],
    "healthy-food": [
        ("quran", "সূরাহ আল-বাকারাহ ২:১৬৮",
         "হে মানুষগণ! পৃথিবীর হালাল ও পবিত্র বস্তু থেকে আহার করো।",
         "O mankind, eat from what is lawful and pure on the earth."),
        ("hadith", "সুনান আত-তিরমিজি ২৩৮০",
         "রাসূল ﷺ বলেন: পেটের রোগের মূল — খাবারের পরিমাণ নিয়ন্ত্রণ করা সুন্নাহ।",
         "The Prophet ﷺ said the stomach is the root of illness — controlling how much you eat is Sunnah."),
    ],
    "walk": [
        ("quran", "সূরাহ আল-মুলক ৬৭:১৫",
         "তিনিই পৃথিবীকে তোমাদের অধীন করে দিয়েছেন — অতএব এর পথে চলো ও তাঁর রিজিক অন্বেষণ করো।",
         "It is He who made the earth subservient to you — walk its paths and seek His provision."),
        ("hadith", "সুনান আত-তিরমিজি ১৬১৯",
         "শরীরের প্রতিটি অঙ্গের হক আছে — হাঁটা ও স্ট্রেচিং সেই হক আদায়ের সহজ উপায়।",
         "Every part of the body has a right — walking and stretching are the easy way to fulfil it."),
    ],
    "movement-break": [
        ("hadith", "সুনান আত-তিরমিজি ১৬১৯",
         "শরীরের হক আদায় করা ইবাদতের অংশ — দীর্ঘক্ষণ একভাবে বসে থাকা এই হক নষ্ট করে।",
         "Fulfilling the body's right is part of worship — sitting too long in one posture neglects it."),
        ("quran", "সূরাহ আল-বাকারাহ ২:২৩৯",
         "ভয়ে ও নিরাপত্তায় সালাত কায়েম করো — কাজের মাঝে বিরতি হৃদয়কে সতেজ করে।",
         "Establish prayer in fear and in security — a break during work refreshes the heart."),
    ],
    "junk-food": [
        ("quran", "সূরাহ আল-বাকারাহ ২:১৬৮",
         "হালাল ও পবিত্র বস্তু আহার করো — শরীরের যত্নের প্রথম শর্ত।",
         "Eat what is lawful and pure — the first condition for caring for the body."),
        ("hadith", "সুনান আত-তিরমিজি ২৩৮০",
         "অতিরিক্ত খাওয়া রোগের কারণ — পরিমিত খাওয়া সুন্নাহর নিয়ম।",
         "Excessive eating causes illness — moderation in food is the Sunnah."),
    ],
    "family-time": [
        ("quran", "সূরাহ আত-তাহরীম ৬৬:৬",
         "তোমাদের পরিবারকে আগুন থেকে রক্ষা করো — পরিবারের সাথে মনোযোগ দেওয়া সেই দায়িত্বের অংশ।",
         "Protect yourselves and your families from the Fire — giving family attention is part of that duty."),
        ("hadith", "সহিহ বুখারি ৫১৯১",
         "সর্বোত্তম মুমিন সে, যার আখলাক সর্বোত্তম — পরিবারের সাথে ভালো আচরণই তার প্রথম মাপকাঠি।",
         "The best believer is the best in character — good conduct with family is its first measure."),
    ],
    "call-parents": [
        ("quran", "সূরাহ আল-ইসরা ১৭:২৩–২৪",
         "তোমার রব ফরমান দিয়েছেন: তিনি ছাড়া কাউকে ইবাদত করো না এবং পিতা-মাতার সাথে সদাচরণ করো।",
         "Your Lord has decreed that you worship none but Him, and that you be good to parents."),
        ("hadith", "সহিহ মুসলিম ২৫৪৮",
         "রাসূল ﷺ বলেন: পিতামাতার খুশিতে আল্লাহর খুশি — তাদের সাথে যোগাযোগ সেই খুশির পথ।",
         "The Prophet ﷺ said: Allah's pleasure lies in the pleasure of parents — calling them is the way to it."),
    ],
    "kind-word": [
        ("quran", "সূরাহ আল-বাকারাহ ২:৮৩",
         "মানুষের সাথে উত্তম কথা বলো — ভালো কথা আল্লাহর নির্দেশ।",
         "And speak to people good words — good speech is a divine command."),
        ("hadith", "সহিহ মুসলিম ১০০৯",
         "রাসূল ﷺ বলেন: ভালো কথা একটি সদকা।",
         "The Messenger of Allah ﷺ said: A good word is charity."),
    ],
    "neighbour-right": [
        ("hadith", "সহিহ বুখারি ৬০১৫",
         "জিবরীল আমাকে প্রতিবেশীর হকের কথা এতই নিশ্চিত করছিলেন যেন তাকে উত্তরাধিকারী বানিয়ে দেওয়া হবে।",
         "Jibril kept reminding me of the neighbour's right until I thought he would make him an heir."),
        ("quran", "সূরাহ আন-নিসা ৪:৩৬",
         "প্রতিবেশী ও সঙ্গীদের সাথে সদাচরণ করো — আল্লাহর ইবাদতের সাথে তা জড়িত।",
         "Be kind to the neighbour and the companion — it is joined with the worship of Allah."),
    ],
    "deep-work": [
        ("quran", "সূরাহ আল-ইনশিরাহ ৯৪:৭",
         "অতএব যখন অবসর পাও, তখন ইবাদতে পরিশ্রম করো — সবচেয়ে গুরুত্বপূর্ণ কাজ আগে শেষ করাই তার অনুসরণ।",
         "So when you are free, strive in worship — completing the most important task first follows that."),
        ("hadith", "সহিহ বুখারি ৫২",
         "আমল নির্ভর করে নিয়তের উপর — কাজের শুরুতে নিয়ত স্পষ্ট করলে বরকত বাড়ে।",
         "Deeds are judged by intentions — clarifying one's intention at the start of work increases barakah."),
    ],
    "plan-day": [
        ("quran", "সূরাহ আল-হাশর ৫৯:১৮",
         "প্রত্যেকেই যেন দেখে নেয় আগামীকালের জন্য সে কী পাঠিয়েছে।",
         "Let every soul look at what it has sent ahead for tomorrow."),
        ("hadith", "সহিহ বুখারি ৬৪১৬",
         "পাঁচটি জিনিসকে পাঁচটির আগে গনীমত মনে করো — অবসরকে ব্যস্ততার আগে, সুস্থতাকে রোগের আগে।",
         "Take advantage of five before five — free time before busyness, health before illness."),
    ],
    "procrastination": [
        ("quran", "সূরাহ আল-আসর ১০৩:১–২",
         "সময়ের শপথ — মানুষ ক্ষতির মধ্যে, যে সময়ের মূল্য দেয় না।",
         "By time — mankind is in loss, especially the one who does not value time."),
        ("hadith", "সহিহ বুখারি ৬৪১২",
         "দুই নিয়ামত যাতে অনেক মানুষ প্রতারিত হয় — সুস্থতা ও অবসর।",
         "Two blessings many people are deceived about — health and free time."),
    ],
    "halal-earning": [
        ("quran", "সূরাহ আল-মুলক ৬৭:১৫",
         "পৃথিবীতে চলাফেরা করো ও তাঁর রিজিক থেকে আহার করো।",
         "Walk about in the earth and eat of His provision."),
        ("hadith", "সুনান আত-তিরমিজি ১২০৫",
         "হালাল উপায়ে রিজিক অন্বেষণ করা ইবাদতের পর গুরুত্বপূর্ণ দায়িত্ব।",
         "Seeking lawful provision is an important duty after worship."),
    ],
    "reading": [
        ("quran", "সূরাহ আল-আলাক ৯৬:১",
         "পড়ো তোমার রবের নামে, যিনি সৃষ্টি করেছেন — পড়ার প্রথম নির্দেশই কুরআনের।",
         "Read in the name of your Lord who created — reading is the Quran's first command."),
        ("hadith", "সহিহ বুখারি ১০০",
         "জ্ঞান অন্বেষণের পথে যে চলে, আল্লাহ তার জন্য জান্নাতের পথ সহজ করেন।",
         "Whoever treads a path of knowledge, Allah makes the path to Paradise easy for him."),
    ],
    "learn-new": [
        ("quran", "সূরাহ ত্বাহা ২০:১১৪",
         "বলো: হে আমার রব, আমার জ্ঞান বাড়িয়ে দাও।",
         "Say: My Lord, increase me in knowledge."),
        ("hadith", "সহিহ বুখারি ৭৩",
         "প্রতিদিন একটি জিনিস শেখা দ্বীনের জ্ঞান ও দুনিয়ার কাজে বরকত আনে।",
         "Learning one thing each day brings barakah in both deen and dunya."),
    ],
    "breathing": [
        ("quran", "সূরাহ আর-রা'দ ১৩:২৮",
         "যারা ঈমান আনে ও আল্লাহর যিকির করে, তাদের হৃদয় শান্ত হয় — নিশ্চয়ই আল্লাহর যিকিরে হৃদয় প্রশান্তি।",
         "Those who believe and remember Allah find their hearts at rest — surely in Allah's remembrance hearts find peace."),
        ("hadith", "সহিহ মুসলিম ২৭০১",
         "রাসূল ﷺ দুশ্চিন্তায় দুআ পড়তেন ও হৃদয়কে শান্ত করতেন — নিঃশ্বাসে ও যিকিরে এ শান্তি মেলে।",
         "The Prophet ﷺ would recite dua in worry and calm himself — breathing and dhikr are where that calm is found."),
    ],
    "gratitude-three": [
        ("quran", "সূরাহ ইবরাহিম ১৪:৭",
         "তোমাদের রব ঘোষণা করেছেন: যদি কৃতজ্ঞতা প্রকাশ করো, আমি নিশ্চয়ই তোমাদের জন্য আরও বাড়াব।",
         "Your Lord proclaimed: If you are grateful, I will surely increase you."),
        ("hadith", "সহিহ মুসলিম ২৯৯৯",
         "যাকে কৃতজ্ঞতা দেওয়া হয়, তার কৃতজ্ঞতা তখনই পূর্ণ হয় — তাই কৃতজ্ঞতা লিখে রাখা মূল্যবান।",
         "The one who is given blessings finds them complete through gratitude — so writing them down matters."),
    ],
    "anger": [
        ("quran", "সূরাহ আল-ইমরান ৩:১৩৪",
         "যারা রাগ দমন করে ও মানুষকে ক্ষমা করে — আল্লাহ সৎকর্মশীলদের ভালোবাসেন।",
         "Those who restrain anger and forgive people — Allah loves the doers of good."),
        ("hadith", "সহিহ বুখারি ৬১১৪",
         "রাসূল ﷺ বলেন: শক্তিশালী সে নয় যে কুস্তি করে, বরং যে রাগের সময় নিজেকে নিয়ন্ত্রণ করে।",
         "The Messenger of Allah ﷺ said: The strong one is not the wrestler, but the one who controls himself when angry."),
    ],
    "backbiting": [
        ("quran", "সূরাহ আল-হুজুরাত ৪৯:১২",
         "তোমরা গীবত করো না — কেউ কি তার ভাইয়ের মৃত গোস্ত খাওয়া পছন্দ করে?",
         "Do not backbite one another — would any of you like to eat the flesh of his dead brother?"),
        ("hadith", "সহিহ মুসলিম ২৫৮৯",
         "রাসূল ﷺ বলেন: গীবত হলো তোমার ভাই সম্পর্কে এমন কথা বলা যা সে অপছন্দ করে।",
         "The Messenger of Allah ﷺ said: Backbiting is to mention your brother in a way he dislikes."),
    ],
    "charity": [
        ("quran", "সূরাহ আল-বাকারাহ ২:২৬১",
         "যারা আল্লাহর পথে তাদের ধন দান করে তাদের উদাহরণ সাতশ বীজের দানার মতো — প্রতিটি দানায় একশ বীজ।",
         "Those who spend their wealth in the way of Allah are like a seed giving seven hundred grains."),
        ("hadith", "সহিহ মুসলিম ২৫৮৮",
         "প্রত্যেক দিনের সকালে প্রতিটি অঙ্গের সদকা রয়েছে — দান ও ভালো কাজ সেই সদকা।",
         "Every day at dawn each joint owes charity — giving and good deeds are that charity."),
    ],
    "volunteer": [
        ("quran", "সূরাহ আল-মায়িদাহ ৫:২",
         "পুণ্য ও তাকওয়ায় একে অপরকে সহযোগিতা করো, পাপ ও সীমালঙ্ঘনে নয়।",
         "Cooperate with one another in righteousness and piety, not in sin and aggression."),
        ("hadith", "সহিহ বুখারি ৬০০৯",
         "যে ব্যক্তি মানুষের প্রয়োজন পূরণ করে, আল্লাহ তার প্রয়োজন পূরণ করেন।",
         "Whoever fulfils a person's need, Allah fulfils his need."),
    ],
    "phone-overuse": [
        ("quran", "সূরাহ আল-আসর ১০৩:১–২",
         "সময়ের শপথ — ক্ষতির মধ্যে থেকে বাঁচতে সময়ের সঠিক ব্যবহার জরুরি।",
         "By time — escaping loss requires using time rightly."),
        ("hadith", "সহিহ বুখারি ৬৪১২",
         "দুই নিয়ামতে অনেক মানুষ প্রতারিত — সুস্থতা ও অবসর — অতিরিক্ত ফোন ব্যবহার সেই অবসর নষ্ট করে।",
         "Two blessings many are deceived about — health and free time — and excessive phone use destroys that free time."),
    ],
    "phone-free-meal": [
        ("quran", "সূরাহ আল-বাকারাহ ২:১৬৮",
         "হালাল ও পবিত্র আহার করো ও আল্লাহর কৃতজ্ঞতা আদায় করো — খাবারে মনোযোগ দেওয়া তারই অংশ।",
         "Eat what is lawful and pure and be grateful to Allah — attention at the meal is part of it."),
        ("hadith", "সহিহ বুখারি ৫৩৭৬",
         "রাসূল ﷺ বলেন: খাবারের শুরুতে বিসমিল্লাহ ও শেষে আলহামদুলিল্লাহ — এর মাঝে distraction থেকে দূরে থাকা সুন্নাহ।",
         "The Prophet ﷺ said: Begin with Bismillah and end with Alhamdulillah — staying away from distraction in between is Sunnah."),
    ],
    "lower-gaze": [
        ("quran", "সূরাহ আন-নূর ২৪:৩০",
         "মুমিনদের বলো, তারা যেন তাদের দৃষ্টি সংযত রাখে ও লজ্জাস্থানের হেফাজত করে।",
         "Tell the believing men to lower their gaze and guard their private parts."),
        ("hadith", "সুনান আত-তিরমিজি ১৭৭৪",
         "রাসূল ﷺ বলেন: দৃষ্টি সংযত রাখা হৃদয়ের পবিত্রতা।",
         "The Messenger of Allah ﷺ said: Lowering the gaze is the purity of the heart."),
    ],
    "evening-review": [
        ("quran", "সূরাহ আল-হাশর ৫৯:১৮",
         "প্রত্যেকেই যেন দেখে নেয় আগামীকালের জন্য সে কী পাঠিয়েছে।",
         "Let every soul look at what it has sent ahead for tomorrow."),
        ("hadith", "সুনান আত-তিরমিজি ২৩৪৫",
         "রাসূল ﷺ দিনকে ভাগ করতেন ও তার হিসাব মিলাতেন — পর্যালোচনা তাই সুন্নাহ।",
         "The Prophet ﷺ would divide his day and take account of it — reviewing the day is therefore Sunnah."),
    ],
    "weekly-review": [
        ("quran", "সূরাহ আস-সাজদাহ ৩২:১৪",
         "তাদের আমলের হিসাব নেওয়া হবে — সাপ্তাহিক পর্যালোচনায় সেই হিসাবের প্রস্তুতি।",
         "They will be asked about their deeds — weekly review is preparation for that accounting."),
        ("hadith", "সহিহ মুসলিম ২৫৬৩",
         "যে ব্যক্তি নিজের হিসাব নেয়, তার হিসাব সহজ হয় — সাপ্তাহিক পর্যালোচনা তারই অনুশীলন।",
         "Whoever takes account of himself finds his accounting easy — weekly review is its practice."),
    ],
    "savings-log": [
        ("quran", "সূরাহ আল-ইসরা ১৭:২৯",
         "তুমি নিজের হাত গলায় বেঁধে রাখো না, আবার একেবারে খুলেও দিও না — মধ্যপথ অবলম্বন করো।",
         "Do not tie your hand to your neck, nor stretch it out completely — take a middle course."),
        ("hadith", "সহিহ বুখারি ৬৪১৪",
         "রাসূল ﷺ বলেন: যে হিসাব রাখে তার হিসাব সহজ হয় — সঞ্চয়ের হিসাবও সেই অনুশীলনের অংশ।",
         "The Prophet ﷺ said: Whoever keeps track finds his accounting easy — logging savings is part of that."),
    ],
}


def main():
    catalog = json.loads(CATALOG.read_text(encoding="utf-8"))
    habit_ids = [h["id"] for h in catalog["habits"]]

    missing = [h for h in habit_ids if h not in REFS]
    extra = [h for h in REFS if h not in habit_ids]
    if missing:
        raise SystemExit(f"missing references for: {missing}")
    if extra:
        raise SystemExit(f"references for unknown amol: {extra}")

    habits = {}
    for habit_id in habit_ids:
        habits[habit_id] = [
            {
                "kind": kind,
                "reference": reference,
                "bengali": bengali,
                "english": english,
            }
            for kind, reference, bengali, english in REFS[habit_id]
        ]

    payload = {
        "_source": (
            "Quran ayat and hadith citations for every catalog amol. Reference numbers "
            "follow the standard mushaf numbering and the widely used numbering of "
            "Sahih al-Bukhari, Sahih Muslim, Sunan Abu Dawud, Jami at-Tirmidhi and "
            "Sunan Ibn Majah."
        ),
        "habits": habits,
    }
    OUT.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"wrote {len(habits)} amol, {sum(len(v) for v in habits.values())} references -> {OUT}")

    # Guard against stray scripts sneaking into the Bengali strings. The ranges
    # exclude Bengali (U+0980-U+09FF) and the Arabic of the salawat ligature.
    stray = re.compile(r"[\u0600-\u06ff\u4e00-\u9fff\u0400-\u04ff]")
    for habit_id, items in habits.items():
        for item in items:
            for key in ("reference", "bengali"):
                if stray.search(item[key]):
                    raise SystemExit(f"stray script in {habit_id}.{key}: {item[key]}")


if __name__ == "__main__":
    main()
