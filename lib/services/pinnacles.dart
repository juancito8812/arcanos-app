import '../data/pinnacles_data.dart';

/// Pináculos: cuadro de 15 posiciones (A–O) calculado con la fecha de
/// nacimiento, según el método de Numerana 777 (Ana Dorotea) y el nombre que
/// cada posición tiene en el `Formato Pinaculo.xlsx`.
///
/// Reglas del método:
/// 1. Día, mes y año se reducen **por separado** (sumando sus dígitos).
/// 2. En la mitad de arriba (+) los maestros **11, 22 y 33 se conservan**.
/// 3. En la mitad de abajo (−) se resta la **base** del maestro (11→2,
///    22→4, 33→6) y todo se reduce a un dígito; el **0** significa «todos
///    los retos a la vez».
///
/// Estructura (verificada con los ejemplos del vídeo):
/// ```
///            H          J
///            G
///            I
///          E   F
///      A   B   C   D
///        K   L
///          O
///          M
///          N
/// ```
class PosicionPinaculo {
  /// Letra de la posición: A..O.
  final String letra;

  /// Qué es esa posición, en palabras: «Mes», «Día + año», «Intuición»…
  final String titulo;

  /// Número que va en el círculo (1–9, 11, 22, 33; 0 solo en retos).
  final int numero;

  /// Cómo salió, para mostrarlo: «7 + 9 = 16 → 7».
  final String desglose;

  const PosicionPinaculo({
    required this.letra,
    required this.titulo,
    required this.numero,
    required this.desglose,
  });

  bool get esMaestro => numero == 11 || numero == 22 || numero == 33;

  bool get esCero => numero == 0;

  /// «11 (maestro) · 2» o «7».
  String get etiquetaNumero => esMaestro ? '$numero (maestro)' : '$numero';

  /// Nombre y explicación que le da el formato del Excel (A = Karma,
  /// D = Misión, J = Pareja…). `null` en las posiciones que el formato no
  /// nombra y son solo una suma.
  SignificadoPosicion? get significado => significadoPosicion[letra];

  /// «Karma» si el formato lo nombra; si no, el título de la cuenta.
  String get nombreFormato => significado?.nombre ?? titulo;
}

/// El cuadro completo de un nacimiento.
class CuadroPinaculo {
  /// Fecha usada para el cálculo.
  final DateTime fecha;

  /// A, B, C, D — la línea base.
  final List<PosicionPinaculo> base;

  /// E, F, G, H, I, J — mitad positiva (el «ángel»).
  final List<PosicionPinaculo> positivo;

  /// K, L, M, N, O — mitad negativa (la «voz del miedo»).
  final List<PosicionPinaculo> negativo;

  const CuadroPinaculo({
    required this.fecha,
    required this.base,
    required this.positivo,
    required this.negativo,
  });

  List<PosicionPinaculo> get todas => [...base, ...positivo, ...negativo];

  PosicionPinaculo porLetra(String letra) =>
      todas.firstWhere((p) => p.letra == letra);

  /// Intuición (posición I).
  int get intuicion => porLetra('I').numero;

  /// Misión (posición D, la suma de la fecha, hoja `PINACULO`).
  int get mision => porLetra('D').numero;

  /// Pareja o complemento (posición J = D + H).
  int get pareja => porLetra('J').numero;

  /// Intuición negativa, el «diablito» (posición O = K + L + M).
  int get intuicionNegativa => porLetra('O').numero;

  /// Los cuatro retos de la mitad negativa, en orden K..N.
  List<int> get retos => [paraLetra('K'), paraLetra('L'), paraLetra('M'), paraLetra('N')];

  int paraLetra(String letra) => porLetra(letra).numero;
}

class Pinaculos {
  Pinaculos._();

  static int sumarDigitos(int n) {
    var s = 0;
    n = n.abs();
    while (n > 0) {
      s += n % 10;
      n ~/= 10;
    }
    return s;
  }

  /// Reduce sumando dígitos, **conservando** los maestros 11, 22 y 33.
  static int reducir(int n) {
    while (n > 9 && n != 11 && n != 22 && n != 33) {
      n = sumarDigitos(n);
    }
    return n;
  }

  /// Base de un maestro: 11→2, 22→4, 33→6.
  static int base(int n) => switch (n) {
        11 => 2,
        22 => 4,
        33 => 6,
        _ => n,
      };

