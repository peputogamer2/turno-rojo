# Turno Rojo

Simulador político narrativo en español, para Android en vertical. Godot 4.8, GDScript y renderizado de compatibilidad. Versión 0.1.0.

El 30 de diciembre de 2026, la fábrica de Álex Rivera elimina el turno de noche en Detroit. Seis compañeros esperan en la cafetería. La primera decisión define quién regresa al día siguiente.

## Partida

En **Turno** se elige una de tres respuestas. Antes se puede tomar una medida en **Partido**, que pasa a llamarse **Plan** al alcanzar el gobierno. El efecto directo se aplica primero. El cierre de turno añade desgaste, presión política, presupuesto y comercio. Los puntos representan índices del juego. La caja no se mide en dólares y el apoyo no es un sondeo.

- **Barrio y Michigan.** Hay ocho turnos para alcanzar al menos 25 de apoyo y organización. El paso al frente nacional exige 39 de apoyo y 45 de organización. El apoyo se vuelve a medir en el territorio nuevo.
- **Frente nacional.** El partido presenta candidatura presidencial cuando Álex cumple 35 años. Las elecciones de 2040, 2044 y 2048 se resuelven por territorio con un umbral de 270 electores. La simulación se queda con el reparto 2024–2028 y agrega Maine y Nebraska como unidades completas. La sucesión presidencial previa a la candidatura es ficticia.
- **Gobierno y socialismo.** Los ciclos tienen cuatro años. Tras dos mandatos, Álex puede continuar como delegado. Se distingue propiedad social, control efectivo de los trabajadores, producción y bienestar. Para avanzar hacen falta reformas y una base organizada. Una dirección burocratizada puede perder incluso tras socializar las fábricas.
- **Comunas.** El objetivo final exige aprobar la distribución por necesidad y mantener 80 de propiedad social, 65 de control obrero y bienestar, 60 de producción y cuatro socios internacionales durante dos años consecutivos. Hay hasta 16 años de gobierno colectivo.

**Mundo** presenta 16 países y regiones. Cada vínculo transmite el efecto con un año de retraso. Una federación de consejos entra a la red al alcanzar 60 y puede retirarse al caer por debajo. La cooperación repercute en el abastecimiento estadounidense. Por ejemplo, Chile transmite cambios a Brasil, China y Australia. Los consejos de cada país representan movimientos y organizaciones ficticias, no su gobierno real.

**Diario** guarda las decisiones y sus consecuencias. El archivo local se escribe tras cada acción y se recupera al iniciar la aplicación. El menú permite reiniciar la campaña. El APK funciona sin conexión y sin cuentas.

## Alcance histórico

El enfoque es marxista-leninista. La vía jugable combina organización obrera, partido, alianza nacional, acceso electoral al gobierno y transformación de las relaciones de producción. El desenlace comunista es una condición de victoria definida por el diseño. La simulación no predice la viabilidad histórica de una revolución.

**Archivo** contiene un corte documental del 30 de diciembre de 2026 y 630 registros consultables. Hay 441 entradas de la Cámara, incluidas delegaciones y cuatro vacantes identificadas, 100 del Senado, 23 del Ejecutivo, 9 de la Corte Suprema, 55 gobernaciones y dos alcaldías. Es una selección de instituciones, sin pretensión de incluir cada cargo estatal o local. Son registros de referencia, sin conductas, votos o citas inventadas para sus titulares. Los personajes, conflictos, índices regionales, elecciones posteriores, instituciones agregadas y relaciones causales del juego son ficción.

### Fuentes del escenario

- [Casa Blanca](https://www.whitehouse.gov/administration/cabinet/), [Cámara de Representantes](https://www.house.gov/representatives), [liderazgo de la Cámara](https://www.house.gov/leadership), [Senado](https://www.senate.gov/senators/index.htm), [liderazgo del Senado](https://www.senate.gov/senators/leadership.htm), [Corte Suprema](https://www.supremecourt.gov/about/biographies.aspx) y [National Governors Association](https://www.nga.org/governors/). Los directorios enlazados pueden cambiar tras el corte.
- [Detroit](https://detroitmi.gov/government/mayors-office/mayor) y [Nueva York](https://www.nyc.gov/mayors-office).
- [Resultados legislativos, AP](https://apnews.com/article/f126e12e05b579a327b98481c0ae2226) y [elección de la jefatura demócrata del Senado, AP](https://apnews.com/article/cd7901af20eab71fd9a282c3a7d665c4).
- [Gallup, actitudes hacia el socialismo](https://news.gallup.com/poll/714653/socialism-positive-rating-tops-first-time), [Pew Research Center, noticias en TikTok](https://www.pewresearch.org/short-reads/2026/10/19/1-in-5-americans-regularly-get-news-on-tiktok/) y [Reserva Federal, 9 de diciembre](https://www.federalreserve.gov/newsevents/pressreleases/monetary20261209a.htm).
- Reuters sobre [las tensiones en la derecha](https://www.reuters.com/world/us/republicans-confront-their-gen-z-problem-conservative-youth-summit-2026-12-17/), [la tregua comercial con China](https://www.reuters.com/world/china/trump-says-us-will-extend-trade-truce-with-china-2026-12-10/), [los controles sobre chips](https://www.reuters.com/world/us/trump-says-he-will-let-export-control-bill-become-law-without-his-signature-2026-12-27/) y [las relaciones con Israel](https://www.reuters.com/world/us/israeli-pm-eisenkot-speaks-with-top-democrats-jeffries-schumer-reset-ties-2026-12-25/).
- Archivos Nacionales de EE. UU. sobre [requisitos presidenciales](https://www.archives.gov/founding-docs/constitution-transcript), [mandatos](https://www.archives.gov/founding-docs/amendments-11-27) y [asignación de electores](https://www.archives.gov/electoral-college/allocation).

## Ejecución y pruebas

Importa `project.godot` en Godot 4.8 y usa F6 sobre `main.tscn` o F5 en el proyecto. Con el ejecutable de Godot en el PATH, desde la raíz se pueden ejecutar los siguientes comandos.

```sh
godot --headless --import
godot --headless --script res://tests/sim.gd
godot --headless --script res://tests/network.gd
```

La primera prueba ejecuta 240 partidas con dos políticas de decisión. La segunda comprueba el contenido, las opciones sin costo, la propagación diferida y la reversión de una onda internacional. El porcentaje de victorias en las pruebas no estima la dificultad para jugadores reales.

Para [exportar a Android](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html), instala las plantillas 4.8, configura el JDK, Android SDK y la clave de depuración en el editor. Crea la carpeta `build` y aplica el preset Android.

```sh
godot --headless --export-debug Android build/Turno-Rojo.apk
```

La clave de firma se mantiene fuera del repositorio. El APK de prueba no está preparado para distribución en Google Play.

## Archivos

- `game/simulation.gd` implementa calendario, progresión, elecciones, guardado y finales.
- `game/world.gd` contiene el modelo internacional y los territorios electorales.
- `game/events.gd` contiene 52 escenas y 156 opciones, con antecedentes que abren ramas.
- `game/roster.gd` y `game/archive.gd` mantienen por separado los datos documentales.
- `game/main.gd` y `game/press.gd` componen los controles adaptables, las tarjetas y los informes.
- `art/` contiene dos ilustraciones originales generadas para esta historia y los iconos vectoriales propios.
