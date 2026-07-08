# Создание vhost
resource "rabbitmq_vhost" "broker" {
  name = local.vhost
}

# DLX exchange
resource "rabbitmq_exchange" "dlx" {
  name  = local.dlx_exchange
  vhost = rabbitmq_vhost.broker.name

  settings {
    type        = "fanout"
    durable     = true
    auto_delete = false
  }
}

# Основной topic exchange для транзакций
resource "rabbitmq_exchange" "transactions" {
  name  = "${local.prefix}.transactions.topic"
  vhost = rabbitmq_vhost.broker.name

  settings {
    type        = "topic"
    durable     = true
    auto_delete = false
  }
}

# Основные очереди
resource "rabbitmq_queue" "service_queues" {
  for_each = local.queues

  name  = each.value.name
  vhost = rabbitmq_vhost.broker.name

  settings {
    durable     = true
    auto_delete = false

    arguments_json = jsonencode(
      merge(
        {
          "x-queue-type"           = "quorum"
          "x-dead-letter-exchange" = rabbitmq_exchange.dlx.name
        },
          each.key == "input" ? {
          "x-dead-letter-routing-key" = local.queues.input.retry_queue
        } : {}
      )
    )
  }
}

# Retry очередь для input
resource "rabbitmq_queue" "input_retry" {
  name  = local.queues.input.retry_queue
  vhost = rabbitmq_vhost.broker.name

  settings {
    durable     = true
    auto_delete = false

    arguments_json = jsonencode({
      "x-dead-letter-exchange" = rabbitmq_exchange.transactions.name
      "x-message-ttl"          = tonumber(local.retry_ttl_ms)
    })
  }
}

# Bindings основных очередей к transactions exchange
resource "rabbitmq_binding" "bindings" {
  for_each = local.queues

  source           = rabbitmq_exchange.transactions.name
  vhost            = rabbitmq_vhost.broker.name
  destination      = rabbitmq_queue.service_queues[each.key].name
  destination_type = "queue"
  routing_key      = each.value.routing_keys[0]
}

resource "rabbitmq_binding" "input" {
  source           = rabbitmq_exchange.transactions.name
  vhost            = rabbitmq_vhost.broker.name

  destination      = rabbitmq_queue.service_queues["input"].name
  destination_type = "queue"

  routing_key      = "transaction.input.report"
}