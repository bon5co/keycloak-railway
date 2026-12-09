# Keycloak for Railway — prebuilt, rolling on the 26 line, seeded with a real administrator.
#
# The stock image runs `kc.sh build` on every container start unless it was
# built ahead of time. Building it here means the deploy starts in seconds and
# the deployer never pays for the augmentation step.
#
# Keycloak publishes no rolling major tag (quay.io has 26.8 and 26.8.2 but no
# 26), so the default below is the major LINE and the scheduled build resolves
# the newest 26.y.z release and passes it as KEYCLOAK_VERSION. To build by hand:
#   docker build --build-arg KEYCLOAK_VERSION=26.8.2 .
ARG KEYCLOAK_VERSION=26

# upstream: keycloak/keycloak
FROM quay.io/keycloak/keycloak:${KEYCLOAK_VERSION} AS builder

ENV KC_DB=postgres
ENV KC_HEALTH_ENABLED=true
ENV KC_METRICS_ENABLED=true

RUN /opt/keycloak/bin/kc.sh build

# upstream: keycloak/keycloak
FROM quay.io/keycloak/keycloak:${KEYCLOAK_VERSION}

# Settings the Railway template used to carry as literal variables. A literal
# template variable publishes as a required blank on the deploy form, so they
# live in the image; the JDBC URL and the database secret still arrive from the
# template as references to the Postgres service.
ENV KC_DB=postgres \
    KC_DB_USERNAME=postgres

COPY --from=builder /opt/keycloak/ /opt/keycloak/
COPY railway-entrypoint.sh /usr/local/bin/railway-entrypoint.sh

USER root
RUN chmod +x /usr/local/bin/railway-entrypoint.sh
USER 1000

ENTRYPOINT ["/usr/local/bin/railway-entrypoint.sh"]
