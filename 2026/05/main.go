package main

import (
	"bytes"
	_ "embed"
	"fmt"

	. "github.com/beanz/advent/lib-go"
)

//go:embed input.txt
var input []byte

func oct(a int) int {
	if a == 0 {
		return 0
	}
	r, m := 0, 1
	for a > 0 {
		r += (a % 8) * m
		m *= 10
		a /= 8
	}
	return r
}

func bksp(a int) int {
	if a < 10 {
		return 0
	}
	for a > 10 {
		a /= 10
	}
	return a
}

func replace(s, r byte) func(int) int {
	return func(a int) int {
		n := 0
		for _, c := range []byte(fmt.Sprintf("%d", a)) {
			d := c
			if d == s {
				d = r
			}
			n = n*10 + int(d&0xf)
		}
		return n
	}
}

func mult(a byte) func(n int) int {
	return func(n int) int {
		return n * int(a&0xf)
	}
}

func div(a byte) func(n int) int {
	return func(n int) int {
		return n / int(a&0xf)
	}
}

func part1(buttons []func(int) int) (s int) {
	todo := [][]int{{0, 2}}
	seen := map[int]struct{}{}
	for len(todo) > 0 {
		cur, steps := todo[0][0], todo[0][1]
		todo = todo[1:]
		for _, b := range buttons {
			n := b(cur)
			if _, ok := seen[n]; ok {
				continue
			}
			seen[n] = struct{}{}
			s += n
			if steps > 0 {
				todo = append(todo, []int{n, steps - 1})
			}
		}
	}
	return
}

func part2(buttons []func(int) int) (s int) {
	todo := []int{0}
	seen := map[int]struct{}{}
	for len(todo) > 0 {
		cur := todo[0]
		todo = todo[1:]
		for _, b := range buttons {
			n := b(cur)
			if n > 9999 {
				continue
			}
			if _, ok := seen[n]; ok {
				continue
			}
			seen[n] = struct{}{}
			s += n
			todo = append(todo, n)
		}
	}
	return
}

func Parts(in []byte, args ...int) (int, int) {
	buttons := make([]func(int) int, 0, 16)
	for t := range bytes.SplitSeq(in, []byte{' '}) {
		switch {
		case t[1] == '*':
			buttons = append(buttons, mult(t[2]))
		case t[1] == '/':
			buttons = append(buttons, div(t[2]))
		case t[1] == 'b':
			buttons = append(buttons, bksp)
		case t[1] == 'o':
			buttons = append(buttons, oct)
		case t[2] == '-':
			buttons = append(buttons, replace(t[1], t[4]))
		default:
			buttons = append(buttons, func(n int) int {
				return n*10 + int(t[1]&0xf)
			})
		}
	}
	DB(mult('9')(9))
	DB(div('7')(118))
	DB(replace('1', '8')(101))
	DB(oct(123), oct(173))
	DB(bksp(26), bksp(2), bksp(0))
	return part1(buttons), part2(buttons)
}

func main() {
	p1, p2 := Parts(InputBytes(input))
	if !benchmark {
		fmt.Printf("Part 1: %v\n", p1)
		fmt.Printf("Part 2: %v\n", p2)
	}
}

var benchmark = false
