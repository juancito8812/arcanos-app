import 'package:arcanos_mayores/widgets/yummy_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Verifica de verdad el gesto: tocar una pestana y arrastrar la bolita
/// tienen que llamar a [YummyNavBar.onSelected] con el indice correcto.
void main() {
  const icons = [
    Icons.home_outlined,
    Icons.tag,
    Icons.grid_view_outlined,
    Icons.menu_book_outlined,
    Icons.settings_outlined,
  ];
  const labels = ['Inicio', 'Numeros', 'Matriz', 'Arcanos', 'Ajustes'];

  Future<List<int>> montar(WidgetTester tester) async {
    final llamadas = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: 400,
              child: YummyNavBar(
                selectedIndex: 2,
                onSelected: llamadas.add,
                icons: icons,
                activeIcons: icons,
                labels: labels,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return llamadas;
  }

  testWidgets('tocar una pestana cambia de indice', (tester) async {
    final llamadas = await montar(tester);
    final caja = tester.getRect(find.byType(YummyNavBar));
    // slot 4 (Ajustes): 10 px de padding + 4.5 slots de 76 px
    await tester.tapAt(Offset(caja.left + 10 + 76 * 4.5, caja.center.dy));
    await tester.pump();
    expect(llamadas, [4]);
  });

  testWidgets('arrastrar la bolita cambia de indice', (tester) async {
    final llamadas = await montar(tester);
    final caja = tester.getRect(find.byType(YummyNavBar));
    final desde = Offset(caja.left + 10 + 76 * 2.5, caja.center.dy);
    // dos slots y medio hacia la izquierda -> Inicio
    final gesto = await tester.startGesture(desde);
    await gesto.moveBy(const Offset(-40, 0));
    await tester.pump();
    await gesto.moveBy(const Offset(-80, 0));
    await tester.pump();
    await gesto.moveBy(const Offset(-70, 0));
    await tester.pump();
    await gesto.up();
    await tester.pumpAndSettle();
    expect(llamadas, [0]);
  });

  testWidgets('arrastrar poco vuelve al mismo tab', (tester) async {
    final llamadas = await montar(tester);
    final caja = tester.getRect(find.byType(YummyNavBar));
    final desde = Offset(caja.left + 10 + 76 * 2.5, caja.center.dy);
    final gesto = await tester.startGesture(desde);
    await gesto.moveBy(const Offset(-20, 0));
    await tester.pump();
    await gesto.up();
    await tester.pumpAndSettle();
    expect(llamadas, isEmpty);
  });
}
