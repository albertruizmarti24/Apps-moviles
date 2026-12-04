import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:http/http.dart' as http;

import 'nolan_catalog.dart';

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
  bool _loading = true; // les dades es carreguen soles en arrencar
  String _decade = 'Totes';

  // Valoracions de l'usuari: id de la pel·lícula -> estrelles (0-5)
  final Map<int, int> _ratings = {};

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // Carrega les pel·lícules des de l'API
  Future<void> loadData() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }
      final data = json.decode(response.body);
      if (!mounted) return;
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

  // Torna a provar de carregar si ha fallat
  void _retry() {
    setState(() => _loading = true);
    loadData();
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

  // Obre el detall i, en tornar, guarda la valoració si l'usuari ha premut Submit
  Future<void> _openDetail(Map movie) async {
    final result = await Navigator.push<int>(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPage(
          movie: movie,
          initialRating: _ratings[movie['id']] ?? 0,
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() => _ratings[movie['id']] = result);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Valoració de "${movie['title']}" guardada')),
    );
  }

  // Botó "+": obre el formulari i afegeix la pel·lícula nova a la llista
  Future<void> _addMovie() async {
    final movie = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const AddMoviePage()),
    );
    if (movie == null || !mounted) return;

    // No deixem afegir una pel·lícula que ja és a la llista
    final exists = _items.any(
      (m) => normalizeTitle(m['title']) == normalizeTitle(movie['title']),
    );
    if (exists) {
      alertDialog(context, 'Ja existeix',
          '"${movie['title']}" ja és a la llista.');
      return;
    }

    // L'id nou és el més gran que hi ha + 1
    final maxId = _items.fold<int>(
        0, (max, m) => (m['id'] as int) > max ? m['id'] as int : max);
    setState(() {
      _items = [
        ..._items,
        {...movie, 'id': maxId + 1},
      ];
      _decade = 'Totes';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('"${movie['title']}" afegida')),
    );
  }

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

  Widget _movieCard(Map movie) {
    final rating = _ratings[movie['id']] ?? 0;
    return Card(
      key: ValueKey(movie['id']),
      margin: const EdgeInsets.all(10),
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        isThreeLine: true,
        leading: Hero(
          tag: 'poster-${movie['id']}',
          child: posterImage(movie['poster'], 50),
        ),
        title: Text(
          movie['title'],
          style: Theme.of(context).textTheme.titleLarge,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${movie['year']} · Christopher Nolan'),
            const SizedBox(height: 6),
            // Valoració de l'usuari (només lectura a la llista)
            StarRating(rating: rating, size: 20),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _openDetail(movie),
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
      // Botó "+" per afegir una pel·lícula nova
      floatingActionButton: _loading
          ? null
          : FloatingActionButton(
              onPressed: _addMovie,
              tooltip: 'Afegir pel·lícula',
              child: const Icon(Icons.add),
            ),
      body: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            if (_loading)
              const Expanded(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_items.isEmpty)
              Expanded(
                child: Center(
                  child: FilledButton.icon(
                    onPressed: _retry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Tornar a provar'),
                  ),
                ),
              )
            else ...[
              _filterChips(),
              const SizedBox(height: 10),
              // Llista de pel·lícules carregades de l'API
              Expanded(
                child: ListView.builder(
                  // espai al final perquè el botó "+" no tapi l'última targeta
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: _filtered.length,
                  itemBuilder: (context, index) => _movieCard(_filtered[index]),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Pòster amb indicador de càrrega i icona si no hi ha imatge o falla
Widget posterImage(String? url, double width, {double radius = 8.0}) {
  final placeholder = SizedBox(
    width: width,
    height: width * 1.5,
    child: Icon(Icons.movie, size: width * 0.6),
  );
  if (url == null || url.isEmpty) return placeholder;
  return ClipRRect(
    borderRadius: BorderRadius.circular(radius),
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
      errorBuilder: (context, error, stack) => placeholder,
    ),
  );
}

// Cinc estrelles estil Letterboxd: buides per defecte, plenes segons la valoració.
// Si onChanged és null només es mostren; si no, es poden tocar.
// Tocar l'última estrella marcada torna la valoració a 0.
class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.rating,
    this.size = 24,
    this.onChanged,
  });

  final int rating;
  final double size;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final star = i + 1;
        final filled = star <= rating;
        return GestureDetector(
          onTap: onChanged == null
              ? null
              : () => onChanged!(star == rating ? 0 : star),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              filled ? Icons.star_rounded : Icons.star_border_rounded,
              size: size,
              color: filled
                  ? Colors.amber
                  : Theme.of(context).colorScheme.outline,
            ),
          ),
        );
      }),
    );
  }
}

