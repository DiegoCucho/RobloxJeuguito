-- Script: ServerScriptService/GameServer
-- Logica del "Simulador de Ensamblaje de PC" (ODS 12) + construccion del taller en 3D.
-- El estado de cada jugador vive aqui en el servidor; el cliente solo muestra la interfaz.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local ITEMS = Config.ITEMS

local Accion = Instance.new("RemoteEvent")
Accion.Name = "Accion"
Accion.Parent = ReplicatedStorage

local Estado = Instance.new("RemoteEvent")
Estado.Name = "Estado"
Estado.Parent = ReplicatedStorage

----------------------------------------------------------------------
-- TALLER EN 3D (decoracion + efectos)
-- El taller se construye flotando en el cielo para no chocar con tu mapa.
-- Cambia ORIGEN si lo quieres en otro lugar.
----------------------------------------------------------------------
local ORIGEN = Vector3.new(0, 100, 0)

local function parte(padre, nombre, tam, pos, color, material)
	local p = Instance.new("Part")
	p.Name = nombre
	p.Anchored = true
	p.Size = tam
	p.Position = ORIGEN + pos
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = padre
	return p
end

local function textoEnParte(p, cara, txt, fondo, colorTexto, tamano)
	local sg = Instance.new("SurfaceGui")
	sg.Face = cara
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 40
	sg.Parent = p
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, 0, 1, 0)
	l.BackgroundColor3 = fondo
	l.BackgroundTransparency = fondo and 0 or 1
	l.TextColor3 = colorTexto
	l.Font = Enum.Font.GothamBold
	l.TextSize = tamano
	l.TextWrapped = true
	l.Text = txt
	l.Parent = sg
	return l
end

local taller = Instance.new("Model")
taller.Name = "TallerDePC"
taller.Parent = Workspace

-- Suelo y paredes (en Roblox la cara "Back" de una parte mira hacia +Z)
parte(taller, "Suelo", Vector3.new(70, 1, 50), Vector3.new(0, 0.5, 0), Color3.fromRGB(70, 74, 84), Enum.Material.Concrete)
parte(taller, "ParedFondo", Vector3.new(70, 16, 1), Vector3.new(0, 9, -25), Color3.fromRGB(200, 205, 215))
parte(taller, "ParedFrente", Vector3.new(70, 16, 1), Vector3.new(0, 9, 25), Color3.fromRGB(200, 205, 215))
parte(taller, "ParedIzq", Vector3.new(1, 16, 50), Vector3.new(-35, 9, 0), Color3.fromRGB(190, 196, 208))
parte(taller, "ParedDer", Vector3.new(1, 16, 50), Vector3.new(35, 9, 0), Color3.fromRGB(190, 196, 208))

local cartel = parte(taller, "Cartel", Vector3.new(30, 5, 0.4), Vector3.new(0, 11, -24.3), Color3.fromRGB(24, 28, 38))
textoEnParte(cartel, Enum.NormalId.Back, "TALLER DE PCs  ♻  ODS 12", Color3.fromRGB(24, 28, 38), Color3.fromRGB(90, 220, 140), 60)

-- Mesa de trabajo
parte(taller, "MesaTope", Vector3.new(16, 1, 7), Vector3.new(0, 4, -14), Color3.fromRGB(150, 110, 70), Enum.Material.Wood)
for _, dx in ipairs({ -7, 7 }) do
	for _, dz in ipairs({ -16, -12 }) do
		parte(taller, "MesaPata", Vector3.new(1, 3, 1), Vector3.new(dx, 2.5, dz), Color3.fromRGB(110, 80, 50), Enum.Material.Wood)
	end
end

-- PC sobre la mesa + monitor
local pcCaja = parte(taller, "PCCaja", Vector3.new(3.5, 5, 4), Vector3.new(-4, 7, -14), Color3.fromRGB(35, 38, 48))
local monitor = parte(taller, "Monitor", Vector3.new(6, 4, 0.5), Vector3.new(3, 7, -15), Color3.fromRGB(15, 15, 18))
local pantallaLabel = textoEnParte(monitor, Enum.NormalId.Back, "Apagado", Color3.fromRGB(10, 10, 12), Color3.new(1, 1, 1), 50)

