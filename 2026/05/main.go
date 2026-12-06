package main

import (
	"bytes"
	_ "embed"
	"fmt"

	. "github.com/beanz/advent/lib-go"
)

//go:embed input.txt
var input []byte

type op byte

const (
	opAppend op = iota
	opMul
	opDiv
	opBksp
	opOct
	opReplace
)

type button struct {
	op op
	a  int
	b  int
}

func (b button) apply(a int) int {
	switch b.op {
	case opAppend:
		return a*10 + b.a
	case opMul:
		return a * b.a
	case opDiv:
		return a / b.a
	case opBksp:
		if a < 10 {
			return 0
		}
		for a > 10 {
			a /= 10
		}
		return a
	case opOct:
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
	case opReplace:
		if a == 0 {
			if b.a == 0 {
				return b.b
			}
			return 0
		}

		n := 0
		m := 1

		for a > 0 {
			d := a % 10
			if d == b.a {
				d = b.b
			}
			n += d * m
			m *= 10
			a /= 10
		}
		return n
	}
	panic("invalid op")
}

func part1(buttons []button) (s int) {
	todo := make([][2]int, 1, 128)
	todo[0] = [2]int{0, 2}
	seen := make([]bool, 1000)
	for len(todo) > 0 {
		cur, steps := todo[0][0], todo[0][1]
		todo = todo[1:]
		for _, b := range buttons {
			n := b.apply(cur)
			if seen[n] {
				continue
			}
			seen[n] = true
			s += n
			if steps > 0 {
				todo = append(todo, [2]int{n, steps - 1})
			}
		}
	}
	return
}

func part2(buttons []button) (s int) {
	back := [3000]int{}
	todo := NewDeque(back[0:])
	todo.Push(0)
	seen := make([]bool, 10000)
	for todo.Len() > 0 {
		cur := todo.Pop()
		for _, b := range buttons {
			n := b.apply(cur)
			if n > 9999 {
				continue
			}
			if seen[n] {
				continue
			}
			seen[n] = true
			s += n
			todo.Push(n)
		}
	}
	return
}

func Parts(in []byte, args ...int) (int, int) {
	buttons := make([]button, 0, 16)
	for t := range bytes.SplitSeq(in, []byte{' '}) {
		switch {
		case t[1] == '*':
			buttons = append(buttons, button{op: opMul, a: int(t[2] & 0xf)})
		case t[1] == '/':
			buttons = append(buttons, button{op: opDiv, a: int(t[2] & 0xf)})
		case t[1] == 'b':
			buttons = append(buttons, button{op: opBksp})
		case t[1] == 'o':
			buttons = append(buttons, button{op: opOct})
		case t[2] == '-':
			buttons = append(buttons, button{
				op: opReplace,
				a:  int(t[1] & 0xf),
				b:  int(t[4] & 0xf),
			})
		default:
			buttons = append(buttons, button{op: opAppend, a: int(t[1] & 0xf)})
		}
	}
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
