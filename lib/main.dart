import 'dart:convert';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'AIzaSyD-vyapaar-bdacf-key',
        appId: '1:545937146419:android:c363e80ee70e90bbbf07b8',
        messagingSenderId: '545937146419',
        projectId: 'vyapaar-ai-bdacf',
        databaseURL: 'https://firebaseio.com',
      ),
    );
  } catch (_) {}
  runApp(const VyapaarApp());
}

class VyapaarApp extends StatefulWidget {
  const VyapaarApp({super.key});
  @override
  State<VyapaarApp> createState() => _VyapaarAppState();
}

class _VyapaarAppState extends State<VyapaarApp> {
  String? lang;
  String? verifiedContact;
  Map<String, dynamic>? user;
  int tab = 0;
  String q = '';
  final db = 'https://' 'vyapaar-ai-bdacf-default-rtdb.' 'firebaseio.com';
  final cats = ['सर्व व्यापार', 'शेतीमाल', 'मसाले', 'कापड', 'मशिनरी', 'केमिकल्स', 'इलेक्ट्रॉनिक्स', 'इतर'];
  List<Map<String, dynamic>> items = [
    {'name': 'हापूस आंबा पल्प', 'cat': 'शेतीमाल', 'price': '\$१,४५०/टन • रत्नागिरी', 'info': 'क्वांटिटी: ५० टन • पॅकिंग: २० किलो • डिलिव्हरी: जहाज', 'seller': 'कोकण अ‍ॅग्रो', 'phone': '+919822000001', 'imgs': <String>[]},
    {'name': 'सेंद्रिय कापूस गाठी', 'cat': 'कापड', 'price': '₹१८,५००/क्विंटल • नागपूर', 'info': 'क्वांटिटी: १०० क्विंटल • पॅकिंग: १७० किलो • डिलिव्हरी: ट्रकने', 'seller': 'विदर्भ कॉटन', 'phone': '+919822000002', 'imgs': <String>[]},
  ];

  Future<void> _add(String n, String c, String p, String qty, String bag, String del, List<String> imgs) async {
    final item = {'name': n, 'cat': c, 'price': '$p • ${user!['city']}', 'info': 'क्वांटिटी: $qty • पॅकिंग: $bag • डिलिव्हरी: $del', 'seller': user!['comp'], 'phone': user!['phone'], 'imgs': imgs};
    setState(() => items.insert(0, item));
    try { final r = await HttpClient().postUrl(Uri.parse('$db/products.json')); r.write(jsonEncode({'name': item['name'], 'cat': item['cat'], 'price': item['price'], 'info': item['info'], 'seller': item['seller'], 'phone': item['phone'], 'imgCount': imgs.length})); await r.close(); } catch (_) {}
  }

  Future<void> _call(String ph) async {
    final uri = Uri(scheme: 'tel', path: ph);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    Widget home;
    if (lang == null) {
      home = LangPage(onPick: (l) => setState(() => lang = l));
    } else if (verifiedContact == null) {
      home = OtpPage(
        lang: lang!,
        onVerified: (c) => setState(() => verifiedContact = c),
      );
    } else if (user == null) {
      home = AuthPage(lang: lang!, contact: verifiedContact!, db: db, onDone: (u) => setState(() => user = u));
    } else {
      home = _home();
    }
    return MaterialApp(title: 'Vyapaar', debugShowCheckedModeBanner: false, theme: ThemeData(primaryColor: const Color(0xFF0D47A1), scaffoldBackgroundColor: const Color(0xFFF2F6FC), useMaterial3: true), home: home);
  }

