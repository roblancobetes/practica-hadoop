FROM apache/hadoop:3.4.1

USER root

# Configurar los repositorios archivados de CentOS 7
RUN sed -i \
    -e 's/^mirrorlist=/#mirrorlist=/g' \
    -e 's|^#baseurl=http://mirror.centos.org/centos/$releasever|baseurl=https://vault.centos.org/7.9.2009|g' \
    /etc/yum.repos.d/CentOS-Base.repo

# Instalar Python 3
RUN yum --disablerepo="*" \
    --enablerepo=base,updates,extras \
    install -y python3 && \
    yum clean all

# Comprobar la instalación
RUN python3 --version