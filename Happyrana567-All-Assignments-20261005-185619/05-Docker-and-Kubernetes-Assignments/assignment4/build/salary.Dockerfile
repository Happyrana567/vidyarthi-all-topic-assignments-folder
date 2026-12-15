FROM maven:3.9-eclipse-temurin-17 AS builder
WORKDIR /src
COPY pom.xml .
COPY src src
RUN mvn -B package
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --from=builder /src/target/salary-0.3.0-RELEASE.jar salary.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/salary.jar"]
