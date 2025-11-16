extends Node2D

const CLIENTE_FILA = preload("res://escenas/jugador.tscn")

var horas: int  = 0
var minutos: int = 0
var segundos: int = 0

var timer_elapsed_time: float = 0.0
var timer_timeout: float = 0.1
var current_client: ClienteFila = null
var last_client: ClienteFila = null

var fila_actual: int = 0
var dinero_total: int = 50

var total_jugadores: int = 50
var jugadores: int = 0
var fin_del_juego: int = 0
var dinero_actual: int = 0

var rnd: RandomNumberGenerator = RandomNumberGenerator. new()

@onready var time_label: Label = %TimeLabel
@onready var client_spawm: Node2D = %client_spawm
@onready var cash_position: Node2D = %cash_position

@onready var cantidad_jugadores: Label = %cantidad_jugadores
@onready var dinero_inicial: Label = %dinero_inicial

@onready var opción: Label = $VBoxContainer2/opción
@onready var resultado_opcion: Label = $VBoxContainer2/resultado_opcion
@onready var exit: Label = %exit
@onready var mensaje_fin: Label = %mensaje_fin

@onready var ganancia: Label = %ganancia
@onready var perdida: Label = %perdida

func _ready() -> void:
	self.rnd.randomize()
	self.dinero_actual = self.dinero_total
	self.dinero_inicial.text = "$: %s" % [self.dinero_total]
	cantidad_jugadores.text = "C. Jugadores Permitidos: 0 / %s" % [total_jugadores]
	
func _process(delta: float) -> void:
	self .timer_elapsed_time += delta
	
	if self.timer_elapsed_time >= self.timer_timeout:
		self.timer_elapsed_time = 0.0
		self.tick_simulation_time()
		
func spam_cliente() -> void:
	if self.jugadores >= total_jugadores:
		return
	
	if self.fin_del_juego:
		return
		
	if self.rnd.randf() <= 0.5:
		var player: ClienteFila = CLIENTE_FILA.instantiate(PackedScene.GEN_EDIT_STATE_DISABLED)
		
		player.position = self.client_spawm.position
		
		if self.last_client != null:
			if self.last_client.position.x < 80:
				player.position.x = last_client.position.x - 60
				
		player.target_position = self.cash_position.position
		player.items_count = self.rnd.randi_range(5, 10)
		player.time_scale = self.timer_timeout
		
		player.already_in_chasdrawer.connect(self._on_client_cash_reacheg_reached.bind(player))
		self.add_child(player)
		
		
func tick_simulation_time() -> void:
	if self.fin_del_juego:
		return
	
	if self.minutos == 60:
		self.horas += 1
		self.minutos = 0
	
	if self.segundos == 60:
		self.minutos += 1
		self.segundos = 0
		
	self.segundos += 1
		
	self.time_label.text = "Tiempo: %sh : %sm : %ss" %[self.horas, self.minutos, self.segundos]
	
	if self.segundos % 5 == 0:
		self.spam_cliente()
		
	if self.current_client != null:
		
		var opciones = self.rnd.randi_range(1, 3)
		var rango_estimado = self.rnd.randi_range(0, 9) 
		var resultado: int = 0
		var cambio: int = 0
		
		if rango_estimado < 3:
			resultado = 1
		elif rango_estimado < 5:
			resultado = 2
		elif rango_estimado < 6:
			resultado = 3
		else:
			resultado = 0
			
		self.opción.text = "El jugador eligió: %s" % opciones
		self.resultado_opcion.text = "El resultado es: %s" % resultado
		
		self.current_client.items_count -= 1
		self.dinero_total += 1
			
		if opciones == 1:
			if resultado == 1:
				cambio += 1
				self.dinero_total -= 1
				
		elif opciones == 2:
			if resultado == 2:
				cambio += 2
				self.dinero_total -= 2
				
		elif opciones == 3:
			if resultado == 3:
				cambio += 3
				self.dinero_total -= 3
			
				
		self.current_client.items_count += cambio
		self.dinero_inicial.text = "$: %s" %[self.dinero_total]
		self.actualizar_ganancia_perdida()
		
		if self.dinero_total == 0:
			self.mensaje_fin.text = "El juego se ha terminado"
			self.fin_del_juego = true
			return  
		
		if self.rnd.randf() <= 0.5:
			self.exit.text = "EL jugador se retiro"
			self.current_client.queue_free()
			self.jugadores += 1
			self.cantidad_jugadores.text = "C. Jugadores Permitidos: %s / %s" %[self.jugadores, self.total_jugadores]
			self.current_client = null
			
			if jugadores >= total_jugadores:
				self.mensaje_fin.text = "El juego ha terminado, límite permitdo"
				fin_del_juego = true
			return
		

func _on_client_cash_reacheg_reached(cliente: ClienteFila) -> void:
	self.exit.text = ""
	self.current_client = cliente

func actualizar_ganancia_perdida() -> void:
	if self.dinero_total > self.dinero_actual:
		var ganancias = self.dinero_total - self.dinero_actual
		self.ganancia.text = "Ganancias: $%s" % ganancias
		self.perdida.text = "Pérdidas: $0"
		
	elif self.dinero_total < self.dinero_actual:
		var perdidas = self.dinero_actual - self.dinero_total
		self.perdida.text = "Pérdidas: $%s" % perdidas
		self.ganancia.text = "Ganancias: $0"


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://escenas/examen.tscn")