local humo = Instance.new("ParticleEmitter")
humo.Rate = 45
humo.Lifetime = NumberRange.new(2, 3)
humo.Speed = NumberRange.new(5, 8)
humo.SpreadAngle = Vector2.new(25, 25)
humo.EmissionDirection = Enum.NormalId.Top
humo.Color = ColorSequence.new(Color3.fromRGB(90, 90, 90))
humo.Size = NumberSequence.new(2, 6)
humo.Transparency = NumberSequence.new(0.2, 1)
humo.Enabled = false
humo.Parent = pcCaja

-- Estantes con cajas de piezas (decoracion)
for fila = 1, 3 do
	parte(taller, "Estante", Vector3.new(3, 0.5, 22), Vector3.new(31, 1 + fila * 3.5, 0), Color3.fromRGB(90, 96, 110))
	for i = 1, 6 do
		parte(
			taller,
			"CajaPieza",
			Vector3.new(2, 2, 2.4),
			Vector3.new(31, 2.3 + fila * 3.5, -10 + i * 3.2),
			Color3.fromHSV((fila * 6 + i) / 20, 0.5, 0.85)
		)
	end
end

-- Mostrador y cliente
parte(taller, "Mostrador", Vector3.new(10, 3, 3), Vector3.new(-18, 2.5, -2), Color3.fromRGB(120, 90, 60), Enum.Material.Wood)
parte(taller, "ClientePiernas", Vector3.new(2, 2, 1), Vector3.new(-18, 2, -8), Color3.fromRGB(50, 60, 90))
local clienteCuerpo = parte(taller, "ClienteCuerpo", Vector3.new(2, 2.4, 1), Vector3.new(-18, 4.2, -8), Color3.fromRGB(110, 190, 120))
local clienteCabeza = parte(taller, "ClienteCabeza", Vector3.new(1.8, 1.8, 1.8), Vector3.new(-18, 6.3, -8), Color3.fromRGB(240, 200, 160))
clienteCabeza.Shape = Enum.PartType.Ball

local bb = Instance.new("BillboardGui")
bb.Size = UDim2.new(0, 340, 0, 120)
bb.StudsOffset = Vector3.new(0, 4, 0)
bb.AlwaysOnTop = true
bb.Parent = clienteCabeza
local bbFondo = Instance.new("Frame")
bbFondo.Size = UDim2.new(1, 0, 1, 0)
bbFondo.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
bbFondo.BackgroundTransparency = 0.15
bbFondo.Parent = bb
Instance.new("UICorner").Parent = bbFondo
local bbNombre = Instance.new("TextLabel")
bbNombre.Size = UDim2.new(1, -12, 0, 26)
bbNombre.Position = UDim2.new(0, 6, 0, 4)
bbNombre.BackgroundTransparency = 1
bbNombre.Font = Enum.Font.GothamBold
bbNombre.TextSize = 20
bbNombre.TextColor3 = Color3.fromRGB(250, 210, 90)
bbNombre.Text = "..."
bbNombre.Parent = bbFondo
local bbFrase = Instance.new("TextLabel")
bbFrase.Size = UDim2.new(1, -12, 1, -34)
bbFrase.Position = UDim2.new(0, 6, 0, 30)
bbFrase.BackgroundTransparency = 1
bbFrase.Font = Enum.Font.Gotham
bbFrase.TextSize = 15
bbFrase.TextWrapped = true
bbFrase.TextColor3 = Color3.new(1, 1, 1)
bbFrase.Text = "Esperando al siguiente cliente..."
bbFrase.Parent = bbFondo

-- Punto de aparicion de los jugadores (desactiva los otros SpawnLocation del mapa)
local spawn = Instance.new("SpawnLocation")
spawn.Name = "SpawnTaller"
spawn.Anchored = true
spawn.Size = Vector3.new(8, 1, 8)
spawn.Position = ORIGEN + Vector3.new(0, 1.5, 15)
spawn.Neutral = true
spawn.Duration = 0
spawn.Transparency = 0.6
spawn.Color = Color3.fromRGB(90, 150, 240)
spawn.Parent = taller
for _, d in ipairs(Workspace:GetDescendants()) do
	if d:IsA("SpawnLocation") and d ~= spawn then
		d.Enabled = false
	end
