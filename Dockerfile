# Runtime only: Maven has already built and tested the JAR before this step.
FROM eclipse-temurin:17-jre

# Lets the pipeline find and clean up only this project's images.
LABEL app="shopcalc-22"

WORKDIR /app
COPY target/shopcalc.jar app.jar

# Real value is passed with "docker run -e REG_NO=..."
ENV REG_NO=unknown

# Do not run the app as root inside the container.
USER 1000
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
