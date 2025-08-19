import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(home: AsyncDemo()));
}

class AsyncDemo extends StatefulWidget {
  const AsyncDemo({super.key});

  @override
  State<AsyncDemo> createState() => _AsyncDemoState();
}

class _AsyncDemoState extends State<AsyncDemo>
    with SingleTickerProviderStateMixin {
  //Durchlauf Checker
  bool _running = false;

  //Millisekunden Zähler
  int _elapsedMs = 0;

  //60-fps Ticker
  Timer? _ticker;

  //LogListe
  final List<String> _log = [];

  //Controller für Animation
  late final AnimationController _controller;

  //init state, Controller einbetten, animation loopen
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();
  }

  //Zeitmesser starten mit Ticker
  void _startCounter() {
    _elapsedMs = 0;
    _running = true;
    final started = DateTime.now();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 8), (_) {
      setState(
        () => _elapsedMs = DateTime.now().difference(started).inMilliseconds,
      );
    });
  }

  //Zeitmesser stoppen
  void _stopCounter() {
    _ticker?.cancel();
    setState(() => _running = false);
  }

  //Async
  //FakeWork Methode
  Future<void> _fakeWork(int ms, String label) async {
    await Future.delayed(Duration(milliseconds: ms));
    setState(() => _log.add("$label fertig nach ${ms}ms"));
  }

  //Aufgaben nacheinander ausführen
  Future<void> _runSequential() async {
    _reset();
    _startCounter();
    await _fakeWork(600, "A");
    await _fakeWork(400, "B");
    await _fakeWork(1800, "C");
    _finish();
  }

  //Aufgaben parallel ausführen
  Future<void> _runParallel() async {
    _reset();
    _startCounter();
    await Future.wait([
      _fakeWork(600, "A"),
      _fakeWork(400, "B"),
      _fakeWork(1800, "C"),
    ]);
    _finish();
  }

  //sync beispiel
  void _runBlocking() {
    _reset();
    _startCounter();

    final start = DateTime.now();
    while (DateTime.now().difference(start).inMilliseconds < 4000) {}

    _stopCounter();
    setState(() => _log.add("Alles fertig in ${_elapsedMs}ms"));
  }

  //reset
  void _reset() {
    _log.clear();
    setState(() {});
  }

  //finish
  void _finish() {
    _stopCounter();
    setState(() => _log.add("Alles fertig in ${_elapsedMs}ms"));
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Async App")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            RotationTransition(
              turns: _controller,
              child: const Text("😊", style: TextStyle(fontSize: 48)),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [Text("Zeit"), Text("${_elapsedMs} ms")],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _running ? null : _runSequential,
                    child: Text("Sequential"),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: _running ? null : _runParallel,
                    child: Text("Parallel"),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: _running ? null : _runBlocking,
                    child: Text("Sync"),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: ListView.builder(
                    itemCount: _log.length,
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.all(4),
                      child: Text("${_log[i]}"),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