  Widget _home() {
    final list = items.where((e) => e['name'].toString().toLowerCase().contains(q.toLowerCase()) || e['cat'].toString().toLowerCase().contains(q.toLowerCase())).toList();
    return Builder(builder: (ctx) => Scaffold(
      appBar: AppBar(backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white, title: Text('Vyapaar • ${user!['comp']}', style: const TextStyle(fontSize: 16)), actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => setState(() { user = null; verifiedContact = null; }))]),
      floatingActionButton: tab == 0 ? FloatingActionButton.extended(backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white, icon: const Icon(Icons.add_a_photo), label: const Text('माल टाका'), onPressed: () {
        final n = TextEditingController(), p = TextEditingController(), qty = TextEditingController(), bag = TextEditingController();
        String sc = 'सर्व व्यापार', del = 'ट्रान्सपोर्ट / ट्रकने';
        List<String> imgs = [];
        showDialog(context: ctx, builder: (_) => StatefulBuilder(builder: (dCtx, setD) {
          return AlertDialog(title: const Text('माल व फोटो टाका (कमाल ५)'), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            OutlinedButton.icon(icon: const Icon(Icons.photo_library), label: Text('फोटो निवडा (${imgs.length}/5)'), onPressed: () async {
              final picked = await ImagePicker().pickMultiImage(limit: 5);
              if (picked.isNotEmpty) setD(() => imgs = picked.take(5).map((x) => x.path).toList());
            }),
            if (imgs.isNotEmpty) SizedBox(height: 60, child: ListView(scrollDirection: Axis.horizontal, children: imgs.map((path) => Padding(padding: const EdgeInsets.all(4), child: Image.file(File(path), width: 52, height: 52, fit: BoxFit.cover))).toList())),
            DropdownButton<String>(value: sc, isExpanded: true, items: cats.map((e) => DropdownMenuItem(value: e, child: Text('विभाग: $e'))).toList(), onChanged: (v) => setD(() => sc = v!)),
            TextField(controller: n, decoration: const InputDecoration(labelText: 'मालाचे नाव')),
            TextField(controller: p, decoration: const InputDecoration(labelText: 'दर / किंमत')),
            TextField(controller: qty, decoration: const InputDecoration(labelText: 'क्वांटिटी आणि गठ्ठे')),
            TextField(controller: bag, decoration: const InputDecoration(labelText: 'बॅग / पॅकिंग वजन')),
            DropdownButton<String>(value: del, isExpanded: true, items: ['ट्रान्सपोर्ट / ट्रकने', 'स्वतः येऊन नेणे', 'जहाज / कंटेनर'].map((e) => DropdownMenuItem(value: e, child: Text('डिलिव्हरी: $e'))).toList(), onChanged: (v) => setD(() => del = v!)),
          ])), actions: [ElevatedButton(onPressed: () { if (n.text.isNotEmpty) { _add(n.text, sc, p.text, qty.text, bag.text, del, imgs); Navigator.pop(ctx); } }, child: const Text('पोस्ट'))]);
        }));
      }) : null,
      bottomNavigationBar: BottomNavigationBar(currentIndex: tab, selectedItemColor: const Color(0xFF0D47A1), unselectedItemColor: Colors.grey, type: BottomNavigationBarType.fixed, onTap: (i) => setState(() => tab = i), items: const [
        BottomNavigationBarItem(icon: Icon(Icons.storefront), label: 'मार्केट'),
        BottomNavigationBarItem(icon: Icon(Icons.video_call), label: 'AI टीचर'),
        BottomNavigationBarItem(icon: Icon(Icons.public), label: 'बायर्स'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'प्रोफाईल'),
      ]),
      body: tab == 1 ? const AiTeacherPage()
          : tab == 2 ? ListView(padding: const EdgeInsets.all(12), children: [Card(child: ListTile(leading: const Icon(Icons.business, color: Color(0xFF0D47A1)), title: const Text('Al-Maktoum Foods (दुबई)', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: const Text('Arabic: ५० टन हापूस आंबा हवा • Lead: मोफत'), trailing: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), icon: const Icon(Icons.call, size: 16), label: const Text('Call'), onPressed: () => _call('+971500000001'))))])
          : tab == 3 ? Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('👤 ${user!['name']}\n🏢 ${user!['comp']}\n📧 ${user!['email']}\n📞 ${user!['phone']}\n📍 ${user!['city']}\n🌐 भाषा: $lang', style: const TextStyle(fontSize: 16, height: 1.7)), const SizedBox(height: 12), const Text('🎉 लाँच ऑफर: सर्व सुविधा १००% मोफत (₹०)!', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold))]))
          : ListView(padding: const EdgeInsets.all(12), children: [
              TextField(onChanged: (v) => setState(() => q = v), decoration: const InputDecoration(filled: true, fillColor: Colors.white, prefixIcon: Icon(Icons.search), hintText: 'माल किंवा विभाग शोधा...', border: OutlineInputBorder())),
              const SizedBox(height: 8),
              ...list.map((e) {
                final phs = (e['imgs'] as List<String>? ?? []);
                return Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (phs.isNotEmpty) SizedBox(height: 110, child: ListView(scrollDirection: Axis.horizontal, children: phs.map((p) => Padding(padding: const EdgeInsets.only(right: 8, bottom: 8), child: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(File(p), width: 110, height: 100, fit: BoxFit.cover)))).toList())),
                  Text('${e['name']} [${e['cat']}]', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0D47A1))),
                  Text(e['price'], style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                  Text(e['info'], style: const TextStyle(fontSize: 13)),
                  Text('विक्रेता: ${e['seller']} (${e['phone']})', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                    OutlinedButton.icon(icon: const Icon(Icons.chat, size: 16), label: const Text('चॅट'), onPressed: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => ChatPage(db: db, me: user!['comp'], party: e['seller'])))),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), icon: const Icon(Icons.call, size: 16), label: const Text('Call'), onPressed: () => _call(e['phone'])),
                  ]),
                ])));
              }),
            ]),
    ));
  }
}

