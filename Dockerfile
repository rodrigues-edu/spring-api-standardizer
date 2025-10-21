# =========================================================================
# 🧩 Etapa 1: Build com Maven (para compilar e empacotar a aplicação)
# =========================================================================
FROM maven:3.9.4-eclipse-temurin-21 AS build

# Define o diretório de trabalho dentro do container
WORKDIR /app

# Define encoding padrão para UTF-8
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8
ENV MAVEN_OPTS="-Dfile.encoding=UTF-8"

# Copia apenas o POM primeiro (melhor cache de dependências)
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Agora copia o código-fonte
COPY src ./src

# Executa o build (pula testes para acelerar o Docker build, mas você pode remover o -DskipTests)
# Cria o JAR executável no diretório 'target'
RUN mvn clean package -DskipTests -Dfile.encoding=UTF-8

# =================================================
# ☕ Etapa 2: Runtime (Imagem Final (JRE -> Menor que JDK)
# =================================================
FROM eclipse-temurin:21-jre

WORKDIR /app

# Copia o jar da etapa anterior
COPY --from=build /app/target/*.jar app.jar

# Expõe a porta da aplicação
EXPOSE 8080

# Variáveis de ambiente opcionais
ENV JAVA_OPTS="-Xms256m -Xmx512m"

# Ponto de entrada da aplicação
ENTRYPOINT ["java", "-jar", "app.jar"]
