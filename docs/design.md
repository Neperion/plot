# The design of plot

plot turns one procedure into a file, a widget in a window or a page. The person who
writes it says what is in the plot; plot decides where everything goes.

Three goals shaped it:

- The first try is already good to show: sizes, ticks, colours and the places of the names
  need no adjusting.
- A picture never misleads. Poles aren't joined, a single wrong value among ten million
  stays visible, bars begin at zero.
- A graphing calculator like Desmos is a small program: `examples/calculator.nox` has 70
  lines, with its layout for phones.

## The choices

| Choice | What is built | The other way |
|---|---|---|
| How a plot is described | A procedure, called again for every picture, as in ui. Nothing is kept between calls, so a changed number shows by itself | An object that is made once and changed later, as in matplotlib and Makie |
| Mistakes | The plot keeps the first one. `save` returns it, a window writes it into the plot | Every mark returns a `Result`, so every line begins with `try` |
| Colours | Eight, given to names. A name has the same colour in every plot of a figure; from the ninth on they are grey | The colours start again after the last one |
| Never offered | A second vertical axis, rainbow colours, bars that don't begin at zero | Offer them to those who ask |
| Values of 0 or less on a logarithmic axis | Left out, and a line below the plot says how many | An error, or nothing said |
| Unknown letters in a formula | Numbers to choose, each with a slider in a `Sheet` | An error |
| `1/2x` | Half of x, read from left to right | 1/(2x) |
| Text in an SVG | Shapes, so that it looks the same on every computer. `.letters = .text` keeps it as text | Text that can be selected, in whatever font the reader has |
| Windows | In the same package, with their own import (`plot/plot_ui.nox`). A window on Linux needs the C library; a program that only writes files needs neither it nor a C compiler, and compiles twice as fast without the import | One import for all, or a second package for windows |

## How a plot is described

A plot is a procedure that receives `p` and says what is in it. Who calls the procedure
decides where the picture goes.

- **Data is never copied.** A column can be a slice of any number type, a field of a slice of
  structs (`plot.field`), a row or a column of an array (`plot.column`), or evenly spaced
  numbers that take no memory (`plot.every(0.001)`).
- **The order of the lines doesn't matter for the axes.** The procedure is called first to
  measure and then to draw, so an axis fits everything in the plot.
- **In a window** it is `plot_ui.view(u, name, view mut&, box, proc(p:) { … })`. Moving, zooming,
  the values under the pointer, the keyboard and hiding a series come with it. The `View` holds
  what the person has moved.
- **It moves when it asks for the time.** `p.seconds()` is enough: the window then draws it
  again for every frame.
- **It can be changed by hand.** `p.handle(point mut&, "start")` draws a point that writes into the
  program's own two numbers when it is dragged.
- **It can be typed.** `Formula` reads `y = a sin(b x)`, `x² + y² < 25`, `r = 4 cos(5θ)`,
  `(cos t, sin 2t)`, `f(x) = x² {x > 0}`. A `Sheet` holds many of them, with the definitions and
  the sliders between them.

No syntax hides a call. The only procedures that run are those written with brackets, and
the ones handed to plot.

## Taken from other libraries, and avoided

Most ideas here exist somewhere already. What is missing elsewhere is one library that has
them together.

| Library | Taken | Avoided |
|---|---|---|
| matplotlib (Python) | Marks that say what they are: line, bars, histogram | [Two interfaces](https://matplotlib.org/3.7.2/users/explain/api_interfaces.html), one of which draws into whichever plot was made last. plot has no current plot |
| Makie (Julia) | One description for files, windows and pages. Numbers that change the picture when they change | Links between values that must be updated together, so that [their lengths never disagree for a frame](https://discourse.julialang.org/t/ann-makie-v0-24/130207). Here the plot is described anew, so there is nothing to keep in step |
| Plotly (JavaScript) | Moving, zooming and values under the pointer without asking for them | Its size: [about 3 MB](https://community.plotly.com/t/plotly-js-size-is-huge-3mb-in-production-build/45407) in a page. A page with twelve plots, a calculator and ui is 1 MB |
| Desmos | Formulas as people write them, a slider for each unknown letter, equations by [halving squares](https://gist.github.com/jared-hughes/d9a27764c7f8a6e07ba7e2aa89fb5f10) | It is a program, not something to build with |
| ImPlot (C++) | A plot inside a window made of widgets, described in every frame | Long lines are drawn whole: [reducing them is still on its list](https://github.com/epezent/implot/blob/master/TODO.md). It draws only in windows |
| Fortran | Its users keep numbers in columns and want one call for one picture | Leaving the language: [pyplot-fortran](https://github.com/jacobwilliams/pyplot-fortran) writes a Python program and runs it. [fortplot](https://github.com/lazy-fortran/fortplot) is native, without bars and histograms so far |

Two results of research are used as they are. [M4](https://datavis.cs.columbia.edu/files/papers/m4.pdf)
keeps four values for each column of the picture. The order of the colours is chosen so that
neighbours stay apart for people who don't see red or green, as in
[Petroff's work](https://arxiv.org/pdf/2107.02270).

## How it stays fast

Ten million values become a picture in about 35 ms, 23 times as fast as with matplotlib. Both
were measured on the same four cores, from the numbers in memory to the finished file, at 1440
by 880 pixels, in milliseconds.

| Work | plot | matplotlib 3.11 |
|---|---|---|
| Line of 100 values, SVG | 0.6 | 28 |
| Line of 100 values, PNG | 22 | 74 |
| Line of 10 million values, PNG | 35 | 800 |
| 10 million points, PNG | 77 | 1614 |
| Histogram of 10 million values, PNG | 34 | 360 |

matplotlib uses one core, plot uses all of them. Julia's Makie is not measured yet. The
programs are `bench/speed.nox` and `bench/speed.py`.

- **Long lines** are reduced to the first, last, lowest and highest value of each column of
  pixels, on every core. No peak is lost. All values are read again for each picture, many at a
  time: two million take half a millisecond. So there is no index to build, to keep up to date
  or to be wrong when a value changes.
- **Crowds of points** (over 20,000) are counted for each place and shown as how dense they are,
  which also says more than a blot does.
- **Curves** are worked out where they bend, and halved until a straight line fits. The steps are
  finer beside a pole or a jump.
- **Formulas** are calculated with ranges of numbers, not only with single ones. A square of the
  picture that a curve can't enter is dropped at once, and a narrow peak between two sampled places
  is still found.
- **Pictures** are drawn in bands, one for each core, and the PNG is written the same way. The
  picture is the same with any number of threads.
- **In a window** a plot is drawn again only when something in it changes.

## What is missing

In the order in which it is planned:

1. Drawing on the graphics card, chosen by plot itself when there is one and enough data. The
   picture must be the same with and without it.
2. Axes of dates and times, films, zooming with two fingers, moving and zooming a figure of several
   plots.
3. Contours, 3D and PDF.

Known faults:

- An equation whose curve only touches zero, such as (x² + y² - 1)² = 0, stays empty.
- Very close to a hole such as the one of (x + 2)/(x² + 3x + 2) at -2, rounding draws a vertical
  line. [Desmos draws false lines there too](https://mrhonner.com/archives/11643).
