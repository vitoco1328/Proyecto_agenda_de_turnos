# AgendaTurnos — Proyecto de portafolio CI/CD (IACC, Unidad 3)

## 1. Propósito y alcance

AgendaTurnos es un portal web **estático** de información y solicitud demostrativa de horas médicas, publicado por Nginx dentro de un contenedor Docker. El objetivo del portafolio es demostrar un flujo CI/CD reproducible con GitHub Actions, controles automáticos, despliegue de desarrollo simulado y monitoreo básico del contenedor.

**Alcance funcional:** portada informativa, especialidades, horarios ficticios, formulario deshabilitado y una ruta técnica `verificacion.html`. **No incluye** API, base de datos, autenticación, almacenamiento ni integración clínica. No se deben ingresar datos personales reales. El despliegue de GitHub Actions ocurre dentro de un runner efímero y no publica el sitio en infraestructura externa.

## 2. Estructura del repositorio

```text
AgendaTurnos/
├── .github/workflows/ci-cd.yml  # Pipeline build, test y deploy
├── src/
│   ├── index.html               # Portal principal
│   ├── styles.css               # Estilos responsive
│   └── verificacion.html        # Recurso de verificación HTTP
├── nginx/default.conf           # Servidor, access log y 404 real
├── scripts/
│   ├── medir.ps1                # M1/M2/M3 + exportación CSV
│   └── prueba-rutas.ps1         # 200/200/404 + logs con timestamp
├── evidencias/README.md         # Guía para guardar capturas originales
├── Dockerfile                   # Imagen Nginx y healthcheck
├── compose.yaml                # Puerto, healthcheck y rotación de logs
├── .dockerignore
├── .gitignore
├── .env.example
└── README.md
```

## 3. Requisitos del entorno

- Docker Desktop instalado y ejecutándose.
- Docker Compose v2 disponible mediante `docker compose`.
- Git instalado.
- Cuenta de GitHub y permisos para crear un repositorio público.
- PowerShell para ejecutar los scripts incluidos (recomendado Windows PowerShell 5.1 o PowerShell 7+).

Verifica las herramientas:

```powershell
docker --version
docker compose version
git --version
```

## 4. Ejecución local reproducible

Desde PowerShell, cambia al directorio raíz `AgendaTurnos`:

```powershell
# Comprueba la sintaxis y la configuración ya interpolada de Compose.
docker compose config

# Construye la imagen local y crea/inicia el contenedor en segundo plano.
docker compose up -d --build

# Muestra el servicio, su estado, el healthcheck y el puerto publicado.
docker compose ps
```

Espera a que el estado del contenedor muestre `Up` y el healthcheck indique `healthy` (si el primer resultado aparece como `starting`, vuelve a consultar `docker compose ps`). Abre:

- Portal: <http://localhost:8080>
- Ruta técnica: <http://localhost:8080/verificacion.html>

Pruebas desde PowerShell:

```powershell
curl.exe -I http://localhost:8080/
curl.exe -i http://localhost:8080/verificacion.html
curl.exe -i http://localhost:8080/ruta-inexistente
```

Respuestas esperadas: HTTP 200 para `/` y `/verificacion.html`; HTTP 404 para `/ruta-inexistente`. La respuesta 404 es intencional en la prueba negativa: confirma que el servidor no entrega una página válida para un recurso inexistente.

## Organización de las seis respuestas

Cada respuesta está separada y corresponde a un indicador de evaluación. Se recomienda mantener el orden, porque todas utilizan el mismo repositorio y el mismo contenedor AgendaTurnos.

| Respuesta | Pregunta que resuelve | Producto o evidencia central |
|---|---|---|
| 1 | ¿Cómo se diseña y controla el pipeline? | `.github/workflows/ci-cd.yml` comentado y tabla de flujo. |
| 2 | ¿Cómo se construye y despliega el portal? | Aplicación estática, Dockerfile, Compose, PR y push a `main`. |
| 3 | ¿Qué muestran los logs y las métricas? | `docker logs`, `docker stats` y tabla basada en salidas reales. |
| 4 | ¿Cómo se comportan los recursos en tres momentos? | Mediciones M1/M2/M3 y CSV comparativo. |
| 5 | ¿El servicio se comporta de forma estable? | Pruebas HTTP 200/200/404 y análisis de registros. |
| 6 | ¿Qué mejoras se justifican con la evidencia? | Plan priorizado con evidencia, acción, beneficio y verificación. |

