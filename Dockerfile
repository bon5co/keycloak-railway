# Keycloak for Railway — prebuilt, pinned, and seeded with a real administrator.
#
# The stock image runs `kc.sh build` on every container start unless it was
# built ahead of time. Building it here means the deploy starts in seconds and
# the deployer never pays for the augmentation step.
FROM quay.io/keycloak/keycloak:26.7.2 AS builder

ENV KC_DB=postgres
ENV KC_HEALTH_ENABLED=true
ENV KC_METRICS_ENABLED=true

RUN /opt/keycloak/bin/kc.sh build

FROM quay.io/keycloak/keycloak:26.7.2

COPY --from=builder /opt/keycloak/ /opt/keycloak/
COPY railway-entrypoint.sh /usr/local/bin/railway-entrypoint.sh

USER root
RUN chmod +x /usr/local/bin/railway-entrypoint.sh
USER 1000

ENTRYPOINT ["/usr/local/bin/railway-entrypoint.sh"]
