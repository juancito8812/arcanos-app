# PsicoTarot App — Contexto para Agentes IA

## Stack
- Flutter 3.27+ / Dart 3.7+ (verificado con Flutter 3.47.7 stable)
- Android: Gradle 8.14.3, AGP 8.11.1, Kotlin 2.2.20, Java 17, minSdk 23, compileSdk/targetSdk 36, NDK 27.0.12077973
- SQLite (sqflite) para persistencia
- flutter_secure_storage para API key
- SharedPreferences para historial y tema
- Navigator 1.0 con rutas push
- Tema: AppTheme (5 paletas, acento dorado #FFD700 fijo)
- IA: Proveedor genérico OpenAI-compatible (NVIDIA NIM, OpenAI, Together AI, etc.)

## Estructura clave

### Modelos
- `lib/models/arcano.dart` — 18 campos: id, numero, nombre, nombreRomano, leyEspiritual, leccionVida, miedoAsociado, descripcionGeneral, arquetipo, elemento, polaridad, valorNuclear, desafio, significadoPosicion, perspectivaTransgeneracional, colorAsociado, nivel, afirmacionSanadora
- `lib/models/arcano_menor.dart` — 7 campos: id, nombre, palo, rango, numero, elemento, significado. rangos: as, 2-10, sota, caballo, reina, rey
- `lib/models/life_line.dart` — LifeLineResult (5 ArcanoPosicion)
- `lib/models/destiny_matrix.dart` — DestinyMatrix (8 DestinyPosition)
- `lib/models/family_member.dart` — 11 campos: id, nombre, relacion, generacion, eventos, fechaNacimiento, fechaEvento, arcanosAsignados, patternsDetectados, sessionId, fecha
- `lib/models/constellation_session.dart` — ConstellationSession con id, fecha, notas, interpretacionIA

### Datos
- `lib/data/arcanos_data.dart` — Lista `allArcanos` (22 items) + `getArcanoByNumero()`
- `lib/data/arcanos_menores_data.dart` — Lista `allArcanosMenores` (56 items, 4 palos x 14)
- `lib/data/pythagorean_table.dart` — Tabla pitagórica estándar A=1..Z=8, Ñ=5. `reduccionTeosofica()` con 22→0
- `lib/data/healing_phrases_data.dart` — 72 frases sanadoras en 3 niveles (familiar, personal, avanzado)
- `lib/data/pinnacles_data.dart` — **archivo generado**: ficha por número (grupo, planeta, palabra clave, punto débil, dones y sombras), nombres y explicación de las 15 posiciones A–O, reto 0. Se regenera con `python3 scripts/gen_pin_data.py` desde `docs/pinaculo/numeros.json` (volcado de `docs/pinaculo/Formato Pinaculo.xlsx`); **no editar a mano**

### Servicios
- `life_line_calculator.dart` — 5 posiciones (YO, ELLO, MENTE, REALIZACION, SINTESIS)
- `destiny_matrix_calculator.dart` — 8 posiciones (day, month, year, essence, talent, challenge1, challenge2, purpose)
- `daily_card_service.dart` — Carta diaria: con perfil usa edad+arcanos, sin perfil es aleatoria
- `database_service.dart` — SQLite con tablas: perfiles, tiradas, regresiones, daily_cards, constellation_members, constellation_sessions
- `update_service.dart` — Check GitHub Releases + download + install con MethodChannel (Kotlin)
- `ai_service.dart` — API key desde flutter_secure_storage, base URL y modelo desde SP
- `theme_provider.dart` — ChangeNotifier con paleta, modo, persistencia en SP
- `constellation_service.dart` — Asignación de arcanos por numerología, detección de patrones transgeneracionales, interpretación IA
- `pinaculos_guardados` (SQLite v5) — consultas guardadas: nombre + fecha, el cuadro se recalcula al abrirlas
- `pinnacles.dart` — Cuadro de Pináculos: 15 posiciones A–O, maestros 11/22/33 arriba y base abajo; expone `base`, `positivo`, `negativo`, `todas`, `porLetra`, `intuicion`, `mision` (= D), `pareja` (= J), `retos` (K–N), `intuicionNegativa` (= O)
- `pdf_export_service.dart` — Exportación a PDF (Pináculo: informe de 9 páginas con nombre opcional en la cabecera)

### Pantallas principales
- `home_screen.dart` — Grid con 6 módulos + Carta del Día + banner de actualización
- `navigation.dart` — Bottom nav: Inicio, Matriz, Arcanos, Ajustes
- `library/arcana_library_screen.dart` — Tabs Mayores (22 grid) / Menores (56 grid) + búsqueda
- `library/arcana_detail_screen.dart` — 7 secciones para mayores
- `library/arcano_menor_detail_screen.dart` — Imagen, nombre, palo, elemento, significado
- `life_line/life_line_input_screen.dart` — Nombre + fecha, guarda perfil en BD
- `life_line/life_line_result_screen.dart` — Muestra 5 arcanos con imágenes
- `numerology/destiny_matrix_screen.dart` — 8 posiciones con imágenes
- `numerology/numerology_hub_screen.dart` — hub con Números Personales y Pináculos
- `numerology/pinnacles_screen.dart` — rombo A–O con `CustomPaint`, ficha por número en pestañas (dones/sombras), campo **Nombre para el informe** (solo sale en el PDF, no entra en el cálculo), leyenda de posiciones y export PDF
- `settings/settings_screen.dart` — Versión, selector de paleta, API key (URL + modelo + key), actualización
- `constellations/constellation_screen.dart` — 6 tabs: Qué es?, 3 Leyes, Genograma, Rueda, Frases, Patrones
- `constellations/tabs/tab_genograma.dart` — Árbol genealógico con 3 generaciones, CRUD de miembros
- `constellations/tabs/tab_rueda.dart` — Rueda de 7 arcanos animada con numerología y persistencia de sesión
- `constellations/tabs/tab_frases.dart` — 72 frases sanadoras en 3 niveles
- `constellations/tabs/tab_patrones.dart` — Patrones transgeneracionales detectados por IA

### Assets
- `assets/cards/arcano_0.jpg` a `arcano_77.jpg` — 78 cartas unificadas del Tarot de Marseille (mixvlad/TarotCards)

## Convenciones
- **Idioma:** Español para todo (código, comentarios, UI, commits)
- **Estilo:** Sin comentarios en código, nombres descriptivos en español
- **Imágenes:** 78 cartas Marseille unificadas en JPG
- **Git:** Commits en español, rama activa `master`, auto-commit tras cada edición
- **APK:** `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk`
- **Análisis:** `flutter analyze` — por defecto trata **infos y warnings como fatales** (`fatal-infos`/`fatal-warnings` = true). Debe quedar en cero issues, porque el CI (`build-apk.yml`) corre `flutter analyze` y falla con cualquiera.
- **Auto-commit:** Tras cada edición de archivo: `git add -A && git commit -m "checkpoint: <descripción>"`
- **Archivos generados:** `lib/data/pinnacles_data.dart` sale de `scripts/gen_pin_data.py` + `docs/pinaculo/Formato Pinaculo.xlsx`. Cualquier cambio de texto/atributos de un número se hace en el Excel o en el generador y se regenera; editar el `.dart` a mano se pierde en la siguiente pasada
- **Flujo de ramas:** rama secundaria → PR a `master` → preview/APK de CI → OK del dueño → merge. El release se publica con tag `vX.Y.Z` (workflow `release-automatic.yml`), no a mano

## Flujo Línea de Vida → Matriz
1. Usuario ingresa nombre+fecha en LifeLineInputScreen
2. Se calcula y guarda en BD (DatabaseService.guardarPerfil)
3. DestinyMatrixScreen lee el primer perfil de BD y calcula matriz
4. DestinyMatrixScreen usa WidgetsBindingObserver para recargar al reanudar

## Deploy
```bash
# 1. Bump version en pubspec.yaml
# 2. Build
flutter build apk --release
# 3. Commit + push
git add -A && git commit -m "checkpoint: bump version X.X.X"
git push origin master
# 4. Release
gh release create vX.X.X "build/app/outputs/flutter-apk/app-release.apk#app-release.apk" --title "vX.X.X" --notes "## vX.X.X%0A%0A### Descripción" --repo juancito8812/arcanos-app
```

## Handoff
Ver `docs/handoff-actual.md` para estado completo.

---
## Anchored Summary (2026-11-28)

### Goal
App de PsicoTarot con línea de vida, matriz de destino, constelaciones familiares (v2), carta diaria, biblioteca de 78 arcanos, IA configurable.

### Estado
- Versión: `2.9.0+20900` (pubspec.yaml)
- Rama: `master`
- Última release: `v2.8.1` (PDF de Pináculo completo)
- Tags: `v2.2.2`, `v2.3.0`, `v2.4.1`, `v2.5.0`, `v2.5.1`, `v2.6.0`, `v2.7.0`, `v2.7.1`, `v2.7.2`, `v2.8.0`, `v2.8.1`

### Progress
- **v2.8.0** — Pináculos usa el `Formato Pinaculo.xlsx`: ficha por número en la UI, nombres de casilla A–O, cálculo corregido (misión = D, pareja = J, 4 retos + intuición negativa) y PDF de 2 páginas. Datos en `lib/data/pinnacles_data.dart`, generados por `scripts/gen_pin_data.py`
- v2.7.x — numerología método Numerana 777, PDF de Pináculos y rediseño visual tipo Yummy (nav con bead arrastrable)
- v2.4.1 — auto-actualización desde GitHub Releases
- v2.2.2 — fix de APK install (MethodChannel → Kotlin, reemplazó OpenFilex que sobreescribía flags)
- Código limpio tras code review + ponytail: sin errores, sin dead code (`FamilyMember` ahora activo)
- Constellation v2 completo: 6 tabs (Qué es?, 3 Leyes, Genograma, Rueda, Frases, Patrones, interpretación IA, Sesiones)
- Healing phrases: 72 frases en 3 niveles
- DatabaseService: 6 tablas (perfiles, tiradas, regresiones, daily_cards, constellation_members, constellation_sessions)
- ConstellationService: asignación de arcanos por numerología, detección de patrones transgeneracionales, interpretación IA
- `FamilyMember` activo (toMap/fromMap; usado por ConstellationService y TabGenograma)

### Commits clave (SHA más reciente primero)
- `ff599ae` — bump version 2.3.0
- `07692ef` — fixes: personalizar() bug, nested Scaffold, AI persistence, Guardar button no-op, input validation
- `dd9c474` — constelaciones v2: genograma, rueda sistémica, frases por capas, patrones, IA, persistencia BD
- `307b3d6` — TabRueda: rueda constelacional animada
- `d2e654f` — TabFrases: secciones expandibles + selector de miembro

### Pendiente
- Migrar las 21 pantallas restantes al estilo visual nuevo (v2.7.0)
- `docs/handoff-actual.md` es el estado vivo; este resumen es histórico

### Conocido
- `build-apk.yml` compila el APK y lo sube como artifact en ramas `fix/**` y `feature/**`; **no crea releases**. El release (APK firmado + verificación de huella) lo publica `release-automatic.yml` con el push de un tag `vX.Y.Z`
- El CI usa `channel: stable` sin pin: cada subida de Flutter stable puede exigir modernizar Gradle/AGP/minSdk
- `flutter build` avisa que el plugin `jni` pide NDK 28.2.13676358 (hoy 27.0.12077973; el build pasa igual)
