# Gestor de Notas en COBOL

Proyecto pequeño en COBOL (GnuCOBOL) para registrar estudiantes con tres notas, calcular promedios y ver estadísticas. Los datos se guardan en `estudiantes.dat` (archivo de texto de longitud fija).

## Funciones

1. Agregar estudiante (cédula, nombre, 3 notas de 0 a 20, con validación)
2. Listar estudiantes con promedio y estado (APROBADO si el promedio es >= 10)
3. Buscar por cédula
4. Estadísticas: total, promedio general, aprobados, reprobados, mejor y peor promedio

## Requisitos

GnuCOBOL 3.x

- Debian/Ubuntu: `sudo apt install gnucobol`
- Fedora: `sudo dnf install gnucobol`
- macOS: `brew install gnucobol`
- Windows: usar WSL con Ubuntu

## Compilar y ejecutar

```bash
make        # compila a bin/notas
make run    # compila y ejecuta
make clean  # borra binario y datos
```

Sin make:

```bash
cobc -x -fixed -o notas src/notas.cob
./notas
```

## Estructura

```
notas-cobol/
├── Makefile
├── README.md
└── src/
    └── notas.cob
```

## Conceptos de COBOL usados

- Las 4 divisiones: IDENTIFICATION, ENVIRONMENT, DATA, PROCEDURE
- Archivos secuenciales (`LINE SEQUENTIAL`) con `FILE STATUS`
- `EVALUATE`, `PERFORM UNTIL`, niveles 88, `COMPUTE ROUNDED`
- Campos de edición numérica (`PIC Z9.99`)

## OpenCobolIDE

El código está en **formato fijo** (columnas 8-72), así que abre sin errores en OpenCobolIDE con la casilla "Free format" desmarcada. Abre `src/notas.cob`, pulsa Compilar y luego Ejecutar.
