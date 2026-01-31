package main

import "fmt"

func main() {

	defer func() {
		if r := recover(); r != nil {
			fmt.Println("caught panic:", r)
		}
	}()

	fmt.Println("before panic")
	panic("boom")
	fmt.Println("after panic") // 不会执行
}
