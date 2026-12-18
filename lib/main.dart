import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';

void main() => runApp(const VyapaarAIApp());

class VyapaarAIApp extends StatefulWidget {
  const VyapaarAIApp({super.key});
  @override
  State<VyapaarAIApp> createState() => _VyapaarAIAppState();
}

class _VyapaarAIAppState extends State<VyapaarAIApp> {
  Map<String, String>? user;
  int tab = 0;
  String q = '';
      final db = 'https://' 'vyapaar-ai-bdacf-default-rtdb.' 'firebaseio.com';

  final cats = ['सर्व व्यापार', 'शेतीमाल', 'मसाले', 'कापड', 'मशिनरी', 'केमिकल्स', 'इलेक्ट्रॉनिक्स', 'इतर'];
  List<Map<String, String>> items = [
    {'name': 'हापूस आंबा पल्प', 'cat': 'शेतीमाल', 'price': '\$१,४५०/टन • रत्नागिरी', 'info': 'क्वांटिटी: ५० टन • पॅकिंग: २० किलो • डिलिव्हरी: जहाज', 'seller': 'कोकण अ‍ॅग्रो (+91 9822000001)'},
    {'name': 'सेंद्रिय कापूस गाठी', 'cat': 'कापड', 'price': '₹१८,५००/क्विंटल • नागपूर', 'info': 'क्वांटिटी: १०० क्विंटल • पॅकिंग: १७० किलो • डिलिव्हरी: ट्रकने', 'seller': 'विदर्भ कॉटन (+91 9822000002)'},
  ];

  Future<void> _reg(Map<String, String> u) async {
    setState(() => user = u);
    try { final r = await HttpClient().postUrl(Uri.parse('$db/users.json')); r.write(jsonEncode(u)); await r.close(); } catch (_) {}
  }

