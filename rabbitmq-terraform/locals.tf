locals {
  prefix       = "broker-report"
  vhost        = var.vhost
  queue_suffix = ".queue"
  dlx_exchange = "${local.prefix}.dlx.exchange"
  retry_ttl_ms = 5000

  queues = {
    input = {
      name         = "${local.prefix}-input${local.queue_suffix}"
      routing_keys = ["transaction.input.#"]
      retry_queue  = "${local.prefix}-input.retry${local.queue_suffix}"
    }
    validated = {
      name         = "${local.prefix}-validated${local.queue_suffix}"
      routing_keys = ["transaction.validated.#"]
    }
    calculated = {
      name         = "${local.prefix}-calculated${local.queue_suffix}"
      routing_keys = ["transaction.calculated.#"]
    }
  }
}