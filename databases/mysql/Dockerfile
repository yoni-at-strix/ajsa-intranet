FROM --platform=linux/amd64 mysql:5.7.44

COPY 00-create.sh 10-cdtr.sql 20-sasid.sql /docker-entrypoint-initdb.d/
RUN chmod 755 /docker-entrypoint-initdb.d/00-create.sh
