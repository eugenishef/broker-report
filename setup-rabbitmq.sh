#!/bin/bash

set -e

RABBIT_HOST=${RABBIT_HOST:-localhost}
RABBIT_PORT=${RABBIT_PORT:-15672}
USER=${RABBIT_USER:-admin}
PASS=${RABBIT_PASS:-adminpass}
VHOST=${RABBIT_VHOST:-broker-vhost}

EXCHANGE="broker-report.transactions.topic"
DLX="broker-report.dlx.exchange"

INPUT_QUEUE="broker-report-input.queue"
VALIDATED_QUEUE="broker-report-validated.queue"
RETRY_QUEUE="broker-report-input.retry.queue"
CLICKHOUSE_QUEUE="broker-report-clickhouse.queue"
MONGO_QUEUE="broker-report-mongo.queue"

ROUTING_KEY_INPUT="transaction.input.report"
ROUTING_KEY_VALIDATED="transaction.validated.report"
ROUTING_KEY_RETRY="$RETRY_QUEUE"
ROUTING_KEY_CLICKHOUSE="transaction.validated.clickhouse"
ROUTING_KEY_MONGO="transaction.validated.mongo"

BASE_URL="http://$RABBIT_HOST:$RABBIT_PORT/api"

echo "🚀 Creating vhost..."
curl -s -u $USER:$PASS -X PUT "$BASE_URL/vhosts/$VHOST"

echo "🔐 Setting permissions..."
curl -s -u $USER:$PASS -X PUT "$BASE_URL/permissions/$VHOST/$USER" \
  -H "content-type: application/json" \
  -d '{"configure":".*","write":".*","read":".*"}'

echo "📦 Creating exchanges..."

# main exchange
curl -s -u $USER:$PASS -X PUT "$BASE_URL/exchanges/$VHOST/$EXCHANGE" \
  -H "content-type: application/json" \
  -d '{"type":"topic","durable":true}'

# DLX
curl -s -u $USER:$PASS -X PUT "$BASE_URL/exchanges/$VHOST/$DLX" \
  -H "content-type: application/json" \
  -d '{"type":"fanout","durable":true}'

echo "📥 Creating queues..."

# input queue
curl -s -u $USER:$PASS -X PUT "$BASE_URL/queues/$VHOST/$INPUT_QUEUE" \
  -H "content-type: application/json" \
  -d "{
    \"durable\": true,
    \"arguments\": {
      \"x-queue-type\": \"quorum\",
      \"x-dead-letter-exchange\": \"$DLX\"
    }
  }"

# validated queue
curl -s -u $USER:$PASS -X PUT "$BASE_URL/queues/$VHOST/$VALIDATED_QUEUE" \
  -H "content-type: application/json" \
  -d "{
    \"durable\": true,
    \"arguments\": {
      \"x-queue-type\": \"quorum\"
    }
  }"

# retry queue
curl -s -u $USER:$PASS -X PUT "$BASE_URL/queues/$VHOST/$RETRY_QUEUE" \
  -H "content-type: application/json" \
  -d "{
    \"durable\": true,
    \"arguments\": {
      \"x-message-ttl\": 60000,
      \"x-dead-letter-exchange\": \"$EXCHANGE\"
    }
  }"

# clickhouse queue
curl -s -u $USER:$PASS -X PUT "$BASE_URL/queues/$VHOST/$CLICKHOUSE_QUEUE" \
  -H "content-type: application/json" \
  -d '{
    "durable": true,
    "arguments": {
      "x-queue-type": "quorum"
    }
  }'

# mongo queue
curl -s -u $USER:$PASS -X PUT "$BASE_URL/queues/$VHOST/$MONGO_QUEUE" \
  -H "content-type: application/json" \
  -d '{
    "durable": true,
    "arguments": {
      "x-queue-type": "quorum"
    }
  }'

echo "🔗 Creating bindings..."

# input binding
curl -s -u $USER:$PASS -X POST "$BASE_URL/bindings/$VHOST/e/$EXCHANGE/q/$INPUT_QUEUE" \
  -H "content-type: application/json" \
  -d "{\"routing_key\": \"$ROUTING_KEY_INPUT\"}"

# validated binding
curl -s -u $USER:$PASS -X POST "$BASE_URL/bindings/$VHOST/e/$EXCHANGE/q/$VALIDATED_QUEUE" \
  -H "content-type: application/json" \
  -d "{\"routing_key\": \"$ROUTING_KEY_VALIDATED\"}"

# retry binding
curl -s -u $USER:$PASS -X POST "$BASE_URL/bindings/$VHOST/e/$EXCHANGE/q/$RETRY_QUEUE" \
  -H "content-type: application/json" \
  -d "{\"routing_key\": \"$ROUTING_KEY_RETRY\"}"

# clickhouse binding
curl -s -u $USER:$PASS -X POST "$BASE_URL/bindings/$VHOST/e/$EXCHANGE/q/$CLICKHOUSE_QUEUE" \
  -H "content-type: application/json" \
  -d "{\"routing_key\": \"$ROUTING_KEY_CLICKHOUSE\"}"

# mongo binding
curl -s -u $USER:$PASS -X POST "$BASE_URL/bindings/$VHOST/e/$EXCHANGE/q/$MONGO_QUEUE" \
  -H "content-type: application/json" \
  -d "{\"routing_key\": \"$ROUTING_KEY_MONGO\"}"

echo "✅ RabbitMQ setup completed!"