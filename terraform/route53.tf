data "aws_route53_zone" "selected" {
  name         = var.domain_name
  private_zone = false
}

resource "aws_route53_record" "www" {
  zone_id = data.aws_route53_zone.selected.zone_id
  name    = var.full_domain
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.main.domain_name
    zone_id                = aws_cloudfront_distribution.main.hosted_zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_health_check" "app" {
  fqdn              = var.full_domain
  port              = 443
  type              = "HTTPS"
  resource_path     = "/health" # We'll need to make sure both Lambda and ECS handle this
  failure_threshold = "3"
  request_interval  = "30"

  tags = {
    Name = "${var.your_name}-health-check"
  }
}
