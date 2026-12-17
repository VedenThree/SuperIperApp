import 'package:flutter/material.dart';

/// Un negozio con carta fedeltà: nome, colore principale e logo.
///
/// Il colore è lo sfondo della carta, su cui si vede solo il logo (trasparente):
/// per i loghi con uno sfondo proprio (IKEA, Lidl…) è quello stesso colore,
/// così il logo si fonde con la carta; per gli altri è un colore su cui il
/// logo si legge bene (bianco per i loghi scuri, scuro per quelli chiari).
class Store {
  const Store({
    required this.id,
    required this.name,
    required this.color,
    required this.category,
    this.logo,
  });

  /// Identificativo stabile, da salvare nel database insieme alla carta.
  final String id;
  final String name;
  final Color color;

  /// Categoria proposta di default (una di `cardCategories`).
  final String category;

  /// Percorso dell'asset del logo; null se il logo non è ancora disponibile
  /// (in quel caso si mostra l'iniziale del nome).
  final String? logo;

  String get initial => name[0].toUpperCase();
}

const _logos = 'assets/logos';

/// Elenco dei negozi disponibili, in ordine alfabetico.
const stores = <Store>[
  Store(id: 'acqua_sapone', name: 'Acqua & Sapone', color: Color(0xFF0F5CA8), category: 'Casa', logo: '$_logos/acqua_sapone.png'),
  Store(id: 'aldi', name: 'Aldi', color: Color(0xFFFFCD00), category: 'Spesa', logo: '$_logos/aldi.png'),
  Store(id: 'arcaplanet', name: 'Arcaplanet', color: Color(0xFFFFD600), category: 'Altro', logo: '$_logos/arcaplanet.png'),
  Store(id: 'basko', name: 'Basko', color: Color(0xFFD51317), category: 'Spesa', logo: '$_logos/basko.png'),
  Store(id: 'bennet', name: 'Bennet', color: Color(0xFFEC2026), category: 'Spesa', logo: '$_logos/bennet.png'),
  Store(id: 'carrefour', name: 'Carrefour', color: Color(0xFF254F9B), category: 'Spesa', logo: '$_logos/carrefour.png'),
  Store(id: 'conad', name: 'Conad', color: Color(0xFFE20714), category: 'Spesa', logo: '$_logos/conad.png'),
  Store(id: 'coop', name: 'Coop', color: Color(0xFFE4002B), category: 'Spesa', logo: '$_logos/coop.png'),
  Store(id: 'crai', name: 'Crai', color: Color(0xFF006F44), category: 'Spesa', logo: '$_logos/crai.png'),
  Store(id: 'decathlon', name: 'Decathlon', color: Color(0xFF3642B8), category: 'Abbigliamento', logo: '$_logos/decathlon.png'),
  Store(id: 'despar', name: 'Despar', color: Color(0xFF007634), category: 'Spesa', logo: '$_logos/despar.png'),
  Store(id: 'douglas', name: 'Douglas', color: Color(0xFF1A1A1A), category: 'Altro', logo: '$_logos/douglas.png'),
  Store(id: 'dpiu', name: 'D-Più', color: Color(0xFF005CA9), category: 'Spesa', logo: '$_logos/dpiu.png'),
  Store(id: 'eni', name: 'Eni', color: Color(0xFF1C1C1C), category: 'Carburante', logo: '$_logos/eni.png'),
  Store(id: 'esselunga', name: 'Esselunga', color: Color(0xFF0D1F61), category: 'Spesa', logo: '$_logos/esselunga.png'),
  Store(id: 'esso', name: 'Esso', color: Color(0xFF0E52A5), category: 'Carburante', logo: '$_logos/esso.png'),
  Store(id: 'euronics', name: 'Euronics', color: Color(0xFF17408B), category: 'Casa', logo: '$_logos/euronics.png'),
  Store(id: 'eurospin', name: 'Eurospin', color: Color(0xFF0068B0), category: 'Spesa', logo: '$_logos/eurospin.png'),
  Store(id: 'famila', name: 'Famila', color: Color(0xFFE55204), category: 'Spesa', logo: '$_logos/famila.png'),
  Store(id: 'feltrinelli', name: 'laFeltrinelli', color: Color(0xFFDC2819), category: 'Altro', logo: '$_logos/feltrinelli.png'),
  Store(id: 'ikea', name: 'IKEA', color: Color(0xFF0058AB), category: 'Casa', logo: '$_logos/ikea.png'),
  Store(id: 'ip', name: 'IP', color: Color(0xFF0A6DB7), category: 'Carburante', logo: '$_logos/ip.png'),
  Store(id: 'iper', name: 'Iper', color: Color(0xFFEE1D23), category: 'Spesa', logo: '$_logos/iper.png'),
  Store(id: 'isola_dei_tesori', name: "L'Isola dei Tesori", color: Color(0xFF356D39), category: 'Altro', logo: '$_logos/isola_dei_tesori.png'),
  Store(id: 'kiko', name: 'Kiko Milano', color: Color(0xFFC1A7E2), category: 'Altro', logo: '$_logos/kiko.png'),
  Store(id: 'leroy_merlin', name: 'Leroy Merlin', color: Color(0xFF1F3A12), category: 'Casa', logo: '$_logos/leroy_merlin.png'),
  Store(id: 'lidl', name: 'Lidl', color: Color(0xFF0050AA), category: 'Spesa', logo: '$_logos/lidl.png'),
  Store(id: 'md', name: 'MD', color: Color(0xFF005DA6), category: 'Spesa', logo: '$_logos/md.png'),
  Store(id: 'mediaworld', name: 'MediaWorld', color: Color(0xFFDF0000), category: 'Casa', logo: '$_logos/mediaworld.png'),
  Store(id: 'mercato', name: 'Mercatò', color: Color(0xFF213382), category: 'Spesa', logo: '$_logos/mercato.png'),
  Store(id: 'mondadori', name: 'Mondadori Store', color: Color(0xFF191917), category: 'Altro', logo: '$_logos/mondadori.png'),
  Store(id: 'oasi', name: 'Oasi', color: Color(0xFFC8102E), category: 'Spesa', logo: '$_logos/oasi.png'),
  Store(id: 'ovs', name: 'OVS', color: Color(0xFF1A1A1A), category: 'Abbigliamento', logo: '$_logos/ovs.png'),
  Store(id: 'pam', name: 'Pam', color: Color(0xFF0B3954), category: 'Spesa', logo: '$_logos/pam.png'),
  Store(id: 'penny', name: 'Penny', color: Color(0xFFCD1414), category: 'Spesa', logo: '$_logos/penny.png'),
  Store(id: 'q8', name: 'Q8', color: Color(0xFF23408A), category: 'Carburante', logo: '$_logos/q8.png'),
  Store(id: 'sephora', name: 'Sephora', color: Color(0xFF000000), category: 'Altro', logo: '$_logos/sephora.png'),
  Store(id: 'shell', name: 'Shell', color: Color(0xFFDA291C), category: 'Carburante', logo: '$_logos/shell.png'),
  Store(id: 'tamoil', name: 'Tamoil', color: Color(0xFF0B3A6E), category: 'Carburante', logo: '$_logos/tamoil.png'),
  Store(id: 'tigota', name: 'Tigotà', color: Color(0xFFD10B48), category: 'Casa', logo: '$_logos/tigota.png'),
  Store(id: 'tigros', name: 'Tigros', color: Color(0xFFFFCC00), category: 'Spesa', logo: '$_logos/tigros.png'),
  Store(id: 'todis', name: 'Todis', color: Color(0xFF0F6B4A), category: 'Spesa', logo: '$_logos/todis.png'),
  Store(id: 'unieuro', name: 'Unieuro', color: Color(0xFF002A63), category: 'Casa', logo: '$_logos/unieuro.png'),
  Store(id: 'upim', name: 'Upim', color: Color(0xFFFFD100), category: 'Abbigliamento', logo: '$_logos/upim.png'),
];

