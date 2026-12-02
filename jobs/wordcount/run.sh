#!/bin/bash

set -e

cd /jobs/wordcount

STREAMING_JAR=$(find /opt/hadoop/share/hadoop/tools/lib \
    -name "hadoop-streaming-*.jar" -print -quit)

if [ -z "$STREAMING_JAR" ]; then
    echo "No se encuentra Hadoop Streaming"
    exit 1
fi

hadoop jar "$STREAMING_JAR" \
    -D mapreduce.job.name=WordCount \
    -D mapreduce.job.reduces=1 \
    -files mapper.py,reducer.py \
    -input /input/opiniones.txt \
    -output /output/wordcount \
    -mapper "python3 mapper.py" \
    -reducer "python3 reducer.py"