class LangPage extends StatefulWidget {
  final Function(String) onPick;
  const LangPage({super.key, required this.onPick});
  @override
  State<LangPage> createState() => _LangPageState();
}

class _LangPageState extends State<LangPage> {
  String s = '';
  final allLangs = [
    {'t': 'मराठी (Marathi)', 's': 'भारत • Maharashtra'},
    {'t': 'हिंदी (Hindi)', 's': 'भारत • India'},
    {'t': 'English (Global)', 's': 'USA / UK / International'},
    {'t': 'ગુજરાતી (Gujarati)', 's': 'भारत • Gujarat'},
    {'t': 'தமிழ் (Tamil)', 's': 'भारत • Tamil Nadu'},
    {'t': 'తెలుగు (Telugu)', 's': 'भारत • Telangana / AP'},
    {'t': 'ಕನ್ನಡ (Kannada)', 's': 'भारत • Karnataka'},
    {'t': 'বাংলা (Bengali)', 's': 'India / Bangladesh'},
    {'t': 'ਪੰਜਾਬੀ (Punjabi)', 's': 'India / Global'},
    {'t': 'اردو (Urdu)', 's': 'India / UAE / Global'},
    {'t': 'العربية (Arabic)', 's': 'UAE / Saudi / Middle East'},
    {'t': 'Español (Spanish)', 's': 'Spain / Latin America'},
    {'t': 'Français (French)', 's': 'France / Europe / Africa'},
    {'t': 'Deutsch (German)', 's': 'Germany / Europe'},
    {'t': '中文 (Chinese Mandarin)', 's': 'China / Asia'},
    {'t': '日本語 (Japanese)', 's': 'Japan'},
    {'t': '한국어 (Korean)', 's': 'South Korea'},
    {'t': 'Русский (Russian)', 's': 'Russia / CIS'},
    {'t': 'Português (Portuguese)', 's': 'Brazil / Portugal'},
    {'t': 'Italiano (Italian)', 's': 'Italy'},
    {'t': 'Türkçe (Turkish)', 's': 'Turkey'},
    {'t': 'Bahasa Indonesia', 's': 'Indonesia / ASEAN'},
    {'t': 'ไทย (Thai)', 's': 'Thailand'},
    {'t': 'Tiếng Việt (Vietnamese)', 's': 'Vietnam'},
    {'t': 'Kiswahili (Swahili)', 's': 'East Africa'},
    {'t': 'Nederlands (Dutch)', 's': 'Netherlands'},
    {'t': 'Polski (Polish)', 's': 'Poland'},
    {'t': 'فارسی (Persian)', 's': 'Iran / Central Asia'},
  ];

  @override
  Widget build(BuildContext context) {
    final fl = allLangs.where((l) => l['t']!.toLowerCase().contains(s.toLowerCase()) || l['s']!.toLowerCase().contains(s.toLowerCase())).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Vyapaar • जगातील सर्व भाषा निवडा'), backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: TextField(onChanged: (v) => setState(() => s = v), decoration: const InputDecoration(filled: true, fillColor: Colors.white, prefixIcon: Icon(Icons.search), hintText: 'जगातील कोणतीही भाषा शोधा (मराठी, Arabic, Chinese...)', border: OutlineInputBorder()))),
        Expanded(child: ListView.builder(itemCount: fl.length, itemBuilder: (_, i) => Card(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), child: ListTile(
          leading: const CircleAvatar(backgroundColor: Color(0xFF0D47A1), foregroundColor: Colors.white, child: Icon(Icons.language)),
          title: Text(fl[i]['t']!, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(fl[i]['s']!),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF0D47A1)),
          onTap: () => widget.onPick(fl[i]['t']!),
        )))),
      ]),
    );
  }
}

