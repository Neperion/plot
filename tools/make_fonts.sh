#!/bin/sh
# Makes the built-in fonts (fonts/Inter-*.ttf): Inter's letters for Latin
# and Greek, superscripts, and the signs that labels in science need, from
# the whole fonts (https://github.com/rsms/inter, OFL), with fontTools'
# pyftsubset.
#
#     npm pack inter-ui && tar xzf inter-ui-*.tgz
#     pip install fonttools brotli
#     sh tools/make_fonts.sh package/web
set -e
from=${1:?the folder of Inter-Regular.woff2}
chars="U+0020-007E,U+00A0-017F,U+0391-03A9,U+03B1-03C9,U+03D1,U+03D5,U+2009,U+200A,U+202F,U+2010-2027,U+2030-203A,U+2070-209C,U+20AC,U+2122,U+2190-2193,U+2202,U+2205-2208,U+220F-2212,U+2215,U+221A,U+221E,U+222B,U+2243,U+2248,U+2260,U+2264,U+2265,U+22C5,U+00B7,U+25CB,U+25CF,U+2032,U+2033"
for weight in Regular SemiBold; do
    fonttools ttLib.woff2 decompress "$from/Inter-$weight.woff2" -o "/tmp/Inter-$weight.ttf"
    pyftsubset "/tmp/Inter-$weight.ttf" --unicodes="$chars" --layout-features=kern \
        --no-hinting --name-IDs='0,1,2,3,4,5,6,13,14' --output-file="fonts/Inter-$weight.ttf"
    rm "/tmp/Inter-$weight.ttf"
done
