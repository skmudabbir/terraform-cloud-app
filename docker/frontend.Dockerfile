
FROM node:20-alpine AS build
WORKDIR /ui
COPY app/frontend/package.json app/frontend/vite.config.js /ui/
COPY app/frontend/index.html /ui/
COPY app/frontend/src /ui/src
COPY app/frontend/.env.example /ui/.env
RUN npm install && npm run build

FROM nginx:1.27-alpine
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /ui/dist /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
