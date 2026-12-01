-- LocalScript: StarterPlayer/StarterPlayerScripts/GameClient
-- Interfaz y minijuegos del "Simulador de Ensamblaje de PC" (ODS 12).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Accion = ReplicatedStorage:WaitForChild("Accion")
local Estado = ReplicatedStorage:WaitForChild("Estado")

local jugador = Players.LocalPlayer

local C = {
	fondo = Color3.fromRGB(24, 28, 38),
	panel = Color3.fromRGB(38, 44, 60),
	texto = Color3.fromRGB(235, 238, 245),
	verde = Color3.fromRGB(70, 190, 110),
	rojo = Color3.fromRGB(225, 80, 80),
	amarillo = Color3.fromRGB(245, 200, 70),
	azul = Color3.fromRGB(80, 140, 235),
	gris = Color3.fromRGB(120, 128, 145),
}

local clientesPorId = {}
for _, c in ipairs(Config.CLIENTES) do
	clientesPorId[c.id] = c
end

----------------------------------------------------------------------
-- Helpers de interfaz
----------------------------------------------------------------------
local function crear(clase, props, padre)
	local o = Instance.new(clase)
	for k, v in pairs(props) do
		o[k] = v
	end
	o.Parent = padre
	return o
end

local function redondear(o, r)
	crear("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o)
end

local function lbl(padre, props)
	local base = {
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		TextColor3 = C.texto,
		TextSize = 16,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
	}
	for k, v in pairs(props) do
		base[k] = v
	end
	return crear("TextLabel", base, padre)
end

local function btn(padre, props, alClic)
	local base = {
		BackgroundColor3 = C.azul,
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		AutoButtonColor = true,
	}
	for k, v in pairs(props) do
		base[k] = v
	end
	local b = crear("TextButton", base, padre)
	redondear(b, 8)
	if alClic then
		b.MouseButton1Click:Connect(alClic)
	end
	return b
end

local function limpiar(frame)
	for _, h in ipairs(frame:GetChildren()) do
		if not h:IsA("UIListLayout") and not h:IsA("UIPadding") and not h:IsA("UIGridLayout") then
			h:Destroy()
		end
	end
end

local function barajar(lista)
	for i = #lista, 2, -1 do
		local j = math.random(1, i)
		lista[i], lista[j] = lista[j], lista[i]
	end
	return lista
end

----------------------------------------------------------------------
-- Pantalla principal
----------------------------------------------------------------------
local gui = crear("ScreenGui", { Name = "SimuladorPC", ResetOnSpawn = false }, jugador:WaitForChild("PlayerGui"))

-- Barra superior (HUD)
local hud = crear("Frame", { Size = UDim2.new(1, 0, 0, 64), BackgroundColor3 = C.fondo, BorderSizePixel = 0 }, gui)
local lblDinero = lbl(hud, { Position = UDim2.new(0, 12, 0, 6), Size = UDim2.new(0, 200, 0, 26), TextSize = 22, Font = Enum.Font.GothamBold, TextColor3 = C.verde, Text = "$ 0" })
local lblOds = lbl(hud, { Position = UDim2.new(0, 12, 0, 34), Size = UDim2.new(0, 220, 0, 24), Text = "♻ Puntos ODS 12: 0" })
local lblProgreso = lbl(hud, { Position = UDim2.new(0, 250, 0, 6), Size = UDim2.new(0, 200, 0, 26), TextSize = 18, Text = "Cliente 0/0" })
local lblTiempo = lbl(hud, { Position = UDim2.new(0, 250, 0, 34), Size = UDim2.new(0, 200, 0, 24), Font = Enum.Font.GothamBold, Text = "Tiempo: --:--" })

local ewGrupo = crear("Frame", { Position = UDim2.new(0.55, 0, 0, 8), Size = UDim2.new(0.43, 0, 0, 48), BackgroundTransparency = 1 }, hud)
local lblEw = lbl(ewGrupo, { Size = UDim2.new(1, 0, 0, 22), Text = "🗑 Medidor de E-Waste: 0/100", Font = Enum.Font.GothamBold })
local ewFondo = crear("Frame", { Position = UDim2.new(0, 0, 0, 26), Size = UDim2.new(1, 0, 0, 18), BackgroundColor3 = C.panel }, ewGrupo)
redondear(ewFondo, 9)
local ewRelleno = crear("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.verde }, ewFondo)
redondear(ewRelleno, 9)

-- Panel izquierdo: cliente + mensajes
local izq = crear("Frame", { Position = UDim2.new(0, 8, 0, 72), Size = UDim2.new(0.32, -12, 1, -80), BackgroundTransparency = 1 }, gui)

local tarjeta = crear("Frame", { Size = UDim2.new(1, 0, 0, 210), BackgroundColor3 = C.panel }, izq)
redondear(tarjeta, 10)
local lblClienteNombre = lbl(tarjeta, { Position = UDim2.new(0, 12, 0, 8), Size = UDim2.new(1, -24, 0, 26), TextSize = 21, Font = Enum.Font.GothamBold, TextColor3 = C.amarillo, Text = "Esperando cliente..." })
local lblClienteFrase = lbl(tarjeta, { Position = UDim2.new(0, 12, 0, 40), Size = UDim2.new(1, -24, 0, 80), TextSize = 16, Text = "" })
local lblClientePista = lbl(tarjeta, { Position = UDim2.new(0, 12, 0, 124), Size = UDim2.new(1, -24, 0, 80), TextSize = 14, TextColor3 = C.amarillo, Text = "" })

local msgCaja = crear("Frame", { Position = UDim2.new(0, 0, 0, 220), Size = UDim2.new(1, 0, 1, -220), BackgroundColor3 = C.panel }, izq)
redondear(msgCaja, 10)
local lblMensaje = lbl(msgCaja, { Position = UDim2.new(0, 12, 0, 10), Size = UDim2.new(1, -24, 1, -20), TextSize = 17, Text = "" })

-- Panel derecho: pestanas Mercado / Montaje
local der = crear("Frame", { Position = UDim2.new(0.32, 4, 0, 72), Size = UDim2.new(0.68, -12, 1, -80), BackgroundColor3 = C.fondo }, gui)
redondear(der, 10)
local btnTabMercado = btn(der, { Position = UDim2.new(0, 6, 0, 6), Size = UDim2.new(0.5, -9, 0, 36), Text = "🛒 Mercado" })
local btnTabMontaje = btn(der, { Position = UDim2.new(0.5, 3, 0, 6), Size = UDim2.new(0.5, -9, 0, 36), Text = "🔧 Montaje" })

local function crearPagina()
	local f = crear("ScrollingFrame", {
		Position = UDim2.new(0, 6, 0, 48),
		Size = UDim2.new(1, -12, 1, -54),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 8,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, der)
	crear("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, f)
	return f
end
local paginaMercado = crearPagina()
local paginaMontaje = crearPagina()

----------------------------------------------------------------------
-- Estado recibido del servidor
----------------------------------------------------------------------
local estado = nil
local recibidoEn = 0
local pestana = "mercado"

----------------------------------------------------------------------
-- Ventana de minijuegos (modal)
----------------------------------------------------------------------
local modal = crear("Frame", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.45,
	Visible = false,
	ZIndex = 10,
	Active = true,
}, gui)
local modalCaja = crear("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, 520, 0, 330),
	BackgroundColor3 = C.fondo,
}, modal)
redondear(modalCaja, 14)
local modalTitulo = lbl(modalCaja, { Position = UDim2.new(0, 20, 0, 12), Size = UDim2.new(1, -150, 0, 30), TextSize = 21, Font = Enum.Font.GothamBold, Text = "" })
local modalCuerpo = crear("Frame", { Position = UDim2.new(0, 0, 0, 56), Size = UDim2.new(1, 0, 1, -56), BackgroundTransparency = 1 }, modalCaja)

local conexiones = {}
local function conectar(senal, fn)
	table.insert(conexiones, senal:Connect(fn))
end

local function cerrarModal()
	for _, c in ipairs(conexiones) do
		c:Disconnect()
	end
	conexiones = {}
	modal.Visible = false
	limpiar(modalCuerpo)
end

btn(modalCaja, { Position = UDim2.new(1, -112, 0, 10), Size = UDim2.new(0, 100, 0, 32), Text = "Cancelar", BackgroundColor3 = C.rojo, TextSize = 14 }, cerrarModal)

local function abrirModal(titulo)
	cerrarModal()
	modalTitulo.Text = titulo
	modal.Visible = true
	return modalCuerpo
end

-- Minijuego 1: instalar una pieza (timing). "Fisicas torpes": el marcador se mueve y hay que acertar.
local function iniciarInstalacion(id)
	local it = Config.ITEMS[id]
	local forzado = false
	if it.cat == "GPU" and estado.instaladas.CASE then
		local caja = Config.ITEMS[estado.instaladas.CASE]
		if caja.espacio < it.espacio then
			forzado = true
		end
	end

	local cuerpo = abrirModal("Instalar: " .. it.nombre)
	lbl(cuerpo, {
		Position = UDim2.new(0, 20, 0, 0),
		Size = UDim2.new(1, -40, 0, 60),
		TextSize = 15,
		Text = forzado and "¡No cabe en el gabinete! Tendrás que forzarla: la zona verde es MUY pequeña y si fallas se rompe."
			or "Pulsa INSTALAR cuando la línea blanca esté sobre la zona verde. Si fallas, la pieza se puede resbalar y romperse.",
	})

	local barra = crear("Frame", { Position = UDim2.new(0, 30, 0, 90), Size = UDim2.new(1, -60, 0, 36), BackgroundColor3 = C.panel }, cuerpo)
	redondear(barra, 8)
	local ancho = forzado and 0.08 or 0.22
	local inicioZona = math.random() * (1 - ancho)
	local zona = crear("Frame", { Position = UDim2.new(inicioZona, 0, 0, 0), Size = UDim2.new(ancho, 0, 1, 0), BackgroundColor3 = C.verde }, barra)
	redondear(zona, 8)
	local marcador = crear("Frame", { Position = UDim2.new(0, -3, 0, -5), Size = UDim2.new(0, 6, 1, 10), BackgroundColor3 = Color3.new(1, 1, 1) }, barra)

	local pos, dir = 0, 1
	local velocidad = forzado and 1.5 or 0.95
	conectar(RunService.Heartbeat, function(dt)
		pos = pos + dir * velocidad * dt
		if pos >= 1 then
			pos = 1
			dir = -1
		elseif pos <= 0 then
			pos = 0
			dir = 1
		end
		marcador.Position = UDim2.new(pos, -3, 0, -5)
	end)

	btn(cuerpo, { Position = UDim2.new(0.5, -90, 0, 170), Size = UDim2.new(0, 180, 0, 52), Text = "INSTALAR", TextSize = 22, BackgroundColor3 = C.verde }, function()
		local acierto = pos >= inicioZona and pos <= inicioZona + ancho
		cerrarModal()
		Accion:FireServer("Instalar", id, acierto)
	end)
end

-- Minijuego 2: pasta termica (precision). Mucha = corto, poca = se incendia.
local function iniciarPasta()
	local cuerpo = abrirModal("Dilema de la pasta térmica")
	lbl(cuerpo, {
		Position = UDim2.new(0, 20, 0, 0),
		Size = UDim2.new(1, -40, 0, 70),
		TextSize = 15,
		Text = "Mantén presionado el botón para echar pasta y suéltalo con el nivel dentro de la zona verde. Muy poca: el procesador se incendia. Demasiada: mancha la placa y hace corto.",
	})

	local barra = crear("Frame", { Position = UDim2.new(0, 30, 0, 90), Size = UDim2.new(1, -60, 0, 36), BackgroundColor3 = C.panel }, cuerpo)
	redondear(barra, 8)
	crear("Frame", { Position = UDim2.new(0.35, 0, 0, 0), Size = UDim2.new(0.4, 0, 1, 0), BackgroundColor3 = C.verde, BackgroundTransparency = 0.3 }, barra)
	local relleno = crear("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.azul, BackgroundTransparency = 0.45 }, barra)
	redondear(relleno, 8)

	local nivel = 0
	local presionando = false
	conectar(RunService.Heartbeat, function(dt)
		if presionando then
			nivel = math.min(1, nivel + dt * 0.45)
			relleno.Size = UDim2.new(nivel, 0, 1, 0)
		end
	end)

	local b = btn(cuerpo, { Position = UDim2.new(0.5, -130, 0, 170), Size = UDim2.new(0, 260, 0, 52), Text = "🧴 Mantén para echar pasta", TextSize = 18, BackgroundColor3 = C.azul })
	conectar(b.MouseButton1Down, function()
		presionando = true
	end)
	conectar(UserInputService.InputEnded, function(input)
		if presionando and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			presionando = false
			local final = nivel
			cerrarModal()
			if final > 0 then
				Accion:FireServer("Pasta", final)
			end
		end
	end)
end

-- Minijuego 3: ordenar cables (espagueti). Hay que tocar los numeros en orden.
local function iniciarCables(n)
	local cuerpo = abrirModal("Gestión de cables")
	lbl(cuerpo, {
		Position = UDim2.new(0, 20, 0, 0),
		Size = UDim2.new(1, -40, 0, 40),
		TextSize = 15,
		Text = "Toca los cables en orden, del 1 al " .. n .. ". Con 2 errores o más, los cables quedan hechos espagueti.",
	})
	local lblErr = lbl(cuerpo, { Position = UDim2.new(0, 20, 0, 258), Size = UDim2.new(1, -40, 0, 24), TextSize = 15, TextColor3 = C.amarillo, Text = "Errores: 0" })
	local grilla = crear("Frame", { Position = UDim2.new(0.5, -210, 0, 52), Size = UDim2.new(0, 420, 0, 190), BackgroundTransparency = 1 }, cuerpo)
	crear("UIGridLayout", { CellSize = UDim2.new(0, 94, 0, 54), CellPadding = UDim2.new(0, 10, 0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, grilla)

	local numeros = {}
	for i = 1, n do
		numeros[i] = i
	end
	barajar(numeros)

	local siguiente, errores = 1, 0
	for orden, num in ipairs(numeros) do
		local b
		b = btn(grilla, {
			Text = tostring(num),
			TextSize = 24,
			LayoutOrder = orden,
			BackgroundColor3 = Color3.fromHSV(math.random(), 0.65, 0.9),
		}, function()
			if num == siguiente then
				b.Text = "✔"
				b.Active = false
				b.BackgroundColor3 = C.gris
				siguiente = siguiente + 1
				if siguiente > n then
					cerrarModal()
					Accion:FireServer("Cables", errores)
				end
			else
				errores = errores + 1
				lblErr.Text = "Errores: " .. errores
			end
		end)
	end
end

----------------------------------------------------------------------
-- Dibujar las pestanas
----------------------------------------------------------------------
local function detalleItem(it)
	local t = "Falla ~" .. math.floor(it.fallo * 100 + 0.5) .. "%"
	if it.watts then
		t = t .. "  ·  Consumo " .. it.watts .. "W"
	end
	if it.suministro then
		t = t .. "  ·  Entrega " .. it.suministro .. "W"
	end
	if it.espacio then
		t = t .. "  ·  Tamaño " .. it.espacio
	end
	return t
end

local function renderMercado()
	limpiar(paginaMercado)
	local ultimaCat = nil
	for i, id in ipairs(Config.ORDEN_ITEMS) do
		local it = Config.ITEMS[id]
		if it.cat ~= ultimaCat then
			ultimaCat = it.cat
			lbl(paginaMercado, { Size = UDim2.new(1, 0, 0, 26), Text = Config.NOMBRE_CATEGORIA[it.cat], Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = C.amarillo, LayoutOrder = i * 10 - 1 })
		end
		local fila = crear("Frame", { Size = UDim2.new(1, -10, 0, 54), BackgroundColor3 = C.panel, LayoutOrder = i * 10 }, paginaMercado)
		redondear(fila, 8)
		lbl(fila, {
			Position = UDim2.new(0, 10, 0, 5),
			Size = UDim2.new(1, -140, 0, 22),
			Text = it.nombre .. (it.usado and "  ♻" or ""),
			TextColor3 = it.usado and C.verde or C.texto,
		})
		lbl(fila, { Position = UDim2.new(0, 10, 0, 29), Size = UDim2.new(1, -140, 0, 20), TextSize = 13, TextColor3 = C.gris, Text = detalleItem(it) })
		local alcanza = estado ~= nil and estado.dinero >= it.precio
		btn(fila, {
			Position = UDim2.new(1, -120, 0, 9),
			Size = UDim2.new(0, 110, 0, 36),
			Text = "Comprar $" .. it.precio,
			BackgroundColor3 = alcanza and C.verde or C.gris,
		}, function()
			Accion:FireServer("Comprar", id)
		end)
	end
end

local function renderMontaje()
	limpiar(paginaMontaje)
	local orden = 0
	local function nx()
		orden = orden + 1
		return orden
	end

	lbl(paginaMontaje, { Size = UDim2.new(1, 0, 0, 26), Text = "Espacios del PC", Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = C.amarillo, LayoutOrder = nx() })
	for _, cat in ipairs(Config.CATEGORIAS) do
		local id = estado.instaladas[cat]
		local fila = crear("Frame", { Size = UDim2.new(1, -10, 0, 40), BackgroundColor3 = C.panel, LayoutOrder = nx() }, paginaMontaje)
		redondear(fila, 8)
		lbl(fila, {
			Position = UDim2.new(0, 10, 0, 9),
			Size = UDim2.new(1, -110, 0, 22),
			TextColor3 = id and C.verde or C.gris,
			Text = Config.NOMBRE_CATEGORIA[cat] .. ": " .. (id and Config.ITEMS[id].nombre or "— vacío —"),
		})
		if id then
			btn(fila, { Position = UDim2.new(1, -90, 0, 5), Size = UDim2.new(0, 80, 0, 30), Text = "Quitar", BackgroundColor3 = C.rojo, TextSize = 14 }, function()
				Accion:FireServer("Quitar", cat)
			end)
		end
	end

	lbl(paginaMontaje, { Size = UDim2.new(1, 0, 0, 26), Text = "Inventario (" .. #estado.inventario .. ")", Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = C.amarillo, LayoutOrder = nx() })
	if #estado.inventario == 0 then
		lbl(paginaMontaje, { Size = UDim2.new(1, 0, 0, 22), TextColor3 = C.gris, Text = "Vacío. Compra piezas en el Mercado.", LayoutOrder = nx() })
	end
	for _, id in ipairs(estado.inventario) do
		local it = Config.ITEMS[id]
		local fila = crear("Frame", { Size = UDim2.new(1, -10, 0, 40), BackgroundColor3 = C.panel, LayoutOrder = nx() }, paginaMontaje)
		redondear(fila, 8)
		lbl(fila, {
			Position = UDim2.new(0, 10, 0, 9),
			Size = UDim2.new(1, -120, 0, 22),
			TextColor3 = it.usado and C.verde or C.texto,
			Text = it.nombre .. (it.usado and "  ♻" or ""),
		})
		btn(fila, { Position = UDim2.new(1, -100, 0, 5), Size = UDim2.new(0, 90, 0, 30), Text = "Instalar", TextSize = 14 }, function()
			iniciarInstalacion(id)
		end)
	end

	lbl(paginaMontaje, { Size = UDim2.new(1, 0, 0, 26), Text = "Acciones", Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = C.amarillo, LayoutOrder = nx() })
	local cliente = estado.clienteId and clientesPorId[estado.clienteId] or nil

	btn(paginaMontaje, {
		Size = UDim2.new(1, -10, 0, 40),
		LayoutOrder = nx(),
		Text = estado.pasta and "🧴 Pasta térmica aplicada ✔" or "🧴 Aplicar pasta térmica",
		BackgroundColor3 = estado.pasta and C.gris or C.azul,
	}, function()
		if not estado.pasta then
			iniciarPasta()
		end
	end)

	btn(paginaMontaje, {
		Size = UDim2.new(1, -10, 0, 40),
		LayoutOrder = nx(),
		Text = estado.cables and "🔌 Cables conectados ✔" or "🔌 Ordenar cables",
		BackgroundColor3 = estado.cables and C.gris or C.azul,
	}, function()
		if not estado.cables then
			iniciarCables(cliente and cliente.cables or 5)
		end
	end)

	btn(paginaMontaje, {
		Size = UDim2.new(1, -10, 0, 40),
		LayoutOrder = nx(),
		Text = "♻ Reciclar cajas (" .. estado.cajas .. ")",
		BackgroundColor3 = estado.cajas > 0 and C.verde or C.gris,
	}, function()
		Accion:FireServer("Reciclar")
	end)

	btn(paginaMontaje, {
		Size = UDim2.new(1, -10, 0, 50),
		LayoutOrder = nx(),
		Text = "⚡ ENCENDER PC",
		TextSize = 22,
		BackgroundColor3 = C.amarillo,
		TextColor3 = Color3.fromRGB(30, 30, 30),
	}, function()
		Accion:FireServer("Encender")
	end)
end

local function mostrarPestana()
	paginaMercado.Visible = pestana == "mercado"
	paginaMontaje.Visible = pestana == "montaje"
	btnTabMercado.BackgroundColor3 = pestana == "mercado" and C.azul or C.panel
	btnTabMontaje.BackgroundColor3 = pestana == "montaje" and C.azul or C.panel
	if estado then
		if pestana == "mercado" then
			renderMercado()
		else
			renderMontaje()
		end
	end
end

btnTabMercado.MouseButton1Click:Connect(function()
	pestana = "mercado"
	mostrarPestana()
end)
btnTabMontaje.MouseButton1Click:Connect(function()
	pestana = "montaje"
	mostrarPestana()
end)

----------------------------------------------------------------------
-- Pantalla de fin de turno
----------------------------------------------------------------------
local pantallaFin = crear("Frame", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.25,
	Visible = false,
	ZIndex = 20,
	Active = true,
}, gui)
local finCaja = crear("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, 540, 0, 400),
	BackgroundColor3 = C.fondo,
}, pantallaFin)
redondear(finCaja, 16)
lbl(finCaja, { Position = UDim2.new(0, 20, 0, 14), Size = UDim2.new(1, -40, 0, 36), TextSize = 28, Font = Enum.Font.GothamBold, TextColor3 = C.verde, Text = "¡Fin del turno!" })
local lblResumen = lbl(finCaja, { Position = UDim2.new(0, 20, 0, 60), Size = UDim2.new(1, -40, 0, 270), TextSize = 18, Text = "" })
btn(finCaja, { Position = UDim2.new(0.5, -110, 1, -64), Size = UDim2.new(0, 220, 0, 48), Text = "Jugar de nuevo", TextSize = 20, BackgroundColor3 = C.verde }, function()
	Accion:FireServer("Reiniciar")
end)

local function mostrarFin()
	local puntaje = estado.ods + estado.exitos * 10 - estado.ewaste
	local nota
	if puntaje >= 150 then
		nota = "A — ¡Técnico ejemplar! Ensamblas con cabeza y con conciencia ecológica."
	elseif puntaje >= 80 then
		nota = "B — Muy bien, pero aún puedes reciclar y reutilizar más."
	elseif puntaje >= 30 then
		nota = "C — Se nota que el e-waste te pesó. Prueba con más piezas reacondicionadas."
	else
		nota = "D — Mucha basura electrónica. Recicla las cajas y usa piezas de segunda mano."
	end
	lblResumen.Text = "Clientes atendidos: " .. estado.atendidos .. "  (PCs entregadas: " .. estado.exitos .. ")\n"
		.. "Dinero final: $" .. estado.dinero .. "\n"
		.. "Puntos ODS 12: " .. estado.ods .. "\n"
		.. "E-waste final: " .. estado.ewaste .. "/" .. Config.EWASTE_MAX .. "\n"
		.. "Multas ambientales: " .. estado.multas .. "\n\n"
		.. "Nota ODS 12: " .. nota
	pantallaFin.Visible = true
end

----------------------------------------------------------------------
-- Actualizar toda la interfaz cuando llega un estado nuevo
----------------------------------------------------------------------
local colorMensaje = { error = C.rojo, ok = C.verde, aviso = C.amarillo }

local function renderTodo()
	lblDinero.Text = "$ " .. estado.dinero
	lblOds.Text = "♻ Puntos ODS 12: " .. estado.ods
	local numero = math.min(estado.atendidos + (estado.clienteId and 1 or 0), estado.total)
	lblProgreso.Text = "Cliente " .. numero .. "/" .. estado.total
	lblEw.Text = "🗑 Medidor de E-Waste: " .. estado.ewaste .. "/" .. Config.EWASTE_MAX
	ewRelleno.Size = UDim2.new(math.clamp(estado.ewaste / Config.EWASTE_MAX, 0, 1), 0, 1, 0)
	ewRelleno.BackgroundColor3 = estado.ewaste < 50 and C.verde or (estado.ewaste < 80 and C.amarillo or C.rojo)

	local cliente = estado.clienteId and clientesPorId[estado.clienteId] or nil
	if cliente then
		lblClienteNombre.Text = cliente.nombre
		lblClienteFrase.Text = "«" .. cliente.frase .. "»"
		lblClientePista.Text = cliente.pista .. "\nPaga: $" .. cliente.pago
	else
		lblClienteNombre.Text = "Esperando cliente..."
		lblClienteFrase.Text = ""
		lblClientePista.Text = ""
	end

	mostrarPestana()

	if estado.fin then
		cerrarModal()
		mostrarFin()
	else
		pantallaFin.Visible = false
	end
end

Estado.OnClientEvent:Connect(function(snap, mensaje, tipo)
	estado = snap
	recibidoEn = os.clock()
	if mensaje then
		lblMensaje.Text = mensaje
		lblMensaje.TextColor3 = colorMensaje[tipo] or C.texto
	end
	renderTodo()
end)

-- Cuenta regresiva del cliente
RunService.Heartbeat:Connect(function()
	if estado and estado.clienteId then
		local restante = math.max(0, estado.restante - (os.clock() - recibidoEn))
		local m = math.floor(restante / 60)
		local s = math.floor(restante % 60)
		lblTiempo.Text = string.format("Tiempo: %02d:%02d", m, s)
		lblTiempo.TextColor3 = restante < 30 and C.rojo or C.texto
	else
		lblTiempo.Text = "Tiempo: --:--"
		lblTiempo.TextColor3 = C.texto
	end
end)

mostrarPestana()
Accion:FireServer("Listo")
