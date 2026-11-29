# Numerología · Pináculos

Segunda tarjeta del módulo Numerología (la primera es Números Personales).
Se calcula solo con la **fecha de nacimiento** y sigue el cuadro de 15
posiciones A–O del canal Numerana 777 (vídeo `youtu.be/8GgpVWcY78s`).

## Las tres reglas

1. **Día, mes y año se reducen por separado** y luego se combinan. Nunca se
   suma la fecha entera de golpe para la línea base.
2. **Los maestros 11, 22 y 33 se conservan en la parte de arriba.** 1984 →
   1+9+8+4 = 22 (no 4). 29 → 11. 33 se queda 33.
3. **Abajo no.** En la mitad negativa se restan las *bases*: 11→2, 22→4,
   33→6, y el resultado final se lleva a un dígito. El **0 solo puede salir
   aquí** y significa «todos los retos a la vez».

## El cuadro

```
            H     J
            |
            G
            |
            I
          E   F
        A   B   C   D
          K   L
            O
            |
            M
            |
            N
```

### Línea base

| Pos | Nombre en el formato | Fórmula |
|---|---|---|
| A | Karma — «de tu pecho hacia afuera» | mes reducido |
| B | Alma — «de tu pecho hacia adentro» | día reducido |
| C | Vidas pasadas — el árbol genealógico | año reducido |
| D | **Misión** | suma dígito a dígito de la fecha completa: `1+8+0+7+1+9+8+4 = 38 → 11` |

### Lado positivo (+) — lo que ya tienes

| Pos | Fórmula |
|---|---|
| E | A + B |
| F | B + C |
| H | A + C |
| G | E + F |
| I | E + F + G → **intuición positiva** (el angelito) |
| J | D + H → **pareja o complemento** |

### Lado negativo (−) — la voz del miedo

| Pos | Fórmula |
|---|---|
| K | \|A − B\| |
| L | \|B − C\| |
| M | \|K − L\| |
| N | \|A − C\| |
| O | K + L + M → **intuición negativa** (el diablito) |

Los maestros se sustituyen por su base antes de restar (11→2, 22→4, 33→6).
El 0 solo puede aparecer en K, L, M, N u O.

## Ejemplo verificado · 18/07/1984

Doble maestro (año 22, día 18+… total 38 → 11):

```
A=7  B=9  C=22  D=11
E=7  F=4  G=11  H=11  I=22  J=22
K=2  L=5  M=3   N=3   O=1
```

## Ideas del método

- El ángel y el demonio son **la misma energía con distinta polaridad**: la
  misma voz. Por eso cada número lleva dos lecturas, no dos personas.
- El 0 no es «nada»: es la activación simultánea de todas las sombras.

## Código

- `lib/services/pinnacles.dart` — cálculo (`Pinaculos.calcular`), reducción
  (`reducir`, `base`, `sumarDigitos`) y `desglose` legible por posición
  («7 + 9 = 16 → 7»).
- `lib/data/pinnacles_data.dart` — ficha completa por número (grupo, planeta,
  palabra clave, punto débil, dones y sombras), texto de luz y sombra, nombre y
  explicación de cada posición A–O, y el reto 0. Se genera desde el
  `Formato Pinaculo.xlsx` con `scripts/gen_pin_data.py`; no se edita a mano.
- `lib/screens/numerology/pinnacles_screen.dart` — rombo dibujado con
  `CustomPaint` (`_RomboPainter`) y las tres secciones de lectura.
- `lib/screens/numerology/numerology_hub_screen.dart` — las 2 tarjetas.
- `test/pinnacles_test.dart` — casos 18/07/1984, 05/03/1988 y 22/11/1984.
