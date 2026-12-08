output "vpc_id" {
  value = module.network.vpc_id
}

output "private_subnet_id" {
  value = module.network.private_subnet_id
}

output "webserver_sg_id" {
  value = module.network.webserver_sg_id
}