  static String _suma(String expresion, int total, int resultado) =>
      total == resultado ? '$expresion = $total' : '$expresion = $total → $resultado';

  /// Cuadro completo de 15 posiciones.
  static CuadroPinaculo calcular(DateTime fechaNacimiento) {
    final dia = fechaNacimiento.day;
    final mes = fechaNacimiento.month;
    final anio = fechaNacimiento.year;

    // Línea base.
    final a = reducir(mes);
    final b = reducir(dia);
    final c = reducir(anio);

    final digitosFecha = '${dia.toString().padLeft(2, '0')}'
            '${mes.toString().padLeft(2, '0')}'
            '$anio'
        .split('')
        .map(int.parse)
        .toList(growable: false);
    final d = reducir(digitosFecha.fold<int>(0, (x, y) => x + y));

    // Mitad positiva: se suman los valores completos (con maestros).
    final e = reducir(a + b);
    final f = reducir(b + c);
    final h = reducir(a + c);
    final g = reducir(e + f);
    final i = reducir(e + f + g);
    final j = reducir(d + h);

    // Mitad negativa: diferencias sobre la base, siempre a un dígito.
    final k = reducir((base(a) - base(b)).abs());
    final l = reducir((base(b) - base(c)).abs());
    final m = reducir((k - l).abs());
    final n = reducir((base(a) - base(c)).abs());
    final o = reducir(k + l + m);

    return CuadroPinaculo(
      fecha: fechaNacimiento,
      base: [
        PosicionPinaculo(
          letra: 'A',
          titulo: 'Karma',
          numero: a,
          desglose: mes == a ? 'mes $mes' : 'mes $mes → $a',
        ),
        PosicionPinaculo(
          letra: 'B',
          titulo: 'Alma',
          numero: b,
          desglose: dia == b ? 'día $dia' : _suma('día $dia', sumarDigitos(dia), b),
        ),
        PosicionPinaculo(
          letra: 'C',
          titulo: 'Vidas pasadas',
          numero: c,
          desglose: anio == c
              ? 'año $anio'
              : _suma('año $anio', sumarDigitos(anio), c),
        ),
        PosicionPinaculo(
          letra: 'D',
          titulo: 'Misión',
          numero: d,
          desglose: _suma(digitosFecha.join(' + '), digitosFecha.fold<int>(0, (x, y) => x + y), d),
        ),
      ],
      positivo: [
        PosicionPinaculo(
          letra: 'E',
          titulo: 'Día + mes',
          numero: e,
          desglose: _suma('$a + $b', a + b, e),
        ),
        PosicionPinaculo(
          letra: 'F',
          titulo: 'Día + año',
          numero: f,
          desglose: _suma('$b + $c', b + c, f),
        ),
        PosicionPinaculo(
          letra: 'G',
          titulo: 'E + F',
          numero: g,
          desglose: _suma('$e + $f', e + f, g),
        ),
        PosicionPinaculo(
          letra: 'H',
          titulo: 'Mes + año',
          numero: h,
          desglose: _suma('$a + $c', a + c, h),
        ),
        PosicionPinaculo(
          letra: 'I',
          titulo: 'Intuición positiva',
          numero: i,
          desglose: _suma('$e + $f + $g', e + f + g, i),
        ),
        PosicionPinaculo(
          letra: 'J',
          titulo: 'Pareja o complemento',
          numero: j,
          desglose: _suma('$d + $h', d + h, j),
        ),
      ],
      negativo: [
        PosicionPinaculo(
          letra: 'K',
          titulo: 'Reto A − B',
          numero: k,
          desglose: '|${base(a)} − ${base(b)}| = $k',
        ),
        PosicionPinaculo(
          letra: 'L',
          titulo: 'Reto B − C',
          numero: l,
          desglose: '|${base(b)} − ${base(c)}| = $l',
        ),
        PosicionPinaculo(
          letra: 'M',
          titulo: 'Reto K − L',
          numero: m,
          desglose: '|$k − $l| = $m',
        ),
        PosicionPinaculo(
          letra: 'N',
          titulo: 'Reto A − C',
          numero: n,
          desglose: '|${base(a)} − ${base(c)}| = $n',
        ),
        PosicionPinaculo(
          letra: 'O',
          titulo: 'Intuición negativa',
          numero: o,
          desglose: _suma('$k + $l + $m', k + l + m, o),
        ),
      ],
    );
  }
}
