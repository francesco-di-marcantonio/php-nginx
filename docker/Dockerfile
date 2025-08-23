FROM php:8.3-fpm-alpine

# An (optional) host that relays your msgs
ENV RELAYHOST=
# An (optional) username for the relay server
ENV RELAYHOST_USERNAME=
# An (optional) login password for the relay server
ENV RELAYHOST_PASSWORD=

# (optional) Should the postfix relay use TLS
ENV SMTP_USE_TLS=

# List of additional PHP extensions
ENV PHP_EXTENSIONS bcmath ftp gd intl opcache pcntl pdo_mysql soap sockets xsl zip

# Install system dependencies
RUN apk --no-cache add \
        ca-certificates \
        gettext \
        bash \
        git \
        curl \
        rsync \
        sudo \
        patch \
        freetype \
        libpng \
        libjpeg-turbo \
        libxslt \
        libzip \
        icu-data-full \
        nginx \
        supervisor \
        postfix \
        unzip


apk add --no-cache \
    php83 php83-fpm php83-cli php83-opcache php83-common php83-mbstring php83-curl \
    php83-xml php83-json php83-session php83-iconv php83-phar php83-intl php83-soap \
    php83-zip php83-bcmath php83-gd php83-simplexml php83-dom php83-fileinfo php83-posix \
    php83-exif php83-tokenizer php83-pdo php83-pdo_mysql php83-mysqli php83-pdo_sqlite \
    php83-sockets php83-ctype php83-ftp php83-bz2 php83-calendar php83-gettext php83-xmlreader \
    php83-xmlwriter php83-sysvmsg php83-sysvsem php83-sysvshm php83-sodium php83-tidy php83-readline \
    php83-sqlite3 php83-filter php83-dba php83-ctype php83-openssl php83-gmp




# Install and configure PHP extensions
RUN apk --no-cache add --virtual .build-deps \
     freetype-dev icu-dev zlib-dev libjpeg-turbo-dev libpng-dev libxml2-dev libxslt-dev libzip-dev linux-headers $PHPIZE_DEPS\
    && docker-php-ext-configure gd --with-freetype=/usr/include/ --with-jpeg=/usr/include/ \
    && docker-php-ext-install -j$(nproc) $PHP_EXTENSIONS \
    && pecl install apcu redis lzf xdebug zstd \
    && docker-php-ext-enable apcu redis lzf zstd \
    && mv "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini" \
    && apk del .build-deps

# Configure nginx and postfix
RUN addgroup nginx postdrop \
    && postalias /etc/postfix/aliases \
    && mkdir /var/log/postfix \
    && sed -i '/Include files with config snippets into the root context/,+1d' /etc/nginx/nginx.conf \
    && sed -ie "s#include /etc/nginx/http.d/#include /etc/nginx/conf.d/#g" /etc/nginx/nginx.conf \
    && postconf "smtputf8_enable = no" && postconf "maillog_file=/var/log/postfix/mail.log" \
    && chown nginx:nginx /var/www/html \
    && ln -sf /dev/stdout /var/log/nginx/access.log \
    && ln -sf /dev/stderr /var/log/nginx/error.log

# Copy configuration and scripts
COPY conf/www.conf /usr/local/etc/php-fpm.d/zz-www.conf
COPY conf/default.conf conf/healthz.conf /etc/nginx/conf.d/
COPY healthz /var/www/healthz
COPY bin/setup.sh /setup.sh
COPY bin/run.sh /run.sh
COPY conf/supervisord.conf /etc/supervisord/supervisord.conf
COPY --from=composer:2.8 /usr/bin/composer /usr/bin/composer

EXPOSE 80

WORKDIR /var/www/html

CMD ["/run.sh"]