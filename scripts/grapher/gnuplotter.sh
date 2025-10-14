#!/usr/bin/env bash
# Usage: ./plot.sh WIDTH HEIGHT XLABEL YLABEL input1.dat [input2.dat ...]

if [ "$#" -lt 5 ]; then
    echo "Usage: $0 WIDTH HEIGHT XLABEL YLABEL OUTPUTPATH input1.dat [input2.dat ...]"
    exit 1
fi

WIDTH=$1
HEIGHT=$2
XLABEL=$3
YLABEL=$4
OUTPUT=$5
shift 5
INPUT_FILES=("$@")
NFILES=${#INPUT_FILES[@]}

BASENAME=$(basename "${INPUT_FILES[0]}" .dat)
SVG_OUT="${OUTPUT}/${BASENAME}.svg"
PNG_OUT="${OUTPUT}/${BASENAME}.png"

# Edinburgh colour palette (converted to hex)
ED_COLORS=(
    "#00325F"  # saphire
    "#C10043"  # crimson
    "#00C4DF"  # capri
    "#F4AA00"  # amber
    "#810262"  # plum
    "#0091B5"  # cerulean
    "#D40072"  # ruby
    "#AC0040"  # cardinal
    "#CD5A13"  # cinnamon
    "#29BC29"  # limegreen
    "#8D744A"  # gold
    "#6E5048"  # taupe
    "#457E81"  # teal
    "#004631"  # forestgreen
    "#6A3328"  # mahogany
    "#C2D3DF"  # silver
    "#B8858D"  # oldrose
    "#9C9A00"  # curry
    "#005072"  # cobalt
)

TMP_SCRIPT=$(mktemp)

cat > "$TMP_SCRIPT" <<EOF
set encoding utf8
set terminal svg enhanced size ${WIDTH},${HEIGHT} \
    fname "FiraCode Nerd Font,10" background rgb 'white'
set output "${SVG_OUT}"

unset key
# set key top right
set xlabel "${XLABEL}" tc 'black'
set ylabel "${YLABEL}" tc 'black'
set style fill transparent solid 0.35 noborder
set border lc rgb 'black'

# Reference lines at x=0 and y=0
set arrow from 0, graph 0 to 0, graph 1 nohead lc rgb "black" dt 2
set arrow from graph 0, first 0 to graph 1, first 0 nohead lc rgb "black" dt 2

# Light grey grid
set grid xtics ytics lc rgb "#cccccc" lw 1

plot \\
EOF

# Assign colours cycling through Edinburgh palette
for i in "${!INPUT_FILES[@]}"; do
    FILE="${INPUT_FILES[$i]}"
    COLOR=${ED_COLORS[$(( i % ${#ED_COLORS[@]} ))]}
    label=$(echo $FILE | sed -E 's/.*-([0-9.]+)\.dat/\1/')
    echo $FILE
    SEP=", \\"
    if [ "$i" -eq $((NFILES - 1)) ]; then SEP=""; fi

    echo "    \"${FILE}\" using 1:2 with lines lc rgb '${COLOR}' title '$label' ${SEP}" >> "$TMP_SCRIPT"
done

# Run gnuplot
gnuplot "$TMP_SCRIPT"

# Convert to PNG at 4× resolution
rsvg-convert -w $((WIDTH*4)) -h $((HEIGHT*4)) "$SVG_OUT" -o "$PNG_OUT"

rm "$TMP_SCRIPT"
echo "Created: $SVG_OUT and $PNG_OUT"
