package basics
import "core:fmt"
import "core:os"
import "core:strings"
import "core:strconv"
import "core:slice"
Count :: slice.Map_Entry(int, int)

read_data :: proc() ->  []Count {
	data, err := os.read_entire_file("data.txt", context.temp_allocator)
 	if err != nil {
        fmt.eprintln("could not read file:", err)
        os.exit(1)
    }
    text := string(data)
    it := text
    numbers := make([dynamic]int, context.temp_allocator)
    for line in strings.split_lines_iterator(&it) {
        n, ok := strconv.parse_int(strings.trim_space(line))
        if !ok do continue   // skip blank or bad lines
        append(&numbers, n)
    }
    counts := make(map[int]int, context.temp_allocator)
    for n in numbers do counts[n] += 1
    entries, _ := slice.map_entries(counts, context.temp_allocator)
    return entries
}

main :: proc() {
    defer free_all(context.temp_allocator)
	entries := read_data()

	slice.reverse_sort_by_key(entries, proc(e: Count) -> int { return e.value })
    top_three := entries[:min(3, len(entries))]; result := 1
    for x in top_three do result *= x.key
    fmt.println("part1: ", result)

    slice.sort_by_key(entries, proc(e: Count) -> int { return e.value })
    bottom_three := entries[:min(3, len(entries))]; result = 1
    for x in bottom_three do result *= x.key
    fmt.println("part2: ", result)
}
