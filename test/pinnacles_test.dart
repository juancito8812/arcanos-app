import 'package:flutter_test/flutter_test.dart';

import 'package:arcanos_mayores/services/pinnacles.dart';

void main() {
  group('Cuadro de pináculos', () {
    test('ejemplo del vídeo: 18/07/1984 con doble maestro', () {
      final c = Pinaculos.calcular(DateTime(1984, 7, 18));

      expect(c.porLetra('A').numero, 7, reason: 'mes 7');
      expect(c.porLetra('B').numero, 9, reason: 'día 1+8');
      expect(c.porLetra('C').numero, 22, reason: 'año 1984 → 22 (maestro)');
      expect(c.porLetra('D').numero, 11, reason: '1+8+0+7+1+9+8+4 = 38 → 11');

      expect(c.porLetra('E').numero, 7, reason: '7+9 = 16 → 7');
      expect(c.porLetra('F').numero, 4, reason: '9+22 = 31 → 4');
      expect(c.porLetra('H').numero, 11, reason: '7+22 = 29 → 11');
      expect(c.porLetra('G').numero, 11, reason: '7+4 = 11');
      expect(c.intuicion, 22, reason: '7+4+11 = 22 (intuición máxima)');
      expect(c.mision, 11, reason: 'misión = D = 11');
      expect(c.pareja, 22, reason: 'pareja = J = 11+11 = 22');

      expect(c.porLetra('K').numero, 2, reason: '|7-9|');
      expect(c.porLetra('L').numero, 5, reason: '|9-4|');
      expect(c.porLetra('M').numero, 3, reason: '|2-5|');
      expect(c.porLetra('N').numero, 3, reason: '|7-4|');
      expect(c.porLetra('O').numero, 1, reason: '2+5+3 = 10 → 1');

      expect(c.base.length, 4);
      expect(c.positivo.length, 6);
      expect(c.negativo.length, 5);
      expect(c.todas.length, 15);
      expect(c.todas.where((p) => p.esMaestro).map((p) => p.letra).toList(),
          ['C', 'D', 'G', 'H', 'I', 'J']);
    });

    test('05/03/1988 sin maestros', () {
      final c = Pinaculos.calcular(DateTime(1988, 3, 5));

      expect(c.porLetra('A').numero, 3);
      expect(c.porLetra('B').numero, 5);
      expect(c.porLetra('C').numero, 8, reason: '1+9+8+8 = 26 → 8');
      expect(c.porLetra('D').numero, 7, reason: '0+5+0+3+1+9+8+8 = 34 → 7');
      expect(c.porLetra('E').numero, 8);
      expect(c.porLetra('F').numero, 4);
      expect(c.porLetra('H').numero, 11, reason: '3+8 = 11');
      expect(c.porLetra('G').numero, 3, reason: '8+4 = 12 → 3');
      expect(c.intuicion, 6, reason: '8+4+3 = 15 → 6');
      expect(c.mision, 7, reason: 'misión = D = 7');
      expect(c.pareja, 9, reason: 'pareja = J = 7+11 = 18 → 9');
      expect(c.retos, [2, 3, 1, 5]);
      expect(c.intuicionNegativa, 6, reason: '2+3+1 = 6');
    });

    test('reto 0 cuando las posiciones coinciden', () {
      final c = Pinaculos.calcular(DateTime(1984, 11, 22));

      expect(c.porLetra('A').numero, 11, reason: 'noviembre es maestro');
      expect(c.porLetra('B').numero, 22, reason: 'día 22 es maestro');
      expect(c.porLetra('C').numero, 22);
      expect(c.porLetra('E').numero, 33, reason: '11+22 = 33');
      expect(c.porLetra('K').numero, 2, reason: 'base 11=2, base 22=4');
      expect(c.porLetra('L').numero, 0, reason: '|4-4| = 0');
      expect(c.retos.contains(0), isTrue);
    });
  });

  group('Reducción', () {
    test('conserva los maestros arriba', () {
      expect(Pinaculos.reducir(11), 11);
      expect(Pinaculos.reducir(22), 22);
      expect(Pinaculos.reducir(33), 33);
      expect(Pinaculos.reducir(38), 11);
      expect(Pinaculos.reducir(29), 11);
    });

    test('reduce a un dígito lo que no es maestro', () {
      expect(Pinaculos.reducir(16), 7);
      expect(Pinaculos.reducir(31), 4);
      expect(Pinaculos.reducir(9), 9);
    });

    test('base del maestro para la mitad negativa', () {
      expect(Pinaculos.base(11), 2);
      expect(Pinaculos.base(22), 4);
      expect(Pinaculos.base(33), 6);
      expect(Pinaculos.base(7), 7);
    });

    test('suma de dígitos', () {
      expect(Pinaculos.sumarDigitos(1984), 22);
      expect(Pinaculos.sumarDigitos(18071984), 38);
    });
  });
}
