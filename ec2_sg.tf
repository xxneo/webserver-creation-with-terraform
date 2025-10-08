#PROVISIONERS

resource "aws_security_group" "sg" {
  name        = "Provisioner_SG"
  description = "For learning about Terraform Provisioners"
}

resource "aws_vpc_security_group_ingress_rule" "SG_Ingress" {
  security_group_id = aws_security_group.sg.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4        = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "sg_egress" {
  security_group_id = aws_security_group.sg.id
  ip_protocol       = "-1"
 #from_port         = 0
 #to_port           = 0
  cidr_ipv4        = "0.0.0.0/0"
}


resource "tls_private_key" "my_key" { #Public Key
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "my_key_pair" { #Creating Key-Pair
  key_name   = "Key_Provisioner"
  public_key = tls_private_key.my_key.public_key_openssh
}

resource "local_file" "private_key_pem" {   #Save key on local
  content  = tls_private_key.my_key.private_key_pem
  filename = "${path.module}/key.pem"
  file_permission = "0600"  # Restrict permissions with octal (numeric) permission code
}

resource "aws_instance" "yo" {
  ami           = "ami-08982f1c5bf93d976" #LINUX AMI
  instance_type = "t3.micro"
 #depends_on    = [aws_key_pair.my_key_pair]
  key_name      = aws_key_pair.my_key_pair.key_name

  vpc_security_group_ids = [aws_security_group.sg.id]


  provisioner "local-exec" { #Using Local Provisioner to fetch Public IP

    command = "echo ${self.public_ip} >> public_ip.txt"

  }

  connection { #Connection for SSH
    type        = "ssh"
    user        = "ec2-user"
    private_key = tls_private_key.my_key.private_key_pem
    host        = self.public_ip
  }

  provisioner "remote-exec"{
    inline = [
      "sudo yum -y install nginx",
      "sudo systemctl start nginx"
    ]

  }
}