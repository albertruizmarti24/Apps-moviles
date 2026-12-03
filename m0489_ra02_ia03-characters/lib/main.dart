import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// API amb les pel·lícules de Christopher Nolan (JSON penjat al meu GitHub)
const String apiUrl =
    'https://raw.githubusercontent.com/albertruizmarti24/Apps-moviles/main/m0489_ra02_ia03-characters/nolan.json';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'M0489 - Apps - Nolan Movies',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.amber,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final String title = 'Albert Ruiz curs 26/27';

  List _items = [];
  bool _loading = false;
  String _decade = 'Totes';

  // Carrega les pel·lícules des de l'API
  Future<void> loadData() async {
    setState(() => _loading = true);
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }
      final data = json.decode(response.body);
      setState(() {
        _items = data;
        _decade = 'Totes';
      });
    } catch (e) {
      if (mounted) {
        alertDialog(context, 'Error', 'No s\'han pogut carregar les dades: $e');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Dècada d'una pel·lícula, per exemple 2008 -> "2000s"
  String _decadeOf(Map movie) => '${(movie['year'] as int) ~/ 10 * 10}s';

  // Llista de dècades que hi ha a les dades (per al filtre)
  List<String> get _decades {
    final list = _items.map((m) => _decadeOf(m)).toSet().toList()..sort();
    return ['Totes', ...list];
  }

  // Pel·lícules que passen el filtre
  List get _filtered => _decade == 'Totes'
      ? _items
      : _items.where((m) => _decadeOf(m) == _decade).toList();

  Widget _filterChips() {
    return Wrap(
      spacing: 8,
      children: _decades
          .map(
            (d) => ChoiceChip(
              label: Text(d),
              selected: _decade == d,
              onSelected: (_) => setState(() => _decade = d),
            ),
          )
          .toList(),
    );
  }

  Widget _poster(String url, double width) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8.0),
      child: Image.network(
        url,
        width: width,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : SizedBox(
                width: width,
                height: width * 1.5,
                child: const Center(child: CircularProgressIndicator()),
              ),
        errorBuilder: (context, error, stack) => SizedBox(
          width: width,
          height: width * 1.5,
          child: const Icon(Icons.movie, size: 40),
        ),
      ),
    );
  }

  Widget _movieCard(BuildContext context, Map movie) {
    return Card(
      key: ValueKey(movie['id']),
      margin: const EdgeInsets.all(10),
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: Hero(
          tag: 'poster-${movie['id']}',
          child: _poster(movie['poster'], 50),
        ),
        title: Text(
          movie['title'],
          style: Theme.of(context).textTheme.titleLarge,
        ),
        subtitle: Text('${movie['year']} · Christopher Nolan'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailPage(movie: movie)),
        ),
        onLongPress: () => alertDialog(
          context,
          movie['title'],
          'Any: ${movie['year']}\nDirector: Christopher Nolan',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            ElevatedButton.icon(
              onPressed: _loading ? null : loadData,
              icon: const Icon(Icons.movie_filter),
              label: const Text('Load Nolan Movies'),
            ),
            const SizedBox(height: 10),
            if (_loading) const LinearProgressIndicator(),
            if (_items.isNotEmpty) _filterChips(),
            // Llista de pel·lícules carregades de l'API
            _items.isNotEmpty
                ? Expanded(
                    child: ListView.builder(
                      itemCount: _filtered.length,
                      itemBuilder: (context, index) =>
                          _movieCard(context, _filtered[index]),
                    ),
                  )
                : Container(),
          ],
        ),
      ),
    );
  }
}

// Pantalla de detall amb el pòster gran (animació Hero)
class DetailPage extends StatelessWidget {
  const DetailPage({super.key, required this.movie});

  final Map movie;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(movie['title']),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              Hero(
                tag: 'poster-${movie['id']}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16.0),
                  child: Image.network(
                    movie['poster'],
                    width: 250,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) =>
                        const Icon(Icons.movie, size: 120),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                movie['title'],
                style: Theme.of(context).textTheme.displaySmall,
                textAlign: TextAlign.center,
              ),
              Text(
                '${movie['year']} · Christopher Nolan',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void alertDialog(BuildContext context, String titleText, String contentText) {
  showDialog<String>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      icon: const Icon(Icons.movie),
      title: Text(titleText),
      content: Text(contentText),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context, 'Close'),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}
