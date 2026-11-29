FROM gradle:8.10.2-jdk17 AS build
WORKDIR /src
RUN chown gradle:gradle /src
COPY --chown=gradle:gradle build.gradle settings.gradle ./
COPY --chown=gradle:gradle src/ src/
USER gradle
RUN gradle --no-daemon bootJar

FROM eclipse-temurin:17-jre-alpine-3.24 AS jre

FROM alpine:3.24
WORKDIR /app
RUN apk add --no-cache ca-certificates libstdc++ zlib \
    && addgroup -S shoplite \
    && adduser -S -G shoplite shoplite
COPY --from=jre /opt/java/openjdk /opt/java/openjdk
COPY --from=build /src/build/libs/shoplite.jar ./shoplite.jar
ENV JAVA_HOME=/opt/java/openjdk
ENV PATH="${JAVA_HOME}/bin:${PATH}"
USER shoplite
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/shoplite.jar"]