end

local tokenPantalla = 0
local function pantalla(txt, fondo, colorTexto, vuelveApagado)
	tokenPantalla = tokenPantalla + 1
	local mio = tokenPantalla
	pantallaLabel.Text = txt
	pantallaLabel.BackgroundColor3 = fondo
	pantallaLabel.TextColor3 = colorTexto or Color3.new(1, 1, 1)
	if vuelveApagado then
		task.delay(vuelveApagado, function()
			if tokenPantalla == mio then
				pantallaLabel.Text = "Apagado"
				pantallaLabel.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
				pantallaLabel.TextColor3 = Color3.new(1, 1, 1)
			end
		end)
	end
end

local function efectoHumo()
	humo.Enabled = true
	local ex = Instance.new("Explosion")
	ex.Position = pcCaja.Position
	ex.BlastRadius = 6
	ex.BlastPressure = 0
	ex.DestroyJointRadiusPercent = 0
	ex.ExplosionType = Enum.ExplosionType.NoCraters
	ex.Parent = Workspace
	pantalla("SIN SEÑAL", Color3.fromRGB(0, 0, 0), Color3.new(1, 1, 1), 6)
	task.delay(6, function()
		humo.Enabled = false
	end)
end

local function mundo(st)
	if st.cliente then
		bbNombre.Text = st.cliente.nombre
		bbFrase.Text = st.cliente.frase
		clienteCuerpo.Color = st.cliente.color
		clienteCabeza.Transparency = 0
		clienteCuerpo.Transparency = 0
	else
		bbNombre.Text = "..."
		bbFrase.Text = "Esperando al siguiente cliente..."
	end
end

----------------------------------------------------------------------
-- ESTADO DE CADA JUGADOR
----------------------------------------------------------------------
local estados = {}

local function barajar(lista)
	for i = #lista, 2, -1 do
		local j = math.random(1, i)
		lista[i], lista[j] = lista[j], lista[i]
	end
	return lista
end

