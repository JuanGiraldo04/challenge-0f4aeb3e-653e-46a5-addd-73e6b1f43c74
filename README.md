# Optimización de rendimiento en aplicaciones móviles

Como desarrollador de aplicaciones móviles, debes identificar y solucionar problemas de rendimiento en una aplicación Flutter existente. La aplicación, utilizada por un minorista en línea, experimenta problemas de rendimiento como bloqueos de desplazamiento, latencias de inicio y transiciones, e ineficiencias energéticas. Tu objetivo es evaluar y mejorar el uso de CPU, memoria, red y almacenamiento para garantizar un rendimiento óptimo.

## Informacion General

| Campo | Valor |
|-------|-------|
| **Tema** | técnicas básicas de medición de performance en apps |
| **Nivel** | advanced-l1 |
| **Tipo** | practical |
| **Tiempo estimado** | 1 semana |

## Fases del Reto

### Fase 0: Configuración del Proyecto

**Objetivo:** Obtener el proyecto base funcional enviando el Código Base a un asistente de IA, que lo analizará, corregirá errores y generará un ZIP listo para usar.

**Tiempo estimado:** 15-30 minutos

**Instrucciones:**

- Asegúrate de tener instalado para ejecutar el proyecto: Un IDE o editor de código.
- Copia todo el contenido del campo **Código Base** de este reto — incluyendo el texto de instrucciones que aparece al inicio.
- Abre un asistente de IA (Claude en claude.ai, ChatGPT o Gemini — se recomienda Claude), pega el contenido copiado en el chat y envíalo.
- El asistente analizará los archivos, corregirá errores y generará un archivo ZIP descargable. Descárgalo y extráelo en la carpeta donde quieras trabajar.
- Verifica que el proyecto arranca sin errores.

**Entregable:** El proyecto compila/arranca sin errores.

<details>
<summary>Pistas de conocimiento</summary>

- Copia el Código Base completo incluyendo el texto de instrucciones al inicio — esas instrucciones le indican al asistente exactamente qué hacer con los archivos.
- Si el asistente no genera el ZIP automáticamente al terminar el análisis, escríbele: "genera el ZIP ahora".
- Si el proyecto tiene errores al arrancar, comparte el mensaje de error con el mismo asistente para que lo corrija.

</details>

### Fase 1: Identificación de problemas de rendimiento

**Objetivo:** Detectar y documentar los principales problemas de rendimiento en la aplicación.

**Tiempo estimado:** 2 días

**Instrucciones:**

- Analiza la aplicación para identificar bloqueos de desplazamiento, latencias de inicio y transiciones, e ineficiencias energéticas.
- Documenta cada problema detectado, incluyendo su impacto en el rendimiento y posibles causas.

**Entregable:** Documento que detalla los problemas de rendimiento detectados.

<details>
<summary>Pistas de conocimiento</summary>

- Considera el uso de herramientas de profiling para identificar cuellos de botella.
- Evalúa el impacto de cada problema en la experiencia del usuario.

</details>

### Fase 2: Optimización del rendimiento

**Objetivo:** Implementar mejoras para solucionar los problemas de rendimiento identificados.

**Tiempo estimado:** 3 días

**Instrucciones:**

- Propón y aplica soluciones para cada problema de rendimiento documentado en la fase anterior.
- Verifica que las mejoras implementadas no introduzcan nuevos problemas de rendimiento.

**Entregable:** Aplicación optimizada con mejoras de rendimiento implementadas.

<details>
<summary>Pistas de conocimiento</summary>

- Considera técnicas como la optimización de imágenes, la reducción de llamadas a la red y la mejora de la gestión de memoria.
- Evalúa el impacto de las mejoras en el rendimiento general de la aplicación.

</details>

### Fase 3: Validación del rendimiento mejorado

**Objetivo:** Verificar que las mejoras implementadas han resuelto los problemas de rendimiento y no han introducido nuevos problemas.

**Tiempo estimado:** 2 días

**Instrucciones:**

- Realiza pruebas de rendimiento para validar que las mejoras implementadas han resuelto los problemas de rendimiento identificados.
- Documenta los resultados de las pruebas y cualquier problema adicional detectado.

**Entregable:** Reporte de pruebas de rendimiento que valida las mejoras implementadas.

<details>
<summary>Pistas de conocimiento</summary>

