output "rds_endpoint" {
  description = "Endpoint de la base de datos MariaDB en RDS"
  value       = aws_db_instance.mariadb.endpoint
}

output "ecs_cluster_name" {
  description = "Nombre del clúster ECS"
  value       = aws_ecs_cluster.main.name
}

output "ecs_service_name" {
  description = "Nombre del servicio ECS"
  value       = aws_ecs_service.dolibarr.name
}

output "cloudwatch_dashboard" {
  description = "Nombre del tablero de CloudWatch"
  value       = aws_cloudwatch_dashboard.main.dashboard_name
}
