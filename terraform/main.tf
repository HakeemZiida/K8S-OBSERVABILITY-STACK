module "monitoring" {
  source = "../modules/monitoring"
}

module "nginx" {
  source = "../modules/nginx"
}

module "elasticsearch" {
  source = "../modules/elasticsearch"
}

module "logging" {
  source     = "../modules/logging"
  depends_on = [module.elasticsearch]
}
