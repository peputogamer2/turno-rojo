extends RefCounted
# Fase, tema, título, escena, antecedente, opciones [acción, cambios, resultado, memoria]
const CARDS = [
	[0, "FÁBRICA", "Se acaba el turno de noche", "Eres Álex, obrero comunista en la Detroit de Trump. Tu fábrica elimina el turno nocturno. Seis compañeros te esperan en la cafetería.", "", [
		["Convocar una asamblea",{"org":9,"ap":5,"caja":-6},"A las seis llega el último bus. Veintitrés personas se quedan y eligen a dos delegados.","comite"],
		["Contarlo en TikTok",{"red":22,"ap":7,"pol":7},"El clip sale de Michigan. Hay miles de respuestas, pero en la cafetería solo quedan dos personas.","viral"],
		["Abrir una caja de resistencia",{"caja":16,"org":5,"ap":2},"Una jubilada deja el primer billete. El grupo paga el transporte de quienes perdieron el turno.","fondo"],
	]],
	[0, "ALQUILER", "La carta bajo la puerta", "A Mara, tu compañera de piso, le suben el alquiler. La asociación de vecinos acepta ayuda, pero teme perder socios si aparece la bandera roja.", "", [
		["Respaldar a los inquilinos",{"ap":8,"org":3,"caja":-9},"El propietario acepta revisar tres contratos. La asociación sigue siendo independiente.",""],
		["Organizar una cooperativa",{"org":8,"caja":-12,"ap":4},"Doce familias reúnen un primer depósito. Comprar el edificio aún queda lejos.",""],
		["Trabajar horas extra",{"caja":18,"ap":-2,"org":-2},"Pagas este mes. Mara preside sola la reunión y pide que nadie hable en su nombre.",""],
	]],
	[0, "MEMORIA", "La palabra prohibida", "El padre de un compañero huyó de un gobierno comunista. Te pregunta ante todos qué impediría que el partido decidiera por él.", "", [
		["Proponer delegados revocables",{"ap":7,"org":5,"pol":-4},"Se aprueba un derecho de revocación. Los delegados deberán rendir cuentas cada mes.","revoca"],
		["Defender el partido de vanguardia",{"org":10,"pol":8,"ap":-2},"El núcleo sale más unido. Tres familias abandonan la reunión antes de la votación.",""],
		["Invitarlo a narrar su historia",{"pol":-10,"ap":6,"red":4},"El taller acaba tarde. No cambia de opinión, pero vuelve con su hija al siguiente debate.",""],
	]],
	[0, "SALUD", "La factura de Leon", "Leon se lastimó la muñeca. Su seguro rechazó la rehabilitación y la empresa lo cambió de puesto. La colecta compite con el arriendo del local.", "", [
		["Cubrir la rehabilitación",{"ap":10,"caja":-14,"org":3},"Leon vuelve a trabajar. El fondo no alcanzará para otro caso igual.",""],
		["Negociar un fondo sindical",{"org":7,"ap":5,"caja":-5},"La plantilla aprueba una cuota. Hay dinero para emergencias y menos para el periódico.",""],
		["Pedir una segunda revisión",{"caja":6,"ap":2,"pol":-3},"El reclamo reduce la deuda, aunque la familia aún vende el auto.",""],
	]],
	[0, "COMUNIDAD", "Domingo en el comedor", "La iglesia del barrio ofrece su cocina. Una parte del colectivo considera que el materialismo y el trabajo con creyentes son incompatibles.", "", [
		["Compartir la cocina",{"ap":8,"caja":7,"pol":-5},"Cocinan juntos sin exigir afiliación. Los turnos de limpieza quedan en manos del barrio.",""],
		["Montar un comedor obrero",{"org":8,"ap":5,"caja":-10},"El comedor reúne a tres talleres. Cada semana hay que conseguir alimentos.",""],
		["Debatir el programa laico",{"red":11,"pol":6,"org":5},"El debate se transmite en directo. La cocina sigue vacía.",""],
	]],
	[0, "VIDA PERSONAL", "Otro cumpleaños sin verte", "Tu hermano dejó dos mensajes. El grupo necesita cerrar las cuentas y tu familia ya puso un plato para ti en la mesa.", "", [
		["Delegar las cuentas",{"org":6,"pol":-4,"caja":-3},"Nina encuentra dos errores y propone rotar la tesorería. Alcanzas el postre.",""],
		["Hacer un turno pagado",{"caja":19,"org":-3},"La caja se recupera. Tu hermano te guarda un trozo de pastel.",""],
		["Invitar a todos a cenar",{"ap":6,"org":3,"caja":-7},"Dos vecinos se apuntan a repartir el boletín. Tu hermano te pide un día sin política.",""],
	]],
	[0, "PRENSA LOCAL", "La portada del viernes", "Un diario de Detroit te presenta como una amenaza al pequeño comercio. Una ferretera que conoce a tu madre quiere hablar en la próxima reunión.", "", [
		["Distinguir tienda y monopolio",{"ap":8,"pol":-5,"red":4},"La ferretera explica a quién le paga intereses. El debate cambia de tema.",""],
		["Publicar las cuentas",{"org":5,"ap":5,"caja":5},"Las cuotas vuelven a crecer y el local paga su primera impresora.",""],
		["Responder con una parodia",{"red":23,"pol":11,"der":5},"El video vuela. Un canal de extrema derecha difunde la versión sin remate.",""],
	]],
	[1, "MICHIGAN", "Una bandera en Flint", "Tres sindicatos quieren coordinarse con Detroit. Uno exige autonomía. Otro propone un partido comunista con una sola dirección estatal.", "", [
		["Fundar el partido",{"org":10,"pol":7,"ap":4},"El congreso vota una dirección común. Las secciones locales piden límites al mandato.","partido"],
		["Federar las secciones",{"ap":8,"org":5,"caja":-7},"Flint y Detroit comparten imprenta. Cada ciudad elige su delegación.",""],
		["Compartir solo la caja",{"caja":18,"org":3,"ap":-1},"La red aprende a administrar cuotas antes de acordar un programa.",""],
	]],
	[1, "AUTOMÓVIL", "Baterías al otro lado del río", "Una planta amenaza con trasladar producción a Canadá. El sindicato de Windsor propone negociar un mismo piso salarial a ambos lados del puente.", "", [
		["Aceptar el convenio binacional",{"org":9,"ap":3,"caja":-7,"ca":12},"La primera reunión cruza el río. La empresa ya no consigue enfrentar a los dos turnos.",""],
		["Pedir compras estatales locales",{"ap":8,"ca":-7,"pol":5},"El pedido salva empleos a corto plazo. Windsor pierde un contrato.",""],
		["Crear una bolsa de empleo",{"caja":10,"ap":3,"org":3},"Los talleres pequeños contratan a varios despedidos, con salarios desiguales.",""],
	]],
	[1, "EXTREMA DERECHA", "La radio del condado", "Un locutor nacionalista culpa a los migrantes por el cierre de una fundición. En el sindicato hay trabajadores que comparten el diagnóstico.", "", [
		["Mostrar la cadena de propiedad",{"ap":6,"der":-8,"red":6},"Los vecinos ven por primera vez las cuentas de la matriz y el destino de los dividendos.",""],
		["Convocar a ambos turnos",{"org":7,"pol":-7,"caja":-6},"Se acuerda un salario común para el personal contratado y el subcontratado.",""],
		["Entrar al duelo televisivo",{"red":24,"pol":14,"der":7},"El canal gana anunciantes. Ambos fragmentos circulan como si fueran debates distintos.",""],
	]],
	[1, "ARMAS", "Un pueblo dividido", "Una cooperativa rural pierde el local donde se reúne. El único salón disponible es el de un club de tiro. Hay familias que no se sienten seguras allí.", "", [
		["Pactar una reunión sin armas",{"ap":7,"pol":-7,"der":-3},"El club acepta. Una enfermera y un mecánico terminan organizando el transporte de vuelta.",""],
		["Alquilar una biblioteca",{"org":6,"caja":-9,"ap":5},"Llegan familias nuevas. Varios socios rurales se quedan sin vehículo para viajar.",""],
		["Hacer una sesión a distancia",{"red":12,"caja":5,"org":-2},"Ganas audiencia en la ciudad. La mala conexión deja fuera a dos pueblos.",""],
	]],
	[1, "UNIVERSIDAD", "La guerra entra al campus", "Una asamblea pide que la universidad publique sus inversiones en empresas militares. Palestinos y judíos del campus denuncian amenazas distintas.", "", [
		["Exigir transparencia y protección",{"ap":7,"pol":-5,"ps":7},"Se publica la cartera. El consejo distingue entre la crítica a un gobierno y la hostilidad a una comunidad.",""],
		["Respaldar la desinversión",{"org":8,"pol":8,"ps":10,"il":-4},"La cuestión pasa a votación. Se rompe la coalición con parte del consejo.",""],
		["Financiar asesoría estudiantil",{"caja":-8,"ap":6,"org":4},"Se tramitan denuncias con garantías. Las inversiones siguen sin publicarse.",""],
	]],
	[1, "AGRICULTURA", "Leche por debajo del costo", "Los productores de la península venden a pérdida mientras la distribuidora anuncia beneficios récord. Piden apoyo a los trabajadores de la ciudad.", "", [
		["Unir cooperativas de consumo",{"org":7,"ap":7,"caja":-10},"Dos escuelas compran sin intermediario. La próxima prueba será el invierno.",""],
		["Negociar un precio mínimo",{"ap":6,"org":4,"pol":3},"Los productores celebran. Los comedores preguntan quién cubrirá la diferencia.",""],
		["Vender en la feria sindical",{"caja":14,"ap":4},"La feria paga una camioneta compartida. La cadena mantiene sus contratos.",""],
	]],
	[1, "DERECHOS", "Salud reproductiva", "La red de clínicas pide transporte para pacientes de zonas rurales. Dos delegados religiosos amenazan con salir si el partido financia el servicio.", "", [
		["Financiar los trayectos",{"ap":7,"org":5,"caja":-11,"pol":5},"Las primeras citas se cumplen. Los delegados presentan una moción de disenso.",""],
		["Abrir la ruta a toda consulta",{"ap":8,"pol":-5,"caja":-8},"La ruta sanitaria incluye a las clínicas. El primer autobús sale lleno.",""],
		["Dejarlo a cada sección",{"caja":5,"org":-3,"pol":5},"Los servicios quedan desiguales. Dos pueblos no logran pagar el viaje.",""],
	]],
	[1, "PODER LOCAL", "El contrato del agua", "Una firma privada ofrece reparar tuberías a cambio de treinta años de concesión. En el ayuntamiento apenas quedan fondos.", "", [
		["Auditar el contrato en público",{"ap":7,"red":8,"org":3},"Aparecen aumentos de tarifa que no figuraban en el folleto.",""],
		["Crear una brigada municipal",{"org":9,"caja":-9,"ap":5},"El ayuntamiento recupera conocimiento técnico, pero las reparaciones tardarán.",""],
		["Aceptar un contrato corto",{"caja":12,"ap":4,"org":-2},"El agua vuelve primero a los barrios más densos. La firma retiene los planos.",""],
	]],
	[0, "TIKTOK", "Un millón de miradas", "Leon aparece de fondo en tu video viral. No quería que su jefe lo reconociera. Borrarlo ahora significa perder buena parte de la audiencia.", "viral", [
		["Retirarlo y pedir disculpas",{"red":-12,"org":9,"pol":-6},"Leon vuelve a la mesa. En adelante el grupo pide permiso antes de grabar.",""],
		["Subir una versión editada",{"red":8,"ap":4,"caja":-6},"La versión nueva circula menos. Leon acepta contar su historia sin mostrar el rostro.",""],
		["Mantener el original",{"red":18,"org":-8,"pol":12},"Los seguidores aumentan, pero Leon y sus dos amigos dejan de ir.",""],
	]],
	[0, "DELEGADOS", "¿Quién puede destituirte?", "La primera delegada firmó un cambio de horarios sin consultar al turno de tarde. Sus compañeros exigen una nueva votación.", "comite", [
		["Votar su continuidad",{"org":7,"ap":5,"pol":-5},"La ratifican por un voto. En adelante las actas se comparten con toda la plantilla.","revoca"],
		["Respetar el mandato completo",{"org":5,"ap":-2,"caja":6},"El acuerdo se ejecuta rápido. El turno de tarde deja dos sillas vacías.",""],
		["Reabrir la negociación",{"ap":6,"caja":-7,"org":4},"La otra parte cede en los fines de semana. Hay que cubrir dos jornadas perdidas.",""],
	]],
	[0, "SOLIDARIDAD", "El último sobre", "La caja alcanza para siete familias y llegaron once solicitudes. La tesorera quiere una regla que también pueda aplicar el mes próximo.", "fondo", [
		["Priorizar las necesidades",{"ap":8,"caja":-10,"org":5},"Las familias acuerdan usar los recibos de alquiler como criterio.",""],
		["Repartir por igual",{"org":7,"caja":-6,"pol":-3},"Nadie se queda sin ayuda, pero la familia de Leon sigue en números rojos.",""],
		["Organizar una cena solidaria",{"caja":12,"ap":5,"org":2},"Dos cocinas se suman. Las cuatro solicitudes restantes quedan cubiertas.",""],
	]],
	[2, "CONGRESO NACIONAL", "Una sola candidatura", "Delegaciones de treinta estados llenan un gimnasio. Los comunistas discuten si presentarse solos o encabezar un frente de organizaciones obreras.", "", [
		["Encabezar un frente común",{"ap":8,"org":4,"caja":-9},"Los aliados aceptan un programa mínimo y exigen libertad para discutir el plan económico.","frente"],
		["Mantener una lista propia",{"org":9,"pol":7,"red":8},"La línea del partido queda clara. En varios estados toca reunir firmas desde cero.","propia"],
		["Consultar a todas las bases",{"ap":5,"org":6,"caja":-5},"La votación tarda dos semanas. Se aprueba una plataforma compartida y auditable.",""],
	]],
	[2, "PLATAFORMAS", "El precio de quince segundos", "Una agencia ofrece llevar tu canal de TikTok. Su contrato premia el tiempo de pantalla, incluso si los usuarios se quedan para insultarte.", "", [
		["Aceptar el contrato",{"red":30,"pol":16,"der":8,"caja":10},"La audiencia crece más rápido que el partido. El algoritmo devuelve los clips más hostiles.","agencia"],
		["Pagar a reporteros locales",{"ap":7,"red":9,"caja":-10},"Los corresponsales cubren cierres de fábricas que nunca llegaron a la prensa nacional.",""],
		["Convertir visitas en asambleas",{"org":9,"ap":4,"red":-5},"Una fracción de las visitas se convierte en grupos que siguen activos tras la caída del alcance.",""],
	]],
	[2, "ECONOMÍA", "Wall Street pone precio al miedo", "Las acciones de las aseguradoras caen ante la perspectiva de una sanidad pública. Los fondos de jubilación sindicales también tienen participaciones.", "", [
		["Proteger las pensiones pequeñas",{"ap":7,"caja":-8,"org":5},"Los jubilados consiguen una garantía en el programa. Falta financiar la transición.",""],
		["Socializar los fondos de inversión",{"org":8,"ap":3,"pol":8},"El partido incorpora el control del ahorro al programa y recibe críticas empresariales.",""],
		["Aplazar el cambio sanitario",{"caja":14,"ap":3,"org":-6},"Regresan donantes. Las enfermeras retiran su aval colectivo.",""],
	]],
	[2, "CHINA", "El precio de los chips", "Las fábricas de Michigan dependen de componentes importados. Un debate sobre controles tecnológicos enfrenta a ingenieros y sindicatos industriales.", "", [
		["Negociar licencias recíprocas",{"cn":12,"ap":6,"pol":4},"Un consorcio de ingenieros prepara un intercambio. Los productores locales piden garantías.",""],
		["Apoyar una fábrica pública",{"org":6,"ap":6,"caja":-8},"Tres universidades ofrecen laboratorios. La planta no producirá de inmediato.",""],
		["Pedir aranceles permanentes",{"ap":4,"der":6,"cn":-12},"Ganas un respaldo industrial. Los importadores trasladan el costo a los talleres.",""],
	]],
	[2, "ISRAEL Y PALESTINA", "Una votación sobre las armas", "Un sindicato portuario exige frenar el envío de armas a Israel. Trabajadores de la industria militar temen perder el empleo si se cancela el contrato.", "", [
		["Proponer reconversión civil",{"ap":6,"org":6,"ps":9,"il":-4,"caja":-8},"Los ingenieros presentan un plan de maquinaria hospitalaria. El cambio tardará años.",""],
		["Pedir un embargo de armas",{"ps":14,"il":-10,"pol":9,"org":5},"El partido adopta la propuesta. El sindicato de la planta pide una garantía salarial.",""],
		["Condicionar los contratos",{"ap":4,"il":3,"ps":3,"pol":-4},"Se exige verificación independiente de cada entrega. El ala portuaria considera insuficiente la medida.",""],
	]],
	[2, "MIGRACIÓN", "Un salario, dos contratos", "Una empacadora paga menos a sus subcontratados. La inspección podría dejar sin trabajo a las familias sin papeles.", "", [
		["Pactar representación común",{"org":8,"ap":4,"mx":9},"Las dos plantillas eligen el mismo comité. La empresa intenta cambiar de contratista.",""],
		["Abrir un consultorio laboral",{"ap":7,"caja":-8,"pol":-5},"Las familias recuperan salarios retenidos sin entregar sus historias a la prensa.",""],
		["Centrarse en el empleo local",{"ap":3,"mx":-7,"der":9},"La empresa conserva los dos contratos. Un bloque nacionalista celebra la división.",""],
	]],
	[2, "VIVIENDA", "El sueño de la casa propia", "Una familia que aún paga su hipoteca teme que el partido confisque su casa. Un fondo inmobiliario posee la mitad de la calle.", "", [
		["Excluir la vivienda de uso propio",{"ap":9,"pol":-6,"org":2},"Queda escrita la diferencia entre vivir en una casa y cobrar renta por cien.",""],
		["Proponer suelo cooperativo",{"org":7,"ap":5,"caja":-7},"El barrio ensaya propiedad colectiva del suelo y uso estable de las viviendas.",""],
		["Gravar la vivienda vacía",{"caja":8,"ap":6,"pol":4},"La campaña consigue apoyo de pequeños propietarios. El fondo inicia una demanda.",""],
	]],
	[2, "DERECHOS CIVILES", "La otra cara de la vigilancia", "Se filtra una lista de activistas elaborada por una empresa privada. Un grupo propone publicar los domicilios de los directivos.", "", [
		["Buscar reparación colectiva",{"ap":6,"caja":-6,"pol":-5},"Un tribunal admite el reclamo. Las familias siguen sin recuperar los datos.",""],
		["Aprobar garantías de privacidad",{"org":7,"ap":5,"red":-4},"El partido limita también su propia base de datos. Se pierde alcance y se gana confianza.",""],
		["Investigar a la empresa",{"red":16,"ap":3,"caja":-7},"El periódico revela quién pagó el contrato sin divulgar datos personales.",""],
	]],
	[2, "TRANSICIÓN VERDE", "Carbón en los Apalaches", "La última mina de un valle va a cerrar. El partido promete energía limpia y el sindicato pide que ningún hogar pierda el ingreso.", "", [
		["Garantizar empleo en la red",{"ap":7,"org":5,"caja":-8},"Los mineros piden una escuela técnica antes de firmar.",""],
		["Reconvertir la mina en cooperativa",{"org":8,"ap":4,"pol":4},"La cooperativa recibe el terreno y también su costosa limpieza.",""],
		["Retrasar el cierre",{"ap":4,"der":5,"eu":-6},"El pueblo gana tiempo. Los contratos de energía limpia se trasladan.",""],
	]],
	[2, "RACISMO", "La autopista del distrito", "El trazado propuesto divide un barrio negro al que ya le expropiaron viviendas décadas atrás. Los camioneros necesitan una ruta más corta.", "", [
		["Rediseñar con el barrio",{"ap":8,"org":4,"caja":-8},"Los vecinos eligen un trazado alternativo y el costo de la obra sube.",""],
		["Proponer carga por ferrocarril",{"org":7,"ap":5,"ca":4},"La empresa ferroviaria ofrece negociar. Los camioneros exigen puestos equivalentes.",""],
		["Respaldar la ruta original",{"caja":11,"ap":-6,"pol":8},"El sindicato de transporte aporta fondos. Las asociaciones vecinales se retiran.",""],
	]],
	[2, "OTAN Y DEFENSA", "La base sostiene al pueblo", "La coalición quiere reducir el gasto militar y revisar los compromisos con la OTAN. Casi todas las familias de un condado dependen de la base.", "", [
		["Presentar un plan de conversión",{"ap":6,"caja":-7,"eu":5,"org":5},"La universidad propone transformar los hangares en talleres de trenes.",""],
		["Defender la salida inmediata",{"org":7,"pol":9,"eu":-9},"El ala antimilitarista celebra. Las organizaciones europeas piden una transición pactada.",""],
		["Negociar por etapas",{"ap":5,"pol":-4,"eu":7},"Los aliados consiguen un calendario. El partido posterga la decisión sobre el último contingente.",""],
	]],
	[2, "DEUDA", "La generación que todavía paga", "Tus amigos de Detroit siguen pagando estudios que dejaron a medias. Un debate en televisión enfrenta la condonación con el financiamiento de oficios.", "", [
		["Defender educación gratuita",{"ap":7,"org":4,"pol":5},"Nuevos aprendices presentan su propio programa de formación pública.",""],
		["Incluir deuda y formación técnica",{"ap":8,"caja":-10,"org":4},"Los sindicatos de oficio respaldan el acuerdo y piden administrar las escuelas.",""],
		["Limitar la ayuda por ingreso",{"ap":4,"caja":8,"pol":-4},"Los acreedores ceden en los intereses. Hay familias apenas por encima del límite.",""],
	]],
	[2, "PODER DIGITAL", "El contrato exige espectáculo", "La agencia que gestiona tus redes amenaza con cortar el financiamiento si no entregas una polémica semanal. El primer pago del alquiler vence mañana.", "agencia", [
		["Romper el contrato",{"red":-18,"org":8,"pol":-9},"La audiencia cae. Los corresponsales recuperan el control de la pauta.",""],
		["Mantener el formato",{"caja":20,"pol":16,"der":10},"El canal vuelve a crecer. También crecen los grupos que viven de responder a tus clips.",""],
		["Transformarlo en cooperativa",{"ap":7,"caja":-12,"org":6},"Los trabajadores del canal adquieren una participación y eligen la línea editorial.",""],
	]],
	[3, "CRÉDITO", "El lunes de los bancos", "Tras tu victoria, los grandes bancos suspenden préstamos a cooperativas. La coalición legislativa pide una respuesta antes de la apertura del lunes.", "", [
		["Crear una banca pública",{"social":14,"caja":-15,"prod":4,"eu":5},"La banca pública paga las primeras nóminas. La disputa por las indemnizaciones pasa a los tribunales.","banca"],
		["Garantizar el crédito cooperativo",{"prod":8,"social":6,"caja":-8,"mx":7},"Vuelven los préstamos, pero la banca privada decide dónde abrir sucursales.",""],
		["Conservar los bancos privados",{"caja":15,"prod":6,"org":-9,"social":-3},"Regresa parte del capital. Las cooperativas siguen al final de la fila.",""],
	]],
	[3, "PLANIFICACIÓN", "¿Quién fija la cuota?", "Los ministerios piden objetivos nacionales de acero. Los consejos de fábrica advierten que no habrá repuestos si se mide el éxito solo en toneladas.", "", [
		["Un plan revisable por los consejos",{"social":10,"org":6,"prod":5,"ca":7},"Los talleres corrigen el objetivo y piden rodamientos. Baja el acero bruto y suben las máquinas útiles.",""],
		["Centralizar las cuotas",{"social":14,"prod":6,"voz":-12,"cn":6},"La siderurgia entrega a tiempo. Una fábrica oculta los defectos para no perder su cupo.",""],
		["Dejar los precios al mercado",{"prod":8,"caja":12,"social":-5},"Las acerías priorizan compradores solventes. El hospital aplaza una ampliación.",""],
	]],
	[3, "COMERCIO", "La mesa de Pekín", "China ofrece equipos de automatización a cambio de compras a largo plazo. México teme perder pedidos y los talleres estadounidenses exigen acceso a los planos.", "", [
		["Licencias y producción compartida",{"cn":17,"mx":8,"prod":7,"caja":-10},"Los equipos cruzan el Pacífico y las piezas se ensamblan en tres países. Las patentes dejan de ser exclusivas.",""],
		["Comprar la línea completa",{"cn":22,"prod":12,"mx":-12,"org":-5},"La fábrica abre en meses. Dos proveedores mexicanos pierden pedidos.",""],
		["Producir todo dentro del país",{"cn":-15,"prod":-5,"social":9,"caja":-6},"Aumenta la propiedad pública. Los primeros lotes llegan con retraso.",""],
	]],
	[3, "PALESTINA E ISRAEL", "El presupuesto de reconstrucción", "Se debate un acuerdo para hospitales palestinos, garantías civiles en Israel y el fin de entregas militares. Los contratos industriales también están en juego.", "", [
		["Financiar hospitales y conversión",{"ps":22,"il":5,"caja":-13,"bien":5},"Se entregan equipos médicos. Los talleres que antes fabricaban componentes militares conservan parte del empleo.",""],
		["Suspender los contratos militares",{"ps":17,"il":-14,"prod":-6,"caja":9},"El presupuesto queda libre para otros fines. Una región industrial pide indemnizaciones.",""],
		["Pactar inspecciones multilaterales",{"il":11,"ps":9,"eu":9,"caja":-6},"El acuerdo habilita corredores civiles. Persisten disputas sobre las inspecciones.",""],
	]],
	[3, "ABASTECIMIENTO", "Colas frente al almacén", "La demanda creció más rápido que las entregas. El barrio que te vio empezar pide controlar la distribución de alimentos.", "", [
		["Distribuir según necesidad",{"bien":10,"social":9,"prod":-3,"br":7},"Las cocinas reciben primero. Los almacenes exigen que se actualice el censo cada mes.",""],
		["Invertir en trenes de carga",{"prod":13,"caja":-14,"ca":9},"El primer tren llega tarde, pero el corredor reduce las pérdidas de alimentos.",""],
		["Liberar los precios",{"caja":12,"prod":5,"bien":-9,"ap":-6},"Desaparecen las colas a costa de los hogares que ya no pueden pagar.",""],
	]],
	[3, "INTERNACIONALISMO", "La deuda del sur", "Brasil y Sudáfrica proponen intercambiar tecnología agrícola por alivio de deuda. Los fondos tenedores de bonos presionan al Congreso.", "", [
		["Renegociar y liberar patentes",{"br":17,"za":16,"caja":-12,"social":6},"Las cooperativas prueban semillas locales. Los acreedores rechazan el canje y cae la recaudación.",""],
		["Crear un banco multilateral",{"za":12,"in":12,"br":10,"caja":-8},"Tres cámaras de compensación reducen la necesidad de dólares.",""],
		["Cobrar los bonos",{"br":-14,"za":-12,"caja":19},"El Tesoro recupera liquidez. Los compradores buscan otros proveedores.",""],
	]],
	[3, "SALUD", "La patente de la insulina", "Las plantas públicas tienen equipos, pero faltan licencias y personal. India ofrece compartir capacidad si se distribuye también fuera de EE. UU.", "", [
		["Compartir la fórmula y las plantas",{"in":18,"bien":10,"social":6,"caja":-9},"Los primeros lotes llegan a clínicas de ambos países. El acuerdo incluye capacitación.",""],
		["Comprar una licencia exclusiva",{"bien":7,"caja":-8,"in":-5},"Los hospitales reciben el suministro. El fabricante conserva las futuras mejoras.",""],
		["Negociar un precio máximo",{"ap":5,"bien":5,"prod":-3},"Baja el precio en farmacias. Las zonas rurales siguen dependiendo de un único mayorista.",""],
	]],
	[3, "TRIBUNALES", "El límite del decreto", "Un tribunal suspende la transferencia de una eléctrica. La mayoría del Congreso es estrecha y los consejos no quieren esperar otro invierno.", "", [
		["Votar una ley con compensación",{"social":10,"caja":-14,"voz":7,"eu":6},"La nueva ley reserva representación obrera y una vía para reclamar el valor de las acciones.",""],
		["Crear cooperativas municipales",{"social":7,"voz":10,"org":6},"Las ciudades compran redes pequeñas. La empresa todavía controla las líneas troncales.",""],
		["Aplazar la reforma",{"caja":12,"ap":-7,"org":-6},"La red sigue funcionando bajo las tarifas anteriores. Una delegación rompe con el gabinete.",""],
	]],
	[3, "TRABAJO", "La semana de treinta horas", "Los robots elevaron la producción por hora. La dirección quiere reinvertir todo el excedente. Las trabajadoras del turno de noche piden tiempo.", "", [
		["Repartir el tiempo liberado",{"bien":12,"org":6,"prod":-5,"mx":10},"Los talleres contratan relevos y los sindicatos vecinos presentan una demanda similar.",""],
		["Reinvertir en maquinaria",{"prod":13,"bien":-4,"cn":7},"Los almacenes se llenan. Las horas que pasan las familias juntas no cambian.",""],
		["Combinar jornada y formación",{"bien":7,"prod":6,"caja":-8,"ca":8},"Las cuadrillas estudian durante parte de la jornada. Baja la rotación.",""],
	]],
	[3, "DEMOCRACIA OBRERA", "Críticas desde la imprenta", "El periódico de una fábrica documenta privilegios en la dirección del partido. El comité teme que la oposición use los datos.", "", [
		["Auditoría elegida por las bases",{"voz":14,"org":5,"caja":-5,"ap":6},"La comisión recupera viviendas asignadas a funcionarios y publica las actas.","control"],
		["Renovar el comité por votación",{"voz":10,"ap":7,"org":-3},"El nuevo comité conserva a los técnicos y cambia el régimen de viáticos.",""],
		["Cerrar la investigación interna",{"voz":-19,"pol":14,"org":4,"ap":-7},"La dirección evita la crisis de hoy. Los talleres dejan de comunicar errores.",""],
	]],
	[3, "DÓLAR", "Reservas en movimiento", "Bancos centrales reducen sus reservas en dólares. Las importaciones de equipos se encarecen. La industria nacional aún necesita piezas extranjeras.", "", [
		["Compensar en monedas locales",{"cn":10,"br":11,"in":11,"prod":4,"caja":-7},"Las entregas vuelven por rutas distintas. Aparecen acuerdos de pago entre los socios.",""],
		["Invertir en piezas nacionales",{"social":9,"prod":8,"caja":-13},"Un consorcio público empieza a fabricar motores. La sustitución tarda dos años.",""],
		["Ofrecer intereses más altos",{"caja":13,"prod":-7,"bien":-5},"Entran divisas. El crédito caro aplaza otra temporada de construcción.",""],
	]],
	[3, "EUROPA", "Una alianza en disputa", "Una coalición sindical europea pide sustituir contratos militares por trenes. Varios gobiernos creen que el giro dejará un vacío de seguridad.", "", [
		["Negociar conversión conjunta",{"eu":18,"prod":8,"caja":-9},"Las fábricas reciben pedidos de trenes. Los gobiernos conservan un período de revisión.",""],
		["Retirar las compras de inmediato",{"eu":-14,"caja":14,"prod":-4},"Sobran fondos y faltan pedidos. Dos astilleros anuncian reducciones de jornada.",""],
		["Compartir el diseño industrial",{"eu":12,"za":8,"social":7},"Las licencias comunes abaratan el transporte y reducen ingresos por regalías.",""],
	]],
	[3, "CAMPO", "Una mala cosecha", "La sequía golpeó al maíz y la reserva estratégica durará seis meses. Los productores brasileños piden maquinaria en vez de efectivo.", "", [
		["Intercambiar máquinas por grano",{"br":15,"bien":9,"prod":-4},"Los trenes llevan grano al interior y las cooperativas brasileñas aumentan su capacidad.",""],
		["Ampliar el riego comunitario",{"social":8,"prod":10,"caja":-12},"Las juntas de agua reparten el caudal. La primera cosecha sigue siendo difícil.",""],
		["Proteger las reservas internas",{"bien":4,"mx":-12,"ca":-8,"pol":5},"Las tiendas estabilizan precios. Las panaderías de la frontera reducen sus turnos.",""],
	]],
	[3, "CUIDADOS", "El trabajo invisible", "La asamblea nacional discute si el plan debe medir las horas de cuidado no remunerado. Las cuidadoras piden centros públicos de barrio.", "", [
		["Abrir centros de cuidado",{"bien":11,"social":8,"caja":-12,"za":8},"Más personas disponen de tiempo para estudiar y participar en sus consejos.",""],
		["Repartir licencias entre hogares",{"bien":6,"voz":7,"prod":-3},"Los hogares ganan tiempo. El efecto es menor entre quienes viven solos.",""],
		["Financiar cooperativas de cuidados",{"org":7,"bien":7,"caja":-6,"br":7},"Las propias cuidadoras eligen los horarios y el destino de los excedentes.",""],
	]],
	[3, "VIVIENDA", "Sin alquiler al final del mes", "Los consejos proponen transformar grandes carteras de alquiler en vivienda de uso. La construcción exige más cemento del previsto.", "", [
		["Traspasar viviendas a los consejos",{"social":13,"bien":8,"caja":-12,"mx":9},"Los hogares reciben derechos de uso estables y deben votar un plan de mantenimiento.",""],
		["Construir antes del traspaso",{"prod":10,"bien":6,"caja":-8},"Se abren dos fábricas de prefabricados. El suelo continúa en manos privadas.",""],
		["Congelar alquileres",{"bien":6,"ap":4,"prod":-4},"Las familias ahorran un mes. El siguiente presupuesto debe cubrir las reparaciones.",""],
	]],
	[3, "CRÉDITO PÚBLICO", "El gerente y su hermana", "El banco que creaste aprobó un préstamo sin garantías para un negocio familiar de su gerente. El comité local exige abrir los libros.", "banca", [
		["Publicar y reasignar el crédito",{"voz":12,"ap":6,"caja":8},"Los vecinos recuperan la cuenta. Dos cooperativas presentan planes alternativos.",""],
		["Elegir una dirección rotativa",{"voz":9,"social":9,"prod":-3},"El nuevo equipo conoce mejor el barrio y tarda en aprender contabilidad.",""],
		["Cubrir la pérdida en silencio",{"voz":-16,"caja":-9,"pol":12},"Otros directores empiezan a tratar los depósitos como un recurso político.",""],
	]],
	[3, "TRANSICIÓN", "El plan después del partido", "Los consejos ya gestionan varios sectores. Proponen asumir el reparto de bienes esenciales y reducir el poder del aparato central.", "consejos", [
		["Delegar el abastecimiento",{"voz":13,"social":9,"bien":8},"Los hogares reciben una canasta según su necesidad. Los consejos publican inventarios comunes.",""],
		["Ensayar en dos regiones",{"voz":7,"prod":7,"bien":6},"La prueba revela un cuello de botella en el transporte de frío.",""],
		["Mantener el control ministerial",{"prod":10,"voz":-14,"org":-6},"La producción se estabiliza. Las comunas siguen esperando autorización para intercambiar excedentes.",""],
	]],
	[3,"PACÍFICO","El cobre de Chile","Una federación minera chilena quiere fabricar cables en el Biobío en vez de exportar solo cobre. Las plantas estadounidenses necesitan entregas este invierno.","",[
		["Compartir la fabricación",{"cl":22,"prod":5,"caja":-8,"au":7},"El cobre pasa por una planta de Talcahuano antes de llegar a los talleres de Michigan. Australia solicita el mismo acuerdo.",""],
		["Asegurar materia prima barata",{"cl":-14,"prod":10,"bien":3},"El plan gana tiempo. Las cooperativas chilenas priorizan otros compradores para el año próximo.",""],
		["Invertir en reciclaje",{"social":7,"prod":5,"caja":-7,"jp":8},"Las ciudades recuperan cables y una cooperativa japonesa comparte equipos de separación.",""],
	]],
	[3,"CARIBE","Un barco en La Habana","El Congreso vuelve a debatir las restricciones al comercio con Cuba. Las clínicas piden insumos y el puerto de Miami exige garantías para las familias separadas.","",[
		["Abrir el comercio civil",{"cu":24,"mx":7,"pol":7,"bien":4},"Los primeros cargamentos llegan al puerto. El debate continúa en Florida.",""],
		["Acordar un corredor médico",{"cu":15,"bien":7,"caja":-6},"Equipos de atención primaria preparan un intercambio de suministros.",""],
		["Mantener las restricciones",{"cu":-10,"caja":8,"der":6},"Las clínicas buscan intermediarios y pagan más por los repuestos.",""],
	]],
	[3,"EUROPA ORIENTAL","Grano y fertilizantes","Las cooperativas de Ucrania necesitan trenes. Los productores de fertilizantes rusos ofrecen un canje, pero la reconstrucción exige garantías independientes.","",[
		["Priorizar el ferrocarril ucraniano",{"ua":21,"eu":9,"caja":-10,"bien":5},"Los silos recuperan acceso al puerto. Los envíos de grano alivian los precios en terceros países.",""],
		["Canje con supervisión multilateral",{"ru":16,"ua":13,"prod":5,"caja":-8},"Los sindicatos exigen publicar destinos y términos del canje. La primera entrega llega con demora.",""],
		["Canjear reservas por grano",{"br":7,"prod":-6,"bien":4},"El canje evita el desabastecimiento, pero deja menos insumos para la industria.",""],
	]],
	[3,"ASIA","La ruta del Índico","Una crisis de transporte encarece el crudo. Irán e India ofrecen un acuerdo de suministro ligado a medicamentos mientras Japón solicita prioridad para los semiconductores.","",[
		["Canjear energía por medicinas",{"ir":20,"in":12,"bien":6,"pol":5},"La producción farmacéutica sube. Los puertos indios reciben más carga y aumentan sus turnos.",""],
		["Priorizar equipos de precisión",{"jp":19,"au":13,"prod":9,"caja":-10},"Llegan máquinas para las fábricas y se desplazan los pedidos de combustible.",""],
		["Reducir el consumo de petróleo",{"social":9,"prod":-5,"caja":-5,"cl":8},"Se electrifican las primeras rutas. El costo de la transición aparece en la producción anual.",""],
	]],
	[3,"AUTORIDAD CIVIL","Una declaración de los mandos","Un grupo de oficiales cuestiona en público la validez de las últimas elecciones. La oposición pide una sesión extraordinaria.","militar",[
		["Convocar al Congreso",{"civil":12,"pacto":7,"caja":-5},"La oposición y el gobierno firman una declaración en defensa del orden constitucional.",""],
		["Pedir una revisión judicial",{"civil":7,"pol":-4,"org":-3},"El tribunal admite la causa. Las bases cuestionan la demora.",""],
		["Mantener la agenda sin cambios",{"social":8,"civil":-15,"pol":8},"Avanza la reforma y crece el desacato a la autoridad civil.",""],
	]],
	[3,"PRESIÓN EMPRESARIAL","Las bodegas cerradas","Una asociación de mayoristas suspende los despachos. Las tiendas de barrio avisan que quedan provisiones para tres días.","paro",[
		["Negociar una garantía de pago",{"empresa":-14,"caja":-9,"prod":6},"Las entregas se reanudan a cambio de garantías públicas.",""],
		["Recurrir a cooperativas",{"social":7,"prod":-4,"voz":6,"infl":6},"Las cooperativas cubren solo parte de las rutas y los precios suben.",""],
		["Abrir una mediación regional",{"pacto":5,"empresa":-6,"bien":-4},"La espera encarece la comida esta semana.",""],
	]],
	[3,"COALICIÓN","El voto que falta","El ala agraria de tu coalición amenaza con votar en contra de la reforma si el Estado no cubre la cosecha.","democracia",[
		["Asegurar la cosecha",{"pacto":9,"caja":-10,"prod":6},"El bloque agrario respalda la ley en ambas cámaras.",""],
		["Aplazar la medida",{"pacto":5,"empresa":-5,"org":-5},"Conservas la mayoría. Los delegados sindicales abandonan la sesión.",""],
		["Mantener el calendario",{"org":6,"pacto":-10,"pol":6},"Las bases mantienen su apoyo. Varios senadores pasan a la oposición.",""],
	]],
	[2,"FAMILIA","La mesa del domingo","Tu hermano lleva un año cuidando a tu madre. La campaña nacional te deja un solo fin de semana libre antes del debate.","",[
		["Volver a casa",{"animo":12,"ahorro":-5,"red":-8},"Mi hermano descansó y volví a compartir una tarde con mi madre.",""],
		["Repartir los gastos del cuidado",{"ahorro":-9,"animo":5,"org":4},"Pudimos pagar un relevo a tiempo. Mis cuentas quedan más ajustadas.",""],
		["Seguir con la campaña",{"ap":6,"animo":-9,"fatiga":6},"Gané el debate. Mi hermano no respondió al teléfono.",""],
	]],
	[1,"TRABAJO","Una firma en el contrato","Te ofrecen trabajo estable fuera de la ciudad. Tendrías que pasar las tardes en carretera.","",[
		["Aceptar el traslado",{"ahorro":18,"salud":-4,"org":-4},"Ahora tengo un ingreso seguro. Leon preside las reuniones entre semana.",""],
		["Pedir menos horas",{"ahorro":5,"org":5,"animo":4},"Conservo las tardes para las asambleas.",""],
		["Seguir en el barrio",{"ap":7,"Mara":8,"ahorro":-4},"Mara y yo reabrimos el local de la asociación de vecinos.",""],
	]],
]