## Respuesta 1. Diseño del pipeline CI/CD

El workflow `.github/workflows/ci-cd.yml` se activa por `pull_request` dirigido a `main` y por `push` a `main`. Está separado en tres jobs:

1. **build:** `checkout`, `docker build --pull` e inspección de la imagen creada.
2. **test:** depende de `build`, construye en su runner aislado, inicia Nginx y valida que la página principal responda, que incluya `AgendaTurnos`, que `/verificacion.html` entregue el texto esperado y que una ruta inexistente devuelva 404. Siempre intenta eliminar el contenedor de prueba.
3. **deploy:** depende de `build` y `test`; la condición `github.event_name == 'push' && github.ref == 'refs/heads/main'` excluye pull requests y ramas distintas a `main`. Levanta Docker Compose en el runner, comprueba `healthy`, consulta `/verificacion.html` y ejecuta `docker compose down` al finalizar.

Los jobs usan runners aislados. Por esa razón `test` vuelve a construir la imagen y no depende de la imagen creada en el job `build`. El deploy también construye con Compose dentro de su propio runner. `persist-credentials: false` evita conservar las credenciales del checkout cuando no se necesitan operaciones Git posteriores.

**Condiciones que bloquean el avance:** un error de build impide ejecutar test por `needs`; un error de test impide deploy; y aun con build/test correctos, deploy se omite cuando el evento es un pull request o el push no corresponde a `main`.

## Respuesta 2. Implementación y despliegue controlado

### 6.1 Crear el repositorio

Crea en GitHub un repositorio público llamado `AgendaTurnos`. Si vas a subir esta carpeta ya preparada, no agregues automáticamente otro README ni otros archivos iniciales.

```powershell
git init
git add .
git commit -m "feat: implementa portal AgendaTurnos y pipeline CI/CD"
git branch -M main
git remote add origin https://github.com/USUARIO/AgendaTurnos.git
git push -u origin main
```

Reemplaza `USUARIO` por el usuario real de GitHub. Nunca incluyas tokens, claves o contraseñas en el repositorio ni en el README.

### 6.2 Evidencia del Pull Request

```powershell
git checkout -b feature/validacion-portal
# Realiza un cambio válido pequeño en src/ o README.md.
git add .
git commit -m "docs: amplía documentación de AgendaTurnos"
git push -u origin feature/validacion-portal
```

En GitHub, crea un Pull Request desde `feature/validacion-portal` hacia `main`. En **Actions**, abre la ejecución asociada al PR. El resultado esperado es `build` exitoso, `test` exitoso y `deploy` omitido por condición. Captura el resumen y los steps expandidos.

### 6.3 Evidencia del push a main

Fusiona el Pull Request. La actualización de `main` debe activar el evento `push`. En **Actions**, comprueba que `build`, `test` y `deploy` finalicen exitosamente. En deploy deben aparecer Compose, estado/healthcheck, consulta del endpoint y limpieza. Captura el resumen y el detalle de cada job.

**Importante:** el repositorio y las ejecuciones de Actions deben crearse en tu cuenta. Este paquete no puede afirmar que ya existen resultados remotos. Guarda los enlaces o identificadores reales de las ejecuciones en el informe.

## Respuesta 3. Análisis de logs y métricas del contenedor

Con el servicio activo, ejecuta:

```powershell
# Eventos de acceso y errores enviados a stdout/stderr por la imagen oficial de Nginx.
docker logs --timestamps --tail 100 agenda-turnos-web

# Lectura puntual de consumo y contadores del contenedor.
docker stats --no-stream agenda-turnos-web
```

`docker logs` entrega los registros emitidos por el proceso principal del contenedor. En la imagen oficial de Nginx, los logs de acceso y error se enlazan a stdout/stderr, por lo que Docker puede recogerlos. En `docker stats`, registra CPU %, memoria usada/límite, memoria %, NET I/O, BLOCK I/O y PIDs. La disponibilidad de algunos valores puede variar según Docker Desktop y el sistema operativo; el script registra `N/D (no disponible en esta plataforma)` si `MemPerc` o `PIDs` no se exponen, nunca se estiman. Los campos MemUsage, CPU, NET I/O y BLOCK I/O deben copiarse tal como los informa Docker.

