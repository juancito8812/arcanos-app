#!/usr/bin/env python3
"""Genera lib/data/pinnacles_data.dart desde docs/pinaculo/numeros.json.

`numeros.json` es el volcado del Excel `docs/pinaculo/Formato Pinaculo.xlsx`
(posiciones A-O, ficha por número: grupo, planeta, palabra clave, punto débil,
dones y sombras). Uso:  python3 scripts/gen_pin_data.py
"""
import json
import os
import re

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(RAIZ, 'docs', 'pinaculo', 'numeros.json')
DST = os.path.join(RAIZ, 'lib', 'data', 'pinnacles_data.dart')

CORTOS = {
    1: ('Iniciativa y mando',
        'Arrancas cosas, decides rápido y no necesitas permiso. Independencia, carácter propio, capacidad de abrir camino donde no hay.',
        'Egoísmo, terquedad y miedo a necesitar a alguien. Querer imponer en vez de proponer, y quedarte solo por no ceder.'),
    2: ('Vínculo y paciencia',
        'Diplomacia, escucha y tacto. Sabes unir gente y sostener lo que crece despacio. Sensibilidad fina para leer a los demás.',
        'Indecisión, dependencia y rencor callado. Decir sí cuando quieres decir no, y guardar la cuenta sin cobrarla.'),
    3: ('Expresión y creatividad',
        'Palabra fácil, talento para comunicar, humor y creatividad. Se te ocurren ideas y las contagias.',
        'Dispersión, exageración y aparentar. Empezar diez cosas y no terminar ninguna por miedo a que salga mal.'),
    4: ('Trabajo y estructura',
        'Orden, método y constancia. Lo que toca, lo deja firme. Confiable y con los pies en la tierra.',
        'Rigidez, control y resistencia al cambio. Trabajar de más para no sentir, y creer que nada está bien hecho si no lo hiciste tú.'),
    5: ('Cambio y libertad',
        'Adaptación, curiosidad y movimiento. Aprendes haciendo y te repones rápido de los giros.',
        'Exceso, inconstancia y huida. Cambiar todo cada vez que algo incomoda, en vez de quedarte a resolverlo.'),
    6: ('Amor y responsabilidad',
        'Cuidado, hogar, armonía y sentido de servicio a los tuyos. Haces que la gente se sienta atendida.',
        'Control disfrazado de cuidado, sacrificio eterno y celos. Cargar con todos para luego cobrar la factura.'),
    7: ('Análisis e introspección',
        'Profundidad, estudio, intuición y criterio propio. Ves lo que otros pasan por alto.',
        'Aislamiento, desconfianza y frialdad. Analizar tanto que no te permites vivir ni dejarte querer.'),
    8: ('Poder material',
        'Gestión, resultados y autoridad natural. Sabes administrar recursos y hacer que las cosas rindan.',
        'Apego, codicia y abuso de poder. Medir tu valor solo en dinero y tratar a la gente como recurso.'),
    9: ('Cierre y servicio',
        'Compasión, generosidad y capacidad de cerrar etapas. Enseñas lo que aprendiste sin quedarte con nada.',
        'Resentimiento, sacrificio y no soltar. Quedarte en el pasado cobrando lo que te debieron.'),
    11: ('Maestro 11 · inspiración',
         'Visión e intuición por encima del promedio. Sensibilidad para captar lo que no se dice y encender a otros.',
         'Ansiedad, idealización y autosabotaje. Ver el destino con claridad y no dar el paso por miedo a fallar.'),
    22: ('Maestro 22 · constructor',
         'Capacidad de materializar algo grande: obra, empresa, institución. El 11 ve, el 22 construye.',
         'Presión propia, bloqueo y miedo al tamaño. Saber que puedes hacerlo todo y no empezar por no quedar en ridículo.'),
    33: ('Maestro 33 · maestro',
         'Enseñar, sanar y sostener a otros desde el ejemplo. Servicio sin buscar nada a cambio.',
         'Complejo de salvador y sobrecarga. Cargar con el mundo y luego resentir que nadie te cargue a ti.'),
}

TYPO = {
    'sobreportección': 'sobreprotección',
    'depreciones': 'depresiones',
    'desonrientadas': 'desorientadas',
    'Sencibilidad': 'Sensibilidad',
    'busqueda': 'búsqueda',
    'progeso': 'progreso',
    'Lucham': 'Luchan',
    'Egoismo': 'Egoísmo',
    'Pluton': 'Plutón',
    'adiciones al trabajo': 'adicciones al trabajo',
    'fisico': 'físico',
    'trataran': 'tratarán',
    'jamas': 'jamás',
    'rehusan': 'rehúsan',
    'Creen que lo saben todo ': 'Creen que lo saben todo. ',
}


def limpia(txt):
    txt = re.sub(r'\s+', ' ', txt).strip()
    for mal, bien in TYPO.items():
        txt = txt.replace(mal, bien)
    if txt and txt[0].islower():
        txt = txt[0].upper() + txt[1:]
    return txt.rstrip('.') if txt.endswith('..') else txt


def dart(txt):
    return "'" + txt.replace('\\', '\\\\').replace("'", "\\'").replace('$', '\\$') + "'"


datos = json.load(open(SRC, encoding='utf-8'))

