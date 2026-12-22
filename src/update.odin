#+build js
package metaphor

import "core:fmt"

show_advancement :: proc(game_state: ^Game_State, name: string, cost:int) {
    if game_state.advancement_points>=cost && game_state_is_alive(game_state) {
        js_write(fmt.tprintf("%s: %d AP\n", name, cost))
    }
}

show_simple_stat :: proc(name: string, value: int) {
    js_write(fmt.tprintf("%s: %d\n", name, value))
}

show_percent_stat :: proc(name: string, value, maximum: int) {
    js_write(fmt.tprintf("%s: %d%%\n", name, value * 100 / maximum))
}

update :: proc() {
    js_clear()

    if !game_state_is_alive(&game_state) {
        js_write("Yer dead!\n")
    }
    show_simple_stat("Coffees Drank", game_state.coffees_drank)
    show_percent_stat("Cup Fullness", game_state.cup_fill, game_state.cup_size)
    show_percent_stat("Cup Filth", game_state.cup_filth, game_state.cup_filth_maximum)
    show_simple_stat("Cup Washings", game_state.cup_wash_count)
    show_percent_stat("Coffee Pot", game_state.coffee_pot, game_state.coffee_pot_maximum)
    show_percent_stat("XP", game_state.xp, game_state.xp_goal)
    show_simple_stat("XP Level", game_state.xp_level)
    show_simple_stat("Advancement Points", game_state.advancement_points)
    show_percent_stat("Bladder", game_state.bladder, game_state.bladder_maximum)
    show_percent_stat("Health", game_state.health, game_state.health_maximum)
    show_percent_stat("Toxicity", game_state.toxicity, game_state.toxicity_maximum)
    show_advancement(&game_state, "Increase Cup Size", game_state.cup_size_advancement_cost)
    show_advancement(&game_state, "Increase Coffee Pot Size", game_state.coffee_pot_advancement_cost)
    for command in COMMANDS {
        if command.condition(&game_state) {
            js_add_button(command.title, command.command)
        }
    }
}
