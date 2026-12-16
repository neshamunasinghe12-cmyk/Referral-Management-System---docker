ARG TAG=qa
FROM openmrs/openmrs-reference-application-3-backend:${TAG}

COPY modules/openmrs.war /openmrs/distribution/openmrs_core/openmrs.war
COPY modules/referrals-1.0.0.omod /openmrs/distribution/openmrs_modules/referrals-1.0.0.omod
COPY modules/metadataexport-1.1.0-SNAPSHOT.omod /openmrs/distribution/openmrs_modules/metadataexport-1.1.0-SNAPSHOT.omod
