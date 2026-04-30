data "aws_secretsmanager_secret" "app" {
  name = var.secret_name
}

data "aws_secretsmanager_secret_version" "app" {
  secret_id = data.aws_secretsmanager_secret.app.id
}
