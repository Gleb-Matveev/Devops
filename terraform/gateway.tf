locals {
  gateway_integration = {
    type    = "http"
    headers = { "*" = "*" }
    query   = { "*" = "*" }
    timeouts = {
      connect = 5
      read    = 15
    }
  }
}

resource "yandex_api_gateway" "notes" {
  name        = "notes-gateway"
  description = "Public address of the Notes app"

  spec = yamlencode({
    openapi = "3.0.0"
    info    = { title = "Notes", version = "1.0.0" }
    paths = {
      "/" = {
        "x-yc-apigateway-any-method" = {
          "x-yc-apigateway-integration" = merge(local.gateway_integration, {
            url = "http://${local.control_public_ip}/"
          })
        }
      }
      "/{path+}" = {
        "x-yc-apigateway-any-method" = {
          parameters = [{
            name     = "path"
            in       = "path"
            required = false
            schema   = { type = "string" }
          }]
          "x-yc-apigateway-integration" = merge(local.gateway_integration, {
            url = "http://${local.control_public_ip}/{path}"
          })
        }
      }
    }
  })
}

output "app_url" {
  description = "Адрес приложения"
  value       = "https://${yandex_api_gateway.notes.domain}"
}
