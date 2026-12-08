# Proyecto Olga Valle Peña

# Implantación y automatización de una infraestructura web de alta disponibilidad con WordPress en AWS


# 1. Introducción

El objetivo de este proyecto es implantar una plataforma web basada en WordPress sobre Amazon Web Services (AWS), automatizando la creación y configuración de la infraestructura mediante Terraform y Ansible.

Para ello, se dispone de una instancia de administración desde la que Terraform crea automáticamente los cinco servidores necesarios. Posteriormente, Ansible se encarga de instalar y configurar los servicios de cada uno.

La infraestructura está formada por dos servidores frontend con WordPress, un servidor backend con MySQL, un servidor NFS para el almacenamiento compartido y un balanceador Nginx para distribuir las peticiones web.

Además, se configura el acceso seguro mediante HTTPS utilizando certificados de Let's Encrypt.

# 2. Requisitos previos
## 2.1. Recursos de AWS

- Cuenta de AWS con acceso a EC2.
- Una instancia Ubuntu que actúa como máquina de administración.
- Una clave SSH (.pem) para acceder a las instancias.
- Permisos de AWS para crear instancias EC2, grupos de seguridad y direcciones IP elásticas.
- Un dominio que apunte a la dirección pública del balanceador para configurar HTTPS.


## 2.2. Herramientas en la instancia de administración

- **Terraform:** herramienta de infraestructura como código (IaC) que permite crear automáticamente las cinco instancias EC2 y los recursos necesarios en AWS mediante archivos de configuración.

- **AWS CLI:** herramienta que permite configurar las credenciales de acceso a AWS para que Terraform pueda gestionar los recursos de la infraestructura.

- **Ansible:** herramienta de automatización que permite instalar y configurar los servicios de los servidores mediante playbooks.

- **Git:** herramienta de control de versiones que permite clonar el repositorio de GitHub y obtener los archivos necesarios para el proyecto.


## 2.3. Otros requisitos

- Archivos de configuración de Terraform para definir la infraestructura.
- Playbooks, inventario y archivos de variables de Ansible.
- Conectividad SSH entre la instancia de administración y los cinco servidores.
- Grupos de seguridad configurados para permitir las comunicaciones necesarias entre los distintos servidores.
- Acceso a Internet desde las instancias para descargar e instalar los paquetes y servicios necesarios.



# 3. Estructura del repositorio
```
Proyecto_Olga_Valle/
│
├── README.md
├── main.yml
├── .gitignore
├── exports/
│
├── htaccess/
│   └── .htaccess
│
├── templates/
│   ├── 000-default.conf
│   └── load_balancer.conf
│
├── inventory/
│   └── inventory
│
├── vars/
│   └── variables.yml
│
├── playbooks/
│   ├── install_lamp_frontend.yml
│   ├── install_lamp_backend.yml
│   ├── deploy_wordpress_backend.yml
│   ├── deploy_wordpress_frontend.yml
│   ├── setup_nfs_server.yml
│   ├── setup_nfs_client.yml
│   ├── setup_load_balancer.yml
│   └── setup_letsencrypt_https.yml
│
└── terraform/
    ├── provider.tf
    ├── variables.tf
    ├── main.tf
    ├── outputs.tf
    ├── .terraform.lock.hcl
    └── .gitignore


```

# 4. Proceso de implantación

1. Preparar la máquina Ubuntu de administración.
2. Instalar y configurar Terraform, AWS CLI y Ansible.
3. Configurar las credenciales de AWS para permitir la conexión con la cuenta.
4. Definir los recursos de infraestructura mediante los archivos de Terraform.
5. Validar la configuración y revisar el plan de ejecución de Terraform.
6. Crear las cinco instancias EC2, los grupos de seguridad y las direcciones IP elásticas mediante Terraform.
7. Configurar el inventario de Ansible con las direcciones IP de las instancias creadas.
8. Preparar las claves SSH y las variables necesarias para la conexión.
9. Preparar la base de datos MySQL. 
10. Configurar el balanceador de carga.
11. Configurar el servidor y los clientes NFS.
12. Asociar el dominio a la dirección IP pública del balanceador.
13. Configurar HTTPS mediante Let's Encrypt.
14. Desplegar y configurar WordPress en los dos servidores frontend.
15. Ejecutar los playbooks de Ansible para instalar y configurar los servicios.
16. Ejecutar las pruebas finales de funcionamiento.


# 5. Seguridad

- Restringir el acceso SSH.
- Evitar la exposición innecesaria de puertos mediante los grupos de seguridad.
- Utilizar IP privadas para las comunicaciones internas.
- Proteger las claves SSH y las credenciales de AWS.
- No publicar contraseñas ni claves de acceso de AWS en GitHub.
- Limitar el acceso al servidor NFS.
- Utilizar HTTPS para proteger las comunicaciones.
- Utilizar `.gitignore` para evitar subir archivos sensibles de Terraform, como los archivos `.tfstate`, `.tfvars` y las claves `.pem`.
- Configurar las credenciales de AWS mediante AWS CLI, sin incluirlas directamente en los archivos de Terraform.
- Revisar los cambios con `terraform plan` antes de crear o modificar recursos.


# 6. Creación de la instancia de administración en AWS

Antes de instalar Terraform y Ansible, es necesario crear una instancia Ubuntu que actuará como máquina de administración. Desde ella se gestionará la creación y configuración del resto de servidores.


## 6.1. Creación del grupo de seguridad

Desde la consola de AWS, accedemos a EC2 y seleccionamos Grupos de seguridad.
Creamos un nuevo grupo con el nombre Seguridad_Terraform, destinado a controlar el acceso a la máquina de administración.
Se configura una regla de entrada para permitir conexiones SSH mediante el puerto 22, restringiendo el acceso a nuestra IP pública.

![Grupo de Seguridad](imagenes/grupo_seguridad_terraform.png)

## 6.2. Creación del par de claves

Accedemos al apartado Pares de claves de EC2 y creamos un nuevo par de claves.
Este archivo permite establecer conexiones SSH con la instancia de administración y los servidores del proyecto.
Descargamos la clave privada en formato .pem y la guardamos en un lugar seguro.

![Claves Privadas](imagenes/par_de_claves.png)

## 6.3. Lanzamiento de la instancia Ubuntu

Desde EC2 seleccionamos Lanzar instancia y configuramos los siguientes elementos:

Nombre: Terraform_Olga.
Sistema operativo: Ubuntu Server.
Tipo de instancia: el seleccionado para la máquina de administración.
Par de claves: CLAVE_OLGA.
Grupo de seguridad: Seguridad_Terraform.

- Una vez revisada la configuración, lanzamos la instancia.

![Configuración Instancia](imagenes/claves_tipo_instancia.png)


## 6.4. Comprobación de la instancia

Cuando finaliza el lanzamiento, accedemos al apartado Instancias de EC2 y comprobamos que la máquina se encuentra en estado En ejecución.

También consultamos su dirección IP pública, que utilizaremos para establecer la conexión SSH.

![Instancias Creadas](imagenes/instancia_creada.png)

![IP Terraform](imagenes/ip_terraform.png)

