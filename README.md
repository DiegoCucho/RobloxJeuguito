# Simulador de Ensamblaje de PC — ODS 12

Juego de Roblox de gestión y ensamblaje con mecánicas de caos, basado en el documento de concepto del proyecto.
Integra el **ODS 12: Producción y Consumo Responsables** como mecánica principal.

## Cómo jugar

Eres un técnico en un taller de computadoras. Cada turno atiendes **6 clientes excéntricos**:

1. **Mercado**: compra piezas nuevas o **reacondicionadas ♻** (más baratas, pero fallan más).
2. **Montaje**: instala cada pieza (minijuego de timing), pon pasta térmica (minijuego de precisión) y ordena los cables.
3. Pulsa **ENCENDER PC**: puede funcionar, dar pantallazo azul o echar humo.

| Mecánica del documento | Cómo está en el juego |
|---|---|
| Medidor de E-Waste (impuesto verde) | Barra arriba a la derecha. Romper piezas, pantallazos, humo y cajas sin reciclar la llenan. Al llegar a 100 llega el inspector ambiental y te multa. |
| Mercado de segunda mano | Piezas ♻ más baratas, con % de falla visible. Dan bono en dinero y puntos ODS 12 si funcionan. |
| El Fanático del RGB | Exige kit de luces RGB. 8 cables en vez de 5 y más consumo. |
| El Ahorrador Peligroso | Pide gráfica + fuente genérica de 300W. Riesgo alto de humo. Si no le haces caso, paga la mitad. |
| El Retro-Gamer | Pide gráfica gigante en el gabinete retro. Hay que forzarla (zona minúscula; si fallas, se rompe). |
| Físicas torpes | Al instalar una pieza el marcador se mueve y hay que acertar. Si fallas, se puede resbalar y romperse. |
| Dilema de la pasta térmica | Poca pasta → el procesador se incendia. Mucha → cortocircuito. Lo sabrás al encender. |
| Test de encendido | Funciona / pantallazo azul (una pieza falla) / humo. |

Al final del turno recibes una nota ODS 12 (A a D) según tus puntos ODS, tus PCs entregadas y tu e-waste.

## Cómo instalarlo en Roblox Studio (sin programas extra)

Abre `Jueguitorobx.rbxl` en Roblox Studio y crea **3 scripts**, pegando el contenido de cada archivo:

| Qué crear en el Explorer | Nombre exacto | Contenido |
|---|---|---|
| **ModuleScript** dentro de `ReplicatedStorage` | `Config` | `src/shared/Config.lua` |
| **Script** dentro de `ServerScriptService` | `GameServer` | `src/server/GameServer.server.lua` |
| **LocalScript** dentro de `StarterPlayer > StarterPlayerScripts` | `GameClient` | `src/client/GameClient.client.lua` |

Luego pulsa **Play**. Spawneas en el taller (un edificio flotando a 100 studs de altura, para no chocar con tu mapa) y la interfaz aparece sola.

### Opción con Rojo (si ya lo usas)

`default.project.json` ya está listo: `rojo serve` y conecta el plugin en Studio.

## Cosas que puedes cambiar fácilmente

Todo está en `src/shared/Config.lua`: precios, probabilidades de falla, tiempos, cantidad de clientes, textos y cuánto e-waste genera cada error.

## Notas

- Está pensado para **un jugador a la vez** (el taller en 3D muestra al cliente del último jugador que actuó).
- La lógica de dinero, piezas y pruebas corre en el servidor; los minijuegos se juegan en el cliente.
- El archivo `.rbxl` no se modificó: es binario y no se puede editar a mano.
