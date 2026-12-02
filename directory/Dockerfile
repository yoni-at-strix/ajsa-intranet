FROM osixia/openldap:1.5.0

# Staff, groups and service accounts are loaded on first start.
COPY 50-ajsa.ldif /container/service/slapd/assets/config/bootstrap/ldif/custom/50-ajsa.ldif

# The svc-logistics credential is site-specific. setup.sh generates it and
# passes the hashed value in at build time.
ARG SVC_LOGISTICS_HASH
RUN test -n "$SVC_LOGISTICS_HASH" \
 || { echo "SVC_LOGISTICS_HASH is not set. Run setup.sh first."; exit 1; } \
 && sed -i "s|@SVC_LOGISTICS_HASH@|${SVC_LOGISTICS_HASH}|" \
      /container/service/slapd/assets/config/bootstrap/ldif/custom/50-ajsa.ldif
