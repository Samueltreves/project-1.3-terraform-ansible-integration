output "vpc_id" {
  value = module.network.vpc_id
}

output "private_subnet_id" {
  value = module.network.private_subnet_id
}

output "webserver_sg_id" {
  value = module.network.webserver_sg_id
}

output "webserver_instance_id" {
  value = module.compute.instance_id
}

output "webserver_private_ip" {
  value = module.compute.private_ip
}

output "ssm_bucket_name" {
 value = module.compute.ssm_bucket_name
}
