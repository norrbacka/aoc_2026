package basics
import "core:fmt"
import "core:os"
import "core:strings"
import "core:strconv"
import "core:slice"
Count :: slice.Map_Entry(int, int)


read_data :: proc() ->  string {
	data, err := os.read_entire_file("data.txt", context.temp_allocator)
 	if err != nil {
        fmt.eprintln("could not read file:", err)
        os.exit(1)
    }
    text := strings.split_lines(string(data))[0]
    return text
}

main :: proc() {
    defer free_all(context.temp_allocator)
	program := strings.split(read_data(), "")
	fmt.println("program: ", program)

	waypoints := strings.split("roygbv", "")
	fmt.println("waypoints: ", waypoints)

	//program = strings.split("vbgyor", "")
	part1 := recursive_count(program, waypoints, 0)
	fmt.println("part1: ", part1)

	part2 := recursive_count(rearrange(program, waypoints), waypoints, 0)
	fmt.println("part2: ", part2)
}

recursive_count :: proc(program: []string, waypoints: []string, count: int) -> int {
    if len(program) == 0 do return count
    idx, _ := slice.linear_search(waypoints, program[0])
    steps := idx == 0 ? len(waypoints) : idx
    fmt.println(waypoints[0], " -> ", program[0], " :: ", count, " + ", steps, " = ", count + steps)
    slice.rotate_left(waypoints, idx)
    return recursive_count(program[1:], waypoints, count + steps)
}

rearrange :: proc(program: []string, waypoints: []string) -> []string {
    wheel := slice.clone(waypoints, context.temp_allocator)
    remaining := slice.clone_to_dynamic(program, context.temp_allocator)
    result := make([dynamic]string, 0, len(program), context.temp_allocator)
    for len(remaining) > 0 {
        for k in 0..<len(wheel) {
            w := (len(wheel) - k) % len(wheel)
            pos, found := slice.linear_search(remaining[:], wheel[w])
            if !found do continue
            append(&result, wheel[w])
            unordered_remove(&remaining, pos)
            slice.rotate_left(wheel, w)
            break
        }
    }
    return result[:]
}
