# build.cmd: put what the draw script needs into $OUT. A real project compiles here; lines with "error" are shown.
cp scene.glsl "$OUT/scene.glsl" || { echo "error: no scene.glsl"; exit 1; }
