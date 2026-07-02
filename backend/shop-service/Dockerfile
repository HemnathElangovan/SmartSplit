FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
COPY common-lib/pom.xml common-lib/
COPY auth-service/pom.xml auth-service/
COPY gateway/pom.xml gateway/
COPY friend-service/pom.xml friend-service/
COPY group-service/pom.xml group-service/
COPY shop-service/pom.xml shop-service/
COPY expense-service/pom.xml expense-service/
COPY settlement-service/pom.xml settlement-service/
COPY payment-service/pom.xml payment-service/
COPY notification-service/pom.xml notification-service/
COPY ai-service/pom.xml ai-service/
RUN mvn dependency:go-offline -pl shop-service -am -B
COPY common-lib common-lib
COPY shop-service shop-service
RUN mvn package -pl shop-service -am -DskipTests -B

FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=build /app/shop-service/target/shop-service-*.jar app.jar
EXPOSE 8088
ENTRYPOINT ["java", "-jar", "app.jar"]
