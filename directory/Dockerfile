FROM osixia/openldap:1.5.0

# Staff, groups and service accounts are loaded on first start.
COPY 50-ajsa.ldif /container/service/slapd/assets/config/bootstrap/ldif/custom/50-ajsa.ldif
