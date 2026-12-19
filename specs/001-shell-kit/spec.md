# Especificación: shell-kit

**Feature ID**: 001-shell-kit  
**Estado**: draft  
**Fecha**: 2026-12-19

## Resumen

Crear un proyecto de skills para que los agentes de OpenCode generen scripts `sh` estables, modulares y fáciles de usar: instaladores, launchers de inicio y utilidades. El usuario no debe escribir comandos largos; los scripts detectan proyectos y ofrecen menús con opciones.

## Problema

Hoy, para instalar `decor-kit` en una app clonada hay que escribir:

```sh
sh /home/victor/skiss/decor-kit/install.sh --to /home/victor/app/omnistock
```

Ese patrón se repite para cualquier app o herramienta. No hay reglas compartidas para detección de proyectos, menús, modo estable sin Node, ni desinstalación.

## Usuarios

- **Usuario final**: quiere `sh run.sh` y elegir en un menú.
- **Agente**: necesita reglas, parámetros y ejemplos para crear estos scripts.
- **Mantenedor**: necesita que el conjunto sea modular y verificable.

## User Stories

### US1 — Menú en lugar de comando largo (P1)

Como usuario, quiero ejecutar un script corto y elegir el proyecto de una lista detectada, para no recordar rutas ni flags.

**Criterios**
- Sin argumentos y con TTY: muestra proyectos detectados y pregunta número.
- Sin TTY: error accionable con `--to`.
- `--list` imprime la lista y termina con 0.
- Atajo positional: `sh install.sh /ruta` equivale a `--to /ruta`.

### US2 — Instalador modular y estable (P1)

Como usuario, quiero instalar un paquete local sin depender de Node para el instalador y poder desinstalar, para usar el paquete incluso si borro el repo.

**Criterios**
- Modo `package` (file:) usa el gestor detectado del proyecto destino.
- Modo `copy` copia runtime a `vendor/<pkg>/` sin PM.
- `--dry-run` no escribe.
- `--uninstall` revierte `package` o `copy`.

### US3 — Reglas y vocabulario para agentes (P1)

Como agente, quiero skills con definiciones, parámetros y reglas, para generar scripts consistentes.

**Criterios**
- Existen skills separadas para arquitectura, parámetros, menús, detección, instalación, seguridad y tests.
- Cada skill referencia al menos un archivo concreto del proyecto.
- La skill de entrada `shell-kit` enruta al resto.

### US4 — Plantillas y ejemplos reales (P2)

Como agente, quiero plantillas y un ejemplo inspirado en `decor-kit`, para copiar y adaptar con cambios mínimos.

**Criterios**
- `templates/` contiene launcher, installer y librería común.
- `examples/` contiene un instalador estilo `decor-kit` y un launcher de inicio.
- Todos pasan `sh -n`.

### US5 — Instalación global del conjunto (P2)

Como usuario, quiero ejecutar `install.sh` del proyecto y usar `@shell-kit-suite` o skills específicas en OpenCode.

**Criterios**
- Copia skills a `~/.config/opencode/skill-libraries/shell-kit/`.
- Crea puntero `~/.config/opencode/skills/shell-kit-suite/SKILL.md`.
- Registra el vault en `~/.config/opencode/opencode.jsonc` sin duplicados.
- Es idempotente y tiene `--uninstall`.

### US6 — Validación reproducible (P3)

Como mantenedor, quiero un `quickstart.md` y checks automáticos, para probar que el sistema funciona.

**Criterios**
- `quickstart.md` describe comandos ejecutables y resultados esperados.
- Los tests usan fixtures temporales bajo `/tmp/opencode`.
- No se usan rutas del usuario final en los contratos.

### US7 — Reinstalación consciente (P2)

Como usuario, quiero que el instalador detecte una instalación previa y me pregunte qué hacer, para no sobrescribir cambios sin querer.

**Criterios**
- Detecta instalación si existe vault, puntero, manifest o entrada en config (incluso instalación parcial).
- Con TTY: menú `1) Reinstalar/actualizar`, `2) Mantener como está`, `3) Desinstalar` (default `2`).
- Sin TTY: no reinstala; implica uso de `--force`, `--keep` o `--uninstall`.
- `--dry-run` respeta la decisión y no modifica nada.
- Dos ejecuciones sin `--force` no duplican entrada en config.

### US8 — Actualizar paquetes locales (P2)

Como usuario, quiero detectar cambios en un paquete local mantenido manualmente y actualizarlo sin publicar en npm ni escribir comandos largos.

**Criterios**
- `--check` compara archivos del origen con el destino y reporta pendientes.
- `--update` aplica solo lo cambiado; con TTY pide confirmación.
- `--dry-run` previsualiza sin escribir.
- `--list` lista instalaciones `vendor/<name>/` detectadas.
- Funciona sin Node (modo `copy`) y con gestor (modo `package`).

## Fuera de alcance

- Publicar paquetes en npm.
- Modificar `decor-kit` u otras apps.
- Agregar soporte a Windows/PowerShell.
- Generar scripts para lenguajes distintos de `sh`.
