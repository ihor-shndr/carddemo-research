FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0
RUN apt-get update && apt-get install -y --no-install-recommends gnucobol3 && rm -rf /var/lib/apt/lists/* && cobc --info | grep -q 'indexed file handler *: BDB'
ENV LANG=C.UTF-8 LC_ALL=C.UTF-8 TZ=UTC COB_LIBRARY_PATH=/opt/bin PATH=/opt/bin:$PATH
WORKDIR /opt/bin
COPY src /src
COPY helpers /helpers
RUN bash /helpers/compile.sh
COPY execute.sh /opt/execute.sh
ENTRYPOINT ["bash","/opt/execute.sh"]
