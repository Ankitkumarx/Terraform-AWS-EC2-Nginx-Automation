#key pair for aws ec2 instance
resource "aws_key_pair" "my_key" {
  key_name   = "terra-key-ec2"
  public_key = file("terra-key-ec2.pub")  
}
#vpc & security group for aws ec2 instance
resource "aws_default_vpc" "default" {
  
}

resource "aws_security_group" "my_security_group" {
  name = "automate-sg"
  description ="Security group for automated EC2 instance"
  vpc_id = aws_default_vpc.default.id   #linking security group to default vpc
  
   #allow inbound traffic
    ingress {
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
        description = "Allow SSH access from anywhere"
    }

    ingress {
        from_port   = 80
        to_port     = 80
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
        description = "Allow HTTP access from anywhere"
    }
   #allow outbound traffic

    egress {
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
        description = "Allow all outbound traffic"
} 
    tags = {
        Name = "automate-sg" 
    }
}
#aws ec2 instance
resource "aws_instance" "my_instance" {
         for_each = tomap({
           twst-1 =  "t3.micro",
           twst-2 =  "t3.micro"
           #meta argument to create multiple instances      
         })
        
        depends_on = [ aws_security_group.my_security_group , aws_key_pair.my_key]

         key_name      = aws_key_pair.my_key.key_name
         vpc_security_group_ids = [aws_security_group.my_security_group.id] 
         instance_type = each.value
         ami           = var.ec2_ami_id
         user_data = file("install_nginx.sh")
        
        root_block_device {
            volume_size = var.ec2_root_storage_size
            volume_type = "gp3"
         }    
        tags = {
                Name = each.key            }
         
  
}