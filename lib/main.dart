
import 'package:flutter/material.dart';
import 'dart:math';

void main() => runApp(const EthioBingoApp());

class EthioBingoApp extends StatelessWidget {
  const EthioBingoApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.green, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double balance = 100.0;
  void _addBalance(double v) => setState(() => balance += v);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ኢትዮ ቢንጎ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green[800],
        actions: [
          Center(child: Padding(padding: const EdgeInsets.only(right: 16), child: Text('${balance.toInt()} ብር', style: const TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold)))),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: Colors.green[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text('ቀሪ ሂሳብ: ${balance.toStringAsFixed(0)} ETB', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700]),
                            onPressed: () async {
                              final res = await Navigator.push<double>(context, MaterialPageRoute(builder: (_) => const DepositPage()));
                              if (res != null) _addBalance(res);
                            },
                            child: const Text('ገቢ (Deposit)', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[800]),
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => WithdrawPage(balance: balance, onDone: (v) => _addBalance(-v)))),
                            child: const Text('ወጪ (Withdraw)', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('የጨዋታ ክፍሎች', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _roomTile('መደበኛ ክፍል (10 ብር)', 10),
            _roomTile('መካከለኛ ክፍል (50 ብር)', 50),
            _roomTile('VIP ክፍል (100 ብር)', 100),
          ],
        ),
      ),
    );
  }

  Widget _roomTile(String title, double bet) {
    return Card(
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: ElevatedButton(
          onPressed: () {
            if (balance >= bet) {
              _addBalance(-bet);
              Navigator.push(context, MaterialPageRoute(builder: (_) => GamePage(bet: bet, onWin: (p) => _addBalance(p))));
            } else {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('በቂ ሂሳብ የለዎትም! Deposit ያድርጉ።')));
            }
          },
          child: const Text('ተጫወት'),
        ),
      ),
    );
  }
}

class DepositPage extends StatefulWidget {
  const DepositPage({super.key});
  @override
  State<DepositPage> createState() => _DepositPageState();
}

class _DepositPageState extends State<DepositPage> {
  final amtCtrl = TextEditingController();
  final txCtrl = TextEditingController();
  String method = 'Telebirr (0911000000)';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ገቢ (Deposit)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButton<String>(
              value: method,
              isExpanded: true,
              items: const [
                DropdownMenuItem(value: 'Telebirr (0911000000)', child: Text('Telebirr (0911000000)')),
                DropdownMenuItem(value: 'CBE (1000123456789)', child: Text('CBE (1000123456789)')),
              ],
              onChanged: (v) => setState(() => method = v!),
            ),
            const SizedBox(height: 12),
            TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'የብር መጠን', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: txCtrl, decoration: const InputDecoration(labelText: 'Transaction ID', border: OutlineInputBorder())),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700], minimumSize: const Size(double.infinity, 48)),
              onPressed: () {
                final a = double.tryParse(amtCtrl.text) ?? 0;
                if (a >= 10 && txCtrl.text.isNotEmpty) Navigator.pop(context, a);
              },
              child: const Text('ገቢ አረጋግጥ', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

class WithdrawPage extends StatefulWidget {
  final double balance;
  final Function(double) onDone;
  const WithdrawPage({super.key, required this.balance, required this.onDone});
  @override
  State<WithdrawPage> createState() => _WithdrawPageState();
}

class _WithdrawPageState extends State<WithdrawPage> {
  final amtCtrl = TextEditingController();
  final accCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ወጪ (Withdraw)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('ያለዎት ሂሳብ: ${widget.balance.toInt()} ብር', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(controller: accCtrl, decoration: const InputDecoration(labelText: 'የቴሌብር ወይም CBE አካውንት', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'የሚወጣ ብር', border: OutlineInputBorder())),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[800], minimumSize: const Size(double.infinity, 48)),
              onPressed: () {
                final a = double.tryParse(amtCtrl.text) ?? 0;
                if (a >= 50 && a <= widget.balance && accCtrl.text.isNotEmpty) {
                  widget.onDone(a);
                  Navigator.pop(context);
                }
              },
              child: const Text('ወጪ ጠይቅ', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

class GamePage extends StatefulWidget {
  final double bet;
  final Function(double) onWin;
  const GamePage({super.key, required this.bet, required this.onWin});
  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late List<int> board;
  final Set<int> marked = {12};
  final List<int> called = [];
  final rnd = Random();

  @override
  void initState() {
    super.initState();
    board = (List<int>.generate(75, (i) => i + 1)..shuffle()).take(25).toList();
  }

  void _callNum() {
    if (called.length >= 75) return;
    int n;
    do { n = rnd.nextInt(75) + 1; } while (called.contains(n));
    setState(() => called.insert(0, n));
  }

  bool _won() {
    for (int i = 0; i < 5; i++) {
      if (marked.containsAll([i * 5, i * 5 + 1, i * 5 + 2, i * 5 + 3, i * 5 + 4])) return true;
      if (marked.containsAll([i, i + 5, i + 10, i + 15, i + 20])) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('ቢንጎ (${widget.bet.toInt()} ብር)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(called.isEmpty ? 'ቁጥር ይጥሩ' : 'ቁጥር: ${called.first}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.red)),
                ElevatedButton(onPressed: _callNum, child: const Text('ቁጥር ጥራ')),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                itemCount: 25,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5, crossAxisSpacing: 6, mainAxisSpacing: 6),
                itemBuilder: (_, idx) {
                  final isM = marked.contains(idx);
                  return GestureDetector(
                    onTap: () {
