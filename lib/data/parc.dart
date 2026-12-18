import 'package:flutter/foundation.dart';

/// Province of the 9 provincial antennas with its main city label.
const parcProvinces = <String, String>{
  'Estuaire': 'Libreville / Ntoum',
  'Woleu-Ntem': 'Oyem',
  'Ngounié': 'Mouila',
  'Haut-Ogooué': 'Franceville',
  'Moyen-Ogooué': 'Lambaréné',
  'Nyanga': 'Tchibanga',
  'Ogooué-Ivindo': 'Makokou',
  'Ogooué-Lolo': 'Koulamoutou',
  'Ogooué-Maritime': 'Port-Gentil',
};

const parcCategories = <String>['Tracteurs', 'Attelages & sols', 'Récolte', 'Transport'];

const parcStatuses = <String>['Disponible', 'En mission', 'Maintenance', 'Réformée'];

const parcOwners = <String>['État', 'Coopérative', 'CGMA', 'Privé'];

/// A machine of the CGMA fleet, shared by the public catalogue and the
/// administration backoffice.
class ParcMachine {
  ParcMachine({
    required this.code,
    required this.name,
    required this.category,
    required this.province,
    required this.owner,
    required this.status,
    required this.price,
    required this.description,
    required this.tag,
    required this.image,
    this.unit = '/ ha',
    this.hours = 0,
  });

  final String code;
  String name;
  String category;
  String province;
  String owner;
  String status;
  int price;
  String unit;
  String description;
  String tag;
  String image;
  int hours;

  bool get available => status == 'Disponible';

  String get priceLabel {
    final digits = price.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return '${buffer.toString()} FCFA';
  }
}

/// In-memory fleet catalogue. A production build would back this with the
/// CGMA API; for the demo it keeps the public catalogue and the admin
/// backoffice in sync within the session.
class ParcCatalog extends ChangeNotifier {
  ParcCatalog._() {
    _machines.addAll(_seed());
  }

  static final ParcCatalog instance = ParcCatalog._();

  final List<ParcMachine> _machines = [];

  List<ParcMachine> get machines => List.unmodifiable(_machines);

  int countByCategory(String category) => _machines.where((m) => m.category == category).length;

  int get availableCount => _machines.where((m) => m.available).length;

  ParcMachine? byCode(String code) {
    for (final machine in _machines) {
      if (machine.code == code) return machine;
    }
    return null;
  }

  void add(ParcMachine machine) {
    _machines.add(machine);
    notifyListeners();
  }

  void update(String originalCode, ParcMachine machine) {
    final index = _machines.indexWhere((m) => m.code == originalCode);
    if (index < 0) return;
    _machines[index] = machine;
    notifyListeners();
  }

  void remove(String code) {
    _machines.removeWhere((m) => m.code == code);
    notifyListeners();
  }

  void setStatus(String code, String status) {
    final machine = byCode(code);
    if (machine == null) return;
    machine.status = status;
    notifyListeners();
  }

  /// Next inventory code for a province, e.g. `CGMA-EST-042`.
  String nextCode(String province) {
    const prefixes = {
      'Estuaire': 'EST',
      'Woleu-Ntem': 'WOL',
      'Ngounié': 'NGO',
      'Haut-Ogooué': 'HOG',
      'Moyen-Ogooué': 'MOY',
      'Nyanga': 'NYA',
      'Ogooué-Ivindo': 'OGI',
      'Ogooué-Lolo': 'OGL',
      'Ogooué-Maritime': 'OGM',
    };
    final prefix = prefixes[province] ?? 'GEN';
    var max = 0;
    for (final machine in _machines) {
      final match = RegExp('^CGMA-$prefix-(\\d+)\$').firstMatch(machine.code);
      if (match != null) {
        final value = int.tryParse(match.group(1)!) ?? 0;
        if (value > max) max = value;
      }
    }
    return 'CGMA-$prefix-${(max + 1).toString().padLeft(3, '0')}';
  }

  static List<ParcMachine> _seed() => [
        ParcMachine(
          code: 'CGMA-EST-014',
          name: 'Massey Ferguson 4709 (90 CV)',
          category: 'Tracteurs',
          province: 'Estuaire',
          owner: 'État',
          status: 'Disponible',
          price: 35000,
          description: 'Antenne Estuaire · Compteur : 1 420 h. Compatible charrue 3 socs, gyrobroyeur 1,8 m et semoir.',
          tag: 'Sans agent : certificat CGMA requis',
          image: 'node_8506726949252215900__img1.jpg',
          hours: 1420,
        ),
        ParcMachine(
          code: 'CGMA-EST-041',
          name: 'Charrue à disques 3 socs',
          category: 'Attelages & sols',
          province: 'Estuaire',
          owner: 'État',
          status: 'Disponible',
          price: 12000,
          description: 'Antenne Estuaire · Attelage 3 points catégorie II. Recommandée pour tracteurs 75 à 110 CV.',
          tag: 'Compatible : MF 4709, JD 5075E',
          image: 'node_8506726949252215900__img2.jpg',
        ),
        ParcMachine(
          code: 'CGMA-NGO-008',
          name: 'Moissonneuse Yanmar YH850',
          category: 'Récolte',
          province: 'Ngounié',
          owner: 'État',
          status: 'Disponible',
          price: 42000,
          description: 'Antenne Ngounié (Mouila) · Compteur : 680 h. Récolte riziculture et céréales sur parcelles planes.',
          tag: 'Agent technique terrain inclus',
          image: 'node_8506726949252215900__img3.jpg',
          hours: 680,
        ),
        ParcMachine(
          code: 'CGMA-WOL-019',
          name: 'Gyrobroyeur lourd 1,80 m',
          category: 'Attelages & sols',
          province: 'Woleu-Ntem',
          owner: 'État',
          status: 'En mission',
          price: 24000,
          description: 'Antenne Woleu-Ntem (Oyem) · Retour prévu le 22 déc. 2026. Nettoyage jachères et sous-bois.',
          tag: 'Requiert tracteur ≥ 85 CV',
          image: 'node_8506726949252215900__img4.jpg',
        ),
        ParcMachine(
          code: 'CGMA-OGL-011',
          name: 'Remorque basculante 6 T',
          category: 'Transport',
          province: 'Ogooué-Lolo',
          owner: 'Coopérative',
          status: 'Disponible',
          price: 12000,
          unit: '/ h',
          description: 'Antenne Ogooué-Lolo (Koulamoutou) · Évacuation récoltes et intrants sur pistes rurales.',
          tag: 'Compatible : Tout tracteur ≥ 65 CV',
          image: 'node_8506726949252215900__img5.jpg',
        ),
        ParcMachine(
          code: 'CGMA-HOG-005',
          name: 'John Deere 5075E (75 CV)',
          category: 'Tracteurs',
          province: 'Haut-Ogooué',
          owner: 'État',
          status: 'Maintenance',
          price: 30000,
          description: 'Antenne Haut-Ogooué (Franceville) · Compteur : 2 110 h. Révision préventive jusqu\'au 20 déc.',
          tag: 'OT préventif GMAO en cours',
          image: 'node_8506726949252215900__img6.jpg',
          hours: 2110,
        ),
      ];
}
