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
	lines := strings.split_lines(strings.trim_space(string(data)), context.temp_allocator)
	return lines
}

can_print :: proc(barcode: string, length: int, one_color: regex.Regular_Expression) -> bool {
	for start in 0 ..< length {
		column := ""
		for position := start; position < len(barcode); position += length {
			column = strings.concatenate(
				{column, barcode[position:position + 1]},
				context.temp_allocator,
			)
		}
		_, matched := regex.match(one_color, column, context.temp_allocator)
		if !matched do return false
	}
	return true
}

main :: proc() {
	defer free_all(context.temp_allocator)
	barcodes := read_data()
	one_color, _ := regex.create(
		`^([?r]*|[?o]*|[?y]*|[?g]*|[?b]*|[?v]*)$`,
		{},
		context.temp_allocator,
	)

	total := 0
	for barcode in barcodes {
		length := 1
		for !can_print(barcode, length, one_color) do length += 1
		total += length
	}
	fmt.println("part1: ", total)

    barcode := strings.join(read_data(), "", context.temp_allocator)
    length := 1
    for !can_print(barcode, length, one_color) do length += 1
    fmt.println("part1: ", length)
}