## 6.5. Conexión mediante Visual Studio Code

Para administrar la instancia desde Visual Studio Code, utilizamos la extensión Remote - SSH.
Añadimos una nueva conexión SSH indicando:

Usuario: ubuntu.
Dirección IP pública de la instancia.
Ruta de la clave privada .pem.

- Una vez establecida la conexión, abrimos la carpeta de trabajo de Ubuntu y ya podemos ejecutar los comandos desde el terminal integrado.


![IP SSH](imagenes/ip_ssh_visual.png)



![IP Visual Studio](imagenes/ip_terraform_visual.png)




# 7. Instalación y configuración de Terraform

Terraform se utiliza para crear automáticamente la infraestructura necesaria en AWS. Desde la máquina Ubuntu de administración se ejecutará Terraform para desplegar cinco instancias EC2, sus grupos de seguridad y sus direcciones IP elásticas.

## 7.1. Actualización de los paquetes del sistema

Primero, actualizamos los paquetes del sistema:

```bash
sudo apt update
sudo apt upgrade -y
```

## 7.2. Instalación de las herramientas necesarias

```bash
sudo apt install -y gnupg software-properties-common wget
```

![Herramientas](imagenes/instalacion_herramientas_wget.png)



```bash
wget -O - https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
```




![Descarga Wget](imagenes/descarga_wget_.png)

## 7.3. Añadir el repositorio de HashiCorp

```bash
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=UBUNTU_CODENAME=).*' /etc/os-release || lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
```





![Añadir Repositorio](imagenes/añadir_repositorio.png)





## 7.4. Instalación de Terraform


```bash
sudo apt update
sudo apt install terraform -y
```

![Instalacion Terraform](imagenes/instalacion_terraform.png)


## 7.5. Comprobación de la instalación

```bash
terraform -version
```


![Version](imagenes/version_terraform.png)





# 8. Preparación de Ubuntu e instalación de Git

## 8.1. Actualizar los paquetes:

```bash
sudo apt update
sudo apt upgrade -y
```
Estos comandos actualizan la información de los repositorios e instalan
las actualizaciones disponibles.

## 8.2. Instalar Git

```bash
sudo apt install git -y
```

![git](imagenes/git.png)




## 8.3. Configurar el usuario de Git


```bash
git config --global user.name "TU_NOMBRE"
git config --global user.email "TU_CORREO"
```

![configuracion_git](imagenes/configuracion_git.png)





## 8.4. Clonar el repositorio

```bash
git clone URL_DEL_REPOSITORIO
```


![clonar](imagenes/clonar.png)




# 9. Configuración de credenciales de AWS

Para permitir que Terraform acceda a nuestra cuenta de AWS, es necesario configurar las credenciales proporcionadas por AWS Learner Lab.

1. Acceder a AWS Academy y abrir el entorno Learner Lab.
2. Pulsar en **AWS Details**.
3. En el apartado de credenciales, seleccionar **Show** para visualizar los datos de acceso.
4. Copiar los siguientes valores:
   - AWS Access Key ID.
   - AWS Secret Access Key.
   - AWS Session Token.


![Credenciales de AWS](imagenes/aws_cli.png)

## 9.2. Configuración de AWS CLI

Una vez obtenidas las credenciales, configurarlas en la máquina Ubuntu de administración mediante AWS CLI:


```bash
sudo apt install awscli
```

![clonar](imagenes/cli.png)




```bash
aws configure
```
![Configuración AWS](imagenes/aws_configure.png)




# 10. Preparación y despliegue de la infraestructura con Terraform

Una vez instalado, accedemos al repositorio del proyecto:

```bash
cd ~/Proyecto_Olga_Valle_Pe-a
```

Accedemos al directorio destinado a los archivos de Terraform:

```bash
cd terraform
```


En este directorio se encuentran los archivos que definen la infraestructura que se desplegará en AWS.


## 10.1. Creación y organización de los archivos de Terraform

La configuración de Terraform está organizada en cuatro archivos principales. Cada uno tiene una función dentro del proceso de creación de la infraestructura en AWS.

### 10.1.1. Archivo `provider.tf`

Este archivo define el proveedor que utilizará Terraform para comunicarse con AWS.

En este proyecto se utiliza el proveedor `aws`, que permite gestionar los recursos de Amazon Web Services desde los archivos de configuración.

También se establece la región donde se desplegarán los recursos. En este proyecto se utiliza la región `us-east-1`.

La configuración del proveedor permite que Terraform sepa en qué plataforma y región debe crear las máquinas virtuales y los demás recursos.

### 10.1.2. Archivo `variables.tf`

Este archivo contiene las variables que se utilizan para configurar los recursos de AWS.

Su función es centralizar los valores que pueden cambiar, evitando tener que modificar directamente todos los recursos de `main.tf`.

Entre los valores utilizados en este proyecto se encuentran:

- **Región:** ubicación de AWS donde se desplegarán los recursos.
- **AMI:** identificador de la imagen de Ubuntu utilizada para crear las máquinas virtuales.
- **Tipo de instancia:** capacidad de las máquinas EC2. En este proyecto se utiliza `t2.small`.
- **Clave SSH:** nombre del par de claves creado en AWS, en este caso `CLAVE_OLGA`.
- **IP de administración:** dirección IP autorizada para acceder a las máquinas mediante SSH.

El uso de variables facilita la modificación y reutilización de la configuración.

### 10.1.3. Archivo `main.tf`

Es el archivo principal de Terraform. En él se definen los recursos que se crearán en AWS.

En este proyecto se utiliza para crear:

- Cuatro grupos de seguridad: frontend, backend, balanceador y NFS.
- Cinco instancias EC2: frontend 1, frontend 2, backend, balanceador y NFS.
- Cinco direcciones IP elásticas (Elastic IP), una para cada servidor.

A continuación se explican tres de los recursos más importantes de este archivo.

**A. Creación de un grupo de seguridad**

Los grupos de seguridad funcionan como un cortafuegos virtual que controla las conexiones que pueden entrar y salir de las máquinas EC2.

En este proyecto se crean cuatro grupos de seguridad diferentes para controlar las comunicaciones entre los servidores.

Por ejemplo, el grupo de seguridad del backend permite el acceso SSH desde la máquina de administración y las conexiones MySQL desde los servidores frontend.

Un fragmento representativo de su configuración es:

```hcl
resource "aws_security_group" "backend_sg" {
  name        = "Backend_Olga"
  description = "Grupo de seguridad para el backend"

  ingress {
    description = "SSH desde administracion"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["54.85.180.57/32"]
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
```

Las partes más importantes son:

- `resource "aws_security_group"`: indica que se va a crear un grupo de seguridad en AWS.
- `name`: establece el nombre del grupo.
- `description`: describe su finalidad.
- `ingress`: define las reglas de entrada, es decir, quién puede conectarse a la máquina.
- `from_port` y `to_port`: indican el puerto o rango de puertos permitido.
- `protocol`: establece el protocolo de comunicación, en este caso TCP.
- `cidr_blocks`: especifica las direcciones IP autorizadas.
- `security_groups`: permite autorizar las conexiones procedentes de otro grupo de seguridad.
- `egress`: define las reglas de salida.
- `tags`: permite identificar el recurso mediante un nombre.

