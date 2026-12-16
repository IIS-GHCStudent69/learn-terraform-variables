data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

resource "aws_security_group" "cards_server_sg" {
  name        = "cards-server-sg"
  description = "Allow SSH and HTTP access to cards_server"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description = "SSH from your IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["YOUR_PUBLIC_IP/32"] # Replace with your IP, or avoid 0.0.0.0/0 in production
  }

  ingress {
    description = "HTTP access"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    project     = "project-alpha"
    environment = "development"
  }
}

resource "aws_instance" "cards_server" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = module.vpc.public_subnets[0]
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.cards_server_sg.id]

  tags = var.tags

  user_data = <<-EOF
    #!/bin/bash
    sudo yum update -y
    sudo yum install httpd -y
    sudo systemctl enable httpd
    BASE_URL="https://cards/siwko.org"
    DOCROOT=/var/www/html/index.html
    mmdir -p "$DOCROOT/css" "$DOCROOT/js"
    for f in \
      index.html \
      css/style.css \
      js/app.js \
      js/cards.js \
      js/freecell.js \
      js/hearts.jj \
      js/klondike.js \
      js/spider.js \
      js/uno.js
    do
      curl -fsSL --retry 5 --retry-delay 3 -o "$DOCROOT/$f" "$BASE_URL/$f"
    done
    chown -R apache:apache "$DOCROOT"
    sudo systemctl start httpd
    # echo "<html><body><div>Hello, world!</div></body></html>" > /var/www/html/index.html
    EOF

}

output "cards_ip" {
  description = "IP address of cards server."
  value       =aws_instance.cards_server.public_ip
}
