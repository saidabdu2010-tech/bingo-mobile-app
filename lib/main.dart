import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

void main() => runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: LoginScreen()));

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  late IO.Socket socket;
  bool loading = false;

  @override
  void initState() {
    super.initState();
socket = IO.io('https://bingo-server-toe2.onrender.com', {'transports': ['websocket'], 'autoConnect': true});

    socket.on('auth_success', (data) {
      if (!mounted) return;
      setState(() => loading = false);
      Navigator.pushReplacement(context, MaterialPageRoute(
        builder: (_) => HomeScreen(socket: socket, phone: data['phone'], initBal: double.parse(data['balance'].toString())),
      ));
    });
    socket.on('auth_error', (msg) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg.toString()), backgroundColor: Colors.red));
    });
  }

  void submit() {
    if (_phone.text.trim().length < 9 || _pass.text.trim().length < 4) return;
    setState(() => loading = true);
    socket.emit('auth_player', {'phone': _phone.text.trim(), 'password': _pass.text.trim()});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D3B1E),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.stars_rounded, size: 80, color: Colors.amber),
            const Text('ኢትዮ ቢንጎ', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 24),
            TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(filled: true, fillColor: Colors.white, hintText: 'ስልክ ቁጥር (09...)')),
            const SizedBox(height: 12),
            TextField(controller: _pass, obscureText: true, decoration: const InputDecoration(filled: true, fillColor: Colors.white, hintText: 'የይለፍ ቃል (Password)')),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
                onPressed: loading ? null : submit,
                child: Text(loading ? 'በመግባት ላይ...' : 'ግባ / ተመዝገብ', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final IO.Socket socket;
  final String phone;
  final double initBal;
  const HomeScreen({super.key, required this.socket, required this.phone, required this.initBal});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late double bal;

  @override
  void initState() {
    super.initState();
    bal = widget.initBal;
    widget.socket.on('balance_update', (d) { if (mounted) setState(() => bal = double.parse(d.toString())); });
    widget.socket.on('error_msg', (m) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m.toString()), backgroundColor: Colors.red)); });
    widget.socket.on('info_msg', (m) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m.toString()), backgroundColor: Colors.green)); });
    widget.socket.on('room_joined', (d) {
      if (!mounted) return;
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => GameScreen(socket: widget.socket, bet: d['bet'], board: List<List<int>>.from(d['board'].map((r) => List<int>.from(r))), initPot: double.parse(d['pot'].toString())),
      ));
    });
  }

  void walletDialog(String type) {
    final amt = TextEditingController();
    final ref = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(type == 'DEPOSIT' ? 'ገቢ (Deposit)' : 'ወጪ (Withdraw)'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          if (type == 'DEPOSIT') const Text('በቴሌብር (09XXXXXXXX) ልከው Ref ያስገቡ፦', style: TextStyle(fontSize: 12)),
          TextField(controller: amt, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'የብር መጠን')),
          TextField(controller: ref, decoration: InputDecoration(labelText: type == 'DEPOSIT' ? 'Transaction ID' : 'ቴሌብር/ባንክ ቁጥር')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('ዝጋ')),
          ElevatedButton(onPressed: () {
            if (amt.text.isNotEmpty && ref.text.isNotEmpty) {
              widget.socket.emit('wallet_request', {'phone': widget.phone, 'type': type, 'amount': amt.text.trim(), 'reference': ref.text.trim()});
              Navigator.pop(context);
            }
          }, child: const Text('ላክ')),
        ],
      ),
    );
  }

  Widget roomTile(int bet) => Card(
    child: ListTile(
      title: Text('የ$bet ብር ቢንጎ ክፍል', style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: const Text('አሸናፊ 80% ያገኛል'),
      trailing: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.green[800], foregroundColor: Colors.white),
        onPressed: () => widget.socket.emit('join_room', bet),
        child: const Text('ተጫወት'),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ኢትዮ ቢንጎ'), backgroundColor: const Color(0xFF14532D), foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: const Color(0xFF14532D), borderRadius: BorderRadius.circular(14)),
            child: Column(children: [
              Text(widget.phone, style: const TextStyle(color: Colors.white70)),
              Text('${bal.toStringAsFixed(2)} ETB', style: const TextStyle(color: Colors.amber, fontSize: 30, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black), onPressed: () => walletDialog('DEPOSIT'), child: const Text('ገቢ (Deposit)'))),
                const SizedBox(width: 10),
                Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black), onPressed: () => walletDialog('WITHDRAW'), child: const Text('ወጪ (Withdraw)'))),
              ]),
            ]),
          ),
          const SizedBox(height: 20),
          roomTile(10),
          roomTile(50),
          roomTile(100),
        ]),
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  final IO.Socket socket;
  final int bet;
  final List<List<int>> board;
  final double initPot;
  const GameScreen({super.key, required this.socket, required this.bet, required this.board, required this.initPot});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  List<List<bool>> marked = List.generate(5, (_) => List.filled(5, false));
  List<int> called = [];
  int? cur;
  late double pot;

  @override
  void initState() {
    super.initState();
    marked[2][2] = true;
    pot = widget.initPot;
    widget.socket.on('pot_update', (d) { if (mounted) setState(() => pot = double.parse(d.toString())); });
    widget.socket.on('new_number', (d) { if (mounted) setState(() { cur = d['number']; called = List<int>.from(d['calledNumbers']); }); });
    widget.socket.on('winner_announced', (d) {
      if (!mounted) return;
      showDialog(context: context, barrierDismissible: false, builder: (_) => AlertDialog(
        title: const Text('🎉 BINGO አሸናፊ!'),
        content: Text('አሸናፊ: ${d['winner']}\nሽልማት: ${d['prize']} ብር'),
        actions: [TextButton(onPressed: () { Navigator.pop(context); Navigator.pop(context); }, child: const Text('እሺ'))],
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('የ${widget.bet} ብር ጨዋታ'), backgroundColor: const Color(0xFF14532D), foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.amber[100], borderRadius: BorderRadius.circular(10)),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(cur == null ? 'በመጠባበቅ ላይ...' : 'ቁጥር: $cur', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text('ሽልማት: $pot ብር', style: const TextStyle(fontWeight: FontWeight.bold)),
            ]),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: GridView.builder(
              itemCount: 25,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5),
              itemBuilder: (_, i) {
                int r = i ~/ 5, c = i % 5, num = widget.board[r][c];
                bool free = r == 2 && c == 2, m = marked[r][c];
                return GestureDetector(
                  onTap: () { if (!free && called.contains(num)) setState(() => marked[r][c] = !marked[r][c]); },
                  child: Container(
                    margin: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: m ? Colors.green[700] : const Color(0xFFE0E0E0),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      free ? 'FREE' : '$num',
                      style: TextStyle(fontWeight: FontWeight.bold, color: m ? Colors.white : Colors.black),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
              onPressed: () => widget.socket.emit('claim_bingo', widget.bet),
              child: const Text('🎉 BINGO! (አሸንፌያለሁ)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ]),
      ),
    );
  }
}
