provider "aws" {
  region = "us-west-2"
}

# Security Group
resource "aws_security_group" "web_sg" {
  name = "terraform-web-sg"
   description = "Allow SSH and HTTP traffic"

  # Allow SSH from your laptop
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow HTTP from everyone
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# EC2 Instance
resource "aws_instance" "web" {
  ami           = "ami-0087d113babc82cbe"

  instance_type = "t3.micro"
  key_name      = "pa"

  associate_public_ip_address = true

  # Attach Security Group
  vpc_security_group_ids = [
    aws_security_group.web_sg.id
  ]

  # SSH Connection
  connection {
    type        = "ssh"
    user        = "ubuntu"
    private_key = file("pa.pem")
    host        = self.public_ip
    timeout     = "10m"
  }

  # Install Nginx
  provisioner "remote-exec" {
    inline = [
      "sudo apt-get update -y",
      "sudo apt-get install -y nginx",
      "sudo systemctl start nginx",
      "sudo systemctl enable nginx"
    ]
  }
  disable_api_termination = true   
  lifecycle {
     prevent_destroy = true 
     }

  tags = {
    Name = "Terraform-Remote-Exec"
  }
}
