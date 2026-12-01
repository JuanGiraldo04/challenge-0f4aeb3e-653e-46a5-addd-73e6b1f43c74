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

## Fase 1: Problemas detectados

Mediciones en un Android físico, modo profile, con DevTools (Performance, Memory) y `--trace-startup`. Un frame cuenta como jank si pasa de 16,7 ms. En una corrida inicial en debug con los trackers de widgets activos apareció un frame de UI de unos 600 ms; era un artefacto de ese modo y no se usó.

| Area | Síntoma medido | Impacto en el usuario | Causa probable |
|---|---|---|---|
| Inicio | `timeAfterFrameworkInit` de 180 ms y `timeToFirstFrame` de 340 ms | La primera pantalla tarda en aparecer | `main` espera `SharedPreferences.getInstance()` (84 ms) antes de `runApp`, y la primera pantalla no lo necesita |
| Scroll | Con scroll rápido, 5 frames de Raster entre 21 y 37 ms (frames 85, 86, 87, 90 y 107); con scroll lento ninguno. Coinciden con la entrada de imágenes nuevas | Tirones al desplazarse rápido | `cacheExtent` de 5 px, así que nada se prepara fuera de pantalla y las imágenes se decodifican al entrar en viewport. Además, un spinner animado por card y fades de 500 ms de entrada y 1000 ms de salida |
| Transición | Al abrir un detalle, 6 frames de Raster entre 21 y 96 ms; jank también al volver y, con menos frames, al re-entrar | La navegación lista a detalle se siente brusca | `FadeUpwardsPageTransitionsBuilder` compone la pantalla completa en cada frame. Es una hipótesis: no se aisló contra la imagen grande del detalle |
| Red | Lista de 20 productos: 30,6 KB. Imágenes de card: 38 a 63 KB | Más datos y más decodificación por card | La consulta trae todos los campos (reviews, dimensions, meta) y la card usa `images[0]` en lugar del thumbnail. Medido con `curl`, no en el dispositivo |
| CPU | Sin medición propia | Trabajo de más en cada build de card | `getQuantityForProduct` lanza y captura una excepción por cada card que no está en el carrito, y cada card escucha todo el `CartViewModel` con `Consumer`. Hallado leyendo el código |
| Energía | Sin medición de batería | Despierta la CPU sin necesidad | `PerformanceMonitor` programa un `Timer` cada segundo con métricas simuladas (fórmulas sobre el reloj) |
| Almacenamiento | Sin medición | Escritura extra en disco por cada refresh | `last_cache_update` se escribe dos veces con tipos distintos (`int` en el repositorio, `String` en el data source) |
| Memoria | Heap de Dart de unos 10 MB, plano en la ventana medida, con 20 productos | Ninguno | No se encontró fuga |
| Primer frame | Raster de 57 a 153 ms según la corrida | Un tirón al abrir la app | Calentamiento del motor (shaders y primer render). No es código de la app |

## Fase 2: Optimizaciones

| Area | Cambio | Archivos |
|---|---|---|
| Inicio | `main` ya no espera `SharedPreferences`: pasa un `Future` a los repositorios, que lo resuelven al acceder a disco. El carrito se carga de disco en su primera operación | `main.dart`, `cart_repository_impl.dart`, `local_cache_datasource.dart` |
| Scroll | `cacheExtent` de 800, placeholder estático, fades de 120 ms de entrada y 0 de salida, y se quitó el `Stopwatch` del `build` de la card | `app_constants.dart`, `product_card.dart` |
| Transición | `ZoomPageTransitionsBuilder` en Android | `app_theme.dart` |
| Red | Parámetro `select` en la consulta, thumbnail como `imageUrl` en la lista y la imagen completa solo en el detalle | `product_remote_datasource.dart`, `product_detail_screen.dart` |
| CPU | `indexWhere` en lugar de `firstWhere` con excepción, y un `Selector` por producto en el botón de carrito | `cart_viewmodel.dart`, `product_viewmodel.dart`, `product_card.dart` |
| Energía | El monitor solo corre en debug (`kDebugMode`) | `app_constants.dart`, `performance_monitor.dart` |
| Almacenamiento | El data source es el único que escribe `last_cache_update`; el repositorio valida con `isCacheValid` | `product_repository_impl.dart` |

Los cambios de scroll se aplicaron juntos, así que la mejora no se atribuye a uno solo.

## Fase 3: Validación

Misma metodología que en la Fase 1: profile, dispositivo físico y sin trackers.

| Area | Antes | Después |
|---|---|---|
| Inicio | `timeAfterFrameworkInit` 180 ms, `timeToFirstFrame` 340 ms | 32 ms y 192 ms |
| Scroll | 5 frames rojos de Raster (21 a 37 ms) en scroll rápido | Sin frames rojos, en arranque en frío y en caliente |
| Transición | 6 frames rojos de Raster al entrar (hasta 96 ms) | Mejoró según la medición en el dispositivo; no se registraron las cifras |
| Red | Lista 30,6 KB; imagen 38 a 63 KB | Lista 10,7 KB; thumbnail 7 a 10 KB (con `curl`) |
| CPU | Sin medición | Sin medición |
| Energía | Timer cada segundo | No corre en profile ni release; sin medición de batería |
| Almacenamiento | Dos escrituras de la misma clave | Una; sin medición |

`flutter analyze` pasa sin issues y los 66 tests de `test/performance` pasan.

## Pendiente

- El Raster del primer frame sigue alto. Es el calentamiento del motor.
- El carrito no tiene acceso desde la UI, y la búsqueda y los filtros son marcadores sin implementar.

---

*Reto generado automaticamente por Challenge Generator - Pragma*
