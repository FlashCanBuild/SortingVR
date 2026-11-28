class_name SortingAudio
extends Node

const PENTATONIC: Array[int] = [0, 2, 4, 7, 9]
const POOL_SIZE := 12
const SFX_BUS := &"SFX"
const MUSIC_BUS := &"Music"

@export var correct: AudioStream
@export var mistake: AudioStream
@export var block_place: AudioStream
@export var block_grab: AudioStream
@export var block_return: AudioStream
@export var block_spawn: AudioStream
@export var button_press: AudioStream
@export var button_denied: AudioStream
@export var slider_snap: AudioStream
@export var loop_tick: AudioStream
@export var ui_click: AudioStream
@export var complete: AudioStream
@export var restart: AudioStream
@export var music: AudioStream
@export var base_semitones: int = -4
@export var finale_interval: float = 0.12

var _pool_3d: Array[AudioStreamPlayer3D] = []
var _pool_2d: Array[AudioStreamPlayer] = []
var _steal_3d := 0
var _steal_2d := 0

func _ready() -> void:
	for i in POOL_SIZE:
		var player_3d := AudioStreamPlayer3D.new()
		player_3d.bus = SFX_BUS
		add_child(player_3d)
		_pool_3d.append(player_3d)
		var player_2d := AudioStreamPlayer.new()
		player_2d.bus = SFX_BUS
		add_child(player_2d)
		_pool_2d.append(player_2d)
	_start_loop(music, MUSIC_BUS)

func pitch_for(value: int) -> float:
	var degree := maxi(value - 1, 0)
	var octave := floori(float(degree) / PENTATONIC.size())
	var semitones := PENTATONIC[degree % PENTATONIC.size()] + 12 * octave + base_semitones
	return pow(2.0, semitones / 12.0)

func play_block(stream: AudioStream, value: int, at: Vector3) -> void:
	play_3d(stream, at, pitch_for(value))

func play_3d(stream: AudioStream, at: Vector3, pitch: float = 1.0) -> void:
	if stream == null:
		return
	var player := _claim_3d()
	player.stream = stream
	player.pitch_scale = pitch
	player.global_position = at
	player.play()

func play_2d(stream: AudioStream, pitch: float = 1.0) -> void:
	if stream == null:
		return
	var player := _claim_2d()
	player.stream = stream
	player.pitch_scale = pitch
	player.play()

func play_finale(slots: Array[Slot]) -> void:
	var tween := create_tween()
	for slot in slots:
		if slot.is_empty():
			continue
		tween.tween_callback(play_3d.bind(block_place, slot.global_position, pitch_for(slot.block.value)))
		tween.tween_interval(finale_interval)
	tween.tween_callback(play_2d.bind(complete))

func hook_buttons(root: Node) -> void:
	for node in root.find_children("*", "BaseButton", true, false):
		(node as BaseButton).pressed.connect(play_2d.bind(ui_click))

func _claim_3d() -> AudioStreamPlayer3D:
	for player in _pool_3d:
		if not player.playing:
			return player
	_steal_3d = (_steal_3d + 1) % _pool_3d.size()
	return _pool_3d[_steal_3d]

func _claim_2d() -> AudioStreamPlayer:
	for player in _pool_2d:
		if not player.playing:
			return player
	_steal_2d = (_steal_2d + 1) % _pool_2d.size()
	return _pool_2d[_steal_2d]

func _start_loop(stream: AudioStream, bus: StringName) -> void:
	if stream == null:
		return
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = bus
	add_child(player)
	player.play()
