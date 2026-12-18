extends Node
## Rede — cria servidor/cliente ENet, conecta, desconecta e (futuro) reconecta.
## Na Fase 0 só existe o esqueleto; a lógica autoritativa entra na Fase 2.

const DEFAULT_PORT := 7777
const MAX_PLAYERS := 10

var peer: ENetMultiplayerPeer = null


func _ready() -> void:
	multiplayer.peer_connected.connect(func(id: int) -> void: Eventos.peer_joined.emit(id))
	multiplayer.peer_disconnected.connect(func(id: int) -> void: Eventos.peer_left.emit(id))
	multiplayer.connected_to_server.connect(func() -> void: Eventos.connected_to_server.emit())
	multiplayer.server_disconnected.connect(func() -> void: Eventos.disconnected_from_server.emit())


## Abre uma sala (este aparelho vira o servidor). Retorna OK ou o código de erro.
func host(port := DEFAULT_PORT) -> Error:
	peer = ENetMultiplayerPeer.new()
	var err := peer.create_server(port, MAX_PLAYERS)
	if err != OK:
		push_error("[Rede] Não foi possível abrir a porta %d (erro %d)." % [port, err])
		peer = null
		return err
	multiplayer.multiplayer_peer = peer
	print("[Rede] Servidor aberto na porta %d." % port)
	return OK


## Entra numa sala pelo IP.
func join(address: String, port := DEFAULT_PORT) -> Error:
	peer = ENetMultiplayerPeer.new()
	var err := peer.create_client(address, port)
	if err != OK:
		push_error("[Rede] Falha ao conectar em %s:%d (erro %d)." % [address, port, err])
		peer = null
		return err
	multiplayer.multiplayer_peer = peer
	print("[Rede] Conectando em %s:%d..." % [address, port])
	return OK


func leave() -> void:
	if peer:
		peer.close()
	peer = null
	multiplayer.multiplayer_peer = null


func is_online() -> bool:
	return peer != null