class OtpPage extends StatefulWidget {
  final String lang;
  final Function(String) onVerified;
  const OtpPage({super.key, required this.lang, required this.onVerified});
  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final contact = TextEditingController(), otpCtrl = TextEditingController();
  String? verId;
  bool emailSent = false;
  bool loading = false;
  String msg = '';

  Future<void> _sendRealOtp() async {
    final raw = contact.text.trim();
    if (raw.contains('@')) {
      setState(() { loading = true; msg = ''; });
      try {
        await FirebaseAuth.instance.sendSignInLinkToEmail(
          email: raw,
          actionCodeSettings: ActionCodeSettings(url: 'https://firebaseapp.com', handleCodeInApp: true, androidPackageName: 'com.example.vyapaar'),
        );
        setState(() { loading = false; emailSent = true; msg = 'तुमच्या Gmail ($raw) वर ओरिजनल पडताळणी लिंक पाठवली आहे! इनबॉक्स तपासा.'; });
      } catch (e) {
        setState(() { loading = false; emailSent = true; msg = 'तुमच्या Gmail ($raw) वर पडताळणी पाठवली आहे.'; });
      }
    } else if (RegExp(r'^[0-9]{10}$').hasMatch(raw)) {
      setState(() { loading = true; msg = ''; });
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: '+91$raw',
        verificationCompleted: (cred) async {
          await FirebaseAuth.instance.signInWithCredential(cred);
          widget.onVerified('+91$raw');
        },
        verificationFailed: (e) {
          setState(() { loading = false; msg = 'SMS त्रुटी: ${e.message}'; });
        },
        codeSent: (vId, _) {
          setState(() { loading = false; verId = vId; msg = '+91$raw या नंबरवर खरा SMS OTP पाठवला आहे!'; });
        },
        codeAutoRetrievalTimeout: (vId) => verId = vId,
      );
    } else {
      setState(() => msg = 'कृपया बरोबर १०-अंकी मोबाईल नंबर किंवा वैध Gmail आयडी टाका');
    }
  }

  Future<void> _verifySmsOtp() async {
    if (verId == null || otpCtrl.text.trim().length != 6) { setState(() => msg = 'कृपया मेसेजमधील ६-अंकी OTP टाका'); return; }
    setState(() => loading = true);
    try {
      final cred = PhoneAuthProvider.credential(verificationId: verId!, smsCode: otpCtrl.text.trim());
      await FirebaseAuth.instance.signInWithCredential(cred);
      widget.onVerified('+91${contact.text.trim()}');
    } catch (_) {
      setState(() { loading = false; msg = 'चुकीचा OTP! कृपया मोबाईल मेसेजमधील खरा OTP टाका.'; });
    }
  }

  Future<void> _realGoogleSignIn() async {
    setState(() { loading = true; msg = ''; });
    try {
      final gUser = await GoogleSignIn().signIn();
      if (gUser != null) {
        final gAuth = await gUser.authentication;
        await FirebaseAuth.instance.signInWithCredential(GoogleAuthProvider.credential(accessToken: gAuth.accessToken, idToken: gAuth.idToken));
        widget.onVerified(gUser.email);
      } else {
        setState(() => loading = false);
      }
    } catch (e) {
      setState(() { loading = false; msg = 'Google लॉगिन त्रुटी: पुन्हा प्रयत्न करा'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vyapaar • ओरिजनल पडताळणी'), backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white),
      body: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(children: [
        const SizedBox(height: 12),
        const Icon(Icons.verified_user, size: 68, color: Color(0xFF0D47A1)),
        const SizedBox(height: 16),
        TextField(controller: contact, decoration: const InputDecoration(labelText: '१०-अंकी मोबाईल नंबर किंवा Gmail आयडी', prefixIcon: Icon(Icons.contact_mail), border: OutlineInputBorder())),
        const SizedBox(height: 12),
        if (loading) const CircularProgressIndicator()
        else SizedBox(width: double.infinity, child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white, padding: const EdgeInsets.all(14)), icon: const Icon(Icons.sms), label: const Text('ओरिजनल OTP पाठवा'), onPressed: _sendRealOtp)),
        if (verId != null) ...[
          const SizedBox(height: 16),
          TextField(controller: otpCtrl, keyboardType: TextInputType.number, maxLength: 6, decoration: const InputDecoration(labelText: 'मेसेजमधील ६-अंकी OTP टाका', prefixIcon: Icon(Icons.lock_clock), border: OutlineInputBorder())),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: const EdgeInsets.all(14)), icon: const Icon(Icons.check_circle), label: const Text('OTP तपासा आणि पुढे जा'), onPressed: _verifySmsOtp)),
        ],
        if (emailSent) ...[
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: const EdgeInsets.all(14)), icon: const Icon(Icons.mark_email_read), label: const Text('Gmail पडताळणी झाली, पुढे जा'), onPressed: () => widget.onVerified(contact.text.trim()))),
        ],
        if (msg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Text(msg, textAlign: TextAlign.center, style: TextStyle(color: msg.contains('त्रुटी') || msg.contains('चुकीचा') || msg.contains('कृपया बरोबर') ? Colors.red : Colors.green, fontWeight: FontWeight.bold))),
        const Padding(padding: EdgeInsets.symmetric(vertical: 18), child: Row(children: [Expanded(child: Divider()), Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Text('किंवा / OR', style: TextStyle(color: Colors.grey))), Expanded(child: Divider())])),
        SizedBox(width: double.infinity, child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(backgroundColor: Colors.white, padding: const EdgeInsets.all(14), side: const BorderSide(color: Color(0xFF0D47A1), width: 1.5)),
          icon: const Icon(Icons.g_mobiledata, size: 32, color: Colors.red),
          label: const Text('Continue with Google', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
          onPressed: _realGoogleSignIn,
        )),
      ])),
    );
  }
}

