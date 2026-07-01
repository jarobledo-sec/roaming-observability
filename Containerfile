# Defino ubuntu como la imagen de partida y evito que durante la instalación haga preguntas interactivas

FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive

# Instalamos las utilidades de red (para UE) y herramientas de compilación. Finalmente borramos la caché de apt-get

RUN apt-get update && apt-get install -y \
	sudo curl gnupg ca-certificates \
	iproute2 iputils-ping net-tools iptables \
	git cmake make gcc g++ libsctp-dev lksctp-tools \
	software-properties-common \
&& rm -rf /var/lib/apt/lists/*

# Instalación de Open5GS

RUN add-apt-repository -y ppa:open5gs/latest \
	&& apt-get update \
	&& apt-get install -y open5gs \
&& rm -rf /var/lib/apt/lists/*

# Instalación y compilación de UERANISM

# yq es una herramienta empleada para modificar ficheros YAML desde la línea de comandos de forma segura
RUN curl -fsSL https://github.com/mikefarah/yq/releases/download/v4.53.3/yq_linux_amd64 \
	-o /usr/bin/yq && chmod +x /usr/bin/yq

RUN git clone https://github.com/aligungr/UERANSIM /opt/UERANSIM \
	&& cd /opt/UERANSIM && make -j"$(nproc)"

# Copiar los ficheros y definir el arranque

COPY config/open5gs-gnb.yaml /opt/UERANSIM/config/open5gs-gnb.yaml
COPY config/open5gs-ue.yaml /opt/UERANSIM/config/open5gs-ue.yaml
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