/// Cerca un negozio per id; null se non esiste.
Store? storeById(String? id) {
  for (final s in stores) {
    if (s.id == id) return s;
  }
  return null;
}

/// Riconosce il negozio dal nome scritto a mano (es. "COOP" o "Coop Lombardia"
/// → Coop). Usato per collegare le carte salvate prima dell'elenco dei negozi.
Store? matchStoreByName(String name) {
  final words = normalizeStoreText(name);
  if (words.isEmpty) return null;
  final compact = words.replaceAll(' ', '');
  for (final s in stores) {
    final sWords = normalizeStoreText(s.name);
    final sCompact = sWords.replaceAll(' ', '');
    if (compact == sCompact || compact == s.id.replaceAll('_', '') || words.startsWith('$sWords ')) {
      return s;
    }
  }
  return null;
}

/// Minuscolo, senza accenti e senza simboli: per confrontare i nomi.
String normalizeStoreText(String text) {
  const accents = {'à': 'a', 'á': 'a', 'è': 'e', 'é': 'e', 'ì': 'i', 'í': 'i', 'ò': 'o', 'ó': 'o', 'ù': 'u', 'ú': 'u'};
  final lower = text.toLowerCase().replaceAll('&', ' e ').split('').map((c) => accents[c] ?? c).join();
  return lower.replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();
}
