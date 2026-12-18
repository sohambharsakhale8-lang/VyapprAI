import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const VyapaarAIApp());

class VyapaarAIApp extends StatefulWidget {
  const VyapaarAIApp({super.key});
  @override
  State<VyapaarAIApp> createState() => _VyapaarAIAppState();
}

class _VyapaarAIAppState extends State<VyapaarAIApp> {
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
    return MaterialApp(debugShowCheckedModeBanner: false, theme: ThemeData(primaryColor: const Color(0xFF0D47A1), scaffoldBackgroundColor: const Color(0xFFF2F6FC), useMaterial3: true), home: user == null ? AuthPage(db: db, onDone: (u) => setState(() => user = u)) : _home());
  }

  Widget _home() {
    final list = items.where((e) => e['name'].toString().toLowerCase().contains(q.toLowerCase()) || e['cat'].toString().toLowerCase().contains(q.toLowerCase())).toList();
    return Builder(builder: (ctx) => Scaffold(
      appBar: AppBar(backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white, title: Text('Vyapaar AI • ${user!['comp']}', style: const TextStyle(fontSize: 16)), actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => setState(() => user = null))]),
      floatingActionButton: tab == 0 ? FloatingActionButton.extended(backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white, icon: const Icon(Icons.add_a_photo), label: const Text('माल टाका'), onPressed: () {
        final n = TextEditingController(), p = TextEditingController(), qty = TextEditingController(), bag = TextEditingController(), cs = TextEditingController();
        String sc = 'सर्व व्यापार', del = 'ट्रान्सपोर्ट / ट्रकने';
        List<String> imgs = [];
        showDialog(context: ctx, builder: (_) => StatefulBuilder(builder: (dCtx, setD) {
          final fc = cats.where((x) => x.toLowerCase().contains(cs.text.toLowerCase())).toList();
          return AlertDialog(title: const Text('माल व फोटो टाका (कमाल ५)'), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            OutlinedButton.icon(icon: const Icon(Icons.photo_library), label: Text('फोटो निवडा (${imgs.length}/5)'), onPressed: () async {
              final picked = await ImagePicker().pickMultiImage(limit: 5);
              if (picked.isNotEmpty) setD(() => imgs = picked.take(5).map((x) => x.path).toList());
            }),
            if (imgs.isNotEmpty) SizedBox(height: 60, child: ListView(scrollDirection: Axis.horizontal, children: imgs.map((path) => Padding(padding: const EdgeInsets.all(4), child: Image.file(File(path), width: 52, height: 52, fit: BoxFit.cover))).toList())),
            TextField(controller: cs, onChanged: (_) => setD(() {}), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'कॅटेगरी शोधा...')),
            DropdownButton<String>(value: fc.contains(sc) ? sc : fc.first, isExpanded: true, items: fc.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setD(() => sc = v!)),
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
        BottomNavigationBarItem(icon: Icon(Icons.school), label: 'AI टीचर'),
        BottomNavigationBarItem(icon: Icon(Icons.public), label: 'बायर्स'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'प्रोफाईल'),
      ]),
      body: tab == 1 ? const AiTeacherPage()
          : tab == 2 ? ListView(padding: const EdgeInsets.all(12), children: [Card(child: ListTile(leading: const Icon(Icons.business, color: Color(0xFF0D47A1)), title: const Text('Al-Maktoum Foods (दुबई)', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: const Text('Arabic: ५० टन हापूस आंबा हवा • Lead: मोफत'), trailing: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), icon: const Icon(Icons.call, size: 16), label: const Text('Call'), onPressed: () => _call('+971500000001'))))])
          : tab == 3 ? Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('👤 ${user!['name']}\n🏢 ${user!['comp']}\n📧 ${user!['email']}\n📞 ${user!['phone']}\n📍 ${user!['city']}', style: const TextStyle(fontSize: 16, height: 1.7)), const SizedBox(height: 12), const Text('🎉 लाँच ऑफर: सर्व सुविधा १००% मोफत (₹०)!', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold))]))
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

