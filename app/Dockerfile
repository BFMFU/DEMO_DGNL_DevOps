FROM gradle:8.10.2-jdk17 AS build
WORKDIR /src
RUN chown gradle:gradle /src
COPY --chown=gradle:gradle build.gradle settings.gradle ./
COPY --chown=gradle:gradle src/ src/
USER gradle
RUN gradle --no-daemon bootJar

FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
RUN addgroup -S shoplite && adduser -S -G shoplite shoplite
COPY --from=build /src/build/libs/shoplite.jar ./shoplite.jar
USER shoplite
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/shoplite.jar"]
