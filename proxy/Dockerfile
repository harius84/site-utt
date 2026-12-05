FROM nginx:1.30.8-alpine

COPY nginx.conf /etc/nginx/nginx.conf

RUN mkdir -p /var/cache/nginx/site \
      /tmp/nginx/client_body /tmp/nginx/proxy \
      /tmp/nginx/fastcgi /tmp/nginx/uwsgi /tmp/nginx/scgi \
    && chown -R nginx:nginx /var/cache/nginx /tmp/nginx

EXPOSE 8080
