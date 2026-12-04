# gestioncomida_front

Frontend Flutter de **GestionComida / ScanTicket Fresh**: inventario de alimentos, tickets (OCR), caducidades y comparación de precios.

## Estado (2026-12-04)

| Fase | Estado |
| --- | --- |
| MVP / soft launch | Cerrado ([SCRUM-98](https://juliovela86.atlassian.net/browse/SCRUM-98)) |
| Google Play | **Publicada en producción** ([SCRUM-136](https://juliovela86.atlassian.net/browse/SCRUM-136), [SCRUM-54](https://juliovela86.atlassian.net/browse/SCRUM-54)) |
| Trabajo activo | Post-prod ([SCRUM-187](https://juliovela86.atlassian.net/browse/SCRUM-187)) |

Detalle: [`docs/ESTADO_ACTUAL_APP.md`](docs/ESTADO_ACTUAL_APP.md). Versión actual: ver `pubspec.yaml`.

## Funcionalidades principales

- Carga de tickets por imagen, PDF y creación manual.
- Revisión y edición de líneas antes de sincronizar con inventario.
- Inventario por lotes con fechas de caducidad, alertas y papelera.
- Gestión de ubicaciones y catálogo de productos.
- Análisis de precios (resumen, tendencias y comparación por supermercado).
- Notificaciones push y preferencias de usuario.

## Requisitos

- Flutter SDK estable.
- Android Studio o VS Code con plugins de Flutter/Dart.
- Backend de GestionComida disponible (API + Keycloak).

## Configuración rápida

1. Clona el repositorio.
2. Configura URLs de backend y auth (`.env` / `lib/app_config.dart`) según tu entorno.
3. Instala dependencias.

```bash
flutter pub get
```

## Arranque

```bash
flutter run
```

```bash
flutter devices
flutter run -d <device_id>
```

## Stack técnico

- Flutter
- Dio (cliente HTTP)
- Keycloak (OIDC/JWT)
- Firebase Cloud Messaging
- Backend Spring Boot ([GestionComida](https://github.com/juliovela1986/GestionComida))