En este ejemplo, el puerto 22 permite la administración mediante SSH, mientras que el puerto 3306 permite que los frontend se conecten a MySQL en el backend.


**B. Creación de una instancia EC2**

Las instancias EC2 son las máquinas virtuales que ejecutarán los diferentes servicios de la arquitectura.

En este proyecto se crean cinco instancias Ubuntu, cada una destinada a una función concreta.

Por ejemplo, para crear el servidor backend se utiliza el recurso `aws_instance`.

Un fragmento representativo es:

```hcl
resource "aws_instance" "backend" {
  ami           = "ami-02fffd5f990bcc920"
  instance_type = "t2.small"
  key_name      = "CLAVE_OLGA"

  vpc_security_group_ids = [
    aws_security_group.backend_sg.id
  ]

  tags = {
    Name = "Backend_Olga"
  }
}
```

Las partes más importantes son:

- `resource "aws_instance"`: indica que se va a crear una instancia EC2.
- `ami`: identifica la imagen de Ubuntu que se utilizará para crear la máquina.
- `instance_type`: establece la capacidad de la instancia. En este proyecto se utiliza `t2.small`.
- `key_name`: indica el nombre del par de claves SSH creado previamente en AWS.
- `vpc_security_group_ids`: asocia la instancia con el grupo de seguridad del backend.
- `tags`: establece el nombre que aparecerá en AWS para identificar la máquina.

De esta manera, Terraform crea la máquina virtual con el sistema operativo, la capacidad y las reglas de acceso definidas.

El mismo procedimiento se utiliza para crear los dos frontend, el balanceador y el servidor NFS, modificando el nombre, el grupo de seguridad y las características correspondientes a cada servidor.

**C. Creación de una dirección IP elástica (Elastic IP)**

Una dirección IP elástica es una dirección IPv4 pública estática que se puede asociar a una instancia EC2.

Se utiliza para que los servidores dispongan de una dirección pública estable, evitando depender de una dirección pública dinámica.

En este proyecto se crean cinco direcciones IP elásticas, una para cada instancia.

Por ejemplo, para el backend se utiliza:

```hcl
resource "aws_eip" "backend_eip" {
  domain   = "vpc"
  instance = aws_instance.backend.id

  tags = {
    Name = "EIP_Backend"
  }
}
```

Las partes más importantes son:

- `resource "aws_eip"`: indica que se va a crear una dirección IP elástica.
- `domain = "vpc"`: indica que la dirección se utilizará dentro de una VPC.
- `instance`: asocia la dirección IP elástica con la instancia EC2 correspondiente.
- `aws_instance.backend.id`: identifica la instancia backend creada anteriormente.
- `tags`: establece el nombre con el que se identificará la dirección IP.

De esta forma, Terraform crea la dirección IP y la asocia automáticamente al servidor backend.

El mismo procedimiento se aplica a los dos frontend, el balanceador y el servidor NFS.

### 10.1.4. Archivo `outputs.tf`

Este archivo permite mostrar información de los recursos creados después de ejecutar Terraform.

En este proyecto se utiliza principalmente para obtener las direcciones IP públicas de las cinco máquinas virtuales.

Los valores de salida están identificados mediante los siguientes nombres:

- `frontend1_ip`
- `frontend2_ip`
- `backend_ip`
- `balanceador_ip`
- `nfs_ip`

Estos valores permiten conocer las direcciones públicas de cada servidor y utilizarlas posteriormente para configurar el inventario de Ansible.

### 10.1.5. Archivos auxiliares de Terraform

Además de los cuatro archivos principales, el directorio contiene otros dos archivos importantes:

- **`.terraform.lock.hcl`:** registra las versiones de los proveedores utilizados para que Terraform pueda mantener una instalación consistente.
- **`.gitignore`:** evita incorporar al repositorio determinados archivos locales o sensibles, como los archivos de estado, las variables privadas y las claves PEM.

---



## 10.2. Inicialización de Terraform**

Una vez preparados los archivos, inicializamos Terraform desde el directorio correspondiente:

```bash
terraform init
```

Este comando descarga el proveedor de AWS y prepara el directorio de trabajo para poder ejecutar Terraform.

![init](imagenes/terraform_init.png)



### 10.2.1. Validación de la configuración**

Comprobamos que los archivos de Terraform tienen una sintaxis correcta:

```bash
terraform fmt
terraform validate
```

- `terraform fmt`: organiza el formato de los archivos.
- `terraform validate`: comprueba que la configuración sea válida.




![Validate](imagenes/terraform_validate.png.png)

##  10.3. Revisión y creación de la infraestructura

Antes de crear los recursos, revisamos las acciones que Terraform va a realizar:

```bash
terraform plan
```

Este comando muestra los recursos que se van a crear, modificar o eliminar, permitiendo revisar la configuración antes de aplicarla.

En este proyecto, el plan muestra la creación de cinco instancias EC2, cuatro grupos de seguridad y cinco direcciones IP elásticas.

Si la configuración es correcta, ejecutamos:


![Terraform plan](imagenes/terraform_plan.png)

![configuracion plan](imagenes/plan.png)

## 10.4. Creación de las instancias EC2


```bash
terraform apply
```

Terraform solicita confirmación antes de crear los recursos. Para continuar, escribimos:

```text
yes
```

Este proceso crea automáticamente la infraestructura definida en los archivos de configuración.

![Apply](imagenes/apply.png)


Una vez finalizada la creación de la infraestructura, consultamos las direcciones IP públicas mediante:

```bash
terraform output
```

Los resultados permiten identificar las direcciones de los siguientes servidores:

- Frontend 1.
- Frontend 2.
- Backend.
- Balanceador.
- Servidor NFS.

Estas direcciones se utilizarán posteriormente para configurar el inventario de Ansible y las variables del proyecto.

![IP terraform](imagenes/creacion_ip.png)


## 10.5. Comandos útiles de Terraform

Además de los comandos utilizados durante el despliegue, existen otros que permiten consultar y administrar los recursos creados.

**Consultar los recursos registrados:**

```bash
terraform state list
```

Muestra una lista de los recursos que Terraform tiene registrados en su estado.

**Consultar los detalles de un recurso:**

```bash
terraform state show aws_instance.backend
```

Permite consultar los detalles de una instancia concreta, como su identificador, dirección IP y configuración.

**Consultar las salidas:**

```bash
terraform output
```

Muestra las direcciones IP públicas definidas en `outputs.tf`.

**Comprobar los cambios antes de aplicarlos:**

```bash
terraform plan
```

Permite revisar qué cambios se realizarán en AWS antes de ejecutarlos.

**Volver a aplicar la configuración:**

```bash
terraform apply
```

Crea los recursos que falten o aplica los cambios realizados en los archivos de Terraform.

**Eliminar la infraestructura:**

```bash
terraform destroy
```

Este comando elimina los recursos de AWS que están siendo gestionados por Terraform.

En este proyecto, si se confirma la operación, se eliminarán las cinco instancias EC2, las cinco direcciones IP elásticas y los cuatro grupos de seguridad creados mediante Terraform.

