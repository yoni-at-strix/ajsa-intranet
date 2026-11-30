FROM httpd:2.4.57

COPY intranet.conf /usr/local/apache2/conf/extra/intranet.conf
RUN echo "Include conf/extra/intranet.conf" >> /usr/local/apache2/conf/httpd.conf
COPY htdocs/ /usr/local/apache2/htdocs/
