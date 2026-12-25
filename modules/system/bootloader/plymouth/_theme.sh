# Draws the splash artwork and assembles the theme. Run by plymouth.nix, which sets
# the colours, the font files, $script and $out.
dir=$out/share/plymouth/themes/neticus
mkdir -p "$dir"

# text NAME FONT SIZE COLOUR SPACING STRING
text() {
  magick -background none -fill "#$4" -font "$2" -pointsize "$3" -kerning "$5" \
    label:"$6" -trim +repage "PNG32:$dir/$1.png"
}
# shape NAME WIDTHxHEIGHT draw-arguments...
shape() {
  local name=$1 size=$2
  shift 2
  magick -size "$size" xc:none "$@" "PNG32:$dir/$name.png"
}

text title      "$dotFont"  190 "$ink"       24 "NETICUS"
text boot       "$sansFont"  40 "$muted"     14 "INITIALISING"
text shutdown   "$sansFont"  40 "$muted"     14 "SHUTTING DOWN"
text passphrase "$sansFont"  40 "$signal"    14 "// PASSPHRASE"
text denied     "$sansFont"  40 "$signalHot" 14 "ACCESS DENIED"

# As wide as the title, with a brighter stub at its left end.
width=$(magick "$dir/title.png" -format %w info:)
shape rule "${width}x6" -fill "#$signalDeep" -draw "rectangle 0,2 $((width - 1)),3" \
  -fill "#$signal" -draw "rectangle 0,0 $((width / 6)),5"
shape segment-off 44x20 -fill "#$off" -draw "polygon 8,0 43,0 35,19 0,19"
shape segment-on  44x20 -fill "#$signal" -draw "polygon 8,0 43,0 35,19 0,19"
# Cut corners, top left and bottom right.
shape box 840x130 -fill "#$surface" -stroke "#$signalDim" -strokewidth 3 \
  -draw "polygon 28,2 837,2 837,101 811,127 2,127 2,28"
shape dot 18x18 -fill "#$ink" -draw "rectangle 0,0 17,17"

cp "$script" "$dir/neticus.script"
cat > "$dir/neticus.plymouth" <<END
[Plymouth Theme]
Name=Neticus
Description=Neticus boot splash
ModuleName=script

[script]
ImageDir=$dir
ScriptFile=$dir/neticus.script
END
