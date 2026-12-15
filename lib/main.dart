import 'package:flutter/material.dart';
import 'dart:math';

void main() => runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: HomeScreen()));

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double balance = 100.0;
  void _add(double v) => setState(() => balance += v);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ኢትዮ ቢንጎ', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.green[800],
        actions: [Center(child: Padding(padding: const EdgeInsets.only(right: 16), child: Text('${balance.toInt()} ብር', style: const TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold))))],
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
                    Text('ቀሪ ሂሳብ: ${balance.toInt()} ETB', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700]),
                            onPressed: () async {
                              final r = await Navigator.push<double>(context, MaterialPageRoute(builder: (_) => const DepositPage()));
                              if (r != null) _add(r);
                            },
                            child: const Text('ገቢ (Deposit)', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[800]),
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => WithdrawPage(balance: balance, onDone: (v) => _add(-v)))),
                            child: const Text('ወጪ (Withdraw)', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _room('መደበኛ ክፍል (10 ብር)', 10),
            _room('መካከለኛ ክፍል (50 ብር)', 50),
            _room('VIP ክፍል (100 ብር)', 100),
          ],
        ),
      ),
    );
  }

  Widget _room(String t, double b) {
    return Card(
      child: ListTile(
        title: Text(t, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: ElevatedButton(
          onPressed: () {
            if (balance >= b) {
              _add(-b);
              Navigator.push(context, MaterialPageRoute(builder: (_) => GamePage(bet: b, onWin: (p) => _add(p))));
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
  final amt = TextEditingController();
  final tx = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ገቢ (Deposit) - Telebirr: 0911000000')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: amt, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'የብር መጠን', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: tx, decoration: const InputDecoration(labelText: 'Transaction ID', border: OutlineInputBorder())),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700], minimumSize: const Size(double.infinity, 48)),
              onPressed: () {
                final a = double.tryParse(amt.text) ?? 0;
                if (a >= 10 && tx.text.isNotEmpty) Navigator.pop(context, a);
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
  final amt = TextEditingController();
  final acc = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ወጪ (Withdraw)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: acc, decoration: const InputDecoration(labelText: 'የቴሌብር / CBE አካውንት', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: amt, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'የሚወጣ ብር', border: OutlineInputBorder())),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[800], minimumSize: const Size(double.infinity, 48)),
              onPressed: () {
                final a = double.tryParse(amt.text) ?? 0;
                if (a >= 50 && a <= widget.balance && acc.text.isNotEmpty) {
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

  void _call() {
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
                ElevatedButton(onPressed: _call, child: const Text('ቁጥር ጥራ')),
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
                      if (idx != 12 && called.contains(board[idx])) setState(() => marked.add(idx));
                    },
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: isM ? Colors.green[700] : Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                      child: Text(idx == 12 ? 'FREE' : '${board[idx]}', style: TextStyle(fontWeight: FontWeight.bold, color: isM ? Colors.white : Colors.black)),
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[700], minimumSize: const Size(double.infinity, 50)),
              onPressed: () {
                if (_won()) {
                  widget.onWin(widget.bet * 4);
                  Navigator.pop(context);
                }
              },
              child: const Text('BINGO!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)),
            ),
          ],
        ),
      ),
    );
  }
}