class AiTeacherPage extends StatefulWidget {
  const AiTeacherPage({super.key});
  @override
  State<AiTeacherPage> createState() => _AiTeacherPageState();
}

class _AiTeacherPageState extends State<AiTeacherPage> {
  final q = TextEditingController();
  final chat = <Map<String, String>>[{'s': 'ai', 't': 'नमस्कार! मी तुमचा Vyapaar AI Export-Import टीचर आहे. एक्सपोर्ट लायसन्स (IEC), कागदपत्रे, कंटेनर किंवा परदेशी ग्राहक कसे मिळवायचे याबद्दल काहीही विचारा!'}];
  final lessons = [
    {'t': 'धडा १: एक्सपोर्ट सुरू करण्यासाठी लागणारी कागदपत्रे', 'd': '१) कंपनी नोंदणी (Proprietorship/Pvt Ltd)\n२) बँक करंट अकाउंट व AD Code\n३) DGFT पोर्टलवरून IEC (Import Export Code)\n४) GST आणि RCMC (APEDA / Spices Board)'},
    {'t': 'धडा २: परदेशी खरेदीदार (Buyers) कसे शोधायचे?', 'd': '१) Vyapaar AI च्या बायर्स टॅबवर थेट संपर्क करा.\n२) भारतीय दूतावास (Indian Embassy) ट्रेड लिस्ट वापरा.\n३) सॅम्पल पाठवून विश्वास निर्माण करा.'},
    {'t': 'धडा ३: सुरक्षित पेमेंट पद्धती (LC आणि Advance)', 'd': 'नवीन बायर्सकडून किमान ३०-५०% Advance किंवा बँकेची Irrevocable LC (Letter of Credit) घ्या आणि ECGC विमा नक्की काढा.'},
  ];

