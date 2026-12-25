import 'package:flutter/material.dart';

import 'pages/grammar_page.dart';
import 'pages/jamo_page.dart';
import 'pages/me_page.dart';
import 'pages/sentences_page.dart';
import 'pages/words_page.dart';
import 'state.dart';

final AppState appState = AppState();

void main() {
  runApp(const HanjuApp());
}

class HanjuApp extends StatefulWidget {
  const HanjuApp({super.key});

  @override
  State<HanjuApp> createState() => _HanjuAppState();
}

class _HanjuAppState extends State<HanjuApp> {
  @override
  void initState() {
    super.initState();
    appState.load();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '看韩剧学韩语',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3A5A6E),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F5F0),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F5F0),
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Color(0xFF1F2A30),
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        cardTheme: CardTheme(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
      ),
      home: const RootShell(),
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        if (appState.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final pages = const [
          SentencesPage(),
          WordsPage(),
          GrammarPage(),
          JamoPage(),
          MePage(),
        ];
        return Scaffold(
          body: IndexedStack(index: index, children: pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (i) => setState(() => index = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.format_quote), label: '句子'),
              NavigationDestination(icon: Icon(Icons.style), label: '单词'),
              NavigationDestination(icon: Icon(Icons.account_tree), label: '语法'),
              NavigationDestination(icon: Icon(Icons.abc), label: '40音'),
              NavigationDestination(icon: Icon(Icons.person), label: '我的'),
            ],
          ),
        );
      },
    );
  }
}
