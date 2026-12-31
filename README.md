# plot

Plots for [Nox](https://github.com/Neperion/nox), written in Nox: in files, in windows
and in pages, from one description. No Python, no browser, no C compiler.

![Measured temperatures of a cup of coffee, and the curve of Newton's law through them](docs/pictures/coffee.svg)

```nox
std := import("std.nox");
using std.prelude;
math := std.math;
plot := import("plot");

main := proc() -> Result(plot.Error) {
    minutes := [0, 5, 10, 15, 20, 30, 40, 50, 60, 75, 90];
    degrees := [91.2, 78.9, 70.8, 61.7, 57.4, 45.1, 39.9, 32.8, 30.4, 25.2, 24.1];
    return plot.save("coffee.svg"&, .{ }, proc(p:) {
        p.title("A cup of coffee cools to the room's temperature");
        p.x("minutes");
        p.y("°C", .{ .from = 0 });
        p.points(minutes&, degrees&, "measured");
        p.curve(proc(x:) -> { return 21.0 + 70.0 * math.exp(-x / 30.0) }, "Newton's law");
        p.horizontal(21.0, "the room");
    });
};
```

- **The first try is already good to show.** Sizes, ticks, colours and the places of the
  names need no adjusting, and nothing overlaps.
- **A picture that doesn't mislead.** Poles and jumps are gaps, one wrong value among ten
  million stays visible, bars begin at zero, and values that can't be shown are counted
  below the plot.
- **The same procedure draws a window**, where moving, zooming, the values under the
  pointer and the keyboard come with it. It moves when it asks for the time, and points
  can be dragged.
- **Formulas can be typed**: `y = a sin(b x)`, `x² + y² < 25`, `r = 4 cos(5θ)`. A
  graphing calculator with sliders takes [70 lines](examples/calculator.nox).
- **Ten million values take 35 ms** from memory to the finished PNG on four cores, with
  matplotlib 800 ms. [Every timing](docs/design.md#how-it-stays-fast).

[Why it is the way it is](docs/design.md) has each choice, and what it takes from other
libraries or avoids.

![tan x, 1/x, floor x and the root of x: no line joins what a pole or a jump parts](docs/pictures/poles.svg)

## Getting started

plot needs a Nox newer than its last release, built from the repository. In a folder of
your program:

```
nox fetch --save plot https://github.com/Neperion/plot/archive/main.tar.gz
nox run program.nox
```

with the program above as `program.nox`. It writes `coffee.svg`.

## What it does

`p` is the plot that the procedure receives.

| To | write | |
|---|---|---|
| write a file | `plot.save("name.svg"&, .{ }, proc(p:) { ... })`, or a name with `.png` | [gallery](examples/gallery.nox) |
| have the picture in memory | `plot.picture(options, body)` for its pixels, `plot.text(options, body)` for an SVG | |
| choose the size, dark paper, the threads | `.{ .size = [720.0, 440.0], .theme = plot.DARK, .pool = pool }` | [gallery](examples/gallery.nox) |
| say what it is about | `p.title`, `p.subtitle`, `p.x("minutes")`, `p.y("°C")` | [gallery](examples/gallery.nox) |
| choose an axis | `p.y("error", .{ .from = 0, .to = 10, .scale = .log })`, `.reversed`, `.zero`, `.ticks = .pi`; `p.same_scale()` keeps circles round | [gallery](examples/gallery.nox) |
| draw a line or points | `p.line(x, y, "name")`, `p.points(x, y, "name", .{ .color_by = z })` | [gallery](examples/gallery.nox) |
| draw a function | `p.curve(proc(x:) -> { return math.sin(x) }, "sin x")` | [gallery](examples/gallery.nox) |
| draw bars | `p.bars(names, values, "name", .{ .values = true })`, `.stacked`, `.across` for long names | [gallery](examples/gallery.nox) |
| show how numbers are spread | `p.histogram(values, "name", .{ .share = true })` | [gallery](examples/gallery.nox) |
| show how sure they are | `p.errors(x, y, error, "name")`, `p.band(x, low, high, "name")` | [gallery](examples/gallery.nox) |
| fill what is below a line | `p.area(x, y, "name")` | |
| show a table of numbers as colours | `p.heatmap(values, columns, "name", .{ .map = .diverging })` | [gallery](examples/gallery.nox) |
| point something out | `p.horizontal(21.0, "the room")`, `p.vertical`, `p.note(x, y, "text")` | [gallery](examples/gallery.nox) |
| put several plots in one picture | `p.grid(.{ .columns = 2, .same_y = true })`, then `p.plot(proc(q:) { ... })` for each | [gallery](examples/gallery.nox) |
| use data without copying it | a slice of any number type, `plot.field(rows, "speed")` of structs, `plot.column(m.column(2))` of [sci](https://github.com/Neperion/sci)'s arrays, `plot.every(0.001)` for even steps | [gallery](examples/gallery.nox) |
| show it in a window | `plot_ui.show(.{ .title = "Walks"& }, data mut&, proc(d:, p:) { ... })`, with `plot_ui := import("plot/plot_ui.nox")` | [window](examples/window.nox) |
| put it among the other widgets of a window or a page made with [ui](https://github.com/Neperion/ui) | `plot_ui.view(u, "name"&, view mut&, .{ }, proc(p:) { ... })` | [live](examples/live.nox) |
| let it move | `t := p.seconds();` | [live](examples/live.nox) |
| let points be dragged | `p.handle(point mut&, "start")` | [live](examples/live.nox) |
| draw a formula that someone typed | `plot.Formula.parse(a, "y = sin x"&)`, then `p.formula(f&)`; `plot.Sheet` for many, with their letters as sliders | [calculator](examples/calculator.nox) |

Three rules hold everywhere:

- **The procedure is called again for every picture**, first to measure and then to draw.
  So the order of its lines doesn't matter for the axes, a changed number shows by itself,
  and it shouldn't change anything of the program.
- **The first mistake is kept**, and `save` returns it: columns of different lengths, an
  axis that ends where it begins. The lines of a plot need no `try`. In a window it is written
  into the plot.
- **A name has one colour**, the same in every plot of a picture.

Build programs that draw a lot of data with `-O fast`.

## Limits

| | |
|---|---|
| A picture | up to 30,000 points wide or high, and 268 million pixels |
| Points | from 20,001 in one series on, they are drawn as how dense they are |
| Colours | eight for the series; those after the eighth are grey |
| A formula | up to 4,000 steps, with brackets 64 deep |

Beyond them there is an error, never a crash. Memory that runs out is an error too.

## Systems

| | |
|---|---|
| Linux, x86-64 and 64-bit Arm | tested with every change |
| Windows, x86-64 | tested with every change |
| macOS, Apple's processors | tested with every change |
| pages (WebAssembly) | compiled with every change, tried by hand in Chromium |

A window on Linux needs its libraries to compile: `libxcb1-dev libwayland-dev libasound2-dev`
on Debian and Ubuntu, and a C compiler. Files need neither.

## What isn't there yet

Nothing is drawn on the graphics card yet, and there are no axes of dates, no films, no
contours, no 3D and no PDF. [The whole list](docs/design.md#what-is-missing), and the
known faults.

## Licence

MIT, see [LICENSE](LICENSE). The letters in the pictures are of the font Inter, under
the SIL Open Font License: [THIRD_PARTY.md](THIRD_PARTY.md).
