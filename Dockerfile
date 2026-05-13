# Build stage
# 基于一个基础镜像
FROM maven:3.9.15-amazoncorretto-17-debian AS builder
# 进入容器内 /app 目录（没有就自动创建）
WORKDIR /app

# 把你本地的 pom.xml 复制到容器 /app 下; 把你本地的 src 源码目录复制到容器里
COPY pom.xml .
COPY src ./src

# mvn package：Maven 打包 -B：后台静默执行 -DskipTests：跳过测试（加快打包）; 最终在 target/ 目录生成可执行 jar
RUN mvn -B -DskipTests package

# Runtime stage
FROM timbru31/java-node:17-alpine-jre-24
WORKDIR /app

# 从刚才的 builder 阶段 把打包好的 jar 复制过来，重命名为 app.jar
COPY --from=builder /app/target/*.jar app.jar

# 容器暴露端口 9080
EXPOSE 9080

# 容器启动命令
ENTRYPOINT ["java", "-jar", "app.jar"]