local function nuevaCola()
	local cola = {}
	for i = 1, Config.TOTAL_CLIENTES do
		table.insert(cola, ((i - 1) % #Config.CLIENTES) + 1)
	end
	return barajar(cola)
end

local function nuevoEstado()
	return {
		dinero = Config.DINERO_INICIAL,
		ewaste = 0,
		ods = 0,
		atendidos = 0,
		exitos = 0,
		multas = 0,
		cola = nuevaCola(),
		cliente = nil,
		inicio = 0,
		inventario = {},
		instaladas = {},
		pasta = nil, -- "ok" | "poca" | "mucha"
		cables = nil, -- "ordenados" | "espagueti"
		cajas = 0,
		bsods = 0,
		fin = false,
	}
end

local function copiarLista(t)
	local r = {}
	for i, v in ipairs(t) do
		r[i] = v
	end
	return r
end

local function copiarMapa(t)
	local r = {}
	for k, v in pairs(t) do
		r[k] = v
	end
	return r
end

local function snapshot(st)
	local restante = 0
	if st.cliente then
		restante = math.max(0, st.cliente.tiempo - (os.clock() - st.inicio))
	end
	return {
		dinero = st.dinero,
		ewaste = st.ewaste,
		ods = st.ods,
		atendidos = st.atendidos,
		total = Config.TOTAL_CLIENTES,
		exitos = st.exitos,
		multas = st.multas,
		clienteId = st.cliente and st.cliente.id or nil,
		restante = restante,
		inventario = copiarLista(st.inventario),
		instaladas = copiarMapa(st.instaladas),
		pasta = st.pasta ~= nil,
		cables = st.cables ~= nil,
		cajas = st.cajas,
		fin = st.fin,
	}
end

local function push(player, mensaje, tipo)
	local st = estados[player]
	if not st then
		return
	end
	mundo(st)
	Estado:FireClient(player, snapshot(st), mensaje, tipo)
end

local function obtener(player)
	if not estados[player] then
		estados[player] = nuevoEstado()
	end
	return estados[player]
end

local function devolverInstaladas(st)
	for _, id in pairs(st.instaladas) do
		table.insert(st.inventario, id)
	end
	st.instaladas = {}
	st.pasta = nil
	st.cables = nil
end

local function siguienteCliente(st)
	devolverInstaladas(st)
	local idx = table.remove(st.cola, 1)
	st.cliente = Config.CLIENTES[idx]
	st.inicio = os.clock()
	st.bsods = 0
end

-- Aplica la multa si el medidor de e-waste se lleno. Devuelve texto extra.
local function revisarMulta(st)
	if st.ewaste >= Config.EWASTE_MAX then
		st.dinero = math.max(0, st.dinero - Config.MULTA)
		st.ewaste = Config.EWASTE_TRAS_MULTA
		st.multas = st.multas + 1
		return " ¡Llegó el inspector ambiental! Multa de $" .. Config.MULTA .. " por tanta basura electrónica."
	end
	return ""
end

local function sumarEwaste(st, cantidad)
	st.ewaste = st.ewaste + cantidad
end

local function terminarCliente(player, st, texto, tipo)
	if st.cajas > 0 then
		sumarEwaste(st, st.cajas * Config.EWASTE_CAJA)
		texto = texto .. " Dejaste " .. st.cajas .. " caja(s) tirada(s): +" .. (st.cajas * Config.EWASTE_CAJA) .. " e-waste."
		st.cajas = 0
	end
	texto = texto .. revisarMulta(st)
	st.atendidos = st.atendidos + 1
	st.cliente = nil
	if st.atendidos >= Config.TOTAL_CLIENTES then
		st.fin = true
		push(player, texto, tipo)
		return
	end
	push(player, texto .. " (Siguiente cliente en 4 segundos...)", tipo)
	task.delay(4, function()
		if estados[player] == st and not st.fin and not st.cliente then
			siguienteCliente(st)
			push(player, "Llegó un cliente nuevo: " .. st.cliente.nombre .. ".", "info")
		end
	end)
end

----------------------------------------------------------------------
-- PRUEBA DE ENCENDIDO
----------------------------------------------------------------------
local function probar(player, st)
	local inst = st.instaladas
	local c = st.cliente

	local demanda = 0
	for _, id in pairs(inst) do
		demanda = demanda + (ITEMS[id].watts or 0)
	end
	local psu = ITEMS[inst.PSU]
	local sobrecarga = demanda > psu.suministro * 0.8

	-- 1) Humo: pasta mal puesta, fuente sobrecargada o fuente defectuosa
	local causaHumo = nil
	if st.pasta == "poca" then
		causaHumo = "El procesador se sobrecalentó y se incendió: faltó pasta térmica."
	elseif st.pasta == "mucha" then
		causaHumo = "Cortocircuito: la pasta térmica de sobra manchó la placa base."
	elseif sobrecarga and math.random() < 0.7 then
		causaHumo = "La fuente no aguantó el consumo de energía y empezó a echar humo."
	elseif math.random() < psu.fallo then
		causaHumo = "La fuente salió defectuosa y echó humo."
	end

	if causaHumo then
		efectoHumo()
		-- se pierden la fuente y el procesador; el resto de piezas se salva
		inst.PSU = nil
		inst.CPU = nil
		sumarEwaste(st, Config.EWASTE_HUMO)
		devolverInstaladas(st)
		terminarCliente(player, st, "🔥 " .. causaHumo .. " El cliente se fue sin pagar. +" .. Config.EWASTE_HUMO .. " e-waste.", "error")
		return
	end

	-- 2) Pantallazo azul: alguna pieza falla (mas probable con cables en espagueti)
	local mult = (st.cables == "espagueti") and 1.6 or 1
	local falla = nil
	for _, cat in ipairs({ "CPU", "RAM", "GPU", "RGB" }) do
		local id = inst[cat]
		if id and not falla and math.random() < ITEMS[id].fallo * mult then
			falla = cat
		end
	end

	if falla then
		local nombre = ITEMS[inst[falla]].nombre
		inst[falla] = nil
		if falla == "CPU" then
			st.pasta = nil
		end
		st.bsods = st.bsods + 1
		sumarEwaste(st, Config.EWASTE_PIEZA_FALLA)
		pantalla("☹ PANTALLAZO AZUL", Color3.fromRGB(0, 80, 200), Color3.new(1, 1, 1), 5)
		local extra = revisarMulta(st)
		local causa = (st.cables == "espagueti") and " (los cables hechos espagueti no ayudaron)" or ""
		push(
			player,
			"Pantallazo azul: falló «" .. nombre .. "»" .. causa .. ". Hay que desecharla (+" .. Config.EWASTE_PIEZA_FALLA .. " e-waste) y poner otra. El cliente paga 10% menos por cada fallo." .. extra,
			"error"
		)
		return
	end

	-- 3) Todo funciona
	local pago = c.pago
	local cumplio = c.cumple(inst)
	if not cumplio then
		pago = math.floor(pago * 0.5)
	end
	pago = math.max(0, math.floor(pago * (1 - 0.1 * st.bsods)))

	local bonus, odsGanado = 0, 0
	for _, id in pairs(inst) do
		if ITEMS[id].usado then
			bonus = bonus + 15
			odsGanado = odsGanado + 10
		end
	end

	st.dinero = st.dinero + pago + bonus
	st.ods = st.ods + odsGanado
	st.exitos = st.exitos + 1
	st.instaladas = {}
	st.pasta = nil
	st.cables = nil
	pantalla("✔ Windows listo", Color3.fromRGB(20, 120, 60), Color3.new(1, 1, 1), 5)

	local txt = "✅ ¡La PC funciona! Cobraste $" .. pago
	if not cumplio then
		txt = txt .. " (la mitad: no era exactamente lo que pidió el cliente)"
	end
	if bonus > 0 then
		txt = txt .. ", más $" .. bonus .. " de bono ecológico y +" .. odsGanado .. " puntos ODS 12 por usar piezas reacondicionadas ♻"
	end
	txt = txt .. "."
	terminarCliente(player, st, txt, "ok")
