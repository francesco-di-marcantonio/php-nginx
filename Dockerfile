FROM alpine:3.19

# An (optional) host that relays your msgs
ENV RELAYHOST=
# An (optional) username for the relay server
ENV RELAYHOST_USERNAME=
# An (optional) login password for the relay server
ENV RELAYHOST_PASSWORD=

# (optional) Should the postfix relay use TLS
ENV SMTP_USE_TLS=

# Fixes an bug with iconv @see https://github.com/docker-library/php/issues/240
RUN apk add --no-cache --repository http://dl-cdn.alpinelinux.org/alpine/v3.13/community/ gnu-libiconv==1.15-r3
ENV LD_PRELOAD /usr/lib/preloadable_libiconv.so php


# mysql-client: dumping db on init
# geos-dev and build-base: php-geos extensions
RUN apk --no-cache --repository=http://dl-cdn.alpinelinux.org/alpine/edge/testing/ add \
	mysql-client \
	build-base \
        ca-certificates \
        gettext \
        gzip \
        bash \
        curl \
        rsync \
        sudo \
        git \
        icu-data-full \
        libmcrypt \
        nginx \
        supervisor \
        postfix \
        unzip \
        php83 \
        php83-bcmath \
        php83-ctype \
        php83-curl \
        php83-dom \
        php83-fpm \
        php83-fileinfo \
        php83-gd \
        php83-iconv \
        php83-intl \
        php83-json \
        php83-mbstring \
        php83-common \
        php83-mysqlnd \
        php83-opcache \
        php83-openssl \
        php83-pcntl \
        php83-pecl-apcu \
        php83-pecl-zstd \
        php83-pdo \
        php83-pdo_mysql \
        php83-phar \
        php83-posix \
        php83-redis \
        php83-session \
        php83-simplexml \
        php83-soap \
        php83-sodium \
        php83-sockets \
        php83-tokenizer \
        php83-xml \
        php83-xmlreader \
        php83-xmlwriter \
        php83-xsl \
        php83-zip \
        php83-dev \
        && addgroup nginx postdrop && postalias /etc/postfix/aliases && mkdir /var/log/postfix \
        && sed -i '/Include files with config snippets into the root context/,+1d' /etc/nginx/nginx.conf \
        && sed -ie "s#include /etc/nginx/http.d/#include /etc/nginx/conf.d/#g" /etc/nginx/nginx.conf \
        && postconf "smtputf8_enable = no" && postconf "maillog_file=/var/log/postfix/mail.log" \
        && mkdir /var/www/html && chown nginx:nginx /var/www/html \
        && ln -sf /dev/stdout /var/log/nginx/access.log \
        && ln -sf /dev/stderr /var/log/nginx/error.log

# Remove /var/spoon/crontabs/root
RUN rm /var/spool/cron/crontabs/root

### Install PHP GEOS

COPY conf/www.conf /etc/php83/php-fpm.d/www.conf
COPY conf/default.conf conf/healthz.conf /etc/nginx/conf.d/
COPY healthz /var/www/healthz
COPY bin/setup.sh /setup.sh
COPY bin/run.sh /run.sh
# Give permission to supervisord
COPY conf/supervisord.conf /etc/supervisord/supervisord.conf
RUN chown nginx:nginx -R /etc/supervisord
RUN mkdir /var/log/supervisord
RUN chown nginx:nginx -R /var/log/supervisord
# php
RUN mkdir /var/run/php/
RUN chown nginx:nginx -R /var/run/php
RUN chown nginx:nginx -R /var/log/php83
RUN  ln -sf /usr/bin/php83 /usr/local/bin/php

# nginx

# Composer
COPY --from=composer:2.8 /usr/bin/composer /usr/bin/composer

EXPOSE 8080

WORKDIR /var/www/html

# Supervisord
RUN chown nginx:nginx -R /etc/supervisord
RUN chown nginx:nginx -R /var/log/supervisord
# Php Permission
# php permission, move to container php
RUN mkdir /var/log/php
RUN chown nginx:nginx /var/log/php
RUN chown nginx:nginx -R /var/run/php
# Nginx permission
RUN touch /etc/nginx/header_params
RUN chown nginx:nginx -R /etc/nginx
RUN touch /etc/crontabs/nginx
RUN chown nginx:nginx  /etc/crontabs/nginx
RUN chown -R nginx:nginx /var/lib/nginx/logs
RUN chown -R nginx:nginx /var/log/nginx
RUN touch /etc/crontabs/nginx
RUN chown -R nginx:nginx /var/lib/nginx/logs

USER nginx
CMD ["/run.sh"]
