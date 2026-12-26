# Dockerfile - Package the static portfolio website into an nginx image.
FROM nginx:alpine
COPY site/ /usr/share/nginx/html/
EXPOSE 80
