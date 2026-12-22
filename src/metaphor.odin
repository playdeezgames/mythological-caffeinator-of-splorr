#+build js
package metaphor

@(export)
step :: proc(dt: f32) -> bool {
    if js_can_read() {
        buf: [256]byte
        name := read_input(buf[:])
        command_dispatch(name)
        js_save(game_state_save(&game_state))
        update()
        free_all(context.temp_allocator)
    }
    return true
}

read_input :: proc(buf: []byte) -> string {
    n := int(js_read(raw_data(buf), i32(len(buf))))
    n = min(n, len(buf))
    return string(buf[:n])
}

main :: proc() {
    buf: [512]byte
    n := min(int(js_load(raw_data(buf[:]), i32(len(buf)))), len(buf))
    if !game_state_load(&game_state, string(buf[:n])) {
        game_state_init(&game_state)
    }
    update()
    free_all(context.temp_allocator)
}
