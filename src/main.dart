import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Projeto JM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple, useMaterial3: true),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  String? _termoPesquisado;

  final categorias = ['Todos', 'Clássicos', 'Frutados', 'Sem álcool', 'Shots'];
  final drinks = [
    {'nome': 'Caipirinha', 'desc': 'Cachaça, limão, açúcar e gelo'},
    {'nome': 'Mojito', 'desc': 'Rum, hortelã, limão e água com gás'},
    {'nome': 'Margarita', 'desc': 'Tequila, licor de laranja e limão'},
    {'nome': 'Piña Colada', 'desc': 'Rum, leite de coco e abacaxi'},
    {'nome': 'Negroni', 'desc': 'Gin, Campari e vermute rosso'},
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validar(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Digite o nome de um drink para pesquisar (ex.: Mojito).';
    }
    return null;
  }

  void _pesquisar() {
    if (!_formKey.currentState!.validate()) {
      setState(() => _termoPesquisado = null);
      return;
    }

    final termo = _controller.text.trim().replaceAll(RegExp(r'\s+'), ' ');

    FocusScope.of(context).unfocus();
    setState(() => _termoPesquisado = termo);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Pesquisando por "$termo"...')));
  }

  void _limpar() {
    _controller.clear();
    _formKey.currentState?.reset();
    setState(() => _termoPesquisado = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Projeto JM - Drinks'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Encontre seu drink',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Form(
              key: _formKey,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _controller,
                      textInputAction: TextInputAction.search,
                      onFieldSubmitted: (_) => _pesquisar(),
                      validator: _validar,
                      decoration: InputDecoration(
                        labelText: 'Nome da receita',
                        hintText: 'Pesquisar drink...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: IconButton(
                          tooltip: 'Limpar',
                          icon: const Icon(Icons.clear),
                          onPressed: _limpar,
                        ),
                        border: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 56,
                    child: FilledButton.icon(
                      onPressed: _pesquisar,
                      icon: const Icon(Icons.search),
                      label: const Text('Pesquisar'),
                    ),
                  ),
                ],
              ),
            ),
            if (_termoPesquisado != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Você pesquisou por: "$_termoPesquisado"',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categorias.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => Chip(label: Text(categorias[i])),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Populares',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: drinks.length,
                itemBuilder: (_, i) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.local_bar, size: 36),
                    title: Text(drinks[i]['nome']!),
                    subtitle: Text(drinks[i]['desc']!),
                    trailing: const Icon(Icons.chevron_right),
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
