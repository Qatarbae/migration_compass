#!/bin/bash

set -e

BROKER="kafka:9092"
TOPIC_FILE="/scripts/topics.txt"

echo "Waiting for Kafka..."
sleep 5

# Wait until Kafka is ready
until kafka-topics --bootstrap-server $BROKER --list >/dev/null 2>&1; do
  echo "Kafka not ready yet..."
  sleep 2
done

echo "Kafka is ready. Creating topics..."

while IFS= read -r line; do
  [[ -z "$line" ]] && continue

  TOPIC=$(echo "$line" | cut -d':' -f1)
  PARTS=$(echo "$line" | cut -d':' -f2)
  REPL=$(echo "$line" | cut -d':' -f3)

  echo "Ensuring topic: $TOPIC"

  kafka-topics \
    --bootstrap-server $BROKER \
    --create \
    --if-not-exists \
    --topic "$TOPIC" \
    --partitions "$PARTS" \
    --replication-factor "$REPL" || true

done < "$TOPIC_FILE"

echo "Topic initialization complete."