Es importante tener precaución con este comando, ya que puede provocar la pérdida de los datos almacenados en las máquinas virtuales.

Para realizar la eliminación sin solicitar confirmación:

```bash
terraform destroy -auto-approve
```

Este último comando debe utilizarse con especial cuidado, porque ejecuta directamente la eliminación de los recursos.

## 10.6. Resumen de comandos

| Comando | Función |
|---|---|
| `terraform init` | Inicializa Terraform y descarga los proveedores. |
| `terraform fmt` | Formatea los archivos de configuración. |
| `terraform validate` | Comprueba que la configuración sea válida. |
| `terraform plan` | Muestra los cambios previstos. |
| `terraform apply` | Crea o modifica los recursos. |
| `terraform output` | Muestra las direcciones IP de los servidores. |
| `terraform state list` | Lista los recursos registrados. |
| `terraform state show` | Consulta los detalles de un recurso. |
| `terraform destroy` | Elimina los recursos administrados por Terraform. |

**Importante:** Terraform utiliza el archivo `terraform.tfstate` para registrar los recursos que administra. Este archivo es fundamental para conocer el estado de la infraestructura y poder modificarla o eliminarla correctamente. No debe eliminarse manualmente.







# 11. Instalación de Ansible


Una vez creada la infraestructura mediante Terraform, el siguiente paso es instalar Ansible en la máquina Ubuntu de administración.

Ansible permitirá conectarse a los servidores EC2 y automatizar la instalación y configuración de los servicios necesarios para el funcionamiento de WordPress.

## 11.1. Actualización de los repositorios

Primero, actualizamos los repositorios del sistema:

```bash
sudo apt update
```

## 11.2. Instalación de Ansible 


```bash
sudo apt install ansible-core -y
```


![ansible](imagenes/install_ansible.png)




## 11.3. Comprobación de la instalación
```bash
ansible --version
```

Este comando muestra la versión instalada de Ansible y permite comprobar que está disponible en la máquina de administración.



# 12. Preparación de la clave privada SSH (PEM)

Para que Ansible pueda conectarse a las instancias EC2, necesita utilizar la clave privada SSH asociada al par de claves configurado durante la creación de las máquinas en AWS.

En este proyecto se utiliza la clave `CLAVE_OLGA.pem`.


## 12.1. Creación del directorio .ssh


Primero, creamos el directorio `.ssh` en la máquina de administración, si todavía no existe:

```bash
mkdir -p ~/.ssh
```

Establecemos los permisos del directorio:

```bash
chmod 700 ~/.ssh
```

A continuación, movemos la clave privada desde la carpeta principal del proyecto hasta el directorio `.ssh`:

```bash
mv ~/Proyecto_Olga_Valle_Pe-a/CLAVE_OLGA.pem ~/.ssh/CLAVE_OLGA.pem
```

De esta forma, la clave queda almacenada fuera de la carpeta del proyecto y se utiliza desde una ubicación protegida.

La ruta final del archivo es:

```text
/home/ubuntu/.ssh/CLAVE_OLGA.pem
```

## 12.2. Configuración de los permisos de la clave

Por seguridad, SSH requiere que la clave privada tenga permisos restringidos.

Ejecutamos:

```bash
chmod 400 ~/.ssh/CLAVE_OLGA.pem
```

Este comando permite que únicamente el propietario pueda leer el archivo.

## 12.3. Comprobación de la conexión SSH


Podemos comprobar los permisos mediante:

```bash
ls -l ~/.ssh/CLAVE_OLGA.pem
```

La salida debe mostrar permisos de lectura únicamente para el propietario:

```text
-r-------- 1 ubuntu ubuntu ... CLAVE_OLGA.pem
```



Antes de utilizar Ansible, podemos comprobar que la máquina de administración puede conectarse a una de las instancias EC2 mediante SSH.

Ejecutamos:

```bash
ssh -i ~/.ssh/CLAVE_OLGA.pem ubuntu@IP_PUBLICA_FRONTEND_1
```

Sustituimos `IP_PUBLICA_FRONTEND_1` por la dirección IP pública real del primer frontend.

- `-i`: indica la clave privada que se utilizará.
- `ubuntu`: es el usuario de conexión de las instancias Ubuntu.
- `IP_PUBLICA_FRONTEND_1`: corresponde a la dirección IP pública del servidor.

Si la conexión se realiza correctamente, podremos acceder al terminal de la máquina remota.

Para salir de la conexión SSH:

```bash
exit
```

**Captura 7.** Conexión SSH correcta desde la máquina de administración al servidor Frontend.


## 12.4. Protección de la clave privada en GitHub

La clave privada PEM debe mantenerse protegida y nunca debe subirse a GitHub ni incluirse en el README del proyecto.

Para evitar que Git incorpore accidentalmente este tipo de archivos al repositorio, añadimos la siguiente regla al archivo `.gitignore`:

```gitignore
*.pem
```

Esta regla excluye del seguimiento de Git todos los archivos con extensión `.pem`.

De esta manera, la clave privada permanece almacenada únicamente en la máquina de administración y puede utilizarse para las conexiones SSH de Ansible sin exponerla públicamente.

# 13. Configuración y preparación de Ansible

## 13.1. Creación y organización del inventario

El archivo `inventory/inventory` contiene los grupos de servidores y sus direcciones.

Ejemplo de estructura:


```ini
[frontend]
IP_PUBLICA_FRONTEND_1
IP_PUBLICA_FRONTEND_2

[frontend1]
IP_PUBLICA_FRONTEND_1

[backend]
IP_PUBLICA_BACKEND

[balanceador]
IP_PUBLICA_BALANCEADOR

[nfs]
IP_PUBLICA_NFS

[all:vars]

ansible_user=ubuntu
ansible_ssh_private_key_file=/home/ubuntu/ruta_clave_privada
ansible_ssh_common_args='-o StrictHostKeyChecking=accept-new'       
```

Las direcciones IP son ejemplos y deben sustituirse por las direcciones reales.La ruta de `ansible_ssh_private_key_file` debe apuntar a la
clave privada disponible en la máquina de control.


-   `frontend`: incluye los dos servidores web.
-   `frontend1`: identifica individualmente el primer frontend, al que
    apunta el playbook de despliegue de WordPress.
-   `backend`: identifica el servidor de MySQL.
-   `balanceador`: identifica el servidor Nginx.
-   `nfs`: identifica el servidor que comparte los archivos.

![Varibales](imagenes/inventory.png)

## 13.2. Configuración de las variables del proyecto


El archivo `vars/variables.yml` centraliza los valores utilizados por
los playbooks, como las direcciones IP, las credenciales de la base de
datos, el dominio y el directorio de WordPress.

Se incluyen variables para:

- Direcciones IP públicas y privadas.
- Base de datos: nombre, usuario y contraseña.
- Servidor: dominio y correo electrónico.
- WordPress: título, administrador, contraseña, correo electrónico y URL de acceso.
- NFS: dirección IP del servidor y de los clientes.
- Balanceador: direcciones IP de los servidores web.

Las contraseñas y las claves privadas no deben publicarse en el repositorio.