lineas = []
lineas.append("""/// Contenido interpretativo del módulo Pináculos.
///
/// Fuente: `Formato Pinaculo.xlsx` (hoja por número, del 1 al 33). Cada número
/// trae su ficha completa —grupo, planeta, palabra clave y punto débil— y dos
/// listas largas: los dones (el lado positivo) y las sombras (el negativo).
/// `luz` y `sombra` son el resumen corto que se ve en la lista.
class NumeroInfo {
  /// Grupo al que pertenece la vibración: Mental, Emocional o Material.
  final String grupo;

  /// Planeta asociado (el 33 no tiene).
  final String planeta;

  /// Palabra clave del número.
  final String palabraClave;

  /// Punto débil declarado en el formato.
  final String puntoDebil;

  /// Número al que vibra cuando está en negativo (solo maestros).

  final String titulo;
  final String luz;
  final String sombra;

  /// Lista completa de dones del formato original.
  final List<String> dones;

  /// Lista completa de sombras del formato original.
  final List<String> sombras;

  const NumeroInfo({
    required this.grupo,
    required this.planeta,
    required this.palabraClave,
    required this.puntoDebil,
    required this.titulo,
    required this.luz,
    required this.sombra,
    required this.dones,
    required this.sombras,
  });

  bool get esMaestro => titulo.startsWith('Maestro');

  /// «Sol · Mental» o «Maestro Crístico».
  String get sello {
    if (planeta.isEmpty) return grupo;
    return '$planeta · $grupo';
  }
}

const Map<int, NumeroInfo> numerosPinaculo = {""")

for clave in sorted(datos, key=int):
    n = int(clave)
    d = datos[clave]
    titulo, luz, sombra = CORTOS[n]
    lineas.append(f"  {n}: NumeroInfo(")
    lineas.append(f"    grupo: {dart(limpia(d['grupo']))},")
    lineas.append(f"    planeta: {dart(limpia(d['planeta']))},")
    lineas.append(f"    palabraClave: {dart(limpia(d['palabraClave']))},")
    lineas.append(f"    puntoDebil: {dart(limpia(d['puntoDebil']))},")
    lineas.append(f"    titulo: {dart(titulo)},")
    lineas.append(f"    luz: {dart(luz)},")
    lineas.append(f"    sombra: {dart(sombra)},")
    lineas.append("    dones: [")
    for item in d['positivo']:
        lineas.append(f"      {dart(limpia(item))},")
    lineas.append("    ],")
    lineas.append("    sombras: [")
    for item in d['negativo']:
        lineas.append(f"      {dart(limpia(item))},")
    lineas.append("    ],")
    lineas.append("  ),")

lineas.append("""};

/// Qué representa cada posición del cuadro, según la hoja `PINACULO` del
/// formato original. Solo están las que el formato define con nombre propio;
/// el resto son sumas cuyo título es la cuenta misma.
class SignificadoPosicion {
  final String nombre;
  final String texto;

  const SignificadoPosicion({required this.nombre, required this.texto});
}

const Map<String, SignificadoPosicion> significadoPosicion = {
  'A': SignificadoPosicion(
    nombre: 'Karma',
    texto:
        'Quiénes somos de nuestro pecho hacia afuera: nuestro mundo externo.',
  ),
  'B': SignificadoPosicion(
    nombre: 'Alma',
    texto:
        'Quiénes somos de nuestro pecho hacia adentro: nuestro mundo interno.',
  ),
  'C': SignificadoPosicion(
    nombre: 'Vidas pasadas',
    texto:
        'El árbol genealógico o de vidas pasadas: lo que ya se había tomado '
        'como examen y se reprobó, y vuelve a presentarse.',
  ),
  'D': SignificadoPosicion(
    nombre: 'Misión',
    texto:
        'La misión de nuestra vida. El estado de paz y armonía se consigue solo '
        'cuando estamos cumpliendo con nuestra misión.',
  ),
  'I': SignificadoPosicion(
    nombre: 'Intuición positiva',
    texto:
        'El angelito. La voz que nos habla en las corazonadas y la intuición.',
  ),
  'J': SignificadoPosicion(
    nombre: 'Pareja o complemento',
    texto:
        'La energía que nuestro ser busca en otras personas para cumplir '
        'nuestra misión.',
  ),
  'O': SignificadoPosicion(
    nombre: 'Intuición negativa',
    texto:
        'El diablito. Nuestro saboteador: la voz que nos habla desde nuestros '
        'miedos e inseguridades.',
  ),
};

/// Reto 0: solo aparece en la mitad negativa.
const String retoCero =
    'Reto 0: no hay un reto puntual, están todos a la vez. Es la posición más '
    'exigente del cuadro: todo lo que está en sombra arriba se activa junto.';

/// Nombre corto de cada reto para la lista.
const Map<int, String> nombreReto = {
  0: 'Todos los retos',
  1: 'Imponerse o desaparecer',
  2: 'Sensibilidad y decisión',
  3: 'Dispersión y autoestima',
  4: 'Orden y disciplina',
  5: 'Libertad sin exceso',
  6: 'Cuidar sin controlar',
  7: 'Confianza y apertura',
  8: 'Dinero y poder',
};""")

texto = '\n'.join(lineas) + '\n'
open(DST, 'w', encoding='utf-8').write(texto)
print('escrito', DST, len(texto), 'chars')
