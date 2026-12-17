# Ayuda — Nombre y tipo de ubicaciones (SCRUM-210)

Texto orientado a usuarios (también base para vídeo YouTube / FAQ in-app).

## En una frase

El **Nombre** es único. El **Tipo** es una etiqueta libre (zona o grupo).

## Cómo pensarlo

| Campo | Qué poner | ¿Único? |
|-------|-----------|---------|
| **Nombre** | Lo que identifica el sitio en la lista | Sí |
| **Tipo** | Zona o “carpeta” lógica (Nevera, Cocina…) | No |

No hay jerarquía padre/hijo todavía: no es “Nevera → cajón dentro”. Son ubicaciones planas.

## Ejemplo: nevera con cajones

| Nombre (único) | Tipo |
|----------------|------|
| Nevera | Cocina |
| Cajón 1 | Nevera |
| Cajón 2 | Nevera |

En la lista verás el nombre en grande y el tipo debajo.

## Qué no funciona

- Dos ubicaciones con Nombre `Nevera` (aunque el Tipo sea distinto: Cocina vs Cajón).
- Usar Tipo para “inventar” un segundo Nevera.

## Mensaje de la app

Si repites un nombre: *«Ya existe una ubicación llamada '…'. Elige otro nombre (la unicidad es por nombre, no por tipo).»*

## Dónde está en la app

- Gestionar ubicaciones → icono **?** en la barra / enlace en el diálogo crear-editar.
- Ajustes → **Ayuda: ubicaciones**.

## Futuro (fuera de scope)

Jerarquía real (Nevera con cajones hijos) → spike [SCRUM-197](https://juliovela86.atlassian.net/browse/SCRUM-197).
