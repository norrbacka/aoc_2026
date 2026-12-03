package basics
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
Count :: slice.Map_Entry(int, int)


read_data :: proc() -> [][]string {
	data, err := os.read_entire_file("data.txt", context.temp_allocator)
	if err != nil {
		fmt.eprintln("could not read file:", err)
		os.exit(1)
	}
	lines := strings.split_lines(strings.trim_space(string(data)), context.temp_allocator)
	grid := make([][]string, len(lines), context.temp_allocator)
	for line, i in lines {
		grid[i] = strings.split(line, "", context.temp_allocator)
	}
	return grid
}

same_corners :: proc(first, second: [4][2]int) -> bool {
	second := second
	for corner in first {
		if !slice.contains(second[:], corner) do return false
	}
	return true
}

tree_at :: proc(forest: [][]string, row, col: int) -> bool {
	if row < 0 || row >= len(forest) do return false
	if col < 0 || col >= len(forest[row]) do return false
	return forest[row][col] == "#"
}

main :: proc() {
	defer free_all(context.temp_allocator)
	forest := read_data()
	fmt.println("forest: ", forest)
	rows := len(forest)
	columns := len(forest[0])
	last := rows - 1
	squares: [dynamic][4][2]int
	for y in 0 ..< rows {
		for x in 0 ..< columns {
			is_tree := forest[y][x] == "#"
			if (is_tree) {
				for right in 1 ..< columns {
					for down in 0 ..< rows {
						is_square :=
							tree_at(forest, y + down, x + right) &&
							tree_at(forest, y + down + right, x + right - down) &&
							tree_at(forest, y + right, x - down)
						if (is_square) {
							cordinates := [4][2]int {
								{y, x},
								{y + down, x + right},
								{y + down + right, x + right - down},
								{y + right, x - down},
							}
							append(&squares, cordinates)
						}
					}
				}
			}
		}
	}

	unique_squares: [dynamic][4][2]int
	for square in squares {
		already_added := false
		for added in unique_squares {
			if same_corners(square, added) do already_added = true
		}
		if !already_added do append(&unique_squares, square)
	}
	fmt.println(unique_squares)
	fmt.println("part1: ", len(unique_squares))
}
