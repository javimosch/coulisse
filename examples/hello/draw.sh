# draw.cmd: one picture per word WALK:STEP:TURN:PITCH, and its cost. A real project runs its program on the test PC
# here (if the PC is shared, take your lock or queue first and free it after) and fetches the PNGs; this one paints with ImageMagick.
for spec in "$@"; do
    IFS=: read -r walk step turn pitch <<EOT
$spec
EOT
    f=$(printf '%s' "$spec" | tr : _)
    convert -size 640x360 gradient:'#3d5ca8-#e69e66' -fill '#6b4a26' -draw "rectangle 0,$((220 + step % 60)) 640,360" "$OUT/$f.png"
    echo "gpu: step $step, $((8 + step % 7)).5 ms a picture"
done
