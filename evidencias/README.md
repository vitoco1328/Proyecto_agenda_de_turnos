# Evidencias del portafolio AgendaTurnos

Esta carpeta debe contener **evidencia original obtenida en tu ejecución**. No agregues capturas recreadas, salidas de ejemplo ni valores inventados.

## Convención de nombres recomendada

| Archivo | Contenido que debe mostrar |
|---|---|
| `01-pr-build-test.png` | Resumen del workflow activado por Pull Request; build y test exitosos; deploy omitido. |
| `02-main-build-test-deploy.png` | Resumen del workflow activado por push a main; los tres jobs exitosos. |
| `03-local-compose-up-ps.png` | Terminal con `docker compose up -d --build` y `docker compose ps`, incluido el estado/health. |
| `04-portal-principal.png` | Navegador con `http://localhost:8080` visible. |
| `05-verificacion.png` | Navegador con `http://localhost:8080/verificacion.html` y el mensaje técnico. |
| `06-docker-logs.png` | Terminal con `docker logs --timestamps --tail 100 agenda-turnos-web`. |
| `07-stats-m1-m2-m3.png` | Tres bloques de resultados M1, M2 y M3 del script `medir.ps1`. |
| `08-rutas-y-404.png` | Prueba HTTP 200, 200 y 404 y/o su registro real en Nginx. |

## Archivos de datos generados por los scripts

- `stats-mediciones.csv`: el script `scripts/medir.ps1` agrega fecha/hora y los campos de `docker stats` para M1, M2 y M3.
- `docker-logs-rutas.txt`: el script `scripts/prueba-rutas.ps1` conserva los logs consultados después de las pruebas de rutas.

## Criterios de calidad de la evidencia

1. La captura debe permitir identificar el programa, comando, URL o ejecución que se está documentando.
2. El texto de la captura debe ser legible; evita recortes de códigos HTTP, estados de jobs o columnas de métricas.
3. Incluye fecha/hora o identificador de ejecución cuando sea posible.
4. Oculta cualquier dato personal o secreto, pero no alteres el resultado técnico.
5. En el informe, incorpora la figura inmediatamente después del párrafo que la analiza y añade número, título y nota de fuente.
6. Si una evidencia no se obtuvo, deja constancia de que está pendiente; no la reemplaces por una captura de ejemplo.