Ejemplo basado en la estructura compartida:


``` yaml
ip:
  frontend_private_ip: ""
  backend_private_ip: ""

db:
  name: 
  user: 
  password: 

certbot:
  email: otrousuario@gmail.es
  domain: dominio

wordpress:
  directory: /var/www/html
  domain: "https://dominio"
  title: "Mi Sitio WordPress"
  admin_user: ""
  admin_password: ""
  admin_email: "admin@example.com"
  hide_login_url: ""
  locale: es_ES

nfsserver:
  server_ip: ""

nfscliente:
  client_ip: ""

balanceador:
  IP_FRONTEND_1: ""
  IP_FRONTEND_2: ""
```

Las IP vacías son marcadores de posición: deben completarse antes de
ejecutar los playbooks. Los nombres de las variables deben escribirse
exactamente igual en todos los archivos, ya que Ansible distingue entre
mayúsculas y minúsculas.



![Varibales](imagenes/variables.png)



## 13.3. Configuración del archivo .gitignore


Este archivo evita incorporar accidentalmente archivos sensibles al repositorio.

```gitignore
*.pem
*.key
.aws/
.env
.env.*
*.log
```

Estas reglas evitan que Git añada archivos que coincidan con esos
patrones cuando todavía no están siendo rastreados. No excluyen
automáticamente `vars/variables.yml`.

Si un archivo ya se ha añadido al repositorio, incluirlo posteriormente
en `.gitignore` no elimina su historial ni las copias que ya se hayan
subido..



# 14. Instalación y configuración del frontend

Este playbook prepara los servidores frontend mediante la instalación de
Apache y PHP, y copia la configuración del sitio web.

## 14.1. Selección de los servidores frontend


``` yaml
- name: Playbook para instalar la pila LAMP en el FrontEnd
  hosts: frontend
  become: yes
```

-   `name`: describe el propósito del playbook.
-   `hosts: frontend`: ejecuta las tareas en los servidores del grupo
    `frontend`.
-   `become: yes`: permite realizar las tareas con privilegios de
    administrador.


## 14.2 Instalación de Apache

``` yaml
- name: Instalar el servidor web Apache
  apt:
    name: apache2
    state: present
```

Instala Apache, que recibirá las peticiones web y servirá el contenido
de WordPress.
`state: present` indica que el paquete debe estar
instalado.


## 14.3 Copia de la configuración de Apache

``` yaml
- name: Copiar el archivo de configuración de Apache
  copy:
    src: ../templates/000-default.conf
    dest: /etc/apache2/sites-available/
    mode: '0644'
```

Copia `000-default.conf` desde `templates` al directorio de sitios
disponibles de Apache. El archivo define la configuración del sitio web.

## 14.4. Habilitación del módulo `rewrite`

``` yaml
- name: Habilitar el módulo rewrite de Apache
  apache2_module:
    name: rewrite
    state: present
```

El módulo `rewrite` permite aplicar reglas de reescritura de URL,
necesarias para determinados enlaces permanentes de WordPress. Si la
tarea aparece duplicada en el playbook, basta con mantener una sola
copia.

## 14.5. Instalación de PHP

``` yaml
- name: Instalar PHP y los módulos necesarios
  apt:
    name:
      - php
      - php-mysql
      - libapache2-mod-php
    state: present
```

-   `php`: instala el intérprete de PHP.
-   `php-mysql`: permite que PHP se conecte a MySQL.
-   `libapache2-mod-php`: integra PHP con Apache.

## 14.6. Reinicio de Apache

``` yaml
- name: Reiniciar el servidor web Apache
  service:
    name: apache2
    state: restarted
```

Reinicia Apache para aplicar los cambios que lo requieran.

### 14.7. Comprobaciones del frontend

Comprobar el estado de Apache:

``` bash
sudo systemctl status apache2
```

Validar la sintaxis de la configuración de Apache:

``` bash
sudo apache2ctl configtest
```

La respuesta `Syntax OK` indica que la sintaxis comprobada es válida.
También hay que confirmar que el sitio `000-default.conf` está
habilitado, porque copiarlo a `sites-available` no lo activa
automáticamente.




## 14.8. Archivo de configuración de Apache: `templates/000-default.conf`

Este archivo define el sitio que Apache sirve en el frontend. Es una
configuración de Apache, no de Nginx.

Contenido compartido:

``` apache
ServerSignature Off
ServerTokens Prod

<VirtualHost *:80>
    DocumentRoot /var/www/html
    DirectoryIndex index.php index.html
    ServerName _dominio_

    ErrorLog ${APACHE_LOG_DIR}/error.log
    CustomLog ${APACHE_LOG_DIR}/access.log combined

    <Directory "/var/www/html">
        AllowOverride All
    </Directory>
</VirtualHost>
```

### 14.8.1. Ocultar información de la versión

``` apache
ServerSignature Off
ServerTokens Prod
```

Estas directivas reducen la información de identificación de Apache que
puede aparecer en determinadas respuestas y páginas de error.

### 14.8.2. Definir el sitio web

-   `<VirtualHost *:80>`: define el sitio que atiende las peticiones
    recibidas en el puerto 80.
-   `DocumentRoot /var/www/html`: establece el directorio de los
    archivos web.
-   `DirectoryIndex index.php index.html`: indica que Apache busque
    primero `index.php` y después `index.html`.
-   `ServerName`: especifica el nombre de dominio asociado al sitio.

### 14.8.3 Registros

-   `ErrorLog`: indica dónde se guardan los errores de Apache.
-   `CustomLog`: registra las peticiones de acceso.

### 14.8.4. Permitir el uso de `.htaccess`

``` apache
<Directory "/var/www/html">
    AllowOverride All
</Directory>
```

`AllowOverride All` permite que Apache aplique las directivas
compatibles incluidas en `.htaccess`. Esto puede ser necesario para las
reglas de enlaces permanentes de WordPress.

El dominio de `ServerName` debe coincidir con el dominio que realmente
se utiliza en el proyecto. El archivo también debe estar habilitado y
ser aceptado por Apache antes de considerarlo operativo.





# 15. Instalación y configuración del backend

## 15.1. Archivo install_lamp_backend.yml

Este playbook prepara el servidor backend para alojar MySQL, la base de
datos que utilizará WordPress.

### 15.1.1. Selección del servidor y carga de variables

``` yaml
- name: Playbook para instalar la pila LAMP en el Backend
  hosts: backend
  become: yes
  vars_files:
    - ../vars/variables.yml
```

`vars_files`
carga los valores definidos en `variables.yml`.


## 15.2. Instalación de MySQL

``` yaml
- name: Instalar el sistema gestor de bases de datos MySQL
  apt:
    name: mysql-server
    state: present
```

Instala MySQL para almacenar las entradas, páginas, usuarios y opciones de WordPress.

## 15.3. Instalación de PyMySQL

``` yaml
- name: Instalar el módulo de pymysql
  apt:
    name: python3-pymysql
    state: present
```

Instala la biblioteca que permite a Python comunicarse con MySQL y que
puede ser necesaria para que los módulos de Ansible administren bases de datos y usuarios.

## 15.4. Configuración de la dirección de escucha de MySQL  