- Utiliza herramientas de benchmarking para medir el rendimiento antes y después de las mejoras.
- Evalúa el impacto de las mejoras en la experiencia del usuario.

</details>

## Dimensiones Evaluadas

- **queEs**: ¿Cuáles son las principales métricas de rendimiento en aplicaciones móviles?
- **paraQueSirve**: ¿Por qué es importante medir y optimizar el rendimiento en aplicaciones móviles?
- **comoSeUsa**: ¿Cómo se pueden utilizar herramientas de profiling para identificar problemas de rendimiento?
- **erroresComunes**: ¿Cuáles son los errores comunes al optimizar el rendimiento en aplicaciones móviles?
- **queDecisionesImplica**: ¿Qué decisiones debes tomar al priorizar y solucionar problemas de rendimiento en aplicaciones móviles?

## Criterios de Evaluacion

- Identificar correctamente los problemas de rendimiento en la aplicación.
- Implementar mejoras efectivas para solucionar los problemas de rendimiento.
- Validar que las mejoras implementadas han resuelto los problemas de rendimiento y no han introducido nuevos problemas.

## Como trabajar con un asistente de IA

Hay dos caminos, elegi uno:

- **AGENTS.md** (recomendado) — instrucciones nativas del repo. Abri esta carpeta con tu agente local (Claude Code, Cursor, Codex, Copilot, Gemini) y las carga solo. Sabe que archivos faltan y con que comando se verifica, y completa el scaffold escribiendo en disco.
- **PROMPT_MEJORA.md** — para copiar y pegar en un chat (claude.ai, ChatGPT). Devuelve un ZIP con el proyecto. Sirve si no tenes un agente en el IDE.

Ninguno de los dos resuelve las fases del reto: eso es tu trabajo.

## Verificacion

El proyecto esta listo para trabajar cuando este comando corre sin errores:

```bash
flutter pub get && flutter analyze
```

## Como ejecutarlo

La app consume la API pública de DummyJSON (`https://dummyjson.com`), por lo que no necesita backend propio. Para medir rendimiento hay que correrla en profile y en un dispositivo físico, no en debug ni en emulador:

```bash
flutter pub get
flutter run --profile
```

DevTools se abre con la URL que imprime la terminal. Las mediciones de abajo se hicieron en un Android físico, en profile y con los trackers de widgets desactivados (inflan los tiempos). Para el arranque se usó `--trace-startup`.

## Resultados

Cada cambio salió de una medición en DevTools. Lo que no se pudo medir en el dispositivo se indica.

| Area | Problema | Cambio | Antes | Despues |
|---|---|---|---|---|
| Inicio | `SharedPreferences.getInstance()` con `await` en `main` | Se resuelve de forma perezosa, fuera del primer frame | `timeAfterFrameworkInit` 180 ms | 32 ms |
| Scroll | Imágenes decodificándose al entrar en pantalla (`cacheExtent` de 5 px), spinner animado y fades largos en cada card | `cacheExtent` de 800, placeholder estático, fades de 120 ms | 5 frames rojos de Raster (21 a 37 ms) en scroll rápido | Sin frames rojos |
| Transicion | Fade y slide de pantalla completa en Android | `ZoomPageTransitionsBuilder` | Frames rojos de Raster al entrar y al volver (hasta 96 ms) | Mejoró, sin cifras registradas |
| Red | La lista descargaba todos los campos y las cards la imagen completa | `select` en la consulta y thumbnails en la lista | Lista 30,6 KB, imagen 38 a 63 KB | Lista 10,7 KB, thumbnail 7 a 10 KB (medido con curl) |
| CPU | Una excepción por card en cada build y rebuild de todas las cards al cambiar el carrito | `indexWhere` y `Selector` por producto | Sin medición propia | Sin medición propia |
| Energia | `Timer` periódico del monitor con métricas simuladas | Solo corre en debug | Despertaba cada segundo | No corre en profile ni release |

Memoria: no se encontró fuga. El heap de Dart se mantuvo en unos 10 MB sin tendencia creciente en la ventana medida, con 20 productos cargados.

## Pendiente

- El primer frame sigue con un Raster alto (entre 57 y 153 ms según la corrida). Es el calentamiento del motor, no código de la app.
---

*Reto generado automaticamente por Challenge Generator - Pragma*
