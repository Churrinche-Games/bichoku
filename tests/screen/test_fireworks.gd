extends "res://tests/screen/screen_test_base.gd"
## The win's fanfare: a short show of fireworks over the screen.

var _played: Array[StringName] = []


func _record(effect: StringName) -> void:
	_played.append(effect)


## A saved game one move from the end; returns the screen after that move.
func _win(muted := false) -> GameScreen:
	var s := GameState.new_game(Difficulty.EASY, 11)
	s.values = s.solution.duplicate()
	var cell := -1
	for c in 81:
		if not s.puzzle[c]:
			cell = c
			break
	s.values[cell] = 0
	var store := GameStore.new(PATH)
	store.save_game(s)
	store.set_setting("muted", muted)
	if muted:
		store.set_setting("effects", true)
	var screen := _screen()
	_played.clear()
	screen.sound.played.connect(_record)
	screen.board.cell_pressed.emit(cell)
	screen.palette_button(s.solution[cell]).pressed.emit()
	return screen


func _fireworks_of(screen: GameScreen) -> KitFireworks:
	for child in screen.get_children():
		if child is KitFireworks:
			return child
	return null


## The show itself is the kit's (KitFireworks); here, it uses the bright animal inks.
func test_each_burst_is_in_a_bright_animal_ink() -> void:
	var fw := _fireworks_of(_win())
	var inks: Array[Color] = []
	for d in GameScreen.FIREWORK_ANIMALS:
		inks.append(Animals.ink(d))
	for i in KitFireworks.BURSTS:
		assert_has(inks, fw.burst_color(i), "burst %d" % i)


func test_winning_launches_fireworks_above_the_win_sheet() -> void:
	var screen := _win()
	var fw := _fireworks_of(screen)
	assert_not_null(fw)
	var sheet := _open_sheet_of(screen)
	assert_not_null(sheet)
	assert_gt(fw.get_index(), sheet.get_index())


func test_each_burst_pops() -> void:
	var screen := _win()
	_fireworks_of(screen).advance(KitFireworks.length())
	assert_eq(_played.count(&"pop"), KitFireworks.BURSTS)
	assert_eq(_played[0], &"win")


func test_no_pops_when_muted() -> void:
	var screen := _win(true)
	_fireworks_of(screen).advance(KitFireworks.length())
	assert_eq(_played, [] as Array[StringName])


func test_a_new_game_ends_the_show() -> void:
	var screen := _win()
	var fw := _fireworks_of(screen)
	_button_in(_open_sheet_of(screen), tr("NEW_GAME")).pressed.emit()
	assert_true(not is_instance_valid(fw) or fw.is_queued_for_deletion())


func test_the_show_fills_the_screen() -> void:
	var screen := _win()
	await wait_process_frames(1)
	assert_eq(_fireworks_of(screen).size, screen.size)