// Formulari per afegir una pel·lícula (fet amb Flutter Form Builder).
// Si el títol és d'una pel·lícula de Nolan, es precarrega el pòster i la info.
class AddMoviePage extends StatefulWidget {
  const AddMoviePage({super.key});

  @override
  State<AddMoviePage> createState() => _AddMoviePageState();
}

class _AddMoviePageState extends State<AddMoviePage> {
  final _formKey = GlobalKey<FormBuilderState>();

  Map<String, dynamic>? _match; // pel·lícula de Nolan trobada pel títol
  String _posterUrl = ''; // URL que es veu a la previsualització
  String _typed = ''; // el que l'usuari ha escrit al títol

  // Cada cop que canvia el títol, mirem si és una pel·lícula de Nolan
  void _onTitleChanged(String? value) {
    final match = findNolanMovie(value ?? '');
    setState(() {
      _typed = value ?? '';
      _match = match;
    });
    if (match == null) return;

    final form = _formKey.currentState;
    if (form == null) return;
    // El pòster sempre es precarrega; la resta només si el camp està buit
    final patch = <String, dynamic>{'poster': match['poster']};
    void fillIfEmpty(String field, dynamic value) {
      final current = form.fields[field]?.value;
      if (value != null && (current == null || current.toString().isEmpty)) {
        patch[field] = value.toString();
      }
    }

    fillIfEmpty('year', match['year']);
    fillIfEmpty('genre', match['genre']);
    fillIfEmpty('duration', match['duration']);
    fillIfEmpty('synopsis', match['synopsis']);
    form.patchValue(patch);
    setState(() => _posterUrl = match['poster']);
  }

  // Suggeriments de pel·lícules de Nolan mentre s'escriu el títol
  List<Map<String, dynamic>> get _suggestions {
    final typed = normalizeTitle(_typed);
    if (typed.length < 2 || _match != null) return [];
    return nolanCatalog
        .where((m) => normalizeTitle(m['title']).contains(typed))
        .toList();
  }

  void _pickSuggestion(Map<String, dynamic> movie) {
    _formKey.currentState?.patchValue({'title': movie['title']});
    _onTitleChanged(movie['title']);
  }

  void _save() {
    final form = _formKey.currentState;
    if (form == null || !form.saveAndValidate()) return;
    final v = form.value;
    final poster = (v['poster'] ?? '').toString().trim();
    Navigator.pop(context, <String, dynamic>{
      'title': v['title'].toString().trim(),
      'year': int.parse(v['year'].toString().trim()),
      'genre': _emptyToNull(v['genre']),
      'duration': int.tryParse((v['duration'] ?? '').toString().trim()),
      'synopsis': _emptyToNull(v['synopsis']),
      'poster': poster,
    });
  }

  String? _emptyToNull(dynamic value) {
    final text = (value ?? '').toString().trim();
    return text.isEmpty ? null : text;
  }

  // Validacions
  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Camp obligatori' : null;

  String? _validYear(String? value) {
    if (_required(value) != null) return 'Camp obligatori';
    final year = int.tryParse(value!.trim());
    if (year == null || year < 1990 || year > 2035) {
      return 'Any entre 1990 i 2035';
    }
    return null;
  }

  String? _validDuration(String? value) {
    if (value == null || value.trim().isEmpty) return null; // opcional
    final minutes = int.tryParse(value.trim());
    if (minutes == null || minutes <= 0) return 'Minuts (número positiu)';
    return null;
  }

