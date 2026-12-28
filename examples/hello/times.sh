# time.cmd: "step N ahead right back left" in 1/100 ms, one line a stop along the walk
i=0; while [ $i -lt 3000 ]; do echo "step $i $((700 + i % 900)) $((600 + i % 500)) $((500 + i % 300)) $((800 + i % 700))"; i=$((i + ${EVERY:-500})); done