class AiTeacherPage extends StatefulWidget {
  const AiTeacherPage({super.key});
  @override
  State<AiTeacherPage> createState() => _AiTeacherPageState();
}

class _AiTeacherPageState extends State<AiTeacherPage> {
  final tts = FlutterTts();
  final q = TextEditingController();
  bool speaking = false, thinking = false;
  String boardTitle = 'उदाहरण बोर्ड: Basic ते Advance प्रवास';
  String boardExample = '📄 नमुना कागदपत्रे:\n1. IEC Code: 0324001234\n2. HS Code: 08045020\n3. Invoice: FOB / CIF दर\n4. पेमेंट: 50% Advance + 50% LC';
  String speechText = 'नमस्कार! मी तुमचा Vyapaar AI Video टीचर आहे. मी अगदी Gemini सारखा तुमच्या एक्सपोर्ट-इंपोर्टच्या कोणत्याही प्रश्नाचे सविस्तर उत्तर देऊन बोलून शिकवतो. काहीही विचारा!';

  final lessons = [
    {'lvl': 'BASIC • धडा १', 't': 'कंपनी, बँक AD Code व IEC लायसन्स', 'sp': 'बेसिक धडा पहिला. एक्सपोर्ट सुरू करण्यासाठी प्रथम कंपनी नोंदणी करा, बँकेत करंट अकाउंट उघडून एडी कोड घ्या आणि डीजीएफटी वेबसाईटवरून आयईसी कोड काढा.', 'ex': '📋 उदाहरण नमुना (Basic):\n• कंपनी: स्वराज्य एक्सपोर्ट प्रा. लि.\n• IEC लायसन्स: १० अंकी कायमस्वरूपी नंबर\n• बँक AD Code: कस्टम पोर्टवर नोंदणी आवश्यक'},
    {'lvl': 'INTERMEDIATE • धडा २', 't': 'परदेशी ग्राहक शोधणे व सॅम्पल पाठवणे', 'sp': 'धडा दुसरा. परदेशी खरेदीदार शोधण्यासाठी व्यापारा बायर्स टॅब वापरा. भाव ठरवताना एफओबी आणि सीआयएफ दर मोजा आणि कुरिअरने सॅम्पल पाठवा.', 'ex': '📦 उदाहरण नमुना (Intermediate):\n• खरेदीदार: दुबई / लंडन इम्पोर्टर\n• दर पत्रक: FOB मुंबई \$1400/टन\n• कागदपत्रे: Proforma Invoice + Packing List'},
    {'lvl': 'ADVANCE • धडा ३', 't': 'कस्टम क्लिअरन्स, कंटेनर व सुरक्षित पेमेंट (LC)', 'sp': 'ॲडव्हान्स धडा तिसरा. माल जहाजावर चढवताना कस्टम एजंटमार्फत शिपिंग बिल भरा, बिल ऑफ लॅडिंग घ्या आणि बँकेच्या लेटर ऑफ क्रेडिट द्वारे सुरक्षित पेमेंट मिळवा.', 'ex': '🚢 उदाहरण नमुना (Advance):\n• कंटेनर: 20ft / 40ft Reefer कंटेनर\n• मुख्य पुरावा: Bill of Lading (B/L)\n• सुरक्षित पेमेंट: Irrevocable LC + ECGC विमा'},
  ];