  Future<void> _add(String n, String c, String p, String qty, String bag, String del) async {
    String s = '${user!['comp']} (${user!['phone']})';
    String info = 'क्वांटिटी: $qty • पॅकिंग: $bag • डिलिव्हरी: $del';
    setState(() => items.insert(0, {'name': n, 'cat': c, 'price': '$p • ${user!['city']}', 'info': info, 'seller': s}));
    try { final r = await HttpClient().postUrl(Uri.parse('$db/products.json')); r.write(jsonEncode({'name': n, 'cat': c, 'price': '$p • ${user!['city']}', 'info': info, 'seller': s})); await r.close(); } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, theme: ThemeData(primaryColor: const Color(0xFF0D47A1), scaffoldBackgroundColor: const Color(0xFFF2F6FC), useMaterial3: true), home: user == null ? RegPage(onDone: _reg) : _home());
  }

  Widget _home() {
    final list = items.where((e) => e['name']!.toLowerCase().contains(q.toLowerCase()) || e['cat']!.toLowerCase().contains(q.toLowerCase())).toList();
    return Builder(builder: (ctx) => Scaffold(
      appBar: AppBar(backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white, title: Text('Vyapaar AI • ${user!['comp']}', style: const TextStyle(fontSize: 16))),
      floatingActionButton: FloatingActionButton.extended(backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white, icon: const Icon(Icons.add), label: const Text('माल टाका'), onPressed: () {
        final n = TextEditingController(), p = TextEditingController(), qty = TextEditingController(), bag = TextEditingController(), cs = TextEditingController();
        String sc = 'सर्व व्यापार', del = 'ट्रान्सपोर्ट / ट्रकने';
        showDialog(context: ctx, builder: (_) => StatefulBuilder(builder: (dCtx, setD) {
          final fc = cats.where((x) => x.toLowerCase().contains(cs.text.toLowerCase())).toList();
          return AlertDialog(title: const Text('माल टाका'), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: cs, onChanged: (_) => setD(() {}), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'कॅटेगरी शोधा...')),
            DropdownButton<String>(value: fc.contains(sc) ? sc : fc.first, isExpanded: true, items: fc.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setD(() => sc = v!)),
            TextField(controller: n, decoration: const InputDecoration(labelText: 'मालाचे नाव')),
            TextField(controller: p, decoration: const InputDecoration(labelText: 'दर / किंमत')),
            TextField(controller: qty, decoration: const InputDecoration(labelText: 'क्वांटिटी आणि गठ्ठे')),
            TextField(controller: bag, decoration: const InputDecoration(labelText: 'बॅग / पॅकिंग वजन')),
            DropdownButton<String>(value: del, isExpanded: true, items: ['ट्रान्सपोर्ट / ट्रकने', 'स्वतः येऊन नेणे', 'जहाज / कंटेनर'].map((e) => DropdownMenuItem(value: e, child: Text('डिलिव्हरी: $e'))).toList(), onChanged: (v) => setD(() => del = v!)),
          ])), actions: [ElevatedButton(onPressed: () { if (n.text.isNotEmpty) { _add(n.text, sc, p.text, qty.text, bag.text, del); Navigator.pop(ctx); } }, child: const Text('पोस्ट'))]);
        }));
      }),
      bottomNavigationBar: BottomNavigationBar(currentIndex: tab, selectedItemColor: const Color(0xFF0D47A1), unselectedItemColor: Colors.grey, type: BottomNavigationBarType.fixed, onTap: (i) => setState(() => tab = i), items: const [
        BottomNavigationBarItem(icon: Icon(Icons.storefront), label: 'मार्केट'),
        BottomNavigationBarItem(icon: Icon(Icons.public), label: 'बायर्स'),
        BottomNavigationBarItem(icon: Icon(Icons.card_giftcard), label: 'ऑफर'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'प्रोफाईल'),
      ]),
      body: tab == 1 ? ListView(padding: const EdgeInsets.all(12), children: [Card(child: ListTile(title: const Text('Al-Maktoum Foods (दुबई)', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: const Text('Arabic: ५० टन आंबा हवा • Lead: मोफत'), trailing: ElevatedButton.icon(icon: const Icon(Icons.call, size: 16), label: const Text('AI Call'), onPressed: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => const CallPage(party: 'Al-Maktoum Foods (दुबई)'))))))])
          : tab == 2 ? const Center(child: Text('🎉 लाँच ऑफर: सर्व सुविधा १००% मोफत (₹०)!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)))
          : tab == 3 ? Padding(padding: const EdgeInsets.all(16), child: Text('👤 ${user!['name']}\n🏢 ${user!['comp']}\n📍 ${user!['city']}\n📞 ${user!['phone']}', style: const TextStyle(fontSize: 16, height: 1.6)))
          : ListView(padding: const EdgeInsets.all(12), children: [
              TextField(onChanged: (v) => setState(() => q = v), decoration: const InputDecoration(filled: true, fillColor: Colors.white, prefixIcon: Icon(Icons.search), hintText: 'माल किंवा विभाग शोधा...', border: OutlineInputBorder())),
              const SizedBox(height: 8),
              ...list.map((e) => Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${e['name']} [${e['cat']}]', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0D47A1))),
                Text(e['price']!, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                Text(e['info'] ?? '', style: const TextStyle(fontSize: 13)),
                Text('विक्रेता: ${e['seller']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                  OutlinedButton.icon(icon: const Icon(Icons.chat, size: 16), label: const Text('चॅट'), onPressed: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => ChatPage(party: e['seller']!)))),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), icon: const Icon(Icons.call, size: 16), label: const Text('Call'), onPressed: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => CallPage(party: e['seller']!)))),
                ]),
              ])))),
            ]),
    ));
  }
}

