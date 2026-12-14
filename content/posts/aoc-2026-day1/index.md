+++
date = '2026-12-13T20:57:06+05:30'
draft = false
title = 'AoC 2026 Day 1 - Dusty Shed'
tags = ['advent of code', 'data structures']
+++

As usual, we are tasked to collect stars to return with the supplies by December 12th, so that everyone can have a great Christmas.

Okay, jokes aside, let's come to the real problem description. It's a day one problem, and as the tradition goes, it should not be that hard that we fall right onto our faces on the first day.

We are provided with the list of each container's ID. We are also told that there must be a *lot of contraptions, gizmos, and apparatuses*. So a search for the three **most common** IDs in the list should bring them up.

The second part is not surprising at all, so I would like to reveal it here itself, its to find the **least common** IDs in order to get the total 6 types of items the elves want.

Here's our sample input -

```
❯ cat sample.txt
57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
```

## Solution

First we need to make some kind of structure that holds the number of each item we have. A map of the item ID to its frequency.

We can define a custom type that holds the pair of ID and its frequency.

```go
type ValFreq struct {
    v int
    f int
}
```

Next we iterate over all the values and populate the frequency map.

```go
m := make(map[int]int)
for _, v := range values {
    // zero value for the map keys will be 0 (as type int)
    // so we can blindly add 1 to make the counting work
    m[v] += 1
}

s := make([]ValFreq, 0, len(m))
for v, f := range m {
    s = append(s, ValFreq{v, f})
}
```

Why did we make a map for the frequency and also make a slice for the same values?

Because the question here is to get the "top k" from some values. A map or slice is not the most efficient way to structure that. What we are looking for is a "**Heap**".

I am not in a mood to implement a heap from scratch in Go, so I am borrowing the heap implementation (and other common data structure implementations) from [zyedidia/generic](https://github.com/zyedidia/generic/). There is a built-in heap implentation in Go as well, from [container/heap](https://pkg.go.dev/container/heap).

In the off-the-shelf implementation from zyedidia, you can get a heap from an existing slice as follows:

```go
// s is the slice we want to create it from
// maxh - max heap to store values so we get 
//	them in descending order

// because we have a custom type, `ValFreq`, we 
// also want to pass a custom comparator function (LessFn)
// that  compares the variable's frequency field `f`
maxh := heap.FromSlice(func(a, b ValFreq) bool { return a.f > b.f }, s)
```

I was initially used this same heap for both parts. However it bit me in part two.
The documentation had [this](https://github.com/zyedidia/generic/tree/master/heap#:~:text=FromSlice%20returns%20a%20new%20heap%20with%20the%20given%20less%20function%20and%20initial%20data.%20The%20%60data%60%20is%20not%20copied%20and%20used%20as%20the%20inside%20array.) listed which I glanced over in the first part.


> FromSlice returns a new heap with the given less function and initial data. The data is not copied and used as the inside array.

That meant the slice `s` was modified by the time I reused it for part two leading to a wrong answer.

Simple solution, make another slice for the second part. While at it, let's make this a min-heap instead.
We can give a custom LessFn here that sorts in ascending order and hence control the sorting order ourselves.

```go
minh := heap.FromSlice(func(a, b ValFreq) bool { return a.f < b.f }, d)
```

> If this was an implementation which only does the sorting one way i.e. only ascending or only descending, you can flip the sign for the values before inserting and after taking out of the heap. That will have the same effect as having a heap with the opposite sorting order.

With those two setup, it is very easy for us to get to the final answer, just pop out 3 values from each heap and multiply them together.

```go
r1, r2 := 1, 1
for range 3 {
    vf, ok := maxh.Pop()
    if !ok {
        panic("Not enough values in heap")
    }
    vf2, ok := minh.Pop()
    if !ok {
        panic("Not enough values in heap")
    }
    r1 *= vf.v
    r2 *= vf2.v
}
```

And there we have the first day done!

Happy Holidays!

---

View also:

AoC 2026 Day 2 - [posts/aoc-2026-day2](posts/aoc-2026-day2/)

Header picture by [
Ricky Kharawala](https://unsplash.com/photos/assorted-hand-tool-lot-on-brown-wooden-shelf-4dVDBMAho8c)