////


## 15.5. Comprobaciones del backend

``` bash
sudo systemctl status mysql
```

Se puede revisar la dirección de escucha y confirmar que el puerto 3306
está limitado a las interfaces previstas.

**Captura** estado del servicio MySQL y comprobación de su
configuración.


# 16. Despliegue de la base de datos de WordPress

## 16.1. Archivo deploy_wordpress_backend.yml

Este playbook crea la base de datos y el usuario de MySQL que utilizará
WordPress.

## 16.2. Creación de la base de datos

En el archivo recibido, la primera tarea elimina la base de datos
(`state: absent`) y después la vuelve a crear (`state: present`).


``` yaml
- name: Crear la base de datos de WordPress
  community.mysql.mysql_db:
    name: "{{ db.name }}"
    state: present
    login_unix_socket: /var/run/mysqld/mysqld.sock
```

## 16.3. Creación del usuario de MySQL

El propósito de esta tarea es crear el usuario de WordPress y concederle
permisos sobre su base de datos.

``` yaml
- name: Crear el usuario de la base de datos
  community.mysql.mysql_user:
    name: "{{ db.user }}"
    password: "{{ db.password }}"
    priv: "{{ db.name }}.*:ALL"
    host: "{{ ip.frontend_private_ip }}"
    state: present
    login_unix_socket: /var/run/mysqld/mysqld.sock
```

-   `name`: nombre del usuario.
-   `password`: contraseña del usuario.
-   `priv`: permisos sobre las tablas de la base de datos especificada.
-   `host`: dirección desde la que el usuario puede conectarse.
-   `state: present`: garantiza que el usuario exista.
-   `login_unix_socket`: permite administrar MySQL mediante el socket
    local del backend.

La IP configurada en `host` debe coincidir con la dirección de origen
que MySQL ve cuando el frontend se conecta. Si hay dos frontend, ambos
deben estar autorizados. La colección `community.mysql` y el método de
autenticación deben ser compatibles con las versiones instaladas.

_Reinicio del servicio_


# 17. Configuración del servidor NFS

### Archivo `playbooks/setup_nfs_server.yml`

Este playbook prepara un servidor NFS (Network File System) para
compartir los archivos de WordPress con los servidores frontend. Así,
ambos frontend pueden acceder al mismo almacenamiento.

## 17.1. Selección del servidor

El grupo `nfs` identifica el servidor de almacenamiento compartido.

## 17.2. Actualización e instalación

El playbook actualiza los repositorios e instala el paquete
`nfs-kernel-server`, que permite exportar directorios a otros equipos.

## 17.3. Creación del directorio compartido

``` yaml
- name: Crear el directorio para WordPress
  file:
    path: /var/www/html
    state: directory
    owner: nobody
    group: nogroup
    mode: '0755'
```

Se crea `/var/www/html`, que será la ubicación compartida. Los permisos
y la propiedad deben ser compatibles con el usuario con el que Apache y
WordPress necesitan leer y escribir archivos.

## 17.4. Copia y configuración de `exports`

El playbook copia el archivo `exports` del proyecto a `/etc/exports` y
sustituye el marcador `nfscliente.client_ip` por la variable
correspondiente.

El archivo recibido contiene:

``` text
/var/www/html nfscliente.client_ip(rw,sync,no_root_squash,no_subtree_check)
```

-   `/var/www/html`: directorio exportado.
-   `nfscliente.client_ip`: cliente autorizado, sustituido por Ansible.
-   `rw`: permite lectura y escritura.
-   `sync`: confirma las escrituras una vez guardadas en el
    almacenamiento.
-   `no_root_squash`: conserva los privilegios de root del cliente sobre
    el recurso compartido.
-   `no_subtree_check`: desactiva determinadas comprobaciones de
    subdirectorios.

`no_root_squash` tiene implicaciones de seguridad y no debe utilizarse
sin valorar el riesgo. Además, si los dos frontend necesitan montar el
directorio, ambos deben estar autorizados en la configuración de
exportación.

## 17.5. Reinicio y comprobaciones

El playbook reinicia el servicio `nfs-kernel-server`. Después se puede
comprobar su estado:

``` bash
sudo systemctl status nfs-kernel-server
```

Y revisar los recursos exportados:

``` bash
sudo exportfs -v
```

**Captura** resultado de `exportfs -v`.

![Configuración del servidor NFS](images/nfs-server.png)

# 18. Configuración de los clientes NFS

## 18.1. Archivo setup_nfs_client.yml


Este playbook configura los servidores frontend para montar el
directorio compartido del servidor NFS en `/var/www/html`.

## 18.2. Selección de los servidores frontend


Se ejecuta sobre el grupo `frontend`. El playbook actualiza los
repositorios e instala `nfs-common`, que proporciona las herramientas de
cliente NFS.

## 18.3. Preparación del directorio de montaje

El playbook original utiliza un comando `mount` para montar el
directorio del servidor NFS en el directorio de WordPress. Después
ejecuta `df -h` y añade una entrada a `/etc/fstab`.

La idea de la entrada de montaje es:

``` text
IP_SERVIDOR_NFS:/var/www/html /var/www/html nfs auto,nofail,noatime,nolock,intr,tcp,actimeo=1800 0 0
```

`auto` permite intentar montar el recurso durante el arranque, `nofail`
permite continuar el arranque si el montaje falla, `tcp` solicita TCP y
`actimeo=1800` configura la caché de atributos.


Para que el playbook pueda ejecutarse repetidamente sin fallar porque el
recurso ya está montado, es preferible utilizar el módulo
`ansible.posix.mount` en lugar de ejecutar `mount` directamente y
gestionar `/etc/fstab` por separado.


Después de instalar `nfs-common`, puedes sustituir las tareas originales
de montaje y edición de `/etc/fstab` por una tarea como esta:


``` yaml
- name: Asegurar que el directorio de montaje existe
  ansible.builtin.file:
    path: "{{ wordpress.directory }}"
    state: directory
    mode: '0755'

- name: Montar y registrar el recurso NFS
  ansible.posix.mount:
    src: "{{ nfsserver.server_ip }}:{{ wordpress.directory }}"
    path: "{{ wordpress.directory }}"
    fstype: nfs
    opts: "defaults,_netdev,nofail,noatime,tcp,actimeo=1800"
    state: mounted
```

`state: mounted` mantiene el recurso montado y asegura que la entrada
correspondiente esté presente en `/etc/fstab`. Es más adecuado para
repetir el playbook que ejecutar el comando `mount` en cada ocasión.

Antes de aplicar este cambio, verifica que `nfsserver.server_ip` tenga
la IP privada correcta y que el directorio remoto esté exportado. Si
`/var/www/html` ya contiene archivos locales de WordPress, ten presente
que montar NFS encima del directorio oculta temporalmente esos archivos
locales; realiza una copia de seguridad o migra los archivos al recurso
compartido antes de montarlo.

Si necesitas desmontar el recurso deliberadamente y eliminar su entrada
de `/etc/fstab`, puedes utilizar una tarea separada con `state: absent`,
pero no la incluyas en el despliegue normal:

