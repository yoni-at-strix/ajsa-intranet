FROM postgres:14.9

COPY 00-create.sh /docker-entrypoint-initdb.d/00-create.sh
COPY elp/ /docker-entrypoint-initdb.d/elp/
RUN chmod 755 /docker-entrypoint-initdb.d/00-create.sh
