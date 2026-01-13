#!/usr/bin/env bash
set -euo pipefail

CONNECT_URL="${CONNECT_URL:-http://localhost:8083}"

echo "Waiting for Kafka Connect at ${CONNECT_URL}..."
until curl -s "${CONNECT_URL}/connectors" >/dev/null; do
  sleep 2
done

echo "Registering Debezium Postgres SOURCE (db1-ventas)..."
curl -s -X PUT "${CONNECT_URL}/connectors/ventas-boletos-source/config" \
  -H "Content-Type: application/json" \
  -d '{
    "connector.class": "io.debezium.connector.postgresql.PostgresConnector",
    "tasks.max": "1",

    "database.hostname": "db1-ventas",
    "database.port": "5432",
    "database.user": "postgres",
    "database.password": "postgres",
    "database.dbname": "ventas",

    "topic.prefix": "ventas",
    "schema.include.list": "public",
    "table.include.list": "public.boletos",

    "plugin.name": "pgoutput",
    "slot.name": "debezium_ventas_slot",
    "publication.name": "debezium_ventas_pub",

    "snapshot.mode": "initial",
    "tombstones.on.delete": "false"
  }' | jq .

echo "Registering Debezium JDBC SINK -> db2-ventas-replica..."
curl -s -X PUT "${CONNECT_URL}/connectors/ventas-boletos-sink/config" \
  -H "Content-Type: application/json" \
  -d '{
    "connector.class": "io.debezium.connector.jdbc.JdbcSinkConnector",
    "tasks.max": "1",

    "topics": "ventas.public.boletos",

    "connection.url": "jdbc:postgresql://db2-ventas-replica:5432/ventas_replica",
    "connection.username": "postgres",
    "connection.password": "postgres",

    "insert.mode": "upsert",
    "primary.key.mode": "record_value",
    "primary.key.fields": "id",

    "table.name.format": "public.boletos",
    "schema.evolution": "none",

    "transforms": "unwrap",
    "transforms.unwrap.type": "io.debezium.transforms.ExtractNewRecordState",
    "transforms.unwrap.drop.tombstones": "true",
    "transforms.unwrap.delete.handling.mode": "drop",

    "key.converter": "org.apache.kafka.connect.json.JsonConverter",
    "key.converter.schemas.enable": "true",
    "value.converter": "org.apache.kafka.connect.json.JsonConverter",
    "value.converter.schemas.enable": "true"
  }' | jq .

echo "Done."
echo "TIP: check status with:"
echo "  curl -s ${CONNECT_URL}/connectors/ventas-boletos-source/status | jq ."
echo "  curl -s ${CONNECT_URL}/connectors/ventas-boletos-sink/status   | jq ."
