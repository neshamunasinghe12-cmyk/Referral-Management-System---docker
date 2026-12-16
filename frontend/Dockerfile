# syntax=docker/dockerfile:1.3
FROM openmrs/openmrs-reference-application-3-frontend:qa AS base

FROM node:22-alpine AS injector
WORKDIR /work
ARG CACHE_BUST=r17
ENV CACHE_BUST=${CACHE_BUST}
COPY --from=base /usr/share/nginx/html/importmap.json ./importmap.json
COPY --from=base /usr/share/nginx/html/routes.registry.json ./routes.registry.json
COPY local-modules/openmrs-esm-referrals-app-1.0.0.tgz ./module.tgz
COPY local-modules/openmrs-esm-patient-orders-app-13.0.1.tgz ./orders-app.tgz
RUN mkdir -p /work/pkg /work/dist /work/orders-pkg /work/orders-dist && \
    tar -xzf ./module.tgz -C /work/pkg && \
    tar -xzf ./orders-app.tgz -C /work/orders-pkg && \
    cp -R /work/pkg/package/dist/* /work/dist/ && \
    cp -R /work/orders-pkg/package/dist/* /work/orders-dist/ && \
    node -e " \
      const fs = require('fs'); \
      const cb = process.env.CACHE_BUST || 'r17'; \
      const im = JSON.parse(fs.readFileSync('importmap.json', 'utf8')); \
      im.imports['@openmrs/esm-referrals-app'] = './openmrs-esm-referrals-app-1.0.0-' + cb + '/openmrs-esm-referrals-app.js'; \
      im.imports['@openmrs/esm-patient-orders-app'] = './openmrs-esm-patient-orders-app-13.0.1-' + cb + '/openmrs-esm-patient-orders-app.js'; \
      fs.writeFileSync('importmap.json', JSON.stringify(im)); \
      const reg = JSON.parse(fs.readFileSync('routes.registry.json', 'utf8')); \
      const modRoutes = JSON.parse(fs.readFileSync('/work/dist/routes.json', 'utf8')); \
      reg.routes = reg.routes || {}; \
      reg.routes['@openmrs/esm-referrals-app'] = modRoutes; \
      fs.writeFileSync('routes.registry.json', JSON.stringify(reg)); \
    "

FROM openmrs/openmrs-reference-application-3-frontend:qa
ARG CACHE_BUST=r17
RUN rm -f /usr/share/nginx/html/importmap.json.br /usr/share/nginx/html/importmap.json.gz \
          /usr/share/nginx/html/routes.registry.json.br /usr/share/nginx/html/routes.registry.json.gz
COPY --from=injector /work/importmap.json /usr/share/nginx/html/importmap.json
COPY --from=injector /work/routes.registry.json /usr/share/nginx/html/routes.registry.json
COPY --from=injector /work/dist /usr/share/nginx/html/openmrs-esm-referrals-app-1.0.0-${CACHE_BUST}
COPY --from=injector /work/orders-dist /usr/share/nginx/html/openmrs-esm-patient-orders-app-13.0.1-${CACHE_BUST}
COPY config-core_demo.json /usr/share/nginx/html/config-core_demo.json
