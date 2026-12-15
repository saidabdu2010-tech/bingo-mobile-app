mport 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

void main() => runApp(const MaterialApp(
debugShowCheckedModeBanner: false,
home: LoginScreen(),
));

class LoginScreen extends StatefulWidget
      import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

void main() => runApp(const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginScreen(),
    ));

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D3B1E),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.stars_rounded, size: 90, color: Colors.amber),
            const SizedBox(height: 16),
            const Text('ኢትዮ ቢንጎ (Ethio Bingo)',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
            const Text('ቀጥታ የመላ ኢትዮጵያ የቢንጎ ጨዋታ',
                style: TextStyle(fontSize: 14, color: Colors.white70)),
            const SizedBox(height: 30),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              style: const TextStyle(color: Colors.black, fontSize: 18),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                prefixIcon: const Icon(Icons.phone_android, color: Colors.green),
                hintText: 'ስልክ ቁጥርዎን ያስገቡ (09...)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber[600],
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                onPressed: () {
                  if (_phoneController.text.trim().length >= 9) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HomeLobbyScreen(phone: _phoneController.text.trim()),
                      ),
                    );
                  }
                },
                child: const Text('ወደ ጨዋታ ይግቡ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeLobbyScreen extends StatefulWidget {
  final String phone;
  const HomeLobbyScreen({super.key, required this.phone});
  @override
  State<HomeLobbyScreen> createState() => _HomeLobbyScreenState();
}

class _HomeLobbyScreenState extends State<HomeLobbyScreen> {
  late IO.Socket socket;
  double balance = 0;
  bool isConnected = false;

  @override
  void initState() {
    super.initState();
    connectSocket();
  }

  void connectSocket() {
    socket = IO.io('https://onrender.com', <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': true,
    });

    socket.onConnect((_) {
      if (mounted) setState(() => isConnected = true);
      socket.emit('register_player', widget.phone);
    });

    socket.on('balance_update', (data) {
      if (mounted) setState(() => balance = double.parse(data.toString()));
    });

    socket.on('error_msg', (msg) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg.toString()), backgroundColor: Colors.red),
        );
      }
    });

    socket.on('info_msg', (msg) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg.toString()), backgroundColor: Colors.green),
        );
      }
    });

    socket.on('room_joined', (data) {
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GameBoardScreen(
              socket: socket,
              bet: data['bet'],
              board: List<List<int>>.from(data['board'].map((r) => List<int>.from(r))),
              initialPot: double.parse(data['pot'].toString()),
            ),
          ),
        );
      }
    });
  }

  void showWalletDialog(String type) {
    final amountCtrl = TextEditingController();
    final refCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(type == 'DEPOSIT' ? '💰 ገንዘብ ማስገቢያ (Deposit)' : '💸 ገንዘብ ማውጫ (Withdraw)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (type == 'DEPOSIT')
              const Text('በቴሌብር (09XXXXXXXX) ገንዘብ ከላኩ በኋላ የትራንዛክሽን ቁጥሩን (Ref) ያስገቡ፦',
                  style: TextStyle(fontSize: 13, color: Colors.black87)),
            const SizedBox(height: 10),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'የብር መጠን', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: refCtrl,
              decoration: InputDecoration(
                labelText: type == 'DEPOSIT' ? 'የቴሌብር Transaction ID' : 'የእርስዎ ቴሌብር/ባንክ ቁጥር',
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('ዝጋ')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green[800], foregroundColor: Colors.white),
            onPressed: () {
              if (amountCtrl.text.isNotEmpty && refCtrl.text.isNotEmpty) {
                socket.emit('wallet_request', {
                  'phone': widget.phone,
                  'type': type,
                  'amount': amountCtrl.text.trim(),
                  'reference': refCtrl.text.trim(),
                });
                Navigator.pop(context);
              }
            },
            child: const Text('ላክ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F3),
      appBar: AppBar(
        title: const Text('ኢትዮ ቢንጎ'),
        backgroundColor: const Color(0xFF14532D),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => socket.emit('register_player', widget.phone),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Icon(Icons.circle, color: isConnected ? Colors.greenAccent : Colors.red, size: 14),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF166534), Color(0xFF14532D)]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text('ተጫዋች: ${widget.phone}', style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 6),
                  Text('${balance.toStringAsFixed(2)} ETB',
                      style: const TextStyle(color: Colors.amber, fontSize: 32, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[600], foregroundColor: Colors.black),
                          onPressed: () => showWalletDialog('DEPOSIT'),
                          icon: const Icon(Icons.add_circle),
                          label: const Text('ገቢ (Deposit)', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
                          onPressed: () => showWalletDialog('WITHDRAW'),
                          icon: const Icon(Icons.outbox),
                          label: const Text('ወጪ (Withdraw)', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('የጨዋታ ክፍል ይምረጡ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 12),
            for (int bet in)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  leading: CircleAvatar(
                    backgroundColor: Colors.green[100],
                    child: Text('$bet', style: TextStyle(color: Colors.green[900], fontWeight: FontWeight.bold)),
