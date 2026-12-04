# Documentación del proyecto (frontend)

Esta carpeta centraliza la documentación activa y el histórico del frontend.

## Estado del producto (2026-12-04)

- **Play Store producción** live (~20-nov-2026). Soft launch / MVP cerrados.
- Fuente de verdad del estado: [`ESTADO_ACTUAL_APP.md`](ESTADO_ACTUAL_APP.md)
- Cola activa: [SCRUM-187](https://juliovela86.atlassian.net/browse/SCRUM-187)

## Estructura

- `docs/ESTADO_ACTUAL_APP.md`: estado real del frontend y fase del producto.
- `docs/PLAY_RELEASE_SIGNING.md`: firma release / AAB.
- `docs/LOGGING_DEBUG_VS_PRODUCCION.md`: logs debug vs mensajes de usuario en producción.
- `docs/COMPARE_RANKING_UX_SCRUM-121.md`: notas UX comparativa.
- `docs/setup/`: puesta en marcha y troubleshooting (p. ej. Firebase).
- `docs/funcional/`: guías funcionales vigentes.
- `docs/ideas/`: parking / roadmaps (Play roadmap = histórico completado).
- `docs/archive/`: documentación histórica (p. ej. guía APK soft launch).
- Stub `docs/GUIA_APK_SOFT_LAUNCH.md` → apunta al archivo histórico.

## Regla de mantenimiento

1. Todo documento nuevo debe vivir en `docs/`.
2. Si un documento deja de representar el estado actual, moverlo a `docs/archive/` (o añadir banner HISTÓRICO / COMPLETADO).
3. Evitar duplicar guías de la misma funcionalidad en varios ficheros.
4. Tras cambios de fase (MVP → Play → post-prod), actualizar primero `ESTADO_ACTUAL_APP.md` y los tickets Jira enlazados.
