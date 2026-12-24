# Advent of Code 2026

For 2026 I decided to add an extra challenge by using a different programming languages every day.
This was inspired by [Tsoding's stream series from 2020](https://www.youtube.com/playlist?list=PLpM-Dvs8t0Vba3v-9lweHuomr0DPhdX6P) and my friend Ben Glidden doing the same challenge for his AoC 2026 (you can find his languages and solutions [here](https://github.com/bglid/advent_of_chaos)).
I also saw this as a good opportunity to try out a bunch of languages I'd been curious about for a while.

The languages I used are listed in the table below.
I thought it would be cool to go through them in chronological order of their (official) release.
The only exception was HolyC because it felt appropriate to have it conclude the event given the advent calendar theme
and the language for day 1 being C (a hero's journey of sorts, if you will).
Note that I didn't complete both parts for each day due to time constraints (i.e., having a j*b and wanting to get on with other projects).

| Day | Language | Release Year | Used before? | Stars |
| :-: | --- | :-: | --- | :-: |
| 1 | [C](./01-c/) | 1972 | Yes | ** |
| 2 | [Scheme](./02-scheme/) | 1975 | No | ** |
| 3 | [Ada](./03-ada/) | 1980 | No | ** |
| 4 | [Haskell](./04-haskell/) | 1990 | A little (see 2025) | ** |
| 5 | [Python](./05-python/) | 1991 | Yes | ** |
| 6 | [Lua](./06-lua/) | 1993 | A little (for Neovim) | ** |
| 7 | [OCaml](./07-ocaml/) | 1996 | A little (see 2025) | * |
| 8 | [D](./08-d/) | 2001 | No | ** |
| 9 | [Go](./09-go/) | 2009 | No | * |
| 10 | [Rust](./10-rust/) | 2015 | Yes | ** |
| 11 | [Zig](./11-zig/) | The Future | A little (Ziglings) | * |
| 12 | [HolyC](./12-holyc/) | Timeless | No | * |

I'll conclude by giving some (more or less) brief thoughts on each language:

**C**:
C is like your favorite old-school video game (Morrowind in my case, thanks for asking). It definitely shows its age, but it's so good you just keep coming back to it.

**Scheme**:
Definitely the most frustrating experience I had with any of these languages.
I was curious about Lisp mainly because of the good things I had heard about Structure and Interpretation of Computer Programs (the Wizard Book), so I decided to try the Scheme dialect.
I probably just had a particularily bad experience because I used Gauche Scheme, which has some of the worst error messages I've ever encountered in any compiler or interpreter.
I've heard much better things about Racket, but by this point I'd already decided on the chronological theme and didn't want to switch everything around again.
However, the biggest thing I don't like about Lisp is shared by all dialects, and that is the parenthesis-based syntax.
It gets difficult to read fast, and without a language server you're bound to miss a closing bracket somewhere that you'll then have to debug.
I'll try Lisp again in the future when I get around to reading SICP, and maybe that will change my mind, but it didn't leave the greates first impression.

**Ada**:
I first became aware of Ada after watching [Tsoding's video](https://www.youtube.com/watch?v=MUISz2qA640) on it from a few years ago.
I'm a big fan of languages that allow you to encode a lot of information in the type system, and Ada lets you do some cool things with respect to that (see the "Best Feature of Ada" section in the Tsoding video).
The only bad thing I can say about using it is that Ada mode in Neovim is broken and lags each time you press the space bar, if it's also your leader key.
This was so much of a nuisance that I had ended up writing the code with no syntax highlighting, but if I can find a fix for this I'd definitely consider doing an Ada project in the future.

**Haskell**:
By far my favorite of the new languages I tried in this challenge.
Haskell definitely gets a bad wrap from some people for being a "hard" language.
I think that is mainly because certain people (*cough, cough* Mathematicians) are just really bad at explaining concepts like monads and functors.
What I loved most about Haskell was how elegant it is, allowing you to write whole programs in a single line by chaining simple functions together.
Once again, Tsoding came in clutch with his [Haskellrank](https://www.youtube.com/playlist?list=PLguYJK7ydFE4aS8fq4D6DqjF6qsysxTnx) series, which taught me a bunch about the power of Haskell.
If you were put off of by the language in the past, I encourage you to watch the first few videos in that series and give it another shot.

**Python**:
Not much to say here: it's simple, it's practical, and it's one of the most popular languages for a reason.

**Lua**:
I picked Lua because I use Neovim and figured I should probably know the language my configs are written in.
And after using it here, I'm not sure I'd ever use it for anything else.
Lua is one of those languages that is meant to be simple and easy to learn for beginners, but from my experience that kind of design philosophy always results in a language that is internally inconsistent.
In Lua's case, one example is how several different data structures all take the form of tables, and the gotchas that arise from that.
It also has its own weird idiosyncracies like variables being global by default.
I know Lua's big thing is using it to embed scripts in other programs, but outside of that I just don't see why I'd use Lua over another scripting language like Python.

**OCaml**:
I was compelled to try OCaml by [bglid](github.com/bglid), who's a big fan of the language and told me that I'd enjoy it because it inspired some of my favorite features in Rust.
And, yes, I enjoyed using match expressions and the type system just as much as in Rust, but overall the language didn't really click with me.
Haskell let me grasp the beauty of functional programming through the elegance of its design.
Had OCaml been my first functional language I don't think I would have been able to get the appeal of the functional paradigm.
I don't dislike OCaml, but I think I'd need to spend more time with it to be able to fully appreciate it.

**D**:
To be honest, I added D to the list because I always found the name funny.
Interestingly, it does have some Rust-like features like immutability and safety, but since these are opt-in in D, you're not compelled to use them, which greatly reduces their usefulness.
In the context of AoC, though, I don't have much to say about D.
It just feels like a C-family language, so if you like those, you'll feel at home here.

**Go**:
Go has been on my list of languages that I want to learn for a while.
I didn't get to use the aspects people laud it for here, like concurrency or networking, so what stuck out most to me was the syntax.
Go is meant to be simple and fast to write, and that results in some unique ideas, like while loops and for loops both being expressed with the `for` keyword.
Towards the end I got used to these things, but I don't think I'd write code in Go much faster than in any other language.
I also found the lack of any sort of queue data structure in the standard library weird.
I still plan on properly learning Go to use it in a real project, so I'll reserve judgment until then.

**Rust**:
My beloved. It definitely gets overhyped by some people as the solution to all problems, and I don't like how it's becoming increasingly associated with agentic development, but I just fucking love writing Rust, man.

**Zig**:
After doing Ziglings I felt a bit weird about Zig.
The things it focused on (manual memory management, no hidden control flow, comptime) it did extremely well, and it had most of the things I like about Rust, but in the case of the latter, it didn't feel as cleanly designed (for example, in Zig you have enums, tagged unions, error unions, and nullable types; Rust expresses all that functionality with its enums).
However, writing some actual Zig for this challenge reignited my excitement for it.
It's fun to use and gives me all the tools I need, and I'm looking forward to doing a full project in it in the near future.

**HolyC**:
I put HolyC on here half for the meme and half because of genuine interest.
I've known about Terry Davis ever since I came across the [Down the Rabbit Hole episode on TempleOS](https://www.youtube.com/watch?v=UCgoxQCf5Jg), back when I didn't know jack about computers.
Coming back to Terry's old videos now and actually being able to understand the design decisions behind his work (mainly TempleOS), I find it incredibly inspiring.
Such a shame that he is no longer with us.
As for HolyC, it feels like a nice middle-ground between C and C++, taking the simplicity of C and adding some convenience on top of it.
The coolest part about I didn't get to explore here, which is that it is both the implementation and shell language of TempleOS.
Hopefully I'll find the time to check that out in the future.
And lastly, while the HolyC compiler is not as nice as something like GCC and a bit jank it places, it's nonetheless cool to see people still keeping such a niche language alive.
Props to all the contributors over at [Jamesbarford/holyc-lang](github.com/Jamesbarford/holyc-lang)!
