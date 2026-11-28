/// Contenido interpretativo del módulo Pináculos (1-9) y de los retos
/// (0-8). Mismo tono que Números Personales: directo, en segunda persona.
class PinaculoInfo {
  final String titulo;
  final String esencia;
  final String oportunidad;
  final String recomendacion;

  const PinaculoInfo({
    required this.titulo,
    required this.esencia,
    required this.oportunidad,
    required this.recomendacion,
  });
}

class RetoInfo {
  final String nombre;
  final String texto;

  const RetoInfo({required this.nombre, required this.texto});
}

const Map<int, PinaculoInfo> pinaculoInfo = {
  1: PinaculoInfo(
    titulo: 'Iniciativa e independencia',
    esencia: 'Ciclo de arranque. Te toca empezar de cero, decidir por tu cuenta y sostener lo que empiezas sin esperar respaldo.',
    oportunidad: 'Emprender, independizarte, cambiar de rumbo y ocupar el lugar de quien dirige.',
    recomendacion: 'No esperes permiso ni consenso. Elige una sola cosa que ya está lista y lánzala.',
  ),
  2: PinaculoInfo(
    titulo: 'Vínculos y paciencia',
    esencia: 'Ciclo de alianzas. El avance no viene por empujar solo, sino por aprender a esperar, escuchar y negociar.',
    oportunidad: 'Sociedades, pareja, trabajo en equipo y todo lo que crece despacio pero firme.',
    recomendacion: 'Baja la exigencia de resultados inmediatos. Lo que construyes acompañado en esta etapa te dura.',
  ),
  3: PinaculoInfo(
    titulo: 'Expresión y creatividad',
    esencia: 'Ciclo de mostrarte. Lo que tengas guardado —talento, palabra, humor o arte— pide salida ahora.',
    oportunidad: 'Comunicar, crear, enseñar, vender tu idea y hacerte visible ante más gente.',
    recomendacion: 'Publica, habla, muéstrate aunque no esté perfecto. En este ciclo la visibilidad abre puertas, la discreción las cierra.',
  ),
  4: PinaculoInfo(
    titulo: 'Trabajo y bases',
    esencia: 'Ciclo de construcción. Nada cae del cielo: se trata de orden, método y constancia para levantar estructura.',
    oportunidad: 'Estabilidad laboral, casa propia, negocio formalizado y proyectos que exigen disciplina.',
    recomendacion: 'Acepta el esfuerzo largo. Lo que ordenes y documentes en esta etapa será tu suelo en las siguientes.',
  ),
  5: PinaculoInfo(
    titulo: 'Cambio y libertad',
    esencia: 'Ciclo de movimiento. Se rompen rutinas, aparecen mudanzas, viajes y giros que no controlas.',
    oportunidad: 'Aprender haciendo, diversificar, salir de la zona conocida y adaptarte rápido.',
    recomendacion: 'No te aferres a lo que ya se está moviendo. Elige el cambio tú antes de que te lo impongan.',
  ),
  6: PinaculoInfo(
    titulo: 'Familia y responsabilidad',
    esencia: 'Ciclo de compromiso. La vida te pone a cargo de otros: familia, casa, equipo o comunidad.',
    oportunidad: 'Formar hogar, sanar vínculos, servir a los tuyos y crecer en armonía y belleza.',
    recomendacion: 'Cuida sin cargar con todo. Responsabilidad sí, sacrificio personal permanente no.',
  ),
  7: PinaculoInfo(
    titulo: 'Introspección y estudio',
    esencia: 'Ciclo de profundidad. Menos ruido afuera y más preguntas adentro: estudio, análisis, espiritualidad.',
    oportunidad: 'Especializarte, investigar, sanar hacia dentro y desarrollar tu propio criterio.',
    recomendacion: 'Reserva tiempo a solas sin culpa. Lo que aprendas aquí se convertirá en tu autoridad después.',
  ),
  8: PinaculoInfo(
    titulo: 'Poder material y gestión',
    esencia: 'Ciclo de cosecha y administración. Todo se mide en resultados: dinero, autoridad y consecuencias.',
    oportunidad: 'Crecer económicamente, dirigir, negociar y ordenar tus finanzas con criterio.',
    recomendacion: 'Actúa con ética y números claros. Aquí lo que siembras se multiplica, para bien o para mal.',
  ),
  9: PinaculoInfo(
    titulo: 'Cierre y servicio',
    esencia: 'Ciclo de finales. Se termina una etapa completa: se suelta lo que ya no es tuyo y se aprende a dar.',
    oportunidad: 'Cerrar pendientes, perdonar, enseñar lo aprendido y servir sin esperar retorno.',
    recomendacion: 'No forces lo que se está yendo. Ordena, entrega y deja espacio: lo nuevo entra cuando sueltas.',
  ),
};

const Map<int, RetoInfo> retoInfo = {
  0: RetoInfo(
    nombre: 'Todos los retos',
    texto: 'Ningún desafío domina: la prueba es elegir entre caminos válidos. Cada decisión pesa más de lo normal.',
  ),
  1: RetoInfo(
    nombre: 'Autoafirmación',
    texto: 'Cuesta imponer la propia voluntad. La prueba es decir «yo» sin pedir disculpas ni depender de la aprobación ajena.',
  ),
  2: RetoInfo(
    nombre: 'Sensibilidad',
    texto: 'Se vive pendiente del juicio ajeno. La prueba es no tomarse todo personal y no ceder la propia paz para evitar tensión.',
  ),
  3: RetoInfo(
    nombre: 'Expresión',
    texto: 'Lo que se siente no siempre se dice. La prueba es hablar claro, sin dispersarse ni usar el humor como escudo.',
  ),
  4: RetoInfo(
    nombre: 'Disciplina',
    texto: 'El desorden y la falta de constancia frenan el avance. La prueba es sostener un método aunque no haya ganas.',
  ),
  5: RetoInfo(
    nombre: 'Libertad',
    texto: 'Miedo al cambio o exceso de él. La prueba es moverse sin escaparse y comprometerse sin sentir que pierde libertad.',
  ),
  6: RetoInfo(
    nombre: 'Responsabilidad',
    texto: 'Se carga con lo que no corresponde o se exige perfección. La prueba es servir sin controlar y aceptar lo imperfecto.',
  ),
  7: RetoInfo(
    nombre: 'Confianza',
    texto: 'Se desconfía o se aísla. La prueba es abrirse a otros sin perder profundidad, y confiar también en lo que no se ve.',
  ),
  8: RetoInfo(
    nombre: 'Poder material',
    texto: 'Relación tensa con el dinero y la autoridad. La prueba es administrar sin miedo ni abuso, y no medir el valor propio en cifras.',
  ),
};
