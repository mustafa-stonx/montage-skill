<div dir="rtl">

# مهارة المونتاج لـ Claude Code

ابعت الفيديو واكتب «منتج ده». كلود بيتفرج، يقص، يصلّح الإضاءة والصوت، يختار فكرة تليق بالفيديو، ويبني الجرافيك بالكود، ويراجع نفسه قبل ما يسلّم ريل 1080x1920.

## بتعمل إيه
- **قص:** سكتات، غلطات، إعادات، خبطة المايك في الأول، والكواليس في الآخر.
- **ريلز الكلام:** اقتراح قص السكتات، زووم داخل وخارج بنعومة، ولقطات تغطية بشكل كارت أو شاشة كاملة.
- **صورة:** تحويل لقطات HDR بتاعة الموبايل، إضاءة، لون بشرة طبيعي، ومن غير سواد حوالين العين. من غير لعب في الملامح.
- **صوت:** تنضيف، توازن، ومستوى مناسب للسوشيال.
- **إخراج:** فكرة واحدة من عالم المتكلم، وتجنّب شكل «مونتاج الـ AI» المكرر.
- **عربي مظبوط:** تشكيل، خطوط مقروءة، ومحاذاة سليمة.

<img src="docs/closing-card.png" width="220" alt="كارت النهاية في المثال: حديث مكتوب في كراسة">

المثال اللي في `starter`: حديث بيتكتب في كراسة حفظ مع صوت طفل. الصورة دي كارت النهاية.

## التثبيت

</div>

```bash
git clone https://github.com/mustafa-stonx/montage-skill ~/.claude/skills/montage
```

<div dir="rtl">

للتحديث: `git -C ~/.claude/skills/montage pull`

**المطلوب:** [Claude Code](https://claude.com/claude-code)، و`ffmpeg` (فيه `zscale` لو لقطاتك HDR)، وPython 3، وNode.js 22 أو أحدث، وChrome أو Chromium، و[whisper.cpp](https://github.com/ggml-org/whisper.cpp) أو أي أداة تفريغ بتوقيت الكلمات. اتجرّبت على لينكس بس. لو المتصفح مش في مكانه المعتاد: `CHROME=/path/to/chrome`.

## الاستخدام
افتح Claude Code، ابعت الفيديو، واكتب: «منتج ده». لو عندك ملاحظة أو ألوان أو لوجو، اكتبها معاه.

## الملفات
| الملف | فيه إيه |
|---|---|
| `SKILL.md` | خطوات الشغل اللي كلود بيمشي عليها |
| `GUIDE.md` | قواعد القص واللون والصوت والحركة والإخراج |
| `starter/clip.sh` | كل أرقام الفيديو: القص، الألوان، الصوت، المدة |
| `starter/edit.py` و`edit.example.json` | قص السكتات، الزووم، ولقطات التغطية |
| `starter/scene.js` و`overlay.html` | المشاهد والجرافيك (مثال، بيتغير لكل فيديو) |
| `starter/fonts.sh` | تنزيل خطوط المثال |
| `starter/stills.sh` | لقطات سريعة لمراجعة التصميم |
| `starter/build.sh` | الرندر النهائي وعدّ الفريمات |

## حدود لازم تعرفها
- قص السكتات اقتراح. كلود بيراجعه، والإعادات بتتشال من التفريغ مش من الصوت.
- المهارة مافيهاش لقطات جاهزة. لقطات التغطية منك أو من مصدر مسموح باستخدامه.
- كلود بيقيس الصوت بالأرقام وما بيسمعهوش، فاسمع النتيجة بنفسك.
- أرقام اللون والصوت في المثال لفيديو واحد. كل فيديو محتاج قياسه.

## التطوير
الاقتراحات والتعديلات مرحب بيها في Issues وPull requests.

## شكر
القواعد متلخصة بصياغتنا من الدروس دي، وكل الحقوق لأصحابها:

- [هل مهنة المونتاج في خطر؟](https://youtu.be/H83kXw65p-Y)، اتعلم ببساطة
- [هل مهنة المونتاج خلصت؟](https://youtu.be/6nSjJB1P9g0)، غريب الشيخ
- [خطواتي في مونتاج الريلز](https://youtu.be/2kybEk0Sx7Y)، Wagih Alnajjar
- [بداية تصحيح ألوان الفيديو](https://youtu.be/4QXbu-1Axyg)، محمود فوده
- [ألوان احترافية زي Joe Hattab](https://youtu.be/fm9l-SxjEoE)، MoneyLab University
- [كورس مونتاج الريلز](https://youtu.be/olvqziSkQ4I)، MoneyLab University
- [تعديل الألوان والإضاءة](https://youtu.be/CIZV-2vMsto) و[تعديلات الصوت](https://youtu.be/6NA7JBGhvCU)، أحمد حمدي
- [تصحيح الألوان](https://youtu.be/nSWjUh78mh8)، خالد النجار
- [الهندسة الصوتية للقرآن الكريم](https://youtu.be/O6JuuWpI0cM)، إسماعيل أبوزيد
- [Sound design](https://youtu.be/sXh0tplh0BI)، Mostafa Salah
- [إعدادات الصوت في Audacity](https://youtu.be/s0XwxDgMBSk)، اعرف تفهم
- [انتقالات وقطعات](https://youtu.be/0LEEzjLLF8s)، محمد إحسان
- [٥ تريكات للـ Jump Cut](https://youtu.be/5SCZ9T_nNqc)، ستوديو أشرف
- [مونتاج الريلز الديني](https://youtu.be/EunBBkpB08Y)، ABOOUD DES
- [أسرار مونتاج القرآن الكريم](https://youtu.be/O9llQ44wAoE)، Mohamed Ali
- [5 حاجات أساسية عن المونتاج](https://youtu.be/YVQ_UZX9OCA)، Abdo Awad
- [أخطاء المبتدئين في المونتاج](https://youtu.be/EeH92ZYugts)، هيثم حسن
- [7 Errores de Editores Principiantes](https://youtu.be/tIiKe2Hy1N0)، Guzman Gonzalez
- [كورس مونتاج الريلز](https://youtu.be/xXYS7ypXUlI)، Muhamd Helal

الترخيص: [MIT](LICENSE)

</div>

---

**English:** a Claude Code skill that turns a raw talking-head clip into a finished 1080x1920 reel: trimming, pause cuts, eased zooms, B-roll, phone HDR conversion, light and skin correction, voice repair, and code-built motion graphics designed for that one video, with proper Arabic typography. Clone it into `~/.claude/skills/montage`, send Claude a video, and ask it to edit it. Needs ffmpeg, Python 3, Node.js 22+, Chrome or Chromium, and a word-level transcriber such as whisper.cpp. Tested on Linux only.
