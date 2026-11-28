# Numerología · Pináculos

Segunda tarjeta del módulo Numerología (la primera es Números Personales).
Se calcula solo con la **fecha de nacimiento**.

## Fórmulas

Se reducen por separado **día**, **mes** y **año** a un dígito (igual que
Números Personales: 11→2, 22→4; aquí no se conservan maestros) y se combinan:

| Ciclo | Cálculo | Edades |
|---|---|---|
| 1 | día + mes | 0 → (36 − Número de Vida) |
| 2 | día + año | +9 años |
| 3 | ciclo 1 + ciclo 2 | +9 años |
| 4 | mes + año | resto de la vida |

Retos (desafíos) del camino: `|día−mes|`, `|día−año|`, `|ciclo1−ciclo2|`,
`|mes−año|`, cada uno reducido a un dígito (0 = «todos los retos»).

## Ejemplo verificado

`14/01/1987` → día 5, mes 1, año 1+9+8+7=25→7; Número de Vida 5+1+7=13→4;
primer ciclo cierra a los 32.

- Ciclo 1 (0–32): 5 + 1 = **6**
- Ciclo 2 (33–41): 5 + 7 = 12 → **3**
- Ciclo 3 (42–50): 6 + 3 = **9**
- Ciclo 4 (51+): 1 + 7 = **8**
- Retos: 4, 2, 3, 6

## Código

- `lib/services/pinnacles.dart` — cálculo puro (`Pinaculos.calcular`, `.retos`,
  `.indiceActual`, `.actual`).
- `lib/data/pinnacles_data.dart` — textos por número (esencia / oportunidad /
  recomendación) y por reto.
- `lib/screens/numerology/numerology_hub_screen.dart` — las 2 tarjetas.
- `lib/screens/numerology/pinnacles_screen.dart` — pantalla con los 4 ciclos
  (el vigente marcado «EN CURSO») y los 4 retos.
- `test/pinnacles_test.dart` — casos calculados a mano.
