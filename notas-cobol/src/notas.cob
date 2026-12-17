       IDENTIFICATION DIVISION.
       PROGRAM-ID. GESTOR-NOTAS.
      * Gestor de notas de estudiantes (consola) con archivo de texto.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ARCH-ESTUDIANTES ASSIGN TO "estudiantes.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-FS.

       DATA DIVISION.
       FILE SECTION.
       FD  ARCH-ESTUDIANTES.
       01  REG-ESTUDIANTE.
           05 REG-CEDULA      PIC X(10).
           05 REG-NOMBRE      PIC X(30).
           05 REG-NOTA1       PIC 99.
           05 REG-NOTA2       PIC 99.
           05 REG-NOTA3       PIC 99.

       WORKING-STORAGE SECTION.
       01  WS-FS              PIC XX.
       01  WS-OPCION          PIC X.
       01  WS-FIN             PIC X VALUE "N".
           88 FIN-ARCHIVO     VALUE "S".
       01  WS-ENCONTRADO      PIC X VALUE "N".
           88 ENCONTRADO      VALUE "S".
       01  WS-CEDULA-BUSCAR   PIC X(10).
       01  WS-NOTA-TMP        PIC 99.
       01  WS-NOTA-OK         PIC X VALUE "N".
           88 NOTA-VALIDA     VALUE "S".
       01  WS-PROM            PIC 99V99.
       01  WS-PROM-ED         PIC Z9.99.
       01  WS-ESTADO          PIC X(10).
       01  WS-NOTA-MINIMA     PIC 99 VALUE 10.

      * Acumuladores de estadisticas
       01  WS-TOTAL           PIC 9(5) VALUE 0.
       01  WS-SUMA-PROM       PIC 9(7)V99 VALUE 0.
       01  WS-PROM-GRAL       PIC 99V99.
       01  WS-MAX             PIC 99V99 VALUE 0.
       01  WS-MIN             PIC 99V99 VALUE 20.
       01  WS-APROBADOS       PIC 9(5) VALUE 0.
       01  WS-REPROBADOS      PIC 9(5) VALUE 0.
       01  WS-MAX-NOMBRE      PIC X(30).
       01  WS-MIN-NOMBRE      PIC X(30).

       PROCEDURE DIVISION.
       MAIN-LOGIC.
           PERFORM UNTIL WS-OPCION = "0"
               PERFORM MOSTRAR-MENU
               ACCEPT WS-OPCION
               EVALUATE WS-OPCION
                   WHEN "1" PERFORM AGREGAR-ESTUDIANTE
                   WHEN "2" PERFORM LISTAR-ESTUDIANTES
                   WHEN "3" PERFORM BUSCAR-ESTUDIANTE
                   WHEN "4" PERFORM ESTADISTICAS
                   WHEN "0" DISPLAY "Hasta luego."
                   WHEN OTHER DISPLAY "Opcion invalida."
               END-EVALUATE
           END-PERFORM
           STOP RUN.

       MOSTRAR-MENU.
           DISPLAY " "
           DISPLAY "=============================="
           DISPLAY "   GESTOR DE NOTAS (COBOL)"
           DISPLAY "=============================="
           DISPLAY "1. Agregar estudiante"
           DISPLAY "2. Listar estudiantes"
           DISPLAY "3. Buscar por cedula"
           DISPLAY "4. Estadisticas"
           DISPLAY "0. Salir"
           DISPLAY "Opcion: " WITH NO ADVANCING.

       AGREGAR-ESTUDIANTE.
           INITIALIZE REG-ESTUDIANTE
           DISPLAY "Cedula: " WITH NO ADVANCING
           ACCEPT REG-CEDULA
           DISPLAY "Nombre: " WITH NO ADVANCING
           ACCEPT REG-NOMBRE
           PERFORM PEDIR-NOTA
           MOVE WS-NOTA-TMP TO REG-NOTA1
           PERFORM PEDIR-NOTA
           MOVE WS-NOTA-TMP TO REG-NOTA2
           PERFORM PEDIR-NOTA
           MOVE WS-NOTA-TMP TO REG-NOTA3

           OPEN EXTEND ARCH-ESTUDIANTES
           IF WS-FS = "35"
               OPEN OUTPUT ARCH-ESTUDIANTES
           END-IF
           IF WS-FS NOT = "00"
               DISPLAY "Error al abrir el archivo. Estado: " WS-FS
           ELSE
               WRITE REG-ESTUDIANTE
               DISPLAY "Estudiante guardado."
               CLOSE ARCH-ESTUDIANTES
           END-IF.

       PEDIR-NOTA.
           MOVE "N" TO WS-NOTA-OK
           PERFORM UNTIL NOTA-VALIDA
               DISPLAY "Nota (0-20): " WITH NO ADVANCING
               ACCEPT WS-NOTA-TMP
               IF WS-NOTA-TMP >= 0 AND WS-NOTA-TMP <= 20
                   MOVE "S" TO WS-NOTA-OK
               ELSE
                   DISPLAY "Nota fuera de rango, intente de nuevo."
               END-IF
           END-PERFORM.

       CALCULAR-PROMEDIO.
           COMPUTE WS-PROM ROUNDED =
               (REG-NOTA1 + REG-NOTA2 + REG-NOTA3) / 3
           IF WS-PROM >= WS-NOTA-MINIMA
               MOVE "APROBADO" TO WS-ESTADO
           ELSE
               MOVE "REPROBADO" TO WS-ESTADO
           END-IF
           MOVE WS-PROM TO WS-PROM-ED.

       LISTAR-ESTUDIANTES.
           OPEN INPUT ARCH-ESTUDIANTES
           IF WS-FS NOT = "00"
               DISPLAY "No hay estudiantes registrados."
           ELSE
               DISPLAY " "
               DISPLAY "CEDULA     NOMBRE                         N1 N2"
                   " N3 PROM   ESTADO"
               DISPLAY "-----------------------------------------------"
                   "---------------------"
               MOVE "N" TO WS-FIN
               PERFORM UNTIL FIN-ARCHIVO
                   READ ARCH-ESTUDIANTES
                       AT END SET FIN-ARCHIVO TO TRUE
                       NOT AT END
                           PERFORM CALCULAR-PROMEDIO
                           DISPLAY REG-CEDULA " " REG-NOMBRE " "
                                   REG-NOTA1 " " REG-NOTA2 " " REG-NOTA3
                                       " "
                                   WS-PROM-ED " " WS-ESTADO
                   END-READ
               END-PERFORM
               CLOSE ARCH-ESTUDIANTES
           END-IF.

       BUSCAR-ESTUDIANTE.
           DISPLAY "Cedula a buscar: " WITH NO ADVANCING
           ACCEPT WS-CEDULA-BUSCAR
           MOVE "N" TO WS-ENCONTRADO
           OPEN INPUT ARCH-ESTUDIANTES
           IF WS-FS NOT = "00"
               DISPLAY "No hay estudiantes registrados."
           ELSE
               MOVE "N" TO WS-FIN
               PERFORM UNTIL FIN-ARCHIVO OR ENCONTRADO
                   READ ARCH-ESTUDIANTES
                       AT END SET FIN-ARCHIVO TO TRUE
                       NOT AT END
                           IF REG-CEDULA = WS-CEDULA-BUSCAR
                               SET ENCONTRADO TO TRUE
                               PERFORM CALCULAR-PROMEDIO
                               DISPLAY " "
                               DISPLAY "Nombre:   " REG-NOMBRE
                               DISPLAY "Notas:    " REG-NOTA1 " "
                                   REG-NOTA2
                                       " " REG-NOTA3
                               DISPLAY "Promedio: " WS-PROM-ED
                               DISPLAY "Estado:   " WS-ESTADO
                           END-IF
                   END-READ
               END-PERFORM
               CLOSE ARCH-ESTUDIANTES
               IF NOT ENCONTRADO
                   DISPLAY "Estudiante no encontrado."
               END-IF
           END-IF.

       ESTADISTICAS.
           MOVE 0 TO WS-TOTAL WS-SUMA-PROM WS-APROBADOS WS-REPROBADOS
           MOVE 0 TO WS-MAX
           MOVE 20 TO WS-MIN
           OPEN INPUT ARCH-ESTUDIANTES
           IF WS-FS NOT = "00"
               DISPLAY "No hay estudiantes registrados."
           ELSE
               MOVE "N" TO WS-FIN
               PERFORM UNTIL FIN-ARCHIVO
                   READ ARCH-ESTUDIANTES
                       AT END SET FIN-ARCHIVO TO TRUE
                       NOT AT END
                           PERFORM CALCULAR-PROMEDIO
                           ADD 1 TO WS-TOTAL
                           ADD WS-PROM TO WS-SUMA-PROM
                           IF WS-PROM >= WS-NOTA-MINIMA
                               ADD 1 TO WS-APROBADOS
                           ELSE
                               ADD 1 TO WS-REPROBADOS
                           END-IF
                           IF WS-TOTAL = 1 OR WS-PROM > WS-MAX
                               MOVE WS-PROM TO WS-MAX
                               MOVE REG-NOMBRE TO WS-MAX-NOMBRE
                           END-IF
                           IF WS-TOTAL = 1 OR WS-PROM < WS-MIN
                               MOVE WS-PROM TO WS-MIN
                               MOVE REG-NOMBRE TO WS-MIN-NOMBRE
                           END-IF
                   END-READ
               END-PERFORM
               CLOSE ARCH-ESTUDIANTES
               IF WS-TOTAL = 0
                   DISPLAY "No hay estudiantes registrados."
               ELSE
                   COMPUTE WS-PROM-GRAL ROUNDED = WS-SUMA-PROM /
                       WS-TOTAL
                   DISPLAY " "
                   DISPLAY "Total estudiantes: " WS-TOTAL
                   MOVE WS-PROM-GRAL TO WS-PROM-ED
                   DISPLAY "Promedio general:  " WS-PROM-ED
                   DISPLAY "Aprobados:         " WS-APROBADOS
                   DISPLAY "Reprobados:        " WS-REPROBADOS
                   MOVE WS-MAX TO WS-PROM-ED
                   DISPLAY "Mejor promedio:    " WS-PROM-ED " - "
                       WS-MAX-NOMBRE
                   MOVE WS-MIN TO WS-PROM-ED
                   DISPLAY "Peor promedio:     " WS-PROM-ED " - "
                       WS-MIN-NOMBRE
               END-IF
           END-IF.
