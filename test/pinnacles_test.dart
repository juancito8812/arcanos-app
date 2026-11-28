import 'package:flutter_test/flutter_test.dart';
import 'package:arcanos_mayores/services/pinnacles.dart';
import 'package:arcanos_mayores/data/pinnacles_data.dart';

void main() {
  group('Pinaculos (fecha de nacimiento)', () {
    test('ejemplo 14/01/1987 -> 6, 3, 9, 8 y primer ciclo a los 32', () {
      // día 5 · mes 1 · año 1+9+8+7=25→7 · Vida 5+1+7=13→4 · 36−4=32
      final ciclos = Pinaculos.calcular(DateTime(1987, 1, 14));
      expect(ciclos.map((c) => c.numero).toList(), [6, 3, 9, 8]);
      expect(ciclos[0].edadInicio, 0);
      expect(ciclos[0].edadFin, 32);
      expect(ciclos[1].edadInicio, 33);
      expect(ciclos[1].edadFin, 41);
      expect(ciclos[2].edadInicio, 42);
      expect(ciclos[2].edadFin, 50);
      expect(ciclos[3].edadInicio, 51);
      expect(ciclos[3].edadFin, isNull);
      expect(ciclos[0].desglose, '5 + 1 = 6');
      expect(ciclos[1].desglose, '5 + 7 = 12 → 3');
      expect(ciclos[3].rangoEdades, '51 años en adelante');
    });

    test('retos 14/01/1987 -> 4, 2, 3, 6', () {
      // |5−1| · |5−7| · |6−3| · |1−7|
      expect(Pinaculos.retos(DateTime(1987, 1, 14)), [4, 2, 3, 6]);
    });

    test('ejemplo 29/11/1990 -> 4, 3, 7, 3 (maestros reducidos)', () {
      // día 29→11→2 · mes 11→2 · año 1990→1 · Vida 2+2+1=5 · 36−5=31
      final ciclos = Pinaculos.calcular(DateTime(1990, 11, 29));
      expect(ciclos.map((c) => c.numero).toList(), [4, 3, 7, 3]);
      expect(ciclos[0].edadFin, 31);
      expect(Pinaculos.retos(DateTime(1990, 11, 29)), [0, 1, 1, 1]);
    });

    test('ejemplo 05/05/2000 -> 1, 7, 8, 7', () {
      // día 5 · mes 5 · año 2 · Vida 5+5+2=12→3 · 36−3=33
      final ciclos = Pinaculos.calcular(DateTime(2000, 5, 5));
      expect(ciclos.map((c) => c.numero).toList(), [1, 7, 8, 7]);
      expect(ciclos[0].edadFin, 33);
      expect(Pinaculos.retos(DateTime(2000, 5, 5)), [0, 3, 6, 3]);
    });

    test('siempre 1..9 en pináculos y 0..8 en retos', () {
      final fechas = [
        DateTime(1900, 1, 1),
        DateTime(1955, 7, 31),
        DateTime(1999, 12, 31),
        DateTime(2000, 2, 29),
        DateTime(2026, 11, 25),
      ];
      for (final f in fechas) {
        for (final c in Pinaculos.calcular(f)) {
          expect(c.numero, inInclusiveRange(1, 9), reason: 'fecha $f ciclo ${c.ciclo}');
          expect(pinaculoInfo.containsKey(c.numero), isTrue);
        }
        for (final r in Pinaculos.retos(f)) {
          expect(r, inInclusiveRange(0, 8), reason: 'fecha $f');
          expect(retoInfo.containsKey(r), isTrue);
        }
      }
    });

    test('rangos de edad contiguos y sin huecos', () {
      final ciclos = Pinaculos.calcular(DateTime(1987, 1, 14));
      for (var i = 0; i < ciclos.length - 1; i++) {
        // el siguiente ciclo arranca justo donde cierra el anterior
        expect(ciclos[i + 1].edadInicio, ciclos[i].edadFin! + 1);
      }
      // cada ciclo cerrado dura 9 años (33-41, 42-50)
      expect(ciclos[1].edadFin! - ciclos[1].edadInicio, 8);
      expect(ciclos[2].edadFin! - ciclos[2].edadInicio, 8);
      expect(ciclos[3].edadInicio, ciclos[2].edadFin! + 1);
    });

    test('pináculo en curso según la edad', () {
      final nacimiento = DateTime(1987, 1, 14);
      // 39 años cumplidos en nov-2026 -> segundo ciclo (33 a 41)
      expect(Pinaculos.indiceActual(nacimiento, DateTime(2026, 11, 28)), 1);
      expect(Pinaculos.actual(nacimiento, DateTime(2026, 11, 28)).numero, 3);
      // 2020 con 33 años (ya cumplidos) -> segundo ciclo (33 a 41)
      expect(Pinaculos.indiceActual(nacimiento, DateTime(2020, 6, 1)), 1);
      // 43 años -> tercer ciclo (42 a 50)
      expect(Pinaculos.indiceActual(nacimiento, DateTime(2030, 6, 1)), 2);
      // 13-ene-2020 todavía tenía 32 -> primer ciclo
      expect(Pinaculos.indiceActual(nacimiento, DateTime(2020, 1, 13)), 0);
      // edad avanzada -> cuarto ciclo
      expect(Pinaculos.indiceActual(nacimiento, DateTime(2050, 1, 14)), 3);
    });
  });
}
