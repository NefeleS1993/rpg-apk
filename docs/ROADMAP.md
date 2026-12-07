# PROJECT AETHER — Hoja de ruta

## MVP (TASK 001) — etapas

| Etapa | Contenido | Estado |
|---|---|---|
| 1. Fundamentos | Proyecto Godot (Mobile, horizontal), carpetas, entrada, datos de armas, fusión atómica, tests headless | ✅ |
| 2. Arena y jugador | Arena decorada con límites, caballero, cámara isométrica ortográfica, joystick + WASD | ✅ |
| 3. Combate | Esquiva con resistencia e invulnerabilidad, ataque automático en arco, slime con telegrafía | ✅ |
| 4. Interfaz y efectos | HUD (vida, resistencia, nivel/XP, botón de esquiva, barras de enemigos), VFX, hitstop | ✅ |
| 5. Android | Plantillas de exportación, JDK 17 + Android SDK, `export_presets.cfg`, prueba en dispositivo real y medición de FPS | ⏳ siguiente |

## Después del MVP (orden propuesto)

1. **Arte definitivo de la arena**: sustituir los modelos provisionales por packs CC0 (ver `ASSETS.md`),
   animaciones esqueléticas con `AnimationTree`.
2. **Audio**: golpes, esquiva, muerte de slime, música ambiente.
3. **Inventario y equipamiento**: UI sobre `WeaponInventory`, cambio de arma en `Equipment`.
4. **Mejora y fusión**: UI sobre `WeaponUpgrade` y `WeaponFusion` (la lógica ya existe y está testeada).
   Requiere un `Wallet` (oro y materiales).
5. **Guardado local**: `WeaponInstance` ya es `Resource`; serializar inventario + progreso.
6. **Habilidades especiales**: botón(es) adicionales junto a la esquiva.
7. **Nuevos enemigos** (arquero, carga) y oleadas; después mazmorras y regiones.