  InputDecoration _fieldDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.0)),
    );
  }

  // Previsualització del pòster i avís si és de Nolan
  Widget _preview() {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: KeyedSubtree(
            key: ValueKey(_posterUrl),
            child: posterImage(_posterUrl, 90, radius: 12),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _match != null
              ? Row(
                  children: [
                    Icon(Icons.check_circle, color: scheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Pel·lícula de Nolan trobada: pòster i informació '
                        'precarregats.',
                        style: TextStyle(color: scheme.primary),
                      ),
                    ),
                  ],
                )
              : const Text(
                  'Escriu el títol: si és una pel·lícula de Christopher '
                  'Nolan, el pòster es carregarà sol.',
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Nova pel·lícula'),
      ),
      body: FormBuilder(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(25),
          children: [
            _preview(),
            const SizedBox(height: 20),
            FormBuilderTextField(
              name: 'title',
              textCapitalization: TextCapitalization.words,
              decoration: _fieldDecoration('Títol', Icons.movie),
              validator: _required,
              onChanged: _onTitleChanged,
            ),
            // Suggeriments mentre s'escriu
            if (_suggestions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 8,
                  children: _suggestions
                      .map(
                        (m) => ActionChip(
                          avatar: const Icon(Icons.lightbulb_outline, size: 18),
                          label: Text(m['title']),
                          onPressed: () => _pickSuggestion(m),
                        ),
                      )
                      .toList(),
                ),
              ),
            const SizedBox(height: 8),
            FormBuilderTextField(
              name: 'year',
              keyboardType: TextInputType.number,
              decoration: _fieldDecoration('Any', Icons.calendar_today),
              validator: _validYear,
            ),
            const SizedBox(height: 8),
            FormBuilderTextField(
              name: 'genre',
              decoration: _fieldDecoration('Gènere', Icons.category),
            ),
            const SizedBox(height: 8),
            FormBuilderTextField(
              name: 'duration',
              keyboardType: TextInputType.number,
              decoration: _fieldDecoration('Durada (minuts)', Icons.timer),
              validator: _validDuration,
            ),
            const SizedBox(height: 8),
            FormBuilderTextField(
              name: 'synopsis',
              maxLines: 4,
              decoration: _fieldDecoration('Sinopsi', Icons.notes),
            ),
            const SizedBox(height: 8),
            FormBuilderTextField(
              name: 'poster',
              keyboardType: TextInputType.url,
              decoration: _fieldDecoration('URL del pòster', Icons.image),
              onChanged: (value) =>
                  setState(() => _posterUrl = (value ?? '').trim()),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('Afegir'),
            ),
          ],
        ),
      ),
    );
  }
}

// Pantalla de detall: pòster gran, informació i valoració amb botó Submit
class DetailPage extends StatefulWidget {
  const DetailPage({
    super.key,
    required this.movie,
    required this.initialRating,
  });

  final Map movie;
  final int initialRating;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late int _rating = widget.initialRating;

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;
    final scheme = Theme.of(context).colorScheme;

    // Any · gènere · durada (els camps que no hi siguin s'ometen)
    final info = <String>[
      '${movie['year']}',
      if (movie['genre'] != null) '${movie['genre']}',
      if (movie['duration'] != null) '${movie['duration']} min',
    ].join(' · ');

    return Scaffold(
      appBar: AppBar(
        backgroundColor: scheme.inversePrimary,
        title: Text(movie['title']),
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [scheme.primaryContainer, scheme.surface],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(25),
                  child: Column(
                    children: [
                      Hero(
                        tag: 'poster-${movie['id']}',
                        child: posterImage(movie['poster'], 220, radius: 16),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        movie['title'],
                        style: Theme.of(context).textTheme.displaySmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Christopher Nolan',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        info,
                        style: Theme.of(context).textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                      if (movie['synopsis'] != null) ...[
                        const SizedBox(height: 20),
                        Text(
                          '${movie['synopsis']}',
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              // Panell de valoració
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                color: Colors.black38,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StarRating(
                      rating: _rating,
                      size: 44,
                      onChanged: (value) => setState(() => _rating = value),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _rating == 0
                          ? 'Toca una estrella per valorar'
                          : '$_rating / 5',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => Navigator.pop(context, _rating),
                      icon: const Icon(Icons.check),
                      label: const Text('Submit'),
                    ),
                  ],
                ),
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
