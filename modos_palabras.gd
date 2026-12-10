extends RefCounted

const FotosModos = preload("res://fotos_modos.gd")

const NOMBRES := {
	"clasica": "Campaña clásica",
	"ciencia": "Ciencia",
	"cultura": "Cultura",
	"juegos": "Juegos",
	"aventura": "Aventura",
	"accion": "Acción",
}

# Cada bloque contiene diez palabras, ordenadas de nivel inicial a avanzado.
const BANCOS := {
	"ciencia": """
SOL|Estrella que ilumina la Tierra.
LUNA|Satélite natural de la Tierra.
AGUA|Líquido transparente que forma ríos y mares.
AIRE|Mezcla de gases que respiramos.
LUZ|Radiación que nuestros ojos pueden captar.
HIELO|Agua en estado sólido.
CALOR|Energía que pasa de un cuerpo más caliente a uno más frío.
ROCA|Material sólido natural formado por minerales.
IMÁN|Objeto que atrae piezas de hierro.
ABEJA|Insecto que puede polinizar flores y producir miel.

ÁTOMO|Unidad de un elemento químico.
CÉLULA|Unidad básica de los seres vivos.
PLANETA|Cuerpo redondeado que orbita una estrella.
ÓRBITA|Trayectoria de un cuerpo alrededor de otro.
COMETA|Cuerpo de hielo y polvo que puede formar una cola cerca del Sol.
SEMILLA|Estructura de la que puede crecer una planta.
PULMÓN|Órgano que ayuda a intercambiar oxígeno y dióxido de carbono.
SANGRE|Líquido que circula por arterias y venas.
TERMÓMETRO|Instrumento que mide la temperatura.
SATURNO|Planeta famoso por sus anillos.

ECLIPSE|Fenómeno en que un astro oculta la luz de otro.
GRAVEDAD|Interacción por la que se atraen los cuerpos con masa.
MOLÉCULA|Conjunto de átomos unidos por enlaces.
OXÍGENO|Gas que el cuerpo humano necesita para respirar.
FÓSIL|Resto o huella de un organismo antiguo conservado en roca.
BACTERIA|Organismo microscópico formado por una sola célula.
VACUNA|Preparación que enseña al sistema inmune a responder.
PRISMA|Cuerpo transparente capaz de separar la luz blanca en colores.
CORRIENTE|Flujo de cargas eléctricas en un conductor.
DENSIDAD|Relación entre la masa de un objeto y su volumen.

ECOSISTEMA|Conjunto de seres vivos y el ambiente con el que interactúan.
TELESCOPIO|Instrumento que reúne luz para observar objetos lejanos.
MICROSCOPIO|Instrumento para observar objetos demasiado pequeños para el ojo.
CLOROFILA|Pigmento verde que ayuda a captar luz en las plantas.
TERMÓSFERA|Capa de la atmósfera situada por encima de la mesosfera.
ELECTRÓN|Partícula subatómica con carga negativa.
ENSAYO|Prueba controlada que se realiza para observar un resultado.
MAGNETISMO|Fenómeno relacionado con los imanes y sus campos.
FRECUENCIA|Número de veces que se repite un fenómeno por unidad de tiempo.
REFRACCIÓN|Cambio de dirección de una onda al pasar a otro medio.

EROSIÓN|Desgaste y transporte de materiales de la superficie terrestre.
NEUROCIENCIA|Estudio del sistema nervioso.
METAMORFOSIS|Transformación corporal que ocurre durante el desarrollo de algunos animales.
FOTOSÍNTESIS|Proceso por el que ciertas células usan luz para producir sustancias orgánicas.
CONDUCTIVIDAD|Capacidad de un material para conducir electricidad o calor.
BIODIVERSIDAD|Variedad de seres vivos, genes y ecosistemas.
FERMENTACIÓN|Proceso por el que algunos organismos transforman sustancias como los azúcares.
EVAPORACIÓN|Paso de un líquido a vapor desde su superficie.
ESPECTRO|Distribución de una radiación según sus frecuencias o longitudes de onda.
ESPECTRÓMETRO|Instrumento utilizado para medir un espectro.
""",
	"cultura": """
ARTE|Actividad que expresa ideas o emociones mediante obras.
LIBRO|Conjunto de páginas que contiene un texto o imágenes.
BAILE|Movimiento del cuerpo al ritmo de una música.
CANTO|Uso de la voz para producir melodías.
FOTO|Imagen capturada con una cámara.
CORO|Grupo de personas que cantan juntas.
VERSO|Cada línea de un poema.
RIMA|Coincidencia de sonidos al final de dos versos.
MUSEO|Lugar donde se reúnen y exhiben colecciones.
TRAJE|Conjunto de prendas que se llevan en cierta ocasión.

RITMO|Orden de los sonidos y silencios en el tiempo.
CUENTO|Relato breve que suele tener inicio, desarrollo y final.
NOVELA|Obra narrativa extensa, por lo común escrita en prosa.
TEATRO|Arte de representar historias ante el público.
MURAL|Obra pictórica que ocupa una pared.
POEMA|Composición literaria que usa el lenguaje de forma expresiva.
TAMBOR|Instrumento de percusión con una membrana que se golpea.
FLAUTA|Instrumento de viento que suena al soplar.
CIRCO|Espectáculo con números de habilidad, humor o acrobacia.
FERIA|Evento que reúne puestos, actividades o exhibiciones.

GUITARRA|Instrumento de cuerdas que se toca pulsándolas.
ORQUESTA|Conjunto de músicos que interpretan piezas juntos.
LEYENDA|Relato transmitido por tradición que mezcla elementos reales y fantásticos.
CERÁMICA|Arte de modelar y cocer piezas hechas de arcilla.
BORDADO|Adorno que se hace con aguja e hilo sobre tela.
MÁSCARA|Objeto que cubre todo o parte del rostro.
CONCIERTO|Presentación musical frente a un público.
FESTIVAL|Serie de actividades culturales reunidas en una celebración.
BIBLIOTECA|Lugar donde se conservan libros para consulta o préstamo.
HISTORIETA|Relato que se cuenta mediante imágenes en secuencia.

PATRIMONIO|Bienes y expresiones heredados que una comunidad valora.
ARTESANÍA|Trabajo manual que produce objetos útiles o decorativos.
MITOLOGÍA|Conjunto de mitos de un pueblo o una tradición.
MONUMENTO|Obra construida para recordar a una persona o un acontecimiento.
TRADICIÓN|Práctica o conocimiento que se transmite entre generaciones.
CARNAVAL|Celebración popular con disfraces, desfiles y música.
CUMBIA|Ritmo y baile asociados a tradiciones musicales de Colombia.
COMPARSA|Grupo organizado que desfila o actúa en una fiesta.
ESCULTURA|Obra de arte con volumen, modelada o tallada.
ICONOGRAFÍA|Conjunto o estudio de imágenes y sus símbolos.

CALIGRAFÍA|Arte de escribir con trazos cuidados.
LITOGRAFÍA|Técnica de impresión desarrollada sobre una superficie plana.
ARQUEOLOGÍA|Estudio del pasado humano por medio de restos materiales.
CALIGRAMA|Poema cuyas palabras forman un dibujo.
PANTOMIMA|Representación que comunica por gestos en lugar de diálogo.
COREOGRAFÍA|Organización de los movimientos de una danza.
DOCUDRAMA|Obra que representa hechos reales mediante escenas dramatizadas.
TALLER|Espacio donde se aprende o practica un oficio o arte.
REPERTORIO|Conjunto de obras que una persona o grupo puede interpretar.
MESTIZAJE|Mezcla de grupos y tradiciones que puede producir nuevos rasgos culturales.
""",
	"juegos": """
DADO|Pieza que se lanza para obtener un resultado al azar.
META|Lugar señalado donde termina una carrera.
TURNO|Momento que le corresponde a cada jugador.
FICHA|Pieza pequeña que se mueve sobre un tablero.
PUNTO|Unidad que se suma al marcador de una partida.
REGLA|Norma que indica cómo se juega.
EQUIPO|Grupo de jugadores que colabora para ganar.
CARTA|Pieza de una baraja que se reparte o se coloca en la mesa.
PAREJA|Dos elementos que se agrupan porque coinciden.
PREMIO|Recompensa que se entrega al cumplir una meta.

DOMINÓ|Juego de piezas rectangulares con puntos en los extremos.
AJEDREZ|Juego de tablero cuyo objetivo es dar jaque mate.
PEÓN|Pieza de ajedrez que suele avanzar una casilla hacia delante.
REINA|Pieza de ajedrez que puede avanzar en línea recta o diagonal.
JAQUE|Amenaza directa contra el rey en ajedrez.
MATE|Situación en la que el rey está amenazado y no puede escapar.
BARAJA|Conjunto de cartas con el que se juega.
TABLERO|Superficie marcada donde se colocan o mueven piezas.
AVATAR|Personaje o imagen que representa al jugador.
RÉCORD|Mejor resultado registrado en una prueba.

ZANCOS|Palos con apoyos para caminar a más altura.
CANICA|Bolita que se usa en juegos de puntería.
TROMPO|Juguete que gira sobre una punta.
RAYUELA|Juego de saltos sobre casillas dibujadas en el suelo.
ESCONDITE|Juego en que alguien busca a quienes se ocultaron.
LABERINTO|Conjunto de caminos entre los que debes encontrar una salida.
TORNEO|Competencia organizada que reúne varias partidas o pruebas.
EMPATE|Resultado en que ninguno de los participantes supera al otro.
MEDALLA|Distinción que puede recibir quien se destaca en una prueba.
MARCADOR|Indicador que muestra los puntos obtenidos.

ACERTIJO|Pregunta ingeniosa que exige razonar para hallar la solución.
DESAFÍO|Reto que pone a prueba la habilidad del jugador.
ESTRATEGIA|Plan que orienta varias decisiones para alcanzar una meta.
COOPERACIÓN|Colaboración entre jugadores para cumplir un objetivo común.
MECÁNICA|Regla o acción que define lo que se puede hacer en un juego.
SIMULACIÓN|Representación jugable de un proceso o actividad.
PLATAFORMA|Superficie sobre la que salta o se apoya un personaje.
INVENTARIO|Lista de objetos que ha recogido un personaje.
CLASIFICACIÓN|Tabla que ordena participantes según sus resultados.
MINIJUEGO|Juego corto que forma parte de una experiencia más amplia.

ROMPECABEZAS|Juego que consiste en reunir piezas hasta reconstruir una figura.
CRUCIGRAMA|Juego de colocar palabras cruzadas a partir de definiciones.
SUDOKU|Juego de completar una cuadrícula sin repetir números según sus reglas.
TANGRAM|Rompecabezas de siete piezas geométricas con el que se forman siluetas.
ARCADE|Tipo de juego asociado con máquinas recreativas.
MULTIJUGADOR|Modo en el que participan varias personas.
NARRATIVA|Forma en que se organiza y cuenta la historia de un juego.
PROGRESIÓN|Avance gradual del jugador mediante niveles o retos.
REJUGABILIDAD|Capacidad de un juego para resultar interesante al repetirlo.
DESEMPATE|Prueba adicional que decide un ganador tras un empate.
""",
	"aventura": """
MAPA|Representación que ayuda a ubicarse en un territorio.
ISLA|Terreno rodeado de agua.
PLAYA|Orilla arenosa o pedregosa junto al mar.
RÍO|Corriente natural de agua que recorre un territorio.
LAGO|Masa de agua rodeada de tierra.
CUEVA|Cavidad natural que puede estar dentro de una montaña.
BOSQUE|Terreno en el que crecen muchos árboles.
RUTA|Camino que se elige para llegar a un destino.
BOTA|Calzado que cubre el pie y parte del tobillo.
TIENDA|Refugio de tela que se arma para acampar.

SENDERO|Camino estrecho que suele recorrerse a pie.
MOCHILA|Bolsa que se lleva a la espalda.
BRÚJULA|Instrumento con aguja magnética para orientarse.
LINTERNA|Fuente de luz portátil útil en la oscuridad.
MONTAÑA|Elevación natural pronunciada del terreno.
DESIERTO|Región en la que llueve muy poco.
CASCADA|Caída de agua desde un desnivel.
CAÑÓN|Valle profundo y estrecho con paredes pronunciadas.
REFUGIO|Lugar que ofrece protección del frío, la lluvia o el viento.
FOGATA|Fuego encendido al aire libre para calentarse o cocinar.

VOLCÁN|Estructura natural que puede expulsar lava.
GLACIAR|Masa de hielo que se desplaza lentamente.
CAMPAMENTO|Lugar donde una expedición se instala temporalmente.
TRAVESÍA|Viaje que cruza una región o una masa de agua.
AVISTAMIENTO|Observación de un animal, un objeto o un lugar a distancia.
EXPLORACIÓN|Recorrido que se hace para conocer un sitio.
CAVERNA|Cavidad natural subterránea de gran tamaño.
ACANTILADO|Pared rocosa de pendiente casi vertical.
ARRECIFE|Estructura submarina que puede formar una barrera cerca de la costa.
CUMBRE|Punto más alto de una montaña.

ORIENTACIÓN|Capacidad de ubicarse y elegir una dirección.
EXCURSIÓN|Salida organizada para conocer o recorrer un lugar.
PIRAGUA|Embarcación estrecha que se mueve con remos o palas.
CANTIMPLORA|Recipiente portátil para llevar agua.
CORRIENTE|Movimiento de agua que puede arrastrar una embarcación.
PORTEO|Traslado de carga o material de un punto a otro.
ALTÍMETRO|Instrumento que indica la altitud.
BINOCULARES|Instrumento de dos lentes para mirar de lejos con ambos ojos.
COORDENADA|Valor que ayuda a ubicar un punto en un mapa.
ARCHIPIÉLAGO|Conjunto de islas próximas entre sí.

ALPINISMO|Práctica de ascender montañas.
ESPELEOLOGÍA|Disciplina dedicada a estudiar o explorar cuevas.
SUPERVIVENCIA|Capacidad de mantenerse a salvo ante condiciones difíciles.
HIDRATACIÓN|Acción de reponer el agua que necesita el cuerpo.
EQUIPAJE|Conjunto de cosas que se llevan de viaje.
ITINERARIO|Plan que indica los lugares y etapas de un recorrido.
TORMENTA|Fenómeno atmosférico con viento y, a menudo, lluvia y truenos.
CARTOGRAFÍA|Disciplina que estudia y elabora mapas.
AVALANCHA|Desprendimiento de nieve que baja por una ladera.
VIVAC|Estancia al aire libre durante la noche con abrigo mínimo.
""",
	"accion": """
SALTO|Movimiento con el que alguien se despega del suelo.
GIRO|Movimiento alrededor de un eje.
PASO|Movimiento que se hace al levantar y apoyar un pie.
CARRERA|Desplazamiento veloz a pie o competencia de velocidad.
FRENO|Mecanismo que disminuye la velocidad o detiene un movimiento.
EMPUJE|Fuerza que hace avanzar o desplaza un objeto.
TREPA|Ascenso por un obstáculo usando manos y pies.
SILBATO|Objeto que al soplarlo emite una señal aguda.
SEÑAL|Aviso que indica qué está ocurriendo o qué hacer.
EQUILIBRIO|Capacidad de mantenerse estable sin caer.

ESCAPE|Acción de salir rápidamente de un lugar o situación.
RESCATE|Acción de poner a salvo a una persona o animal.
ALERTA|Aviso que invita a prestar atención ante un posible riesgo.
REFLEJO|Respuesta automática y rápida a un estímulo.
RELEVO|Cambio de una persona por otra para continuar una actividad.
IMPULSO|Empuje inicial que permite iniciar un desplazamiento.
DESVÍO|Cambio hacia otro camino para evitar un obstáculo.
ATERRIZAJE|Maniobra que termina cuando se vuelve a tocar tierra.
ASCENSO|Movimiento que lleva de un punto bajo a uno más alto.
RAMPA|Superficie inclinada que comunica alturas distintas.

OBSTÁCULO|Elemento que dificulta avanzar en un recorrido.
VELOCIDAD|Magnitud que describe qué tan rápido y hacia dónde se mueve algo.
AGILIDAD|Capacidad de moverse con rapidez y control.
PUNTERÍA|Habilidad de dirigir un lanzamiento hacia un objetivo.
SUSPENSIÓN|Estado de algo que queda colgado o separado del suelo.
DESCENSO|Movimiento desde una posición más alta a una más baja.
ESCALADA|Ascenso por una pared o superficie inclinada.
MANIOBRA|Movimiento dirigido que se realiza para cambiar de posición.
ESPRINT|Tramo muy rápido de una carrera.
CAMUFLAJE|Forma de confundirse visualmente con el entorno.

PARACAÍDAS|Dispositivo que frena la caída gracias a la resistencia del aire.
PROTECCIÓN|Acción o equipo que disminuye el riesgo de daño.
MOSQUETÓN|Pieza con cierre móvil que permite enlazar cuerdas o equipos.
COORDINACIÓN|Capacidad de combinar movimientos con precisión.
ACROBACIA|Ejercicio que requiere agilidad, equilibrio y control.
SLALOM|Recorrido que obliga a cambiar de dirección entre puertas o marcas.
NAVEGACIÓN|Acción de guiar un vehículo o una embarcación a su destino.
EXTRACCIÓN|Acción de retirar a alguien o algo de un lugar.
SEÑALIZACIÓN|Conjunto de marcas que orientan o advierten.
INTERCEPCIÓN|Acción de cortar la trayectoria de algo que se mueve.

EVACUACIÓN|Traslado ordenado de personas a una zona segura.
ACELERACIÓN|Cambio de la velocidad de un objeto con el tiempo.
TRAYECTORIA|Camino que sigue un objeto o una persona al moverse.
DESACELERACIÓN|Disminución de la rapidez de un movimiento.
DESPLAZAMIENTO|Cambio de posición entre un punto de salida y uno de llegada.
AMORTIGUACIÓN|Reducción de un golpe, una vibración o un movimiento brusco.
SINCRONIZACIÓN|Ajuste de acciones para que ocurran en los momentos previstos.
ESTABILIZACIÓN|Acción de recuperar o mantener un estado firme.
ANTICIPACIÓN|Preparación de una respuesta antes de que ocurra un movimiento.
CRONOMETRAJE|Medición precisa del tiempo que dura una prueba.
""",
}


static func crear(clasicas: Array[Dictionary]) -> Dictionary:
	var bancos := {"clasica": clasicas}
	var ilustradas := {}
	for ficha in clasicas:
		ilustradas[ficha.palabra] = ficha
	for modo in BANCOS:
		var palabras: Array[Dictionary] = []
		for linea: String in BANCOS[modo].strip_edges().split("\n", false):
			if linea.strip_edges().is_empty():
				continue
			var campos := linea.split("|", false, 1)
			var titulo := campos[0]
			var original: Dictionary = ilustradas.get(titulo, {})
			var imagen := original.get("imagen") as Texture2D
			if imagen == null:
				imagen = FotosModos.cargar(modo, titulo)
			palabras.append({
				"id": "%s:%s" % [modo, titulo],
				"modo": modo,
				"palabra": titulo,
				"categoria": NOMBRES[modo],
				"nivel": int(palabras.size() / 10.0) + 1,
				"pista": campos[1],
				"descripcion": original.get("descripcion", campos[1]),
				"historia": original.get("historia", ""),
				"imagen": imagen,
			})
		bancos[modo] = palabras
	return bancos
