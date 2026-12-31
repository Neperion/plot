# Contributing

Bugs and wishes go in issues. A bug report needs the program that makes the plot, or its
data and the picture, and what should be seen instead.

To work on plot, build [Nox](https://github.com/Neperion/nox) and put it on the `PATH`:

```
for t in tests/*_test.nox; do nox test $t; done
nox run -O fast examples/gallery.nox -- /tmp
nox fmt --check .
```

- A picture is tested by what is in it: `tests/drawn.nox` calls the procedure of a plot
  and answers where its points, words and lines are. A new mark is added to
  `tests/any_plot_test.nox` too, which puts plots together by chance and checks that every
  mark has a place, every text is within the picture and no two labels touch.
- After a change to how something looks, look at the pictures of `examples/gallery.nox`, on
  light and on dark paper.
- The same picture comes out with any number of threads.
- What takes memory may run out of it at every step: `short_of_memory` in
  `tests/drawn.nox` tries them all.
- A claim about speed comes with a line in `bench/speed.nox`, and the same line for
  matplotlib in `bench/speed.py`.
- A choice that another library made in another way is explained in `docs/design.md`.
