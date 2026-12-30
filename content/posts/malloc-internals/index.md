+++
date = '2026-12-30T21:44:25+05:30'
title = 'Understanding how malloc works'
# lastmod = '2026-12-30T21:44:25+05:30'
description = ''
summary = 'Brief look into the ideas of malloc internals and its external API.'
tags = ['C', 'Unix', 'Malloc', 'Programming']
+++

To the outside world, [`malloc(3)`](https://man7.org/linux/man-pages/man3/malloc.3.html) exposes a simple API.

- `void *malloc(size_t size)`
- `void free(void *_Nullable p)`

_I am ignoring the other variants such as `calloc`, `realloc`, `reallocarray`._

One gets you a _generic_ pointer to a chunk of memory of the size you told it to allocate, and another one frees up that memory for others /your own program to use.

This is simple to use in our programs. However, if you have ever thought about something, you'd have a question - While allocating, it `malloc` asked for an explicit `size` argument, however you can pass any pointer to `free` and it will _correctly_ free up the exact amount of memory you had the pointer pointing to by `malloc`.

The pointer `p` that you get back from `malloc`, or the pointer you pass to `free` isn't anything special. It's a plain old pointer it's size being equal to the size of word of the machine (on today's most computers that 8 bytes or 64 bits).

## The question

How's that even possible? Surely it cannot pull things out of thin air to know exact details of the memory `free` was just pointed at.

There has to be some _bookkeeping_.

## The answer

Yes, there is extra bookkeeping! What `malloc` actually stores on the heap is laid out in this structure -

```
┌────────────┬───────────────────────┐
│            │                       │
│  header_t  │     heap memory       │
│            │        size  n        │
└────────────┴───────────────────────┘
             ▲
             │                                                 
   pointer  ─┘ 
```

What is this `header_t`? 

Anything `_t` is used conventionally to denote that its a custom *type* of something. Here, it is the strucct type of a custom header struct, that malloc uses to store its bookkeeping values.

Cruciallly, what it stores is the `size` that is passed to `malloc` to allocate. That way, `free` has a way to calculate how many bytes to be freed.

## But...

Isn't it the case that nothing is pointing to the start of `header_t`? 

How to reach the start of `header_t` to start reading values off from it?

That is where **pointer arithmetic** comes into play.

## It's C! You can do pretty much anything!

And by anything, I mean anything in terms of variables and memory.

For eg. this code is completely valid -

```c
#include <stdio.h>

int main() {
    int x = 0x41414141;
    int *px = &x;
    char *pc = (char*)px;

    printf("int: %d\n", *px);
    printf("char: %c\n", *pc);
    return 0;
}
```

```
$ gcc pointers.c

$ ./a.out
int: 1094795585
char: A
```

The characters "A", "B", "C", "D" stacked next to each other i.e. ASCII 41, 42, 43, 44 respectively stacked next to each other -

```c
#include <stdio.h>

int main() {
    int x = 0x41424344;
    int *px = &x;
    char *pc = (char*) px;

    printf("int: %d\n", *px);

    for(int i = 0; i < 4; i++) {
        printf("char: %c\n", *pc);
        pc++;
    }

    return 0;
}
```

```
❯ gcc pointers2.c&& ./a.out
int: 1094861636
char: D
char: C
char: B
char: A
```

> Yes, we stored, "ABCD" in code but the output is backwards - my machine (Intel) is [little-endian](https://en.wikipedia.org/wiki/Endianness).

---

## Back to original question

What `free` actually does then, is :

```c
void free(void *p) {
	if (!*p) return;

	header_t *hp = (header_t*)p - 1;

	// Read details out of hp
	// Free required memory
}
```

We cast the pointer into the type of `header_t`. Thus, we will now go back the fixed size of `header_t` bytes taken up by struct to land up in the correct starting point of total memory allocated by `malloc`, i.e. bookkeeping + required size.

`free` now can work out the total memory it needs to mark as free / give it up to the kernel. See footnotes [^1] [^2] for details on allocator techniques.

> One more takeaway is that everytime something is `malloc`'d, we end up using a little bit extra memory than what we are allocating.

---

See more implementations of `malloc` and some other discussions -

- https://en.wikipedia.org/wiki/C_dynamic_memory_allocation#Implementations
- https://ankursethi.com/blog/malloc-is-more-complex-than-i-imagined/

[^1]: Memory API Chapter on OSTEP - https://pages.cs.wisc.edu/~remzi/OSTEP/vm-api.pdf
[^2]: Free space management Chapter on OSTEP - https://pages.cs.wisc.edu/~remzi/OSTEP/vm-freespace.pdf