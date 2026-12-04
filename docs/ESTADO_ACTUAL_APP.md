# Estado actual de la app (frontend)

Fecha de referencia: **2026-12-04**

## Fase del producto

| Hito | Estado | Ref. |
| --- | --- | --- |
| MVP / soft launch amigos | **Cerrado** | [SCRUM-98](https://juliovela86.atlassian.net/browse/SCRUM-98) |
| Ratificación Google + Play Store | **Producción live** (~20-nov-2026) | [SCRUM-136](https://juliovela86.atlassian.net/browse/SCRUM-136), [SCRUM-54](https://juliovela86.atlassian.net/browse/SCRUM-54) |
| Trabajo activo | Cola **post-prod** | [SCRUM-187](https://juliovela86.atlassian.net/browse/SCRUM-187) |
| Freemium / ads | Pendiente de tracción | [SCRUM-137](https://juliovela86.atlassian.net/browse/SCRUM-137) |

- App publicada en Google Play (gratis, sin AdMob/IAP en v1).
- Distribución principal: **Play Store** (ya no soft-launch por APK sideload).
- Versión app (`pubspec.yaml`): `1.0.9+11` (bump reciente: pills caducidad, SCRUM-193).

## Contexto de despliegue

- Backend en VPS / OVH (`api-gestioncomida.duckdns.org`).
- Auth Keycloak (`auth-gestioncomida.duckdns.org`).
- Desarrollo local del frontend puede apuntar al backend remoto.
- Firma release: `docs/PLAY_RELEASE_SIGNING.md`.

## Funcionalidades implementadas

- Autenticación con Keycloak (login WebView + refresco de token).
- Procesamiento de tickets por imagen, PDF y creación manual.
- Validación de ticket (edición / borrado / alta de líneas, sync).
- Inventario (productos, lotes, caducidad/alerta, stock).
- Ubicaciones (CRUD + selección al procesar ticket).
- Caducidades (próximos/caducados, gestor de fechas).
- Notificaciones in-app + FCM (registro token, foreground/background).
- Lista de la compra y catálogo.
- Comparativa de precios por supermercado (preferencias zona/supers).
- Extra: estadísticas, modo oscuro, multiidioma (es, en, ca, eu, gl).

## Navegación principal

En `lib/screens/main_navigation_screen.dart`:

- Home · Inventario · Tickets · Compras · Más

## Documentación histórica

- Soft launch APK (amigos): `docs/archive/GUIA_APK_SOFT_LAUNCH.md` — **histórico**.
- Roadmap Play (plan de lanzamiento): `docs/ideas/ROADMAP_DESPLIEGUE_PLAY_STORE.md` — **completado**.
- Ideas aparcadas: `docs/ideas/POST_MVP_PARKING_LOT_2026-11-11.md` · [SCRUM-177](https://juliovela86.atlassian.net/browse/SCRUM-177).

## Siguiente foco

Priorizar la cola **post-prod** ([SCRUM-187](https://juliovela86.atlassian.net/browse/SCRUM-187)): UX/notificaciones, estabilidad, spikes de producto. No reabrir trabajo de validación MVP.
