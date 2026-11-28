/// Contenido interpretativo del módulo Pináculos.
///
/// Cada número tiene dos caras, como en el método del vídeo: el lado
/// positivo (lo que llaman «el ángel») y el negativo («la voz del miedo»),
/// que es la misma energía mal usada, no otra persona.
class NumeroInfo {
  final String titulo;
  final String luz;
  final String sombra;

  const NumeroInfo({
    required this.titulo,
    required this.luz,
    required this.sombra,
  });
}

const Map<int, NumeroInfo> numerosPinaculo = {
  1: NumeroInfo(
    titulo: 'Iniciativa y mando',
    luz: 'Arrancas cosas, decides rápido y no necesitas permiso. Independencia, carácter propio, capacidad de abrir camino donde no hay.',
    sombra: 'Egoísmo, terquedad y miedo a necesitar a alguien. Querer imponer en vez de proponer, y quedarte solo por no ceder.',
  ),
  2: NumeroInfo(
    titulo: 'Vínculo y paciencia',
    luz: 'Diplomacia, escucha y tacto. Sabes unir gente y sostener lo que crece despacio. Sensibilidad fina para leer a los demás.',
    sombra: 'Indecisión, dependencia y rencor callado. Decir sí cuando quieres decir no, y guardar la cuenta sin cobrarla.',
  ),
  3: NumeroInfo(
    titulo: 'Expresión y creatividad',
    luz: 'Palabra fácil, talento para comunicar, humor y creatividad. Se te ocurren ideas y las contagias.',
    sombra: 'Dispersión, exageración y aparentar. Empezar diez cosas y no terminar ninguna por miedo a que salga mal.',
  ),
  4: NumeroInfo(
    titulo: 'Trabajo y estructura',
    luz: 'Orden, método y constancia. Lo que toca, lo deja firme. Confiable y con los pies en la tierra.',
    sombra: 'Rigidez, control y resistencia al cambio. Trabajar de más para no sentir, y creer que nada está bien hecho si no lo hiciste tú.',
  ),
  5: NumeroInfo(
    titulo: 'Cambio y libertad',
    luz: 'Adaptación, curiosidad y movimiento. Aprendes haciendo y te repones rápido de los giros.',
    sombra: 'Exceso, inconstancia y huida. Cambiar todo cada vez que algo incomoda, en vez de quedarte a resolverlo.',
  ),
  6: NumeroInfo(
    titulo: 'Amor y responsabilidad',
    luz: 'Cuidado, hogar, armonía y sentido de servicio a los tuyos. Haces que la gente se sienta atendida.',
    sombra: 'Control disfrazado de cuidado, sacrificio eterno y celos. Cargar con todos para luego cobrar la factura.',
  ),
  7: NumeroInfo(
    titulo: 'Análisis e introspección',
    luz: 'Profundidad, estudio, intuición y criterio propio. Ves lo que otros pasan por alto.',
    sombra: 'Aislamiento, desconfianza y frialdad. Analizar tanto que no te permites vivir ni dejarte querer.',
  ),
  8: NumeroInfo(
    titulo: 'Poder material',
    luz: 'Gestión, resultados y autoridad natural. Sabes administrar recursos y hacer que las cosas rindan.',
    sombra: 'Apego, codicia y abuso de poder. Medir tu valor solo en dinero y tratar a la gente como recurso.',
  ),
  9: NumeroInfo(
    titulo: 'Cierre y servicio',
    luz: 'Compasión, generosidad y capacidad de cerrar etapas. Enseñas lo que aprendiste sin quedarte con nada.',
    sombra: 'Resentimiento, sacrificio y no soltar. Quedarte en el pasado cobrando lo que te debieron.',
  ),
  11: NumeroInfo(
    titulo: 'Maestro 11 · inspiración',
    luz: 'Visión e intuición por encima del promedio. Sensibilidad para captar lo que no se dice y encender a otros.',
    sombra: 'Ansiedad, idealización y autosabotaje. Ver el destino con claridad y no dar el paso por miedo a fallar.',
  ),
  22: NumeroInfo(
    titulo: 'Maestro 22 · constructor',
    luz: 'Capacidad de materializar algo grande: obra, empresa, institución. El 11 ve, el 22 construye.',
    sombra: 'Presión propia, bloqueo y miedo al tamaño. Saber que puedes hacerlo todo y no empezar por no quedar en ridículo.',
  ),
  33: NumeroInfo(
    titulo: 'Maestro 33 · maestro',
    luz: 'Enseñar, sanar y sostener a otros desde el ejemplo. Servicio sin buscar nada a cambio.',
    sombra: 'Complejo de salvador y sobrecarga. Cargar con el mundo y luego resentir que nadie te cargue a ti.',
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
};
