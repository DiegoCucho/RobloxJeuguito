-- ModuleScript: ReplicatedStorage/Config
-- Datos del juego "Simulador de Ensamblaje de PC" (ODS 12: Produccion y Consumo Responsables).
-- Aqui puedes cambiar precios, probabilidades de falla, clientes y tiempos sin tocar el resto del codigo.

local Config = {}

Config.TOTAL_CLIENTES = 6          -- cuantos clientes tiene un turno de trabajo
Config.DINERO_INICIAL = 400
Config.EWASTE_MAX = 100            -- al llegar aqui llega el inspector ambiental
Config.MULTA = 250
Config.EWASTE_TRAS_MULTA = 40
Config.EWASTE_PIEZA_ROTA = 10      -- romper una pieza funcional al instalarla
Config.EWASTE_PIEZA_FORZADA = 15   -- romper una pieza al forzarla en un gabinete chico
Config.EWASTE_PIEZA_FALLA = 8      -- pieza que falla en la prueba de encendido
Config.EWASTE_HUMO = 20            -- la PC echa humo
Config.EWASTE_CAJA = 3             -- por cada caja que dejas tirada sin reciclar

-- Espacios (slots) de la PC, en el orden en que se muestran.
Config.CATEGORIAS = { "CASE", "CPU", "RAM", "GPU", "PSU", "RGB" }
Config.NOMBRE_CATEGORIA = {
	CASE = "Gabinete",
	CPU = "Procesador",
	RAM = "Memoria RAM",
	GPU = "Tarjeta gráfica",
	PSU = "Fuente de poder",
	RGB = "Luces RGB",
}

-- Catalogo de piezas.
--  usado  = true  -> pieza reacondicionada (Mercado de Segunda Mano, mejora el puntaje ODS)
--  fallo  = probabilidad de fallar en la prueba de encendido (0 a 1)
--  watts  = consumo, suministro = lo que entrega la fuente, espacio = tamano
Config.ITEMS = {
	case_grande = { cat = "CASE", nombre = "Gabinete torre", precio = 80, usado = false, fallo = 0, espacio = 4 },
	case_retro = { cat = "CASE", nombre = "Gabinete retro de los 90", precio = 30, usado = true, fallo = 0, espacio = 2 },

	cpu_nuevo = { cat = "CPU", nombre = "Procesador nuevo", precio = 120, usado = false, fallo = 0.02, watts = 65 },
	cpu_reac = { cat = "CPU", nombre = "Procesador reacondicionado", precio = 60, usado = true, fallo = 0.15, watts = 65 },

	ram_nuevo = { cat = "RAM", nombre = "Memoria RAM nueva", precio = 50, usado = false, fallo = 0.02, watts = 5 },
	ram_reac = { cat = "RAM", nombre = "Memoria RAM reacondicionada", precio = 25, usado = true, fallo = 0.12, watts = 5 },

	gpu_nueva = { cat = "GPU", nombre = "Gráfica última generación", precio = 250, usado = false, fallo = 0.02, watts = 220, espacio = 3 },
	gpu_reac = { cat = "GPU", nombre = "Gráfica reacondicionada", precio = 120, usado = true, fallo = 0.18, watts = 220, espacio = 3 },

	psu_buena = { cat = "PSU", nombre = "Fuente certificada 650W", precio = 90, usado = false, fallo = 0.02, suministro = 650 },
	psu_reac = { cat = "PSU", nombre = "Fuente reacondicionada 650W", precio = 45, usado = true, fallo = 0.12, suministro = 650 },
	psu_generica = { cat = "PSU", nombre = "Fuente genérica dudosa 300W", precio = 25, usado = false, fallo = 0.30, suministro = 300 },

	rgb_nuevo = { cat = "RGB", nombre = "Kit RGB nuevo", precio = 40, usado = false, fallo = 0.02, watts = 30 },
	rgb_reac = { cat = "RGB", nombre = "Kit RGB reacondicionado", precio = 18, usado = true, fallo = 0.10, watts = 30 },
}

-- Orden en que aparecen en el Mercado (agrupadas por categoria).
Config.ORDEN_ITEMS = {
	"case_grande", "case_retro",
	"cpu_nuevo", "cpu_reac",
	"ram_nuevo", "ram_reac",
	"gpu_nueva", "gpu_reac",
	"psu_buena", "psu_reac", "psu_generica",
	"rgb_nuevo", "rgb_reac",
}

-- Arquetipos de clientes del documento de concepto.
-- cumple(instaladas) dice si la PC final cumple con lo que pidio el cliente.
-- Si no cumple, paga solo la mitad.
Config.CLIENTES = {
	{
		id = "rgb",
		nombre = "El Fanático del RGB",
		frase = "¡Quiero que ABSOLUTAMENTE TODO tenga luces de colores! Si no brilla, no la quiero.",
		pista = "Pide: kit de luces RGB. Reto: muchos cables (espagueti) y más consumo de energía.",
		pago = 600,
		tiempo = 300,
		cables = 8,
		color = Color3.fromRGB(255, 80, 200),
		cumple = function(inst)
			return inst.RGB ~= nil
		end,
	},
	{
		id = "ahorrador",
		nombre = "El Ahorrador Peligroso",
		frase = "Ponme la gráfica más potente... pero conéctala a la fuente genérica, que es barata.",
		pista = "Pide: tarjeta gráfica + fuente genérica. Reto: puede haber humo o incendio al encender.",
		pago = 650,
		tiempo = 270,
		cables = 5,
		color = Color3.fromRGB(240, 190, 60),
		cumple = function(inst)
			return inst.GPU ~= nil and inst.PSU == "psu_generica"
		end,
	},
	{
		id = "retro",
		nombre = "El Retro-Gamer",
		frase = "Quiero esta gráfica gigante dentro del gabinete de los 90. ¡Tiene que caber, a la fuerza!",
		pista = "Pide: tarjeta gráfica + gabinete retro. Reto: forzar piezas grandes en un espacio chico.",
		pago = 700,
		tiempo = 270,
		cables = 5,
		color = Color3.fromRGB(110, 190, 120),
		cumple = function(inst)
			return inst.GPU ~= nil and inst.CASE == "case_retro"
		end,
	},
}

return Config