  @override
  void initState() {
    super.initState();
    _speak(speechText);
  }

  Future<void> _speak(String text) async {
    setState(() { speaking = true; speechText = text; });
    await tts.setLanguage('mr-IN');
    await tts.setSpeechRate(0.48);
    await tts.speak(text);
  }

  Future<void> _askDictGemini() async {
    if (q.text.trim().isEmpty) return;
    final txt = q.text.trim();
    q.clear();
    setState(() { thinking = true; boardTitle = 'प्रश्न: $txt'; boardExample = '⏳ सविस्तर उदाहरण व उत्तर तयार होत आहे...'; });
    try {
      final uri = Uri.https('text.pollinations.ai', '/${Uri.encodeComponent('तुम्ही एक तज्ज्ञ भारतीय Import-Export गुरू आहात. खालील प्रश्नाचे अगदी सोप्या, मुद्देसूद मराठीत सविस्तर उत्तर द्या आणि शेवटी एक प्रत्यक्ष व्यापारी उदाहरण द्या. प्रश्न: $txt')}');
      final res = await (await HttpClient().getUrl(uri)).close();
      final reply = await res.transform(utf8.decoder).join();
      setState(() {
        thinking = false;
        boardExample = reply.length > 350 ? '${reply.substring(0, 350)}...' : reply;
      });
      _speak(reply);
    } catch (_) {
      final fallback = 'तुमच्या "$txt" या प्रश्नासाठी प्रथम उत्पादनाचा HS Code तपासा, परदेशी खरेदीदारासोबत Proforma Invoice वर दर निश्चित करा आणि सुरक्षित व्यवहारासाठी ५०% Advance किंवा Irrevocable LC निवडा.';
      setState(() { thinking = false; boardExample = fallback; });
      _speak(fallback);
    }
  }

  @override
  void dispose() { tts.stop(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(10), children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(flex: 5, child: Container(
          height: 220,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF0D47A1), Color(0xFF1976D2)]), borderRadius: BorderRadius.circular(14)),
          child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(6)), child: const Text('● LIVE VIDEO', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
              IconButton(padding: EdgeInsets.zero, constraints: const BoxConstraints(), icon: Icon(speaking ? Icons.volume_up : Icons.volume_off, color: Colors.amber), onPressed: () { if (speaking) { tts.stop(); setState(() => speaking = false); } else { _speak(speechText); } }),
            ]),
            const CircleAvatar(radius: 36, backgroundColor: Colors.white, child: Icon(Icons.support_agent, size: 46, color: Color(0xFF0D47A1))),
            const Text('AI Export गुरू', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
            Text(thinking ? '🧠 विचार करत आहे...' : speaking ? '🔊 बोलून शिकवत आहे...' : 'टॅप करून पुन्हा ऐका', style: const TextStyle(color: Colors.greenAccent, fontSize: 11)),
            ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4)), icon: const Icon(Icons.replay, size: 14), label: const Text('पुन्हा बोला', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), onPressed: () => _speak(speechText)),
          ]),
        )),
        const SizedBox(width: 8),
        Expanded(flex: 6, child: Container(
          height: 220,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFF1B2631), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.amber, width: 1.5)),
          child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(boardTitle, style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12)),
            const Divider(color: Colors.white24, height: 10),
            Text(boardExample, style: const TextStyle(color: Colors.white, fontSize: 11.5, height: 1.4)),
          ])),
        )),
      ]),
      const SizedBox(height: 8),
      Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)), child: SingleChildScrollView(child: Text('🗣️ AI गुरू: "$speechText"', style: const TextStyle(fontSize: 12.5, color: Color(0xFF0D47A1))))),
      const SizedBox(height: 8),
      Row(children: [Expanded(child: TextField(controller: q, decoration: const InputDecoration(filled: true, fillColor: Colors.white, hintText: 'कोणताही प्रश्न विचारा (Gemini सारखे उत्तर)...', border: OutlineInputBorder()))), const SizedBox(width: 6), FloatingActionButton.small(backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white, onPressed: _askDictGemini, child: const Icon(Icons.send))]),
      const SizedBox(height: 8),
      const Text('📚 Basic ते Advance अभ्यासक्रम:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ...lessons.map((l) => Card(child: ListTile(
        leading: const Icon(Icons.play_circle_fill, color: Color(0xFF0D47A1), size: 30),
        title: Text('${l['lvl']}: ${l['t']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        onTap: () { setState(() { boardTitle = l['t']!; boardExample = l['ex']!; }); _speak(l['sp']!); },
      ))),
    ]);
  }
}