  void _ask() {
    if (q.text.trim().isEmpty) return;
    final txt = q.text.trim();
    String ans = 'एक्सपोर्ट-इंपोर्टसाठी प्रथम IEC कोड, GST, Packing List, Commercial Invoice आणि Bill of Lading ही मुख्य कागदपत्रे लागतात. सुरक्षित व्यवहारासाठी LC किंवा Advance पेमेंट निवडा.';
    if (txt.contains('कागद') || txt.contains('document') || txt.contains('iec')) ans = 'आवश्यक कागदपत्रे: १) IEC कोड २) GST प्रमाणपत्र ३) Commercial Invoice ४) Packing List ५) Certificate of Origin ६) Bill of Lading / Airway Bill.';
    if (txt.contains('पेमेंट') || txt.contains('payment') || txt.contains('पैसे')) ans = 'सुरक्षित पेमेंटसाठी सर्वात उत्तम मार्ग म्हणजे Confirmed Irrevocable LC (Letter of Credit) किंवा ५०% Advance + ५०% स्कॅन कॉपीवर पेमेंट.';
    if (txt.contains('ग्राहक') || txt.contains('buyer') || txt.contains('दुबई')) ans = 'आखाती देश (दुबई/सौदी) आणि युरोपमध्ये भारतीय शेतीमाल व मसाल्यांना मोठी मागणी आहे. प्रथम सॅम्पल पाठवा व APEDA प्रमाणपत्र सोबत ठेवा.';
    setState(() { chat.add({'s': 'u', 't': txt}); chat.add({'s': 'ai', 't': ans}); q.clear(); });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(12), children: [
      const Text('🎓 AI Export-Import गुरू (संपूर्ण प्रशिक्षण)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
      const SizedBox(height: 8),
      ...lessons.map((l) => Card(child: ExpansionTile(leading: const Icon(Icons.menu_book, color: Color(0xFF0D47A1)), title: Text(l['t']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)), children: [Padding(padding: const EdgeInsets.all(12), child: Text(l['d']!, style: const TextStyle(height: 1.5)))]))),
      const Divider(height: 24),
      const Text('💬 AI टीचरला तुमचा प्रश्न विचारा:', style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      ...chat.map((m) => Align(alignment: m['s'] == 'ai' ? Alignment.centerLeft : Alignment.centerRight, child: Container(margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: m['s'] == 'ai' ? Colors.white : const Color(0xFF0D47A1), borderRadius: BorderRadius.circular(10)), child: Text(m['t']!, style: TextStyle(color: m['s'] == 'ai' ? Colors.black : Colors.white))))),
      Row(children: [Expanded(child: TextField(controller: q, decoration: const InputDecoration(hintText: 'उदा. दुबईला माल कसा पाठवायचा?'))), IconButton(icon: const Icon(Icons.send, color: Color(0xFF0D47A1)), onPressed: _ask)]),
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
  final msgs = <Map<String, String>>[{'s': 'other', 't': 'नमस्कार! आम्हाला या मालाचे कोटेशन आणि सॅम्पल हवे आहे.'}];

  Future<void> _send() async {
    if (c.text.trim().isEmpty) return;
    final t = c.text.trim();
    setState(() { msgs.add({'s': 'me', 't': t}); c.clear(); });
    try { final r = await HttpClient().postUrl(Uri.parse('${widget.db}/chats.json')); r.write(jsonEncode({'from': widget.me, 'to': widget.party, 'msg': t})); await r.close(); } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text(widget.party, style: const TextStyle(fontSize: 15)), backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white), body: Column(children: [
      Expanded(child: ListView.builder(padding: const EdgeInsets.all(12), itemCount: msgs.length, itemBuilder: (_, i) => Align(alignment: msgs[i]['s'] == 'other' ? Alignment.centerLeft : Alignment.centerRight, child: Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: msgs[i]['s'] == 'other' ? Colors.white : const Color(0xFF0D47A1), borderRadius: BorderRadius.circular(10)), child: Text(msgs[i]['t']!, style: TextStyle(color: msgs[i]['s'] == 'other' ? Colors.black : Colors.white)))))),
      Padding(padding: const EdgeInsets.all(8), child: Row(children: [Expanded(child: TextField(controller: c, decoration: const InputDecoration(hintText: 'मेसेज लिहा...'))), IconButton(icon: const Icon(Icons.send, color: Color(0xFF0D47A1)), onPressed: _send)])),
    ]));
  }
}

class AuthPage extends StatefulWidget {
  final String db;
  final Function(Map<String, dynamic>) onDone;
  const AuthPage({super.key, required this.db, required this.onDone});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = false;
  final name = TextEditingController(), comp = TextEditingController(), email = TextEditingController(), phone = TextEditingController(), pass = TextEditingController(), city = TextEditingController();
  String role = 'Exporter / Importer', err = '';
  List<String> places = [];

  Future<void> _find(String s) async {
    if (s.length < 2) { setState(() => places = []); return; }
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
    return Scaffold(appBar: AppBar(title: Text(isLogin ? 'Vyapaar AI • लॉगिन' : 'Vyapaar AI • मोफत नोंदणी'), backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white), body: ListView(padding: const EdgeInsets.all(16), children: [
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
        if (places.isNotEmpty) Container(color: Colors.white, child: Column(children: places.map((pl) => ListTile(dense: true, title: Text(pl), onTap: () => setState(() { city.text = pl; places = []; }))).toList())),
      ],
      if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(err, style: const TextStyle(color: Colors.red))),
      const SizedBox(height: 16),
      ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white, padding: const EdgeInsets.all(14)), onPressed: _submit, child: Text(isLogin ? 'लॉगिन करा' : 'मोफत खाते उघडा')),
      TextButton(onPressed: () => setState(() { isLogin = !isLogin; err = ''; }), child: Text(isLogin ? 'नवीन व्यापारी आहात? येथे मोफत खाते उघडा' : 'आधीच खाते आहे? येथे लॉगिन करा')),
    ]));
  }
}

