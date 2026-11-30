# PsicoTarot

App Flutter de PsicoTarot basada en los 78 Arcanos del Tarot de Marseille unificados. Ofrece análisis numerológicos, líneas de vida, tiradas interactivas, constelaciones familiares, matriz del destino, carta diaria y regresiones.

## Características

- **Biblioteca de Arcanos** — 22 Arcanos Mayores con 7 secciones (Ley Espiritual, Lección de Vida, Arquetipo, Desafío, Perspectiva Transgeneracional, Significado en Posición, Afirmación Sanadora) + 56 Arcanos Menores (Copas, Bastos, Espadas, Oros) con significado por carta
- **Línea de Vida** — Calcula 5 arcanos personales (YO, ELLO, MENTE, REALIZACIÓN, SÍNTESIS) usando tabla pitagórica estándar (A=1...Z=8, Ñ=5)
- **Tiradas de Tarot** — 5 tipos: 3 Cartas, Tríada Vida Pasada, Viaje Vidas Pasadas, Constelación Familiar, Árbol Genealógico. Animaciones de revelación y lectura con IA
- **Arreglos Numéricos** — 8 análisis: Relación Nuclear, Factor Espejo/Cobel, Arreglo de Maya, Consciencia, Trampas de Maya, Polaridad, Tríos, 4 niveles de 5
- **Matriz del Destino** — Cálculo de 8 posiciones numerológicas
- **Pináculo** — Rombo de 15 posiciones (A–O) con la ficha completa de cada número: grupo, planeta, palabra clave, punto débil, dones y sombras; exportación a PDF con el rombo, **la línea principal A–D a fondo** (ángel y voz del miedo, dones y sombras) y el resto del rombo en filas de resumen + cierre «en una frase», con el **nombre de la persona impreso** en la cabecera, sin que afecte al cálculo
- **Constelaciones Familiares** — 3 principios (Pertenencia, Orden, Equilibrio), rueda de 7 arcanos con animación, secretos familiares, frases sanadoras
- **Regresiones** — Guía interactiva de regresión
- **Carta del Día** — Banner diario con o sin perfil
- **5 Paletas de Color** — Azul, Rosa, Verde, Naranja, Violeta — con acento dorado fijo (#FFD700)
- **Actualización en App** — Descarga automática de nuevas versiones desde GitHub Releases
- **Seguridad** — API key cifrada con Android Keystore, Network Security Config, R8 ofuscación, release firmado

## Stack

- **Framework:** Flutter 3.29.2
- **Lenguaje:** Dart 3.7+
- **Persistencia:** SQLite (sqflite), SharedPreferences, flutter_secure_storage
- **Imágenes:** 78 cartas unificadas del Tarot de Marseille en `assets/cards/arcano_{0..77}.jpg`
- **IA:** Proveedor genérico compatible con OpenAI (NVIDIA NIM, OpenAI, Together AI, etc.)

## Requisitos

- Flutter SDK (3.27+)
- Dart SDK
- JDK 17+ (para build Android)
- Android SDK (minSdk 23, compileSdk 36)

## Instalación

```bash
git clone https://github.com/juancito8812/arcanos-app.git
cd arcanos-app
flutter pub get
```

## Ejecutar

```bash
flutter run
```

## Build APK

```bash
flutter build apk --release
```

APK firmado en: `build/app/outputs/flutter-apk/app-release.apk`

## Verificar análisis

```bash
flutter analyze
```

## Seguridad

- Release firmado con keystore personal (`upload-keystore.jks`)
- API key almacenada en `flutter_secure_storage` (Android Keystore)
- `network_security_config.xml` — deniega HTTP claro, solo CAs del sistema
- `allowBackup=false`
- R8 con minify + shrink resources activado

## Metodología Línea de Vida

Basado en el manual "Formación de PsicoTarot Personal, Transpersonal y Sistémico Transgeneracional" (Psic. Blanca E. Siso M.) con tabla pitagórica estándar:

1. **YO**: Valor del nombre completo por tabla pitagórica → reducción teosófica (1-22, con 22→0 El Loco)
2. **ELLO**: Suma de dígitos de la fecha → reducción teosófica
3. **MENTE**: Reducción de ELLO (respetando 11/22 como maestros)
4. **REALIZACIÓN**: YO + MENTE → reducción
5. **SÍNTESIS**: Suma de los 4 anteriores → reducción teosófica

## Metodología Pináculo

Sacada del método de Numerana 777 y del formato de casillas `docs/pinaculo/Formato Pinaculo.xlsx`:

| Casilla | Nombre | Fórmula |
|---|---|---|
| A | Karma — «de tu pecho hacia afuera» | mes reducido |
| B | Alma — «de tu pecho hacia adentro» | día reducido |
| C | Vidas pasadas — el árbol genealógico | año reducido |
| D | **Misión** | suma dígito a dígito de la fecha completa: `1+8+0+7+1+9+8+4 = 38 → 11` |
| E | positivo | A + B |
| F | positivo | B + C |
| G | positivo | E + F |
| H | positivo | A + C |
| I | **Intuición positiva** («el angelito») | E + F + G |
| J | **Pareja o complemento** | D + H |
| K | reto | \|A − B\| |
| L | reto | \|B − C\| |
| M | reto | \|K − L\| |
| N | reto mayor | \|A − C\| |
| O | **Intuición negativa** («el diablito») | K + L + M |

Los maestros se sustituyen por su base antes de restar. El **0 solo puede salir en K, L, M, N u O** y significa «todos los retos a la vez».

Regla del método: los maestros **11/22/33 se conservan arriba** del cuadro y **se reducen abajo** (11→2, 22→4, 33→6).

Los textos de cada número y de cada casilla viven en `lib/data/pinnacles_data.dart`, que es **archivo generado**:

```bash
python3 scripts/gen_pin_data.py   # lee docs/pinaculo/numeros.json y reescribe lib/data/pinnacles_data.dart
```

La fuente es el Excel `docs/pinaculo/Formato Pinaculo.xlsx`; si el Excel cambia hay que regenerar en vez de editar el `.dart` a mano.

## Estado

✅ `flutter analyze` — Sin issues

## Repositorio

https://github.com/juancito8812/arcanos-app

Versión actual: 2.8.1+20801
