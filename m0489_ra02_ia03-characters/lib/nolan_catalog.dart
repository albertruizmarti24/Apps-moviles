// Catàleg amb totes les pel·lícules dirigides per Christopher Nolan.
// Quan l'usuari afegeix una pel·lícula amb el botó "+", si el títol coincideix
// amb una d'aquestes, el formulari es precarrega amb el pòster i la info.

const String _myImg =
    'https://raw.githubusercontent.com/albertruizmarti24/Apps-moviles/main/m0489_ra02_ia03-characters/img';
// Pòsters de les pel·lícules que no tinc al meu repo (repositori amb llicència MIT)
const String _extImg =
    'https://raw.githubusercontent.com/deepakness/christopher-nolan-movies/master/src/images';

const List<Map<String, dynamic>> nolanCatalog = [
  {
    'title': 'Following',
    'aliases': ['Following (El seguidor)'],
    'year': 1998,
    'genre': 'Thriller / Neo-noir',
    'duration': 69,
    'synopsis':
        'Un escriptor sense feina comença a seguir desconeguts pel carrer per inspirar-se, fins que un d\'ells el descobreix i l\'arrossega al món dels robatoris.',
    'poster': '$_extImg/movie-following.jpg',
  },
  {
    'title': 'Memento',
    'aliases': [],
    'year': 2000,
    'genre': 'Thriller',
    'duration': 113,
    'synopsis':
        'Un home amb pèrdua de memòria a curt termini busca l\'assassí de la seva dona fent servir notes, fotografies i tatuatges, mentre la història s\'explica en ordre invers.',
    'poster': '$_myImg/memento.jpg',
  },
  {
    'title': 'Insomnia',
    'aliases': [],
    'year': 2002,
    'genre': 'Thriller',
    'duration': 118,
    'synopsis':
        'Dos detectius de Los Angeles viatgen a un poble d\'Alaska on el sol no es pon mai per investigar un assassinat, i un d\'ells comença a perdre el son i el control.',
    'poster': '$_extImg/movie-insomnia.jpg',
  },
  {
    'title': 'Batman Begins',
    'aliases': ['Batman Inicia'],
    'year': 2005,
    'genre': 'Acció',
    'duration': 140,
    'synopsis':
        'Bruce Wayne torna a Gotham després d\'anys d\'entrenament i es converteix en Batman per enfrontar-se a la corrupció i a l\'Espantaocells.',
    'poster': '$_extImg/movie-batman-begins.jpg',
  },
  {
    'title': 'The Prestige',
    'aliases': ['Prestige', 'El truco final', 'El truc final'],
    'year': 2006,
    'genre': 'Misteri / Drama',
    'duration': 130,
    'synopsis':
        'Dos mags rivals de la Londres victoriana s\'obsessionen a superar-se l\'un a l\'altre amb el truc definitiu, sense importar el preu.',
    'poster': '$_extImg/movie-prestige.jpg',
  },
  {
    'title': 'The Dark Knight',
    'aliases': ['El caballero oscuro', 'El cavaller fosc'],
    'year': 2008,
    'genre': 'Acció / Thriller',
    'duration': 152,
    'synopsis':
        'Batman, el tinent Gordon i el fiscal Harvey Dent s\'alien per desmantellar el crim organitzat de Gotham, però l\'aparició del Joker ho sumeix tot en el caos.',
    'poster': '$_myImg/dark_knight.jpg',
  },
  {
    'title': 'Inception',
    'aliases': ['Origen'],
    'year': 2010,
    'genre': 'Ciència-ficció',
    'duration': 148,
    'synopsis':
        'Un lladre especialitzat a robar secrets a través dels somnis rep una última missió: implantar una idea en la ment d\'un home.',
    'poster': '$_myImg/inception.jpg',
  },
  {
    'title': 'The Dark Knight Rises',
    'aliases': [
      'El caballero oscuro: La leyenda renace',
      'El cavaller fosc: La llegenda reneix',
    ],
    'year': 2012,
    'genre': 'Acció',
    'duration': 164,
    'synopsis':
        'Vuit anys després, Batman ha de tornar per salvar Gotham del terrorista Bane, que vol destruir la ciutat.',
    'poster': '$_extImg/movie-the-dark-knight-rises.jpg',
  },
  {
    'title': 'Interstellar',
    'aliases': [],
    'year': 2014,
    'genre': 'Ciència-ficció',
    'duration': 169,
    'synopsis':
        'Amb la Terra morint-se, un grup d\'astronautes travessa un forat de cuc per buscar un nou planeta on pugui viure la humanitat.',
    'poster': '$_extImg/movie-interstellar.jpg',
  },
  {
    'title': 'Dunkirk',
    'aliases': ['Dunkerque'],
    'year': 2017,
    'genre': 'Bèl·lic',
    'duration': 106,
    'synopsis':
        'L\'evacuació de les tropes aliades atrapades a la platja de Dunkerque el 1940, explicada des de terra, mar i aire.',
    'poster': '$_extImg/movie-dunkirk.jpg',
  },
  {
    'title': 'Tenet',
    'aliases': [],
    'year': 2020,
    'genre': 'Acció / Ciència-ficció',
    'duration': 150,
    'synopsis':
        'Un agent secret fa servir la inversió del temps per evitar una amenaça que podria acabar amb el món.',
    'poster': '$_extImg/movie-tenet.jpg',
  },
  {
    'title': 'Oppenheimer',
    'aliases': [],
    'year': 2023,
    'genre': 'Drama',
    'duration': 180,
    'synopsis':
        'La història de J. Robert Oppenheimer, el físic que va dirigir el Projecte Manhattan i el desenvolupament de la primera bomba atòmica, i de les conseqüències que això va tenir per a ell.',
    'poster': '$_myImg/oppenheimer.jpeg',
  },
  {
    'title': 'The Odyssey',
    'aliases': ['La Odisea', 'L\'Odissea'],
    'year': 2026,
    'genre': 'Aventura',
    'duration': null,
    'synopsis':
        'Adaptació de l\'epopeia d\'Homer: el llarg i perillós viatge d\'Ulisses per tornar a Ítaca després de la guerra de Troia.',
    'poster': '$_myImg/the_odyssey.jpg',
  },
];

// Passa un títol a minúscules i sense espais de més ni "the " al davant,
// perquè "the dark knight", "Dark Knight" i "THE DARK KNIGHT " coincideixin.
String normalizeTitle(String text) {
  var t = text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  if (t.startsWith('the ')) t = t.substring(4);
  return t;
}

// Busca una pel·lícula de Nolan pel títol (o pel títol en castellà/català).
// Torna null si no és de Nolan.
Map<String, dynamic>? findNolanMovie(String title) {
  final wanted = normalizeTitle(title);
  if (wanted.isEmpty) return null;
  for (final movie in nolanCatalog) {
    final names = <String>[
      movie['title'] as String,
      ...(movie['aliases'] as List).cast<String>(),
    ];
    if (names.any((n) => normalizeTitle(n) == wanted)) return movie;
  }
  return null;
}
