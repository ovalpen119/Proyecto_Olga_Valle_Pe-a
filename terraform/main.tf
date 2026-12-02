
# ==========================================
# GRUPO DE SEGURIDAD FRONTEND
# ==========================================

resource "aws_security_group" "frontend_sg" {
  name        = "Frontend1_Olga"
  description = "Grupo de seguridad para los frontend"

  ingress {
    description = "SSH desde administracion"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  ingress {
    description     = "HTTP desde balanceador"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.balanceador_sg.id]
  }

  ingress {
    description     = "HTTPS desde balanceador"
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.balanceador_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Frontend_Olga"
  }
}


# ==========================================
# GRUPO DE SEGURIDAD BACKEND
# ==========================================

resource "aws_security_group" "backend_sg" {
  name        = "Backend_Olga"
  description = "Grupo de seguridad para el backend"

  ingress {
    description = "SSH desde administracion"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  ingress {
    description     = "MySQL desde frontend"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.frontend_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Backend_Olga"
  }
}


# ==========================================
# GRUPO DE SEGURIDAD BALANCEADOR
# ==========================================

resource "aws_security_group" "balanceador_sg" {
  name        = "Balanceador_Olga"
  description = "Grupo de seguridad para Nginx"

  ingress {
    description = "SSH desde administracion"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  ingress {
    description = "HTTP publico"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS publico"
    from_port   = 443
    to_port     = 443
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
    Name = "Balanceador_Olga"
  }
}


# ==========================================
# GRUPO DE SEGURIDAD NFS
# ==========================================

resource "aws_security_group" "nfs_sg" {
  name        = "NFS_Olga"
  description = "Grupo de seguridad para almacenamiento NFS"

  ingress {
    description = "SSH desde administracion"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  ingress {
    description     = "NFS desde frontend"
    from_port       = 2049
    to_port         = 2049
    protocol        = "tcp"
    security_groups = [aws_security_group.frontend_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "NFS_Olga"
  }
}


# ==========================================
# INSTANCIA FRONTEND 1
# ==========================================

resource "aws_instance" "frontend1" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.frontend_sg.id]

  tags = {
    Name = "Frontend_1_Olga"
  }
}


# ==========================================
# INSTANCIA FRONTEND 2
# ==========================================

resource "aws_instance" "frontend2" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.frontend_sg.id]

  tags = {
    Name = "Frontend_2_Olga"
  }
}


# ==========================================
# INSTANCIA BACKEND
# ==========================================

resource "aws_instance" "backend" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.backend_sg.id]

  tags = {
    Name = "Backend_Olga"
  }
}


# ==========================================
# INSTANCIA BALANCEADOR
# ==========================================

resource "aws_instance" "balanceador" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.balanceador_sg.id]

  tags = {
    Name = "Balanceador_Olga"
  }
}


# ==========================================
# INSTANCIA NFS
# ==========================================

resource "aws_instance" "nfs" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.nfs_sg.id]

  tags = {
    Name = "NFS_Olga"
  }
}


# ==========================================
# CINCO IP ELASTICAS
# ==========================================

resource "aws_eip" "frontend1_eip" {
  domain   = "vpc"
  instance = aws_instance.frontend1.id

  tags = {
    Name = "EIP_Frontend_1"
  }
}

resource "aws_eip" "frontend2_eip" {
  domain   = "vpc"
  instance = aws_instance.frontend2.id

  tags = {
    Name = "EIP_Frontend_2"
  }
}

resource "aws_eip" "backend_eip" {
  domain   = "vpc"
  instance = aws_instance.backend.id

  tags = {
    Name = "EIP_Backend"
  }
}

resource "aws_eip" "balanceador_eip" {
  domain   = "vpc"
  instance = aws_instance.balanceador.id

  tags = {
    Name = "EIP_Balanceador"
  }
}

resource "aws_eip" "nfs_eip" {
  domain   = "vpc"
  instance = aws_instance.nfs.id

  tags = {
    Name = "EIP_NFS"
  }
}