`docker stats --no-stream` es una fotografía del instante de consulta, no un historial. Para comparar tiempos se deben ejecutar lecturas separadas y conservar hora y contexto.

## Respuesta 4. Determinación del desempeño mediante docker stats

Inicia o reconstruye el servicio y, de inmediato, ejecuta:

```powershell
docker compose up -d --build
.\scripts\medir.ps1
```

El script realiza:

- **M1:** lectura justo después del arranque, antes de generar la carga deliberada.
- **M2:** lectura después de completar 20 solicitudes HTTP GET secuenciales a `/`.
- **M3:** lectura después de 60 segundos sin solicitudes adicionales.

Cada lectura se obtiene con `docker stats --no-stream --format '{{json .}}'` y se agrega a `evidencias/stats-mediciones.csv` con hora, CPU, memoria, red, I/O de bloque y PIDs. Conserva el CSV y una captura de la terminal. Las 20 solicitudes son una comprobación ligera, no una prueba de carga concurrente ni una certificación de capacidad.

Para interpretar las diferencias, compara M1/M2/M3. Un aumento puntual inmediatamente después de solicitudes no acredita por sí solo degradación. Busca CPU persistentemente alta, memoria que aumenta sin estabilizarse o cambios anómalos acompañados de errores o lentitud. Tres puntos son insuficientes para establecer una línea base definitiva.

## Respuesta 5. Examen de la estabilidad operativa mediante logs

Ejecuta:

```powershell
.\scripts\prueba-rutas.ps1
```

El script consulta `/` (esperado 200), `/verificacion.html` (esperado 200) y `/ruta-inexistente` (esperado 404). Después extrae los logs con timestamp y los conserva en `evidencias/docker-logs-rutas.txt`.

Diferencia tres niveles en el informe:

1. **Evento observado:** línea real del registro, ruta y código HTTP.
2. **Interpretación:** significado técnico limitado a lo que el registro permite concluir.
3. **Decisión operativa:** mantener observación, repetir prueba o investigar estado/logs.

Un 404 provocado deliberadamente es una respuesta esperada. En cambio, 5xx repetidos, reinicios, fallos del healthcheck, ausencia de respuestas o errores de configuración requieren investigación. Un 404 no debe etiquetarse como indisponibilidad si corresponde a la prueba negativa.

## Respuesta 6. Propuesta de mejoras basada en el monitoreo

El informe incluye mejoras sobre: (1) gates de CI/CD y protección de `main`; (2) verificación de salud y procedimiento de recuperación; (3) gestión, conservación y revisión de logs; y (4) línea base y alertas de recursos. Cada propuesta debe relacionarse con una evidencia obtenida en las actividades 3–5, especificar el cambio, el beneficio esperado y una prueba posterior.

No se debe escribir “CPU alta”, “fuga de memoria” o “degradación” sin valores o patrones reales que lo sustenten. Si las mediciones son estables, la mejora puede ser preventiva y debe identificarse como tal.

## Evidencias del portafolio

Consulta `evidencias/README.md` para nombres recomendados. Integra capturas originales y legibles en el informe, junto con su número, título, nota/fuente y análisis. Deben aparecer, como mínimo, las dos ejecuciones de Actions, salida local de Compose, páginas web, logs y tres mediciones de métricas. No uses imágenes ilustrativas para reemplazar resultados que no se han ejecutado.

## Limpieza y seguridad

```powershell
docker compose down
```

No subas `.env`, tokens, contraseñas, datos personales o datos clínicos. `.env.example` contiene solamente valores de ejemplo no sensibles. La aplicación no almacena solicitudes. Para evitar confusión, no presentes el formulario como funcional ni los horarios como disponibilidad médica real.

## Referencias técnicas

- Docker. (s. f.). *docker container logs*. Docker Docs. https://docs.docker.com/reference/cli/docker/container/logs/
- Docker. (s. f.). *docker container stats*. Docker Docs. https://docs.docker.com/reference/cli/docker/container/stats/
- Docker. (s. f.). *docker compose ps*. Docker Docs. https://docs.docker.com/reference/cli/docker/compose/ps/
- Docker. (s. f.). *docker compose up*. Docker Docs. https://docs.docker.com/reference/cli/docker/compose/up/
- GitHub. (s. f.). *Workflow syntax for GitHub Actions*. GitHub Docs. https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax
