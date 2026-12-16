output "instance_id" {
 value = aws_instance.webserver.id
}

output "private_ip" {
 value = aws_instance.webserver.private_ip
}

output "ssm_bucket_name" {
 value = aws_s3_bucket.ansible_ssm.bucket
}
