import 'package:flutter/material.dart';
import 'toxcore.dart';
import 'package:logging/logging.dart';
import 'dart:io';

void main() {
  Logger.root.level = Level.ALL; // defaults to Level.INFO
  Logger.root.onRecord.listen((record) {
    print('${record.level.name}: ${record.time}: ${record.message}');
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Tox Bindings Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Tox Bindings Demo'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  ToxDart tox = ToxDart(); // test instance

  void testToxDart() {
    tox.setName("Nicholas");
    tox.setCallbackForConnectionStatusChange();
    tox.bootstrap();
    for (int i = 0; i < 500; i++) {
      tox.iterate();
      sleep(Duration(milliseconds: tox.getIterationInterval()));
    }
  }

  @override
  Widget build(BuildContext context) {
    testToxDart();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(tox.getName())
          ],
        ),
      ),
    );
  }
}
