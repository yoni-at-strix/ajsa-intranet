FROM php:7.2-apache

# buster has moved to the Debian archive
RUN sed -i -e 's|deb.debian.org|archive.debian.org|g' \
           -e 's|security.debian.org|archive.debian.org|g' \
           -e '/buster-updates/d' /etc/apt/sources.list \
 && apt-get -o Acquire::Check-Valid-Until=false update \
 && apt-get install -y --no-install-recommends libldap2-dev \
 && docker-php-ext-configure ldap --with-libdir=lib/$(gcc -dumpmachine) \
 && docker-php-ext-install ldap mysqli \
 && rm -rf /var/lib/apt/lists/*

COPY php.ini /usr/local/etc/php/conf.d/sasid.ini
COPY src/ /var/www/html/access/

RUN mkdir -p /var/www/html/access/uploads \
 && chown -R www-data:www-data /var/www/html/access/uploads /var/www/html/access/register \
 && echo '<?php header("Location: /access/");' > /var/www/html/index.php
