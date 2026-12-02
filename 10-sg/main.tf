module "ingress_alb" {
    source = "git::https://github.com/Siva-0910/Terraform_SG_Mod.git?ref=main"
    project = var.project
    environment = var.environment
    vpc_id = data.aws_ssm_parameter.vpc_id
    sg_description = var.sg_description
}
resource "aws_security_group_rule" "ingress-alb_https" {
  type = "ingress"
  from_port = 443
  to_port = 443
  protocol = "tcp"
  cidr_blocks = ["0.0.0.0/0"]
  security_group_id = module.ingress.sg_id
}  

module "bastion" {
    source = "git::https://github.com/Siva-0910/Terraform_SG_Mod.git?ref=main"
    project = var.project
    environment = var.environment
    vpc_id = data.aws_ssm_parameter.vpc_id
    sg_description = var.sg_description
}    

resource "aws_security_group_rule" "bastion_ssh" {
  type = "ingress"
  from_port = 22
  to_port = 22
  protocol = "tcp"
  cidr_blocks = ["0.0.0.0/0"]
  security_group_id = module.bastion.sg_id
}

module "eks_control_plane" {
    source = "git::https://github.com/Siva-0910/Terraform_SG_Mod.git?ref=main"
    project = var.project
    environment = var.environment
    vpc_id = data.aws_ssm_parameter.vpc_id
    sg_description = var.sg_description
}
resource "aws_security_group_rule" "eks_control_plane_bastion" {
  from_port = 443
  to_port = 443
  type = "ingress"
  source_security_group_id = module.bastion.sg_id
  security_group_id = module.eks_control_plane.sg_id
  protocol = "tcp"
}
resource "aws_security_group_rule" "eks_control_plane_eks_node" {
  from_port = 0
  to_port = 0
  type = "ingress"
  source_security_group_id = module.eks_node.sg_id
  security_group_id = module.eks_control_plane.sg_id
  protocol = "-1"
}


module "eks_node" {
    source = "git::https://github.com/Siva-0910/Terraform_SG_Mod.git?ref=main"
    project = var.project
    environment = var.environment
    vpc_id = data.aws_ssm_parameter.vpc_id
    sg_description = var.sg_description
}
resource "aws_security_group_rule" "eks_node_eks_control_plane" {
  from_port = 0
  to_port = 0
  type = "ingress"
  source_security_group_id = module.eks_control_plane.sg_id
  security_group_id = module.eks_node.sg_id
  protocol = "-1"
}
resource "aws_security_group_rule" "eks_node_bastion" {
  from_port = 22
  to_port = 22
  type = "ingress"
  source_security_group_id = module.bastion.sg_id
  security_group_id = module.eks_node.sg_id
  protocol = "-1"
}
resource "aws_security_group_rule" "eks_node_vpc" {
  from_port = 0
  to_port = 0
  type = "ingress"
  cidr_blocks = ["10.0.0.0/16"]
  security_group_id = module.eks_node.sg_id
  protocol = "-1"
}