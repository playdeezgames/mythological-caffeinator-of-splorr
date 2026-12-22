#+build !js
package metaphor

import "core:testing"

new_state :: proc() -> Game_State {
    g: Game_State
    game_state_init(&g)
    return g
}

@(test)
fill_then_drink :: proc(t: ^testing.T) {
    g := new_state()
    testing.expect(t, !game_state_can_drink_coffee(&g))
    game_state_fill_cup(&g)
    testing.expect_value(t, g.coffee_pot, 11)
    testing.expect(t, !game_state_can_fill_cup(&g))
    game_state_drink_coffee(&g)
    testing.expect_value(t, g.coffees_drank, 1)
    testing.expect_value(t, g.cup_filth, 1)
    testing.expect_value(t, g.bladder, 1)
    testing.expect_value(t, g.xp, 2)
}

@(test)
a_filthy_cup_is_toxic_until_washed :: proc(t: ^testing.T) {
    g := new_state()
    g.cup_filth = g.cup_filth_maximum
    g.cup_fill = 1
    game_state_drink_coffee(&g)
    testing.expect_value(t, g.toxicity, 1)
    game_state_wash_cup(&g)
    g.cup_fill = 1
    game_state_drink_coffee(&g)
    testing.expect_value(t, g.toxicity, 1)
}

@(test)
the_loo_empties_and_flushes_some_toxicity :: proc(t: ^testing.T) {
    g := new_state()
    g.toxicity = 25
    g.bladder = 49
    game_state_use_loo(&g)
    testing.expect_value(t, g.toxicity, 25) // not yet
    g.bladder = 50
    game_state_use_loo(&g)
    testing.expect_value(t, g.bladder, 0)
    testing.expect_value(t, g.toxicity, 15)
    g.toxicity = 3
    g.bladder = 50
    game_state_use_loo(&g)
    testing.expect_value(t, g.toxicity, 0)
}

@(test)
levelling_up_heals :: proc(t: ^testing.T) {
    g := new_state()
    g.health = 7
    g.xp = g.xp_goal
    game_state_level_up(&g)
    testing.expect_value(t, g.health, 100)
    testing.expect_value(t, g.xp_level, 2)
    testing.expect_value(t, g.xp_goal, 200)
    testing.expect_value(t, g.advancement_points, 10)
}

@(test)
a_full_bladder_kills_and_the_dead_only_start_over :: proc(t: ^testing.T) {
    g := new_state()
    g.advancement_points = 500
    g.xp = g.xp_goal
    g.bladder = g.bladder_maximum
    g.health = 1
    g.cup_fill = 1
    game_state_drink_coffee(&g)
    testing.expect(t, !game_state_is_alive(&g))
    for command in COMMANDS {
        testing.expect_value(t, command.condition(&g), command.command == START_OVER_COMMAND)
    }
    game_state_increase_cup_size(&g)
    testing.expect_value(t, g.advancement_points, 500)
    game_state_start_over(&g)
    testing.expect_value(t, g, new_state())
    g.coffees_drank = 5
    game_state_start_over(&g) // does nothing to the living
    testing.expect_value(t, g.coffees_drank, 5)
}

@(test)
bad_saves_change_nothing :: proc(t: ^testing.T) {
    g := new_state()
    g.coffees_drank = 42
    before := g
    for text in ([]string{"", "nonsense", "1 2 3", "2 0 0 1 12 12 0 0 1 0 0 100 0 0", "1 0 0 1 13 12 0 0 1 0 0 100 0 0",
        "1 0 0 1 12 13 0 0 1 0 0 100 0 0", "1 0 0 1 12 12 0 0 99 0 0 100 0 0", "1 0 0 1 12 12 0 0 1 0 0 101 0 0",
        "1 -1 0 1 12 12 0 0 1 0 0 100 0 0", "1 0 0 1 12 12 0 0 1 0 0 100 0 0 0", "1 0 0 1 12 12 0 0 1 0 0 100 0 "}) {
        testing.expectf(t, !game_state_load(&g, text), "accepted %q", text)
        testing.expect_value(t, g, before)
    }
    testing.expect(t, game_state_load(&g, "1 0 0 1 12 12 0 0 1 0 0 100 0 0"))
    testing.expect_value(t, g, new_state())
}

// A tidy player and a careless one press whatever button comes first or last. Every state on the way saves
// and loads back exactly, nobody alive is ever stuck, and only the careless one dies.
@(test)
play_through :: proc(t: ^testing.T) {
    for tidy in ([]bool{true, false}) {
        g := new_state()
        presses := 0
        for presses < 20_000 && game_state_is_alive(&g) {
            pick: Command
            for command in COMMANDS {
                if !command.condition(&g) do continue
                if pick.handler == nil do pick = command
                if !tidy do continue
                switch command.command {
                case USE_LOO_COMMAND, LEVEL_UP_COMMAND, INCREASE_CUP_SIZE_COMMAND, INCREASE_COFFEE_POT_COMMAND:
                    pick = command
                case WASH_CUP_COMMAND:
                    if g.cup_filth == g.cup_filth_maximum do pick = command
                }
            }
            if pick.handler == nil {
                testing.fail_now(t, "stuck")
            }
            pick.handler(&g)
            presses += 1
            loaded: Game_State
            ok := game_state_load(&loaded, game_state_save(&g))
            if !ok || loaded != g {
                testing.fail_now(t, "a state did not survive its save")
            }
            free_all(context.temp_allocator)
        }
        testing.expect_value(t, game_state_is_alive(&g), tidy)
        if tidy do testing.expect(t, g.xp_level >= 7)
    }
}
