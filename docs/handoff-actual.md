# Handoff — PsicoTarot App

## Estado Actual
- Versión: **2.8.0+20800**
- Rama: `master` (PR #1 ya mergeada; rama de trabajo borrada)
- Releases: `v2.8.1` es la última (PDF de Pináculo completo); `2.8.2` en curso (nombre en el PDF + singular)
- Build: `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk`
- Análisis: `flutter analyze` — Sin issues · 65 tests en verde
- Flutter: 3.29.2 · JDK 17
- Release: tag `vX.Y.Z` → workflow `release-automatic.yml` (firma el APK, verifica la huella del certificado y publica el release que consume el auto-update)

## Módulo Pináculo (foco reciente)
- Fuente de verdad del contenido: `docs/pinaculo/Formato Pinaculo.xlsx` + volcado `docs/pinaculo/numeros.json`
- `python3 scripts/gen_pin_data.py` reescribe `lib/data/pinnacles_data.dart` (no editar a mano)
- Cálculo en `lib/services/pinnacles.dart`; UI en `lib/screens/numerology/pinnacles_screen.dart`; PDF en `lib/services/pdf_export_service.dart`
- Casillas: A Karma · B Alma · C Vidas pasadas · D Misión · E/F/G/H línea base positiva · I Intuición positiva · J Pareja · K/L/M/N retos · O Intuición negativa
- Reglas: día, mes y año se reducen por separado; los maestros 11/22/33 se conservan arriba y se reducen abajo (11→2, 22→4, 33→6); el 0 solo sale en K–O y significa «todos los retos a la vez»
- Detalle del método: `docs/numerologia-pinaculos.md`

## Últimos Cambios (commiteados)
- v2.7.2 — arrastre del bead del nav sin zona muerta
- v2.7.0 — rediseño visual tipo Yummy (5 patrones de animación)
- v2.6.0 — segunda pasada del rediseño
- v2.8.1 — PDF de Pináculo completo (rombo + 15 casillas + ficha por número + «en una frase»)
- v2.5.0 — numerología con el método del vídeo (Numerana 777)
- v2.4.1 — auto-actualización desde GitHub Releases

## Funcionalidades Completadas
1. Línea de Vida con tabla pitagórica estándar (A=1..Z=8, Ñ=5), 22→0 El Loco
2. Números personales y Pináculo (15 posiciones A–O) con ficha completa por número
3. Exportación a PDF de Pináculo completo (rombo, 15 casillas, ficha por número, cierre)
4. 5 paletas de color + acento dorado fijo #FFD700
5. Actualización en app desde GitHub Releases (auto-check, banner, diálogo con progreso)
6. Seguridad: release firmado (upload-keystore.jks), API key cifrada, network security config, R8
7. Constelaciones familiares con rueda animada de 7 arcanos

## Issues Conocidos
- 21 pantallas siguen con el estilo visual anterior al rediseño de v2.7.0
- WidgetsBindingObserver en DestinyMatrixScreen (info preexistente: `use_build_context_synchronously`)

## Para Próxima Sesión
1. Migrar las 21 pantallas restantes al estilo nuevo
2. Revisar si el Excel trae más fichas (dones por casilla, textos de pareja) para ampliar `pinnacles_data.dart`
3. Internacionalización (i18n)

## Comandos Útiles
```bash
python3 scripts/gen_pin_data.py     # regenera lib/data/pinnacles_data.dart
flutter analyze
flutter test
flutter build apk --release
git push origin master
git tag vX.Y.Z && git push origin vX.Y.Z   # publica el release
```