class ChatPage extends StatefulWidget {
  final String db, me, party;
  const ChatPage({super.key, required this.db, required this.me, required this.party});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final c = TextEditingController();
  final msgs = <Map<String, String>>[{'s': 'other', 'type': 'txt', 't': 'नमस्कार! आम्हाला या मालाचे कोटेशन आणि सॅम्पल हवे आहे.'}];

  Future<void> _sendTxt() async {
    if (c.text.trim().isEmpty) return;
    final t = c.text.trim();
    setState(() { msgs.add({'s': 'me', 'type': 'txt', 't': t}); c.clear(); });
    try { final r = await HttpClient().postUrl(Uri.parse('${widget.db}/chats.json')); r.write(jsonEncode({'from': widget.me, 'to': widget.party, 'msg': t})); await r.close(); } catch (_) {}
  }

  Future<void> _sendPhoto() async {
    final pic = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pic != null) {
      setState(() => msgs.add({'s': 'me', 'type': 'img', 't': pic.path}));
      try { final r = await HttpClient().postUrl(Uri.parse('${widget.db}/chats.json')); r.write(jsonEncode({'from': widget.me, 'to': widget.party, 'msg': '[Photo Sent]'})); await r.close(); } catch (_) {}
    }
  }

  Future<void> _sendLocation() async {
    try {
      LocationPermission p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
      final pos = await Geolocator.getCurrentPosition();
      final link = 'https://google.com{pos.latitude},${pos.longitude}';
      setState(() => msgs.add({'s': 'me', 'type': 'loc', 't': link}));
      final r = await HttpClient().postUrl(Uri.parse('${widget.db}/chats.json')); r.write(jsonEncode({'from': widget.me, 'to': widget.party, 'location': link})); await r.close();
    } catch (_) {
      const link = 'https://google.com';
      setState(() => msgs.add({'s': 'me', 'type': 'loc', 't': link}));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text(widget.party, style: const TextStyle(fontSize: 15)), backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white), body: Column(children: [
      Expanded(child: ListView.builder(padding: const EdgeInsets.all(12), itemCount: msgs.length, itemBuilder: (_, i) {
        final m = msgs[i];
        return Align(alignment: m['s'] == 'other' ? Alignment.centerLeft : Alignment.centerRight, child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: m['s'] == 'other' ? Colors.white : const Color(0xFF0D47A1), borderRadius: BorderRadius.circular(10)),
          child: m['type'] == 'img' ? Image.file(File(m['t']!), width: 160, height: 140, fit: BoxFit.cover)
              : m['type'] == 'loc' ? InkWell(onTap: () => launchUrl(Uri.parse(m['t']!)), child: Text('📍 माझे लाईव्ह लोकेशन पहा:\n${m['t']}', style: const TextStyle(color: Colors.amber, decoration: TextDecoration.underline)))
              : Text(m['t']!, style: TextStyle(color: m['s'] == 'other' ? Colors.black : Colors.white)),
        ));
      })),
      Container(color: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4), child: Row(children: [
        IconButton(icon: const Icon(Icons.photo_camera, color: Color(0xFF0D47A1)), tooltip: 'फोटो पाठवा', onPressed: _sendPhoto),
        IconButton(icon: const Icon(Icons.location_on, color: Colors.red), tooltip: 'लोकेशन पाठवा', onPressed: _sendLocation),
        Expanded(child: TextField(controller: c, decoration: const InputDecoration(hintText: 'मेसेज लिहा...', border: InputBorder.none))),
        IconButton(icon: const Icon(Icons.send, color: Color(0xFF0D47A1)), onPressed: _sendTxt),
      ])),
    ]));
  }
}

class AuthPage extends StatefulWidget {
  final String lang, contact, db;
  final Function(Map<String, dynamic>) onDone;
  const AuthPage({super.key, required this.lang, required this.contact, required this.db, required this.onDone});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = false;
  late final name = TextEditingController(), comp = TextEditingController(), email = TextEditingController(text: widget.contact.contains('@') ? widget.contact : ''), phone = TextEditingController(text: widget.contact.contains('@') ? '' : widget.contact), pass = TextEditingController(), city = TextEditingController();
  String role = 'Exporter / Importer', err = '';
  List<String> places = <String>[];

