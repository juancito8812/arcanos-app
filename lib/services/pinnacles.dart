import 'package:arcanos_mayores/services/personal_numbers.dart';

/// Un pináculo (ciclo de vida) calculado desde la fecha de nacimiento.
class Pinaculo {
  /// Posición 1..4
  final int ciclo;

  /// Número del pináculo, 1..9
  final int numero;

  /// Edad de inicio del ciclo (años cumplidos).
  final int edadInicio;

  /// Edad en la que termina el ciclo. `null` = dura el resto de la vida.
  final int? edadFin;

  /// Cómo salió el número, para mostrarlo: "5 + 1 = 6".
  final String desglose;

  const Pinaculo({
    required this.ciclo,
    required this.numero,
    required this.edadInicio,
    required this.edadFin,
    required this.desglose,
  });

  /// "0 a 32 años" · "51 años en adelante"
  String get rangoEdades =>
      edadFin == null ? '$edadInicio años en adelante' : '$edadInicio a $edadFin años';

  bool get esUltimo => edadFin == null;
}

/// Pináculos (ciclos de vida) y retos, método clásico sobre la fecha de
/// nacimiento, con la misma reducción del módulo Números Personales:
/// **todo llega a un dígito** (11→2, 22→4), nunca se conservan maestros.
///
/// Cálculo:
/// 1er pináculo = día + mes
/// 2do pináculo = día + año
/// 3er pináculo = 1ro + 2do
/// 4to pináculo = mes + año
///
/// Edades: el primer ciclo cierra a los `36 − Número de Vida` años y cada
/// ciclo siguiente dura 9 años; el cuarto va hasta el final de la vida.
///
/// Retos: |día − mes|, |día − año|, |1ro − 2do|, |mes − año|.
class Pinaculos {
  static int _digits(int n) {
    var s = 0;
    while (n > 0) {
      s += n % 10;
      n ~/= 10;
    }
    return s;
  }

  static int _root(int n) {
    while (n > 9) {
      n = _digits(n);
    }
    return n;
  }

  /// Día, mes y año ya reducidos a un dígito.
  static (int, int, int) _partes(DateTime f) =>
      (_root(_digits(f.day)), _root(_digits(f.month)), _root(_digits(f.year)));

  static String _suma(int a, int b) {
    final total = a + b;
    return total > 9 ? '$a + $b = $total → ${_root(total)}' : '$a + $b = $total';
  }

  /// Los cuatro pináculos, en orden, con sus rangos de edad.
  static List<Pinaculo> calcular(DateTime fechaNacimiento) {
    final (d, m, y) = _partes(fechaNacimiento);

    final p1 = _root(d + m);
    final p2 = _root(d + y);
    final p3 = _root(p1 + p2);
    final p4 = _root(m + y);

    // El primer ciclo se cierra a los 36 − Número de Vida.
    final cierrePrimero = 36 - PersonalNumbers.numeroDeVida(fechaNacimiento);

    final numeros = [p1, p2, p3, p4];
    final desgloses = [
      _suma(d, m),
      _suma(d, y),
      _suma(p1, p2),
      _suma(m, y),
    ];

    return List<Pinaculo>.generate(4, (i) {
      final inicio = i == 0 ? 0 : cierrePrimero + 1 + (i - 1) * 9;
      final fin = i == 3 ? null : cierrePrimero + i * 9;
      return Pinaculo(
        ciclo: i + 1,
        numero: numeros[i],
        edadInicio: inicio,
        edadFin: fin,
        desglose: desgloses[i],
      );
    });
  }

  /// Los cuatro retos (desafíos) del camino, en el mismo orden que los ciclos.
  static List<int> retos(DateTime fechaNacimiento) {
    final (d, m, y) = _partes(fechaNacimiento);
    final p1 = _root(d + m);
    final p2 = _root(d + y);
    return [
      _root((d - m).abs()),
      _root((d - y).abs()),
      _root((p1 - p2).abs()),
      _root((m - y).abs()),
    ];
  }

  /// Años cumplidos a la fecha [hoy].
  static int edadEn(DateTime fechaNacimiento, DateTime hoy) {
    var edad = hoy.year - fechaNacimiento.year;
    final aunNoCumple = hoy.month < fechaNacimiento.month ||
        (hoy.month == fechaNacimiento.month && hoy.day < fechaNacimiento.day);
    if (aunNoCumple) edad--;
    return edad < 0 ? 0 : edad;
  }

  /// Índice (0..3) del pináculo que la persona está viviendo hoy.
  static int indiceActual(DateTime fechaNacimiento, DateTime hoy) {
    final ciclos = calcular(fechaNacimiento);
    final edad = edadEn(fechaNacimiento, hoy);
    for (var i = 0; i < ciclos.length; i++) {
      final fin = ciclos[i].edadFin;
      if (fin == null || edad <= fin) return i;
    }
    return ciclos.length - 1;
  }

  static Pinaculo actual(DateTime fechaNacimiento, DateTime hoy) =>
      calcular(fechaNacimiento)[indiceActual(fechaNacimiento, hoy)];
}
