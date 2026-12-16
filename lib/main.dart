import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:google_mobile_ads/google_mobile_ads.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await MobileAds.instance.initialize();
  } catch (e) {
    debugPrint('AdMob init error: $e');
  }
  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: LoginScreen()));
}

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
        builder: (_) => HomeScreen(socket: socket, phone: data['phone'], initCoins: int.parse(data['coins'].toString())),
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
            const Text('ኢትዮ ቢንጎ (Free Coins)', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            const Text('ሲመዘገቡ 100 ነፃ ኮይን ያገኛሉ!', style: TextStyle(color: Colors.amberAccent)),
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
  final int initCoins;
  const HomeScreen({super.key, required this.socket, required this.phone, required this.initCoins});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int coins;
  RewardedAd? _rewardedAd;
  bool _adReady = false;

  @override
  void initState() {
    super.initState();
    coins = widget.initCoins;
    _loadRewardedAd();

    widget.socket.on('coins_update', (d) { if (mounted) setState(() => coins = int.parse(d.toString())); });
    widget.socket.on('error_msg', (m) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m.toString()), backgroundColor: Colors.red)); });
    widget.socket.on('info_msg', (m) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m.toString()), backgroundColor: Colors.green)); });
    widget.socket.on('room_joined', (d) {
      if (!mounted) return;
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => GameScreen(socket: widget.socket, bet: d['bet'], board: List<List<int>>.from(d['board'].map((r) => List<int>.from(r))), initPot: int.parse(d['pot'].toString())),
      ));
    });
  }

  void _loadRewardedAd() {
    RewardedAd.load(
      adUnitId: 'ca-app-pub-5390674778400827/1012954795',
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          if (mounted) setState(() { _rewardedAd = ad; _adReady = true; });
        },
        onAdFailedToLoad: (err) {
          if (mounted) setState(() => _adReady = false);
        },
      ),
    );
  }

  void _watchAdForCoins() {
    if (_adReady && _rewardedAd != null) {
      _rewardedAd!.show(onUserEarnedReward: (_, reward) {
        widget.socket.emit('ad_reward');
      });
      setState(() { _rewardedAd = null; _adReady = false; });
      _loadRewardedAd();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ማስታወቂያ በመጫን ላይ ነው፤ እባክዎ ትንሽ ጠብቀው ይሞክሩ!')));
      _loadRewardedAd();
    }
  }

  Widget roomTile(int bet) => Card(
    child: ListTile(
      title: Text('የ$bet ኮይን ቢንጎ ክፍል', style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: const Text('አሸናፊ ሙሉውን ኮይን ይወስዳል'),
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
              Text('$coins Coins', style: const TextStyle(color: Colors.amber, fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 12)),
                  onPressed: _watchAdForCoins,
                  icon: const Icon(Icons.play_circle_fill),
                  label: const Text('🎬 ቪዲዮ አይተው +50 ነፃ ኮይን ያግኙ', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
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
  final int initPot;
  const GameScreen({super.key, required this.socket, required this.bet, required this.board, required this.initPot});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  List<List<bool>> marked = List.generate(5, (_) => List.filled(5, false));
  List<int> called = [];
  int? cur;
  late int pot;

  @override
  void initState() {
    super.initState();
    marked[2][2] = true;
    pot = widget.initPot;
    widget.socket.on('pot_update', (d) { if (mounted) setState(() => pot = int.parse(d.toString())); });
    widget.socket.on('new_number', (d) { if (mounted) setState(() { cur = d['number']; called = List<int>.from(d['calledNumbers']); }); });
    widget.socket.on('winner_announced', (d) {
      if (!mounted) return;
      showDialog(context: context, barrierDismissible: false, builder: (_) => AlertDialog(
        title: const Text('🎉 BINGO አሸናፊ!'),
        content: Text('አሸናፊ: ${d['winner']}\nሽልማት: ${d['prize']} Coins'),
        actions: [TextButton(onPressed: () { Navigator.pop(context); Navigator.pop(context); }, child: const Text('እሺ'))],
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('የ${widget.bet} ኮይን ጨዋታ'), backgroundColor: const Color(0xFF14532D), foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.amber[100], borderRadius: BorderRadius.circular(10)),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(cur == null ? 'በመጠባበቅ ላይ...' : 'ቁጥር: $cur', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text('ሽልማት: $pot Coins', style: const TextStyle(fontWeight: FontWeight.bold)),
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
                  onTap: () { if (!free && called.contains(num)) setState(() => marked[r][c]=!marked[r][c]); },
                  child: Container(
                    margin: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: m ? Colors.green[700] : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.shade900),
                    ),
                    child: Center(
                      child: Text(
                        free ? 'FREE' : '$num',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: m ? Colors.white : Colors.black),
                      ),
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
              onPressed: () => widget.socket.emit('claim_bingo', {'bet': widget.bet, 'marked': marked}),
              child: const Text('🎉 BINGO! (አሸንፌያለሁ)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ]),
      ),
    );
  }
}
