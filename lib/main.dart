import 'package:flutter/material.dart';
import 'package:projetojm/screens/home_shell.dart';
import 'package:projetojm/services/receitas_api.dart';
import 'package:projetojm/state/receitas_controller.dart';
import 'package:projetojm/state/receitas_scope.dart';

void main() => runApp(const SaboreApp());

class SaboreApp extends StatefulWidget {
  const SaboreApp({super.key, this.api});

  final ReceitasApi? api;

  @override
  State<SaboreApp> createState() => _SaboreAppState();
}

class _SaboreAppState extends State<SaboreApp> {
  late final ReceitasController _controller =
      ReceitasController(api: widget.api);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ReceitasScope(
      controller: _controller,
      child: MaterialApp(
        title: 'Saborê',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.deepOrange,
          useMaterial3: true,
        ),
        home: const HomeShell(),
      ),
    );
  }
}
