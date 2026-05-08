# Etapa 1: Construcción usando Java 21
FROM maven:3.9.6-eclipse-temurin-21 AS build
WORKDIR /app
COPY . .
RUN mvn clean package -DskipTests

# Etapa 2: Ejecución usando una versión ligera de Java 21 (Alpine)
FROM eclipse-temurin:21-jdk-alpine
LABEL maintainer="Amesillo"
VOLUME /tmp
EXPOSE 8080

# Usamos el comodín *.jar para que no importe la versión exacta del pom.xml
COPY --from=build /app/target/*.jar app.jar

# Render inyecta el puerto dinámicamente
ENV PORT=8080

ENTRYPOINT ["java", "-Djava.security.egd=file:/dev/./urandom", "-Dserver.port=${PORT}", "-jar", "app.jar"]