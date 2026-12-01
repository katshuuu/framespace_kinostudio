# Production-образ FrameSpace API для облачного деплоя (Render).
FROM maven:3.9.11-eclipse-temurin-21 AS build
WORKDIR /build
COPY pom.xml .
COPY src ./src
RUN mvn -B -ntp -DskipTests package

FROM eclipse-temurin:21-jre-jammy
WORKDIR /app
COPY --from=build /build/target/framespace-backend-*.jar /app/app.jar
COPY docker-entrypoint.sh /app/docker-entrypoint.sh
RUN chmod +x /app/docker-entrypoint.sh \
    && useradd --system --uid 10001 --home /app --shell /usr/sbin/nologin framespace \
    && chown -R framespace:framespace /app
USER framespace
# Быстрый cold start на free Render (512 МБ): SerialGC + C1 only, без долгого JIT.
ENV JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=70 -XX:+UseSerialGC -XX:MaxMetaspaceSize=96m -Xss256k -XX:TieredStopAtLevel=1 -XX:+ExitOnOutOfMemoryError -Djava.security.egd=file:/dev/./urandom -Dspring.jmx.enabled=false"
EXPOSE 8080
ENTRYPOINT ["/app/docker-entrypoint.sh"]