``` yaml
- name: Desmontar y retirar la entrada del recurso NFS
  ansible.posix.mount:
    path: "{{ wordpress.directory }}"
    state: absent
```

No borres ni limpies `/var/www/html` mientras el recurso NFS esté
montado: podrías borrar archivos del almacenamiento compartido o recibir
errores por estar operando sobre un sistema de archivos montado.

## 18.4. Comprobaciones de los clientes NFS
``` bash
findmnt /var/www/html
df -h
```

El resultado de `findmnt` debe indicar que `/var/www/html` está montado
desde el servidor NFS. También hay que comprobar que los grupos de
seguridad de AWS permiten el tráfico NFS entre los clientes y el
servidor, y que el servidor exporta las direcciones de ambos frontend.

**Captura** resultado de `findmnt /var/www/html` en un
frontend.

![Montaje del directorio NFS](images/nfs-client.png)


# 19. Despliegue de WordPress en el frontend

## 19.1. Archivo deploy_wordpress_frontend.yml

Este playbook instala y configura WordPress en el grupo `frontend1`.
Utiliza WP-CLI para descargar WordPress, generar `wp-config.php`,
realizar la instalación inicial y configurar un tema, un plugin y los
enlaces permanentes.

## 19.2. Descarga e instalación de WP-CLI


``` yaml
- name: Descargar la utilidad WP-CLI
  get_url:
    url: https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
    dest: /usr/local/bin/wp
    mode: '0755'
```

Descarga WP-CLI y lo guarda en `/usr/local/bin/wp`. El permiso `0755`
permite ejecutar el archivo.

El playbook original también cambia el propietario del archivo a
`www-data`.

## 19.3. Descarga de WordPress

El playbook utiliza `wp core download` para descargar los archivos
principales de WordPress en `wordpress.directory`.

La tarea debe ejecutarse en un directorio preparado para recibir los
archivos. Si WordPress ya está instalado, hay que comprobar el estado
del directorio antes de repetirla.

## 19.4. Creación del archivo wp-config.php

La tarea `wp config create` utiliza estas variables:

-   `db.name`: nombre de la base de datos.
-   `db.user`: usuario de MySQL.
-   `db.password`: contraseña del usuario.
-   La IP privada del backend: dirección del servidor MySQL.
-   `wordpress.directory`: directorio de instalación.

Este archivo contiene los parámetros de conexión entre WordPress y
MySQL. La dirección IP debe utilizar el mismo nombre de variable que se
haya definido en `variables.yml`.

## 19.5. Instalación inicial de WordPress

La tarea `wp core install` configura:

-   `certbot.domain`: URL utilizada por la instalación.
-   `wordpress.title`: título del sitio.
-   `wordpress.admin_user`: usuario administrador.
-   `wordpress.admin_password`: contraseña del administrador.
-   `wordpress.admin_email`: correo del administrador.
-   `wordpress.directory`: directorio de instalación.

La base de datos y el usuario deben existir previamente, y el frontend
debe poder conectarse al backend.

## 19.6. Configuración de permisos


El playbook configura `www-data` como propietario y grupo de
`/var/www/html`, `wp-content` y `wp-content/upgrade`.

## 19.7. Instalación y activación del tema Mindscape


Se utiliza WP-CLI para instalar y activar el tema `mindscape`, que
determina parte de la apariencia del sitio web.

Si se vuelve a ejecutar el playbook, debe comprobarse si el tema ya está
instalado para evitar errores innecesarios.

## 19.8. Instalación del plugin wps-hide-login

Se instala y activa el plugin `wps-hide-login`, que permite cambiar la
URL de acceso al panel de administración.

## 19.9. Configuración de la dirección de acceso

El playbook actualiza la opción `whl_page` con el valor de
`wordpress.hide_login_url`. De esta forma, se establece la ruta
personalizada que utiliza el plugin.

## 19.10. Configuración de los enlaces permanentes

La tarea `wp rewrite structure` configura la estructura `/%postname%/`,
que utiliza el nombre de la entrada en la URL.

Por ejemplo, una entrada puede utilizar una ruta similar a
`/mi-primera-entrada/`. Para que funcione, la configuración del servidor
web debe permitir las reglas de reescritura correspondientes.


## 19.11. Copia de `.htaccess`

El playbook copia `../htaccess/.htaccess` al directorio de WordPress.
Este archivo contiene reglas compatibles con Apache, por ejemplo, para
los enlaces permanentes.

La ruta de origen debe coincidir con la ubicación real del archivo en el
repositorio. Las reglas de `.htaccess` no se aplican automáticamente si
WordPress se sirve directamente mediante Nginx.

## 19.12. Configuración de HTTPS en `wp-config.php`

El playbook intenta añadir esta línea a `wp-config.php`:

``` php
$_SERVER['HTTPS'] = 'on';
```

La tarea utiliza un patrón `insertbefore` que busca una definición
concreta de `DB_NAME` con el valor `wordpress`. Si el nombre de la base
de datos o el formato de la línea son diferentes, puede no encontrar la
coincidencia.

Además, si HTTPS termina en el balanceador, WordPress debe reconocer
correctamente las peticiones HTTPS reenviadas por el proxy. Esta
configuración debe probarse con el dominio y el balanceador.



# 20. Configuración de Nginx como balanceador de carga


## 20.1. Archivo setup_load_balancer.yml

Este playbook instala y configura Nginx en el servidor `balanceador`
para distribuir las peticiones web entre los dos servidores frontend.


El playbook actualiza los repositorios y los paquetes del sistema, e
instala Nginx.
## 20.2. Copia de la plantilla de configuración


Copia `templates/load_balancer.conf` a
`/etc/nginx/sites-available/load_balancer.conf`.

A continuación, elimina el enlace del sitio predeterminado, sustituye
los marcadores de las dos IP frontend y del dominio, y crea un enlace
simbólico en `sites-enabled` para habilitar la configuración.

Al final solicita a systemd que recargue Nginx. 

El archivo compartido es:

``` nginx
upstream frontend_servers {
    server balanceador.IP_FRONTEND_1;
    server balanceador.IP_FRONTEND_2;
}

server {
    listen 80;
    server_name certbot.domain;

    location / {
        proxy_pass http://frontend_servers;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto https;
    }
}
```

Los textos `balanceador.IP_FRONTEND_1` y `balanceador.IP_FRONTEND_2` se
sustituyen por las direcciones configuradas en las variables del
proyecto.

## 20.3. Configuración de los servidores frontend

-   `listen 80`: hace que Nginx escuche en el puerto HTTP 80.
-   `server_name`: define el dominio que atiende el balanceador.
-   `proxy_pass`: reenvía las peticiones al grupo `frontend_servers`.
-   `proxy_set_header Host $host`: conserva el nombre de dominio
    solicitado.
-   `proxy_set_header X-Forwarded-For`: transmite la cadena de
    direcciones IP de origen.
-   `proxy_set_header X-Forwarded-Proto https`: informa al frontend de
    que el protocolo original es HTTPS.

La cabecera `X-Forwarded-Proto` está fijada en `https`. Esto solo es
correcto si el diseño garantiza que las peticiones reenviadas
corresponden a conexiones HTTPS externas

