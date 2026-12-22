package metaphor

import "core:fmt"
import "core:strconv"
import "core:strings"

// A save is one line of whole numbers: the version, then the fields below in order. Change the version when
// the fields or the rules behind them change; older saves are then ignored.
SAVE_VERSION :: 1
SAVE_FIELDS :: 13
MAXIMUM_LEVEL :: 20 // far past reach (level 20 needs fifty million clicks); keeps the doublings in range
MAXIMUM_COUNT :: 1_000_000_000

game_state_save :: proc(g: ^Game_State) -> string {
    return fmt.tprintf("%d %d %d %d %d %d %d %d %d %d %d %d %d %d", SAVE_VERSION,
        g.coffees_drank, g.cup_fill, g.cup_size, g.coffee_pot, g.coffee_pot_maximum, g.cup_filth, g.xp,
        g.xp_level, g.cup_wash_count, g.bladder, g.health, g.toxicity, g.advancement_points)
}

// Loads a save, or returns false and leaves the game alone when anything about it is wrong. What follows
// from the other fields (the XP goal and both costs) is worked out, not stored.
game_state_load :: proc(game_state: ^Game_State, text: string) -> bool {
    values: [SAVE_FIELDS + 1]int
    count := 0
    rest := text
    for word in strings.split_iterator(&rest, " ") {
        value, ok := strconv.parse_int(word, 10)
        if !ok || count >= len(values) do return false
        values[count] = value
        count += 1
    }
    if count != len(values) || values[0] != SAVE_VERSION do return false

    g: Game_State
    game_state_init(&g)
    g.coffees_drank = values[1]
    g.cup_fill = values[2]
    g.cup_size = values[3]
    g.coffee_pot = values[4]
    g.coffee_pot_maximum = values[5]
    g.cup_filth = values[6]
    g.xp = values[7]
    g.xp_level = values[8]
    g.cup_wash_count = values[9]
    g.bladder = values[10]
    g.health = values[11]
    g.toxicity = values[12]
    g.advancement_points = values[13]

    within :: proc(value, low, high: int) -> bool {
        return value >= low && value <= high
    }
    if !within(g.xp_level, 1, MAXIMUM_LEVEL) || !within(g.cup_size, 1, MAXIMUM_LEVEL) do return false
    if !within(g.coffee_pot_maximum, COFFEE_POT_STEP, COFFEE_POT_STEP * MAXIMUM_LEVEL) do return false
    if g.coffee_pot_maximum % COFFEE_POT_STEP != 0 do return false
    g.xp_goal = INITIAL_XP_GOAL << uint(g.xp_level - 1)
    g.cup_size_advancement_cost = INITIAL_CUP_SIZE_COST << uint(g.cup_size - 1)
    g.coffee_pot_advancement_cost = INITIAL_COFFEE_POT_COST << uint(g.coffee_pot_maximum / COFFEE_POT_STEP - 1)

    if !within(g.cup_fill, 0, g.cup_size) || !within(g.coffee_pot, 0, g.coffee_pot_maximum) do return false
    if !within(g.cup_filth, 0, g.cup_filth_maximum) || !within(g.xp, 0, g.xp_goal) do return false
    if !within(g.bladder, 0, g.bladder_maximum) || !within(g.health, 0, g.health_maximum) do return false
    if !within(g.toxicity, 0, g.toxicity_maximum) do return false
    if !within(g.coffees_drank, 0, MAXIMUM_COUNT) || !within(g.cup_wash_count, 0, MAXIMUM_COUNT) do return false
    if !within(g.advancement_points, 0, MAXIMUM_COUNT) do return false
    game_state^ = g
    return true
}
