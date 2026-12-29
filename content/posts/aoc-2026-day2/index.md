+++
date = '2026-12-13T21:53:07+05:30'
title = 'Aoc 2026 Day 2 - Fulminating Farmland'
tags = ['advent of code']
+++

Apart from the title being associated with thunder, the actual problem for today's puzzle has nothing to do with thunder.

We are interested in the robot that we came across when distancing ourselves from the rumbly crates being loaded onto the train.

The problem states, there are colored **waypoints**, `r`, `o`, `y`, `g`, `b`, `v`. Yes if you are thinking, there's one color missing from the rainbow, that's correct.

The robot always moves in that order, `roygbv` wrapping back around to `r` so the pattern is in a cycle (hint). So for a sample input below, and the robot starting at position `r`, we travel the distance calculated between each waypoint.

```
obbvb
```

```
r -> o 1
o -> b 3
b -> b 6
b -> v 1
v -> b 5

Total of 16
```

For our input what is the distance the robot travels, is the question we need to answer.

First some observation -

- The list wraps around.
- The distance of b to b is 6, not 0. Hence we want to make the full circle to the next same colored waypoint.

---

Let's begin by encoding the position of each waypoint in the order. That will help us calculate the distance between them as well.

In Go, you cannot make a constant map. Hence this function will initialize the map at the beginning beore we start calculating our puzzle inputs.

```go
var wpToDist = make(map[string]int)

func initWpDistMap() {
    wpToDist["r"] = 1
    wpToDist["o"] = 2
    wpToDist["y"] = 3
    wpToDist["g"] = 4
    wpToDist["b"] = 5
    wpToDist["v"] = 6
}

func main() {
	// ...
	initWpDistMap()
	// ...
}
```

As for the first part, the sole tricky thing is to get the wrapping calculation correct for the distance. Let's make a function for that.

Given two waypoints ('r', 'g' etc.), we will get the distance to the destination position that comes forward in the cycle.

```go
func waypointDistance(currPos, destPos string) int {
    destIntPos := wpToDist[destPos]
    currIntPos := wpToDist[currPos]

    if destIntPos-currIntPos == 0 {
        return 6
    }

    if destIntPos > currIntPos {
        return destIntPos - currIntPos
    }

    return (destIntPos + 6 - currIntPos) % 6
}
```

Like we saw in the example above, if the destination position is same as current, then we want to travel the full distance i.e. 6, not 0. 

For a case where the path would not have to wrap around, then its trivial subtraction.

Otherwise, we offset the destination by 6, calculate the effective distance and mod it by 6 to keep within the range. Note that this distance can be equal or less than 6 but never be more than 6. 

This operation can be finicky to get right, so I recommend to try it in a fiddle (something like python interpreter).

---

## Part 1

With that defined, part 1 of the puzzle is as simple as a for loop.

For each of the waypoints, we calculate the distance to the waypoint from our current position (starts at `r`), and add to the running total.

```go
func p1(waypoints []string) int {
    currPos, total := "r", 0 // 'r' is the starting waypoint

    for _, wpv := range waypoints {
        total += waypointDistance(currPos, wpv)
        currPos = wpv
    }

    return total
}
```

## Part 2

We now want to maximize the distance that the robot travels.

For eg. `rybryb` can be rewritten as `rrbbyy` for a total distance of 32.

One thing to note is that, the maximum distance (just like the waypoint distance difference) can never be more than 6.

This means, when we land on a certain waypoint, the next **all waypoints** must be of same color to maximize the distance between them (all with a difference of 6) and in turn, also maximize the total distance.

So, let's keep a map of all the waypoints, we have and their counts.

```go
wpFreq := make(map[string]int)
for _, v := range waypoints {
    wpFreq[v] += 1
}
```

What we want to focus now, is the calculation of next waypoint with the highest distance from the current position. Once we have it, we can append all those waypoints together next in the sequence and continue this till we are out of waypoints to process.

I ended up thinking in pseudocode (sometimes it helps), so here it is -

```
repeat until the wpFreq map is empty
	from currPos, get the next highest dist from all the points available in wpFreq
	once the point with max dist is available, push into the rearranged slice the waypoints equal to the freq in number
	update the current waypoint
	remove that waypoint from the map
pass this modified waypoints into part 1 to get updated distance
```

Here's the above algorithm in code - 

```go
currPos := "r"
rearranged, i := make([]string, len(waypoints)), 0

for len(wpFreq) != 0 {
    highestDistWp, highestDist := currPos, 0

    for k := range wpFreq {
        d := waypointDistance(currPos, k)
        if d > highestDist {
            highestDist = d
            highestDistWp = k
        }
    }

    freq, _ := wpFreq[highestDistWp]

    for range freq {
        rearranged[i] = highestDistWp
        i++
    }
    currPos = highestDistWp

    delete(wpFreq, currPos)
}

fmt.Println(rearranged)
```

That's it for day 2! Cheers!

---

Header picture by [Dan Meyers](https://unsplash.com/photos/vineyard-rows-under-warm-low-sun-0AgtPoAARtE)