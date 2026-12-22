package metaphor

import "core:math"

ADVANCEMENT_POINTS_PER_LEVEL :: 10
INITIAL_XP_GOAL :: 100
COFFEE_POT_STEP :: 12
INITIAL_CUP_SIZE_COST :: 10
INITIAL_COFFEE_POT_COST :: 5
LOO_TOXICITY_RELIEF :: 10 // using the loo flushes some of the toxicity

Game_State :: struct {
    coffees_drank: int,
    cup_fill: int,
    cup_size: int,
    coffee_pot: int,
    coffee_pot_maximum : int,
    cup_filth: int,
    cup_filth_maximum: int,
    xp : int,
    xp_goal: int,
    xp_level: int,
    cup_wash_count: int,
    bladder: int,
    bladder_maximum: int,
    health: int,
    health_maximum: int,
    toxicity: int,
    toxicity_maximum : int,
    advancement_points : int,
    cup_size_advancement_cost: int,
    coffee_pot_advancement_cost: int
}

game_state : Game_State

game_state_init :: proc(game_state: ^Game_State) {
    game_state.coffees_drank = 0
    game_state.cup_fill = 0
    game_state.cup_size = 1
    game_state.coffee_pot = COFFEE_POT_STEP
    game_state.coffee_pot_maximum = COFFEE_POT_STEP
    game_state.cup_filth = 0
    game_state.cup_filth_maximum = 10
    game_state.xp = 0
    game_state.xp_goal = INITIAL_XP_GOAL
    game_state.xp_level = 1
    game_state.cup_wash_count = 0
    game_state.bladder = 0
    game_state.bladder_maximum = 100
    game_state.health = 100
    game_state.health_maximum = 100
    game_state.toxicity = 0
    game_state.toxicity_maximum = 100
    game_state.advancement_points = 0
    game_state.cup_size_advancement_cost = INITIAL_CUP_SIZE_COST
    game_state.coffee_pot_advancement_cost = INITIAL_COFFEE_POT_COST
}

game_state_is_alive :: proc(game_state: ^Game_State) -> bool {
    return game_state.health > 0
}

game_state_can_start_over :: proc(game_state: ^Game_State) -> bool {
    return !game_state_is_alive(game_state)
}

game_state_start_over :: proc(game_state: ^Game_State) {
    if game_state_can_start_over(game_state) {
        game_state_init(game_state)
    }
}

game_state_add_xp :: proc(game_state: ^Game_State, amount: int) {
    game_state.xp = math.clamp(game_state.xp + amount, 0, game_state.xp_goal)
}

game_state_can_drink_coffee :: proc(game_state: ^Game_State) -> bool {
    return game_state.cup_fill>0 && game_state_is_alive(game_state)
}

game_state_change_health :: proc(game_state: ^Game_State, amount: int) {
    game_state.health = math.clamp(game_state.health+amount, 0, game_state.health_maximum)
}

game_state_increase_bladder :: proc(game_state: ^Game_State, amount: int) {
    if amount > 0 {
        capacity:= game_state.bladder_maximum - game_state.bladder
        if amount > capacity {
            game_state_change_health(game_state, capacity - amount)
        }
    }
    game_state.bladder = math.clamp(game_state.bladder+amount, 0, game_state.bladder_maximum)
}

game_state_increase_toxicity :: proc(game_state: ^Game_State, amount: int) {
    game_state.toxicity += amount
    overage := max(0, game_state.toxicity - game_state.toxicity_maximum)
    game_state.toxicity = min(game_state.toxicity, game_state.toxicity_maximum)
    game_state_change_health(game_state, -overage)
}

game_state_drink_coffee :: proc(game_state: ^Game_State) {
    if game_state_can_drink_coffee(game_state) {
        game_state.coffees_drank += game_state.cup_fill
        game_state.cup_fill = 0
        if game_state.cup_filth>=game_state.cup_filth_maximum {
            game_state_increase_toxicity(game_state, 1)
        }
        game_state.cup_filth = min(game_state.cup_filth+1, game_state.cup_filth_maximum)
        game_state_add_xp(game_state, 1)
        game_state_increase_bladder(game_state, 1)
    }
}

game_state_can_fill_cup :: proc(game_state: ^Game_State) -> bool {
    return game_state.cup_fill<=0 && game_state.coffee_pot > 0 && game_state_is_alive(game_state)
}

game_state_fill_cup :: proc(game_state: ^Game_State) {
    if game_state_can_fill_cup(game_state) {
        fill_amount:= min(game_state.cup_size - game_state.cup_fill, game_state.coffee_pot)
        game_state.cup_fill += fill_amount
        game_state.coffee_pot = math.clamp(game_state.coffee_pot-fill_amount, 0, game_state.coffee_pot_maximum)
        game_state_add_xp(game_state, 1)
    }
}

game_state_can_make_pot :: proc(game_state: ^Game_State) -> bool {
    return game_state.coffee_pot <= 0 && game_state_is_alive(game_state)
}

game_state_make_pot :: proc(game_state: ^Game_State) {
    if game_state_can_make_pot(game_state) {
        game_state.coffee_pot = game_state.coffee_pot_maximum
        game_state_add_xp(game_state, 1)
    }
}

game_state_can_level_up :: proc(game_state: ^Game_State) -> bool {
    return game_state.xp >= game_state.xp_goal && game_state_is_alive(game_state)
}

game_state_level_up :: proc(game_state: ^Game_State) {
    if game_state_can_level_up(game_state) {
        game_state.xp = 0
        game_state.advancement_points += game_state.xp_level * ADVANCEMENT_POINTS_PER_LEVEL
        game_state.xp_level += 1
        game_state.xp_goal *= 2
        game_state.health = game_state.health_maximum // a new level heals
    }
}

game_state_can_wash_cup :: proc(game_state: ^Game_State) -> bool {
    return game_state.cup_filth > 0 && game_state_is_alive(game_state) && game_state.cup_fill == 0
}

game_state_wash_cup :: proc(game_state: ^Game_State) {
    if game_state_can_wash_cup(game_state) {
        game_state.cup_filth = 0
        game_state.cup_wash_count += 1
        game_state_add_xp(game_state, 1)
    }
}

game_state_can_use_loo :: proc(game_state: ^Game_State) -> bool {
    return game_state.bladder >= game_state.bladder_maximum / 2 && game_state_is_alive(game_state)
}

game_state_use_loo :: proc(game_state: ^Game_State) {
    if game_state_can_use_loo(game_state) {
        game_state.bladder = 0
        game_state.toxicity = max(0, game_state.toxicity - LOO_TOXICITY_RELIEF)
        game_state_add_xp(game_state, 1)
    }
}

game_state_can_increase_cup_size :: proc(game_state: ^Game_State) -> bool {
    return game_state.advancement_points>=game_state.cup_size_advancement_cost && game_state_is_alive(game_state)
}
game_state_increase_cup_size :: proc(game_state: ^Game_State) {
    if game_state_can_increase_cup_size(game_state) {
        game_state.advancement_points -= game_state.cup_size_advancement_cost
        game_state.cup_size_advancement_cost *= 2
        game_state.cup_size += 1
    }
}

game_state_can_increase_coffee_pot :: proc(game_state: ^Game_State) -> bool {
    return game_state.advancement_points>=game_state.coffee_pot_advancement_cost && game_state_is_alive(game_state)
}

game_state_increase_coffee_pot :: proc(game_state: ^Game_State) {
    if game_state_can_increase_coffee_pot(game_state) {
        game_state.advancement_points -= game_state.coffee_pot_advancement_cost
        game_state.coffee_pot_advancement_cost *= 2
        game_state.coffee_pot_maximum += COFFEE_POT_STEP
    }
}
