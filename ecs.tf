resource "aws_ecs_cluster" "main" {
  name = "${var.project_name}-cluster"
}

resource "aws_cloudwatch_log_group" "dolibarr" {
  name              = "/ecs/${var.project_name}"
  retention_in_days = 7
}

resource "aws_iam_role" "ecs_task_execution" {
  name = "${var.project_name}-ecs-exec-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution" {
  role       = aws_iam_role.ecs_task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_ecs_task_definition" "dolibarr" {
  family                   = var.project_name
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "512"
  memory                   = "1024"
  execution_role_arn       = aws_iam_role.ecs_task_execution.arn

  container_definitions = jsonencode([
    {
      name      = "dolibarr"
      image     = "dolibarr/dolibarr:19.0.3"
      essential = true
      portMappings = [
        {
          containerPort = 80
          hostPort      = 80
          protocol      = "tcp"
        }
      ]
      environment = [
        { name = "DOLI_DB_TYPE", value = "mysqli" },
        { name = "DOLI_DB_HOST", value = aws_db_instance.mariadb.address },
        { name = "DOLI_DB_HOST_PORT", value = "3306" },
        { name = "DOLI_DB_PORT", value = "3306" },
        { name = "DOLI_DB_NAME", value = var.db_name },
        { name = "DOLI_DB_USER", value = var.db_username },
        { name = "DOLI_DB_PASSWORD", value = var.db_password },
        { name = "DOLI_ADMIN_LOGIN", value = "admin" },
        { name = "DOLI_ADMIN_PASSWORD", value = var.db_password },
        { name = "DOLI_INSTALL_AUTO", value = "0" },
        { name = "DOLI_PROD", value = "0" }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.dolibarr.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])
}

resource "aws_ecs_service" "dolibarr" {
  name            = "${var.project_name}-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.dolibarr.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = data.aws_subnets.default.ids
    security_groups  = [aws_security_group.ecs_dolibarr.id]
    assign_public_ip = true
  }

  depends_on = [aws_db_instance.mariadb]
}
