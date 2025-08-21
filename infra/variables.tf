
variable "region_east" { type = string, default = "us-east-1" }
variable "region_west" { type = string, default = "us-west-1" }
variable "env"         { type = string, description = "Environment (dev|stage|prod)" }
variable "release_sha" { type = string, description = "Release identifier (e.g., git SHA)" }
variable "site_domain" { type = string, default = null }
