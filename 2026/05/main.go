package main

import (
	"bytes"
	_ "embed"
	"fmt"

	. "github.com/beanz/advent/lib-go"
)

//go:embed input.txt
var input []byte

var divMagic = [10]uint64{
	1: 0x400000001, // (1<<34)/1 + 1
	2: 0x200000001, // (1<<34)/2 + 1
	3: 0x155555556, // (1<<34)/3 + 1
	4: 0x100000001, // (1<<34)/4 + 1
	5: 0x0cccccccd, // (1<<34)/5 + 1
	6: 0x0aaaaaaab, // (1<<34)/6 + 1
	7: 0x092492493, // (1<<34)/7 + 1
	8: 0x080000001, // (1<<34)/8 + 1
	9: 0x071c71c72, // (1<<34)/9 + 1
}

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
	op  op
	a   int
	b   int
	mul uint64
}

func (b button) apply(a int) int {
	switch b.op {
	case opAppend:
		return a*10 + b.a
	case opMul:
		return a * b.a
	case opDiv:
		return int((uint64(a) * b.mul) >> 34)
	case opBksp:
		if a >= 1000 {
			return a / 1000
		}
		if a >= 100 {
			return a / 100
		}
		if a >= 10 {
			return a / 10
		}
		return 0
	case opOct:
		if a > 4095 {
			return 10000
		}
		d0 := a & 7
		d1 := (a >> 3) & 7
		d2 := (a >> 6) & 7
		d3 := (a >> 9) & 7
		return d0 + d1*10 + d2*100 + d3*1000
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
			a := int(t[2] & 0xf)
			buttons = append(buttons, button{op: opDiv, mul: divMagic[a]})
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