class ChatPage extends StatefulWidget {
  final String party;
  const ChatPage({super.key, required this.party});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final c = TextEditingController();
  final msgs = ['नमस्कार! आम्हाला या मालाचे कोटेशन आणि सॅम्पल हवे आहे.'];
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text(widget.party, style: const TextStyle(fontSize: 15)), backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white), body: Column(children: [
      Expanded(child: ListView.builder(padding: const EdgeInsets.all(12), itemCount: msgs.length, itemBuilder: (_, i) => Align(alignment: i == 0 ? Alignment.centerLeft : Alignment.centerRight, child: Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: i == 0 ? Colors.white : const Color(0xFF0D47A1), borderRadius: BorderRadius.circular(10)), child: Text(msgs[i], style: TextStyle(color: i == 0 ? Colors.black : Colors.white)))))),
      Padding(padding: const EdgeInsets.all(8), child: Row(children: [Expanded(child: TextField(controller: c, decoration: const InputDecoration(hintText: 'मेसेज लिहा...'))), IconButton(icon: const Icon(Icons.send, color: Color(0xFF0D47A1)), onPressed: () { if (c.text.isNotEmpty) { setState(() { msgs.add(c.text); c.clear(); }); } })])),
    ]));
  }
}

class CallPage extends StatelessWidget {
  final String party;
  const CallPage({super.key, required this.party});
  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: const Color(0xFF0D47A1), body: SafeArea(child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
      Column(children: [const Icon(Icons.account_circle, size: 90, color: Colors.white), const SizedBox(height: 12), Text(party, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)), const SizedBox(height: 8), const Text('🔊 AI Live Voice Translator चालू...', style: TextStyle(color: Colors.greenAccent, fontSize: 15))]),
      FloatingActionButton(backgroundColor: Colors.red, foregroundColor: Colors.white, onPressed: () => Navigator.pop(context), child: const Icon(Icons.call_end)),
    ]))));
  }
}

class RegPage extends StatefulWidget {
  final Function(Map<String, String>) onDone;
  const RegPage({super.key, required this.onDone});
  @override
  State<RegPage> createState() => _RegPageState();
}

class _RegPageState extends State<RegPage> {
  final name = TextEditingController(), comp = TextEditingController(), phone = TextEditingController(), city = TextEditingController();
  String role = 'Exporter / Importer';
  List<String> places = [];

  Future<void> _find(String s) async {
    if (s.length < 2) { setState(() => places = []); return; }
    try {
      final uri = Uri.https('photon.komoot.io', '/api/', {'q': s, 'limit': '5'});
      final res = await (await HttpClient().getUrl(uri)).close();
      final data = jsonDecode(await res.transform(utf8.decoder).join());
      setState(() => places = (data['features'] as List).map((f) => [f['properties']['name'], f['properties']['state'], f['properties']['country']].where((e) => e != null).join(', ')).toSet().toList());
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Vyapaar AI • नोंदणी'), backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white), body: ListView(padding: const EdgeInsets.all(16), children: [
      DropdownButton<String>(value: role, isExpanded: true, items: ['Seller / Manufacturer', 'Exporter / Importer', 'Buyer'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => role = v!)),
      TextField(controller: name, decoration: const InputDecoration(labelText: 'तुमचे पूर्ण नाव')),
      TextField(controller: comp, decoration: const InputDecoration(labelText: 'कंपनीचे नाव')),
      TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'मोबाईल नंबर')),
      TextField(controller: city, onChanged: _find, decoration: const InputDecoration(labelText: 'गाव / शहर शोधा (२ अक्षरे लिहा)', prefixIcon: Icon(Icons.location_on, color: Color(0xFF0D47A1)))),
      if (places.isNotEmpty) Container(color: Colors.white, child: Column(children: places.map((pl) => ListTile(dense: true, title: Text(pl), onTap: () => setState(() { city.text = pl; places = []; }))).toList())),
      const SizedBox(height: 16),
      ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white), onPressed: () { if (name.text.isNotEmpty && comp.text.isNotEmpty) widget.onDone({'role': role, 'name': name.text, 'comp': comp.text, 'phone': phone.text, 'city': city.text}); }, child: const Text('मोफत खाते उघडा')),
    ]));
  }
}

