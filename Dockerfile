FROM eclipse-temurin:17-jre
WORKDIR /app
COPY target/shopcalc.jar app.jar
ENV REG_NO=035
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