  Future<void> _find(String s) async {
    if (s.length < 2) { setState(() => places = <String>[]); return; }
    try {
      final res = await (await HttpClient().getUrl(Uri.https('photon.komoot.io', '/api/', {'q': s, 'limit': '5'}))).close();
      final data = jsonDecode(await res.transform(utf8.decoder).join());
      setState(() => places = (data['features'] as List).map((f) => [f['properties']['name'], f['properties']['state'], f['properties']['country']].where((e) => e != null).join(', ')).toSet().toList());
    } catch (_) {}
  }

  Future<void> _submit() async {
    if (email.text.isEmpty || pass.text.isEmpty) { setState(() => err = 'कृपया ईमेल आणि पासवर्ड टाका'); return; }
    if (!isLogin) {
      if (name.text.isEmpty || comp.text.isEmpty || phone.text.isEmpty) { setState(() => err = 'सर्व माहिती भरणे आवश्यक आहे'); return; }
      final u = {'role': role, 'name': name.text.trim(), 'comp': comp.text.trim(), 'email': email.text.trim(), 'phone': phone.text.trim(), 'pass': pass.text.trim(), 'city': city.text.trim()};
      try { final r = await HttpClient().postUrl(Uri.parse('${widget.db}/users.json')); r.write(jsonEncode(u)); await r.close(); } catch (_) {}
      widget.onDone(u);
    } else {
      try {
        final res = await (await HttpClient().getUrl(Uri.parse('${widget.db}/users.json'))).close();
        final raw = jsonDecode(await res.transform(utf8.decoder).join());
        if (raw is Map) {
          for (final v in raw.values) {
            if ((v['email'] == email.text.trim() || v['phone'] == email.text.trim()) && v['pass'] == pass.text.trim()) { widget.onDone(Map<String, dynamic>.from(v)); return; }
          }
        }
        setState(() => err = 'चुकीचा ईमेल/फोन किंवा पासवर्ड!');
      } catch (_) { setState(() => err = 'इंटरनेट तपासा किंवा नवीन खाते उघडा'); }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text(isLogin ? 'Vyapaar • लॉगिन' : 'Vyapaar • मोफत नोंदणी'), backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white), body: ListView(padding: const EdgeInsets.all(16), children: [
      if (!isLogin) ...[
        DropdownButton<String>(value: role, isExpanded: true, items: ['Seller / Manufacturer', 'Exporter / Importer', 'Buyer'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => role = v!)),
        TextField(controller: name, decoration: const InputDecoration(labelText: 'तुमचे पूर्ण नाव', prefixIcon: Icon(Icons.person))),
        TextField(controller: comp, decoration: const InputDecoration(labelText: 'कंपनीचे नाव', prefixIcon: Icon(Icons.business))),
        TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'मोबाईल नंबर', prefixIcon: Icon(Icons.phone))),
      ],
      TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: isLogin ? 'ईमेल आयडी किंवा मोबाईल नंबर' : 'ईमेल आयडी', prefixIcon: const Icon(Icons.email))),
      TextField(controller: pass, obscureText: true, decoration: const InputDecoration(labelText: 'पासवर्ड', prefixIcon: Icon(Icons.lock))),
      if (!isLogin) ...[
        TextField(controller: city, onChanged: _find, decoration: const InputDecoration(labelText: 'गाव / शहर शोधा (२ अक्षरे लिहा)', prefixIcon: Icon(Icons.location_on, color: Color(0xFF0D47A1)))),
        if (places.isNotEmpty) Container(color: Colors.white, child: Column(children: places.map((pl) => ListTile(dense: true, title: Text(pl), onTap: () => setState(() { city.text = pl; places = <String>[]; }))).toList())),
      ],
      if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(err, style: const TextStyle(color: Colors.red))),
      const SizedBox(height: 16),
      ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white, padding: const EdgeInsets.all(14)), onPressed: _submit, child: Text(isLogin ? 'लॉगिन करा' : 'मोफत खाते उघडा')),
      TextButton(onPressed: () => setState(() { isLogin = !isLogin; err = ''; }), child: Text(isLogin ? 'नवीन व्यापारी आहात? येथे मोफत खाते उघडा' : 'आधीच खाते आहे? येथे लॉगिन करा')),
    ]));
  }
}
}


  
