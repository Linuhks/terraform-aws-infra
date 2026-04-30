output "secret_value" {
  value       = data.aws_secretsmanager_secret_version.app.secret_string
  sensitive   = true
  description = "Valor do secret (sensivel)"
}
