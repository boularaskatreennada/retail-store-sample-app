output "vpc_id" {
  value = aws_vpc.shopops.id
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "eks_cluster_name" {
  value = aws_eks_cluster.shopops.name
}

output "ecr_repository_urls" {
  value = {
    for name, repo in aws_ecr_repository.retail :
    name => repo.repository_url
  }
}

output "carts_table_name" {
  value = aws_dynamodb_table.carts.name
}

output "incidents_table_name" {
  value = aws_dynamodb_table.incidents.name
}
