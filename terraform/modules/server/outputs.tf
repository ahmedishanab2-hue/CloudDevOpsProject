output "instance_id" {
  description = "ID of the Jenkins EC2 instance."
  value       = aws_instance.jenkins.id
}

output "public_ip" {
  description = "Public IP address of the Jenkins EC2 instance."
  value       = aws_instance.jenkins.public_ip
}

output "private_ip" {
  description = "Private IP address of the Jenkins EC2 instance."
  value       = aws_instance.jenkins.private_ip
}

output "public_dns" {
  description = "Public DNS name of the Jenkins EC2 instance."
  value       = aws_instance.jenkins.public_dns
}

output "security_group_id" {
  description = "ID of the Jenkins security group."
  value       = aws_security_group.jenkins.id
}

output "ami_id" {
  description = "ID of the AMI used by the Jenkins instance."
  value       = data.aws_ami.ubuntu.id
}
