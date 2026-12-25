import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(
      [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: Game()));
}

class Game extends StatefulWidget {
  const Game({super.key});
  @override
  State<Game> createState() => _GameState();
}

class _GameState extends State<Game> {
  late final WebViewController c;

  @override
  void initState() {
    super.initState();
    c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setOnJavaScriptAlertDialog((r) async {
        await _dialog<void>(r.message, [('OK', null)]);
      })
      ..setOnJavaScriptConfirmDialog((r) async =>
          await _dialog<bool>(r.message, [('Batal', false), ('Ya', true)]) ?? false)
      ..setOnJavaScriptTextInputDialog((r) async {
        final t = TextEditingController(text: r.defaultText);
        final hasil = await showDialog<String>(
            context: context,
            builder: (d) => AlertDialog(
                    scrollable: true,
                    title: Text(r.message),
                    content: TextField(controller: t, autofocus: true),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(d), child: const Text('Batal')),
                      TextButton(onPressed: () => Navigator.pop(d, t.text), child: const Text('OK')),
                    ]));
        return hasil ?? '';
      })
      ..loadFlutterAsset('assets/studio/index.html');
    final p = c.platform;
    if (p is AndroidWebViewController) {
      p.setMediaPlaybackRequiresUserGesture(false);
    }
  }

  Future<T?> _dialog<T>(String pesan, List<(String, T?)> tombol) => showDialog<T>(
      context: context,
      builder: (d) => AlertDialog(scrollable: true, content: Text(pesan), actions: [
            for (final (label, nilai) in tombol)
              TextButton(onPressed: () => Navigator.pop(d, nilai), child: Text(label)),
          ]));

  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(child: WebViewWidget(controller: c)));
}
