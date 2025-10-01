
resource "aws_ecr_repository" "backend" { name = "${var.project}-backend" }
resource "aws_ecr_repository" "frontend" { name = "${var.project}-frontend" }

resource "aws_iam_role" "eks" {
  name = "${var.project}-eks-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{ Effect = "Allow", Principal = { Service = "eks.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}
resource "aws_eks_cluster" "this" {
  name     = "${var.project}-eks"
  role_arn = aws_iam_role.eks.arn
  vpc_config { subnet_ids = concat([for s in aws_subnet.public: s.id], [for s in aws_subnet.private: s.id]) }
  depends_on = [aws_iam_role.eks]
}

output "ecr_backend" { value = aws_ecr_repository.backend.repository_url }
output "ecr_frontend" { value = aws_ecr_repository.frontend.repository_url }
output "eks_cluster_name" { value = aws_eks_cluster.this.name }
