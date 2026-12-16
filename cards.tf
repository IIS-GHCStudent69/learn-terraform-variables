# data "aws_ami" "amazon_linux" {
#   most_recent = true
#   owners      = ["amazon"]

#   filter {
#     name   = "name"
#     values = ["amzn2-ami-hvm-*-x86_64-gp2"]
#   }
# }

# resource "aws_instance" "cards_server" {
#   ami           = data.aws_ami.amazon_linux.id
#   instance_type = var.instance_type

#   user_data = <<-EOF
#     #!/bin/bash
#     sudo yum update -y
#     sudo yum install httpd -y
#     sudo systemctl enable httpd
#     BASE_URL="https://cards/siwko.org"
#     DOCROOT=/var/www/html/index.html
#     mmdir -p "$DOCROOT/css" "$DOCROOT/js"
#     for f in \
#       index.html \
#       css/style.css \
#       js/app.js \
#       js/cards.js \
#       js/freecell.js \
#       js/hearts.jj \
#       js/klondike.js \
#       js/spider.js \
#       js/uno.js
#     do
#       curl -fsSL --retry 5 --retry-delay 3 -o "$DOCROOT/$f" "$BASE_URL/$f"
#     done
#     chown -R apache:apache "$DOCROOT"
#     sudo systemctl start httpd
#     # echo "<html><body><div>Hello, world!</div></body></html>" > /var/www/html/index.html
#     EOF

#   tags = var.tags
# }

# output "cards_ip" {
#   description = "IP address of cards server."
#   value       =aws_instance.cards_server.public_ip
# }
