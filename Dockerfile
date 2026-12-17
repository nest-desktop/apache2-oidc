FROM ubuntu:24.04
LABEL maintainer="Sebastian Spreizer <spreizer@web.de>"
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    apache2 \
    curl \
    libapache2-mod-auth-openidc

RUN apt-get autoremove -y && \
    rm -rf /var/lib/apt/lists/*

# enable needed modules
RUN a2enmod auth_openidc && \
    a2enmod headers && \
    a2enmod proxy && \
    a2enmod proxy_http && \
    a2enmod proxy_wstunnel && \
    a2enmod rewrite && \
    a2enmod ssl

# disable default virtual host
RUN a2dissite 000-default

# send logs to stderr and stdout
# see : https://serverfault.com/questions/711168/writing-apache2-logs-to-stdout-stderr
#
RUN chown -R www-data:www-data /var/log/apache2 && \
    ln -sf /proc/self/fd/1 /var/log/apache2/other_vhosts_access.log && \
    ln -sf /proc/self/fd/2 /var/log/apache2/error.log

COPY vhost.conf /etc/apache2/sites-enabled/
COPY ports.conf /etc/apache2/

EXPOSE 8080

RUN mkdir -p /var/lock/apache2 /var/run/apache2 && \
    chown -R www-data:www-data /var/lock/apache2 /var/run/apache2

USER www-data

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s \
    CMD curl -s -o /dev/null http://localhost:8080/ || exit 1

CMD . /etc/apache2/envvars && apache2 -DFOREGROUND
