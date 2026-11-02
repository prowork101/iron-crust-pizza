variable "name" {
  type = string
}

variable "web_bucket_id" {
  type = string
}

variable "web_bucket_arn" {
  type = string
}

variable "web_regional_domain_name" {
  type = string
}

variable "alb_dns_name" {
  type = string, default = ""
}

variable "aliases" {
  type = list(string), default = []
}

variable "certificate_arn_us_east_1" {
  type = string, default = ""
}
