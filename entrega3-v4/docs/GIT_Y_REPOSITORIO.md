# Organización Git y entrega del proyecto

## Estructura recomendada

La carpeta raíz `Cozymov_Entrega3` ya contiene:

```text
Cozymov_Entrega3/
├── README.md
├── .gitignore
├── sql/
│   ├── 001_esquema_base.sql
│   ├── 002_datos_semilla.sql
│   ├── 003_integridad_y_reglas.sql
│   ├── 004_funciones_procedimientos_triggers.sql
│   ├── 005_vista_y_roles.sql
│   ├── 006_consultas_negocio.sql
│   ├── 007_evidencia_indice.sql
│   └── 008_historial_ef_opcional.sql
├── pruebas/
│   ├── 00_pruebas_integridad.sql
│   ├── 01_demostracion_transacciones.sql
│   ├── 02_pruebas_funciones_procedimientos_triggers.sql
│   ├── 03–06_concurrencia_*.sql
│   ├── 07_prueba_roles.sql
│   ├── 08_prueba_diagnostico.sql
│   └── 09_prueba_set_null_notificaciones.sql
└── docs/
    ├── DIAGRAMA_EER.mmd / .dot / .svg / .png
    ├── ESQUEMA_RELACIONAL.md
    ├── DICCIONARIO_DATOS.md
    ├── ANALISIS_NORMALIZACION.md
    ├── requisitos, estado y supuestos
    ├── declaración de IA
    └── respaldo/restauración
```

## Flujo Git sugerido

```bash
git init
git add .gitignore README.md sql pruebas docs
git commit -m "chore: estructura inicial de entrega 3"
```

Cada integrante debe realizar aportes verificables con su propia identidad Git. No crear commits ficticios ni cambiar autoría para aparentar participación. Ejemplos de commits separados por tarea:

```bash
git add sql/003_integridad_y_reglas.sql pruebas/00_pruebas_integridad.sql
git commit -m "feat(db): completar reglas de integridad"

git add sql/004_funciones_procedimientos_triggers.sql pruebas/02_pruebas_funciones_procedimientos_triggers.sql
git commit -m "feat(db): agregar procedimientos y triggers"

git add docs/ANALISIS_NORMALIZACION.md docs/DICCIONARIO_DATOS.md
git commit -m "docs(db): documentar normalizacion y diccionario"
```

Antes de marcar la entrega:

```bash
git status
git log --oneline --decorate --all
git tag entrega-final
git push origin --all
git push origin entrega-final
```

El tag debe llamarse exactamente como lo solicite la guía/docente. La guía general usa `entrega-final` como etiqueta para la entrega definitiva.

## Reglas de seguridad del repositorio

- No subir `.env`, contraseñas, tokens, llaves privadas, `.pgpass` ni cadenas de conexión.
- No subir archivos `.dump` o respaldos con datos.
- No subir datos personales reales.
- Revisar `git diff --cached` antes de cada commit.
- Mantener el repositorio como fuente de verdad: todos los scripts y documentos necesarios para reconstruir la base deben estar versionados.
- No editar una migración ya aplicada; agregar otra migración numerada con el cambio posterior.