## 20.4. Reinicio y comprobaciones del balanceador

``` bash
sudo nginx -t
sudo systemctl status nginx
```

`nginx -t` comprueba la sintaxis de la configuración. Después, hay que
verificar que el dominio apunta a la IP pública del balanceador y que
ambos frontend responden.

**Captura** resultado de `nginx -t` y acceso a WordPress a
través del dominio.

![Configuración del balanceador](images/balanceador-nginx.png)




# 21. Configuración de HTTPS mediante Let's Encrypt

## 21.1. Archivo setup_letsencrypt_https.yml


Este playbook configura HTTPS en el servidor `balanceador` mediante
Certbot y Let's Encrypt.
## 21.2. Selección del servidor balanceador

El playbook se ejecuta sobre el grupo `balanceador`, con privilegios de
administrador, y carga `vars/variables.yml`.

Utiliza `certbot.email` para el correo electrónico y `certbot.domain`
para el dominio del certificado.
## 21.3. Desinstalación de Certbot mediante APT

Se elimina el paquete `certbot` instalado por APT para preparar la
instalación mediante Snap.
## 21.4. Instalación de Certbot mediante Snap

Se instala Certbot con Snap y se habilita el modo clásico.
## 21.5. Solicitud y generación del certificado

El comando utilizado es equivalente a:

``` bash
sudo certbot --nginx -m CORREO --agree-tos --no-eff-email -d DOMINIO --non-interactive
```

Los marcadores `CORREO` y `DOMINIO` se sustituyen por las variables del
proyecto. El parámetro `--nginx` permite a Certbot trabajar con la
configuración de Nginx.

Para que la solicitud funcione, el dominio debe apuntar al balanceador,
Nginx debe estar instalado y correctamente configurado, y los puertos 80
y 443 deben estar permitidos en los grupos de seguridad
correspondientes.

## 21.6. Comprobación del certificado y acceso HTTPS
El balanceador debe estar instalado y tener una configuración válida
antes de ejecutar Certbot. Después se puede probar el acceso mediante
`https://` y comprobar la renovación del certificado.

**Captura** salida de Certbot y acceso al dominio mediante
HTTPS.

![HTTPS con Let's Encrypt](images/https-lets-encrypt.png)


# 22. Configuración del dominio mediante No-IP

Se ha configurado un dominio mediante el servicio No-IP para acceder al sitio web utilizando un nombre de dominio en lugar de una dirección IP pública.

El proyecto configura el dominio en `certbot.domain` para
acceder a WordPress mediante un nombre de dominio en lugar de una IP
pública.

El dominio debe apuntar a la dirección pública del balanceador. También
debe coincidir con el dominio configurado en WordPress, en la plantilla
de Nginx y en la solicitud del certificado HTTPS.

Si el proveedor DNS cambia la IP pública del balanceador, debe
actualizarse el registro correspondiente.

# 23. Archivo principal main.yml

El archivo `main.yml` permite importar los playbooks y organizar la
ejecución de la infraestructura.

En la versión compartida, las importaciones aparecen así:

``` yaml
#- import_playbook: playbooks/install_lamp_frontend.yml
#- import_playbook: playbooks/install_lamp_backend.yml
#- import_playbook: playbooks/deploy_wordpress_backend.yml
#- import_playbook: playbooks/setup_nfs_server.yml
#- import_playbook: playbooks/setup_nfs_client.yml
#- import_playbook: playbooks/setup_load_balancer.yml
#- import_playbook: playbooks/setup_letsencrypt_https.yml
- import_playbook: playbooks/deploy_wordpress_frontend.yml
```

Para ejecutar los playbooks importados, se utiliza:

``` bash
ansible-playbook -i inventory/inventory main.yml
```

Antes de activar todas las importaciones, hay que resolver las
dependencias. La base de datos debe estar creada antes de instalar
WordPress; el almacenamiento NFS debe estar listo antes de desplegar
WordPress sobre el directorio compartido; y Nginx debe estar instalado y
configurado antes de solicitar el certificado con Certbot.


**Captura** salida real de la ejecución del archivo
`main.yml`.



![Ejecución de Ansible](main.png)




# 24. Validación final del proyecto






## 24.1. Comprobación de las instancias EC2

## 24.2. Comprobación de Apache

``` bash
sudo systemctl status apache2
sudo apache2ctl configtest
```



ansible frontend -i inventory/inventory -m command -a "systemctl is-active apache2"
![alt text](imagenes/image-1.png)


## 24.3. Comprobación de MySQL
``` bash
sudo systemctl status mysql
```



ansible backend -i inventory/inventory -m command -a "systemctl is-active mysql"

![alt text](imagenes/image-2.png)


ansible backend -i inventory/inventory -m command -a "ss -lntp"

![alt text](imagenes/image-3.png)

comprobacion de mysql 
![alt text](imagenes/image-4.png)
comprobacion de la base de datos y usuarios 
![alt text](imagenes/image-5.png)





## 24.4. Comprobación del servidor NFS


``` bash
sudo systemctl status nfs-kernel-server
sudo exportfs -v
findmnt /var/www/html
```



![alt text](imagenes/image-6.png)

![alt text](imagenes/image-7.png)


![alt text](imagenes/image-8.png)


## 24.5. Comprobación de los clientes NFS

![alt text](imagenes/image-9.png)


![alt text](imagenes/image-10.png)


![alt text](imagenes/image-11.png)


![alt text](imagenes/image-12.png)

## 24.6. Comprobación de Nginx

``` bash
sudo nginx -t
sudo systemctl status nginx
```


![alt text](/imagenes/image-15.png)
## 24.7. Comprobación de WordPress

![alt text](imagenes/image-13.png)

## 24.8. Comprobación del dominio No-IP

![alt text](imagenes/image-16.png)

![alt text](imagenes/image-14.png)

## 24.9. Comprobación de HTTPS

![alt text](imagenes/image-17.png)


![alt text](imagenes/image-18.png)

# Bibliografía

- HashiCorp. (s. f.). *Install Terraform*. HashiCorp Developer.  
  https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli

- Sánchez Hernández, J. J. (s. f.). *Ejemplo 01: Configuración de Terraform para AWS*. GitHub.  
  https://github.com/josejuansanchez/terraform-aws/blob/main/ejemplos/ejemplo-01/main.tf

- Sánchez Hernández, J. J. (s. f.). *Práctica 01: Teoría*. Implantación de Aplicaciones Web.  
  https://josejuansanchez.org/iaw/practica-01-01-teoria/index.html

- Sánchez Hernández, J. J. (s. f.). *Práctica 08*. Implantación de Aplicaciones Web.  
  https://josejuansanchez.org/iaw/practica-08/

- Sánchez Hernández, J. J. (s. f.). *Taller de Ansible en AWS*.  
  https://josejuansanchez.org/taller-ansible-aws/#_instalaci%C3%B3n_de_ansible

- Sánchez Hernández, J. J. (s. f.). *Taller de introducción a Markdown*. Implantación de Aplicaciones Web.  
  https://josejuansanchez.org/iaw/taller-markdown/index.pdf

**Fecha de consulta:** diciembre de 2026.












