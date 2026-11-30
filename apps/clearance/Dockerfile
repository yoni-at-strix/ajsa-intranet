FROM --platform=$BUILDPLATFORM maven:3.8.6-openjdk-8 AS build
WORKDIR /build
COPY pom.xml .
RUN mvn -q -B dependency:go-offline
COPY src ./src
RUN mvn -q -B package -DskipTests

# Tomcat 8.5.47 is published for amd64 only
FROM --platform=linux/amd64 tomcat:8.5.47-jdk8-openjdk
RUN mkdir -p /var/ajsa/cdtr/attachments
COPY --from=build /build/target/clearance.war /usr/local/tomcat/webapps/clearance.war
