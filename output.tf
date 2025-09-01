output "instance_public_ip" {
  value = aws_instance.instance.public_ip
}

# output "access_key_id" {
#   value = aws_iam_access_key.example_key.id
# }

# output "secret_access_key" {
#   value     = aws_iam_access_key.example_key.secret
#   sensitive = true
# }