end

----------------------------------------------------------------------
-- ACCIONES DEL JUGADOR
----------------------------------------------------------------------
local NOMBRE_CAT = Config.NOMBRE_CATEGORIA

Accion.OnServerEvent:Connect(function(player, accion, a, b)
	local st = obtener(player)

	if accion == "Listo" then
		push(player, "¡Bienvenido al taller! Compra piezas en el Mercado, instálalas en la pestaña Montaje y enciende la PC.", "info")
		if not st.cliente and not st.fin then
			siguienteCliente(st)
			push(player, "Llegó un cliente: " .. st.cliente.nombre .. ".", "info")
		end
		return
	end

	if accion == "Reiniciar" then
		if st.fin then
			estados[player] = nuevoEstado()
			local nuevo = estados[player]
			siguienteCliente(nuevo)
			push(player, "Nuevo turno de trabajo. ¡Suerte!", "info")
		end
		return
	end

	if st.fin or not st.cliente then
		return
	end

	if accion == "Comprar" then
		local item = type(a) == "string" and ITEMS[a] or nil
		if not item then
			return
		end
		if st.dinero < item.precio then
			push(player, "No te alcanza la plata para " .. item.nombre .. ".", "error")
			return
		end
		st.dinero = st.dinero - item.precio
		table.insert(st.inventario, a)
		st.cajas = st.cajas + 1
		push(player, "Compraste " .. item.nombre .. ". Se generó una caja de cartón: ¡recíclala en Montaje!", "info")

	elseif accion == "Reciclar" then
		if st.cajas > 0 then
			local n = st.cajas
			st.cajas = 0
			st.ods = st.ods + n
			push(player, "♻ Reciclaste " .. n .. " caja(s): +" .. n .. " puntos ODS 12.", "ok")
		end

	elseif accion == "Instalar" then
		local idx = type(a) == "string" and table.find(st.inventario, a) or nil
		if not idx then
			return
		end
		local item = ITEMS[a]
		if st.instaladas[item.cat] then
			push(player, "Ese espacio ya está ocupado. Quita la pieza actual primero.", "error")
			return
		end
		if item.cat ~= "CASE" and not st.instaladas.CASE then
			push(player, "Primero instala el gabinete.", "error")
			return
		end
		local forzado = false
		if item.cat == "GPU" then
			local caja = ITEMS[st.instaladas.CASE]
			if caja.espacio < item.espacio then
				forzado = true
			end
		end

		if b == true then
			table.remove(st.inventario, idx)
			st.instaladas[item.cat] = a
			if item.cat == "CPU" then
				st.pasta = nil
			end
			push(player, forzado and "¡Lograste meter la gráfica a la fuerza en el gabinete chico!" or ("Instalaste " .. item.nombre .. "."), "ok")
		else
			if forzado or math.random() < 0.5 then
				table.remove(st.inventario, idx)
				local cuanto = forzado and Config.EWASTE_PIEZA_FORZADA or Config.EWASTE_PIEZA_ROTA
				sumarEwaste(st, cuanto)
				local extra = revisarMulta(st)
				push(
					player,
					"💥 ¡Se te resbaló y se rompió " .. item.nombre .. (forzado and " al forzarla" or "") .. "! Pieza perdida: +" .. cuanto .. " e-waste." .. extra,
					"error"
				)
			else
				push(player, "Se te resbaló " .. item.nombre .. ", pero la alcanzaste a atrapar. Intenta de nuevo.", "aviso")
			end
		end

	elseif accion == "Quitar" then
		local cat = type(a) == "string" and a or nil
		if not cat or not NOMBRE_CAT[cat] or not st.instaladas[cat] then
			return
		end
		if cat == "CASE" then
			for otra, _ in pairs(st.instaladas) do
				if otra ~= "CASE" then
					push(player, "Primero quita las otras piezas del gabinete.", "error")
					return
				end
			end
		end
		table.insert(st.inventario, st.instaladas[cat])
		st.instaladas[cat] = nil
		if cat == "CPU" then
			st.pasta = nil
		end
		if cat == "PSU" then
			st.cables = nil
		end
		push(player, "Quitaste la pieza (queda en tu inventario).", "info")

	elseif accion == "Pasta" then
		if not st.instaladas.CPU then
			push(player, "Primero instala el procesador.", "error")
			return
		end
		if st.pasta ~= nil or type(a) ~= "number" then
			return
		end
		local nivel = math.clamp(a, 0, 1)
		if nivel < 0.35 then
			st.pasta = "poca"
		elseif nivel > 0.75 then
			st.pasta = "mucha"
		else
			st.pasta = "ok"
		end
		push(player, "Aplicaste la pasta térmica. ¿Habrá sido la cantidad justa? Lo sabrás al encender...", "info")

	elseif accion == "Cables" then
		if not (st.instaladas.CASE and st.instaladas.PSU) then
			push(player, "Instala el gabinete y la fuente antes de ordenar cables.", "error")
			return
		end
		if st.cables ~= nil or type(a) ~= "number" then
			return
		end
		st.cables = (a >= 2) and "espagueti" or "ordenados"
		push(player, "Terminaste de conectar los cables.", "info")

	elseif accion == "Encender" then
		local inst = st.instaladas
		local faltan = {}
		for _, cat in ipairs({ "CASE", "CPU", "RAM", "PSU" }) do
			if not inst[cat] then
				table.insert(faltan, NOMBRE_CAT[cat])
			end
		end
		if #faltan > 0 then
			push(player, "Faltan piezas: " .. table.concat(faltan, ", ") .. ".", "error")
			return
		end
		if not st.pasta then
			push(player, "Falta aplicar la pasta térmica al procesador.", "error")
			return
		end
		if not st.cables then
			push(player, "Falta ordenar los cables.", "error")
			return
		end
		pantalla("Iniciando...", Color3.fromRGB(30, 30, 40), Color3.new(1, 1, 1))
		probar(player, st)
	end
end)

----------------------------------------------------------------------
-- TIEMPO LIMITE POR CLIENTE
----------------------------------------------------------------------
task.spawn(function()
	while true do
		task.wait(1)
		for player, st in pairs(estados) do
			if st.cliente and not st.fin then
				if os.clock() - st.inicio >= st.cliente.tiempo then
					devolverInstaladas(st)
					terminarCliente(player, st, "⏰ ¡Se acabó el tiempo! El cliente se cansó de esperar y se fue sin pagar.", "error")
				end
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	estados[player] = nil
end)
