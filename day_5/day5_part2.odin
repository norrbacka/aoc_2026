package basics
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:text/regex"

read_data :: proc() -> []string {
	data, err := os.read_entire_file("data.txt", context.temp_allocator)
	if err != nil {
		fmt.eprintln("could not read file:", err)
		os.exit(1)
	}
	lines := strings.split(strings.trim_space(string(data)), " ", context.temp_allocator)
	return lines
}

find_combos :: proc(btns: []string, max_presses: int) -> [dynamic][]string {
	nums: [dynamic]string
	is_number, _ := regex.create(`^\[(\d+)\]$`, {}, context.temp_allocator)
	rest: [dynamic]string
	for btn in btns {
		captured, matched := regex.match(is_number, btn, context.temp_allocator)
		if matched {
			append(&nums, btn)
		} else {
			append(&rest, btn)
		}
	}

	combos: [dynamic][]string
	append(&combos, []string{})

	// first press can be any button ([0->5] works on the starting 0)
	for num in nums {
		combo := make([]string, 1, context.temp_allocator)
		combo[0] = num
		append(&combos, combo)
	}
	for btn in rest {
		combo := make([]string, 1, context.temp_allocator)
		combo[0] = btn
		append(&combos, combo)
	}

	start := 1
	for presses in 2 ..= max_presses {
		end := len(combos)
		for i in start ..< end {
			for btn in nums {
				combo := make([]string, presses, context.temp_allocator)
				copy(combo, combos[i])
				combo[presses - 1] = btn
				append(&combos, combo)
			}
			for btn in rest {
				combo := make([]string, presses, context.temp_allocator)
				copy(combo, combos[i])
				combo[presses - 1] = btn
				append(&combos, combo)
			}
		}
		start = end
	}
	return combos
}

main :: proc() {
	defer free_all(context.temp_allocator)
	btns := read_data()
	fmt.println(btns)
	sum := 0
	seen: [dynamic]int
	append(&seen, 0)
	for i := 0; i < len(seen); i += 1 {
		for c in btns {
			value := fmt.tprint(seen[i])

			is_number, _ := regex.create(`^\[(\d+)\]$`, {}, context.temp_allocator)
			captured, matched := regex.match(is_number, c, context.temp_allocator)
			if matched {
				if value == "0" do value = ""
				value = strings.concatenate([]string{value, captured.groups[1]}, context.temp_allocator)
			}

			is_multi_number, _ := regex.create(`^\[\*(\d+)\]$`, {}, context.temp_allocator)
			captured2, matched2 := regex.match(is_multi_number, c, context.temp_allocator)

			if matched2 {
		        value_number, _ := strconv.parse_int(value)
		        multi_number, _ := strconv.parse_int(captured2.groups[1])
		        value = fmt.tprint(value_number * multi_number)
			}

			is_divide, _ := regex.create(`^\[/(\d+)\]$`, {}, context.temp_allocator)
			captured3, matched3 := regex.match(is_divide, c, context.temp_allocator)
			if matched3 {
				value_number, _ := strconv.parse_int(value)
				divide_number, _ := strconv.parse_int(captured3.groups[1])
				value = fmt.tprint(value_number / divide_number)
			}

			is_replace, _ := regex.create(`^\[(\d+)->(\d+)\]$`, {}, context.temp_allocator)
			captured4, matched4 := regex.match(is_replace, c, context.temp_allocator)
			if matched4 {
				value, _ = strings.replace_all(value, captured4.groups[1], captured4.groups[2], context.temp_allocator)
			}

			is_oct, _ := regex.create(`^\[oct\]$`, {}, context.temp_allocator)
			_, matched5 := regex.match(is_oct, c, context.temp_allocator)
			if matched5 {
				value_number, _ := strconv.parse_int(value)
				value = fmt.tprintf("%o", value_number)
			}

			is_bksp, _ := regex.create(`^\[bksp\]$`, {}, context.temp_allocator)
			_, matched6 := regex.match(is_bksp, c, context.temp_allocator)
			if matched6 {
				if len(value) == 1 {
					value = "0"
				} else {
					value = value[:len(value) - 1]
				}
			}
			number, _ := strconv.parse_int(value)
			if number > 9999 do continue // more than four digits: button does nothing
			if !slice.contains(seen[:], number) {
				append(&seen, number)
				sum += number
			}
		}
	}

    fmt.println("part2: ", sum)
}
