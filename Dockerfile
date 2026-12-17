# バックエンドをビルドする。
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY Backend/pom.xml .
COPY Backend/src/main/java/ src/main/java/
RUN mvn -B -ntp clean package

# TomcatとJDKの実行環境に切り替える
FROM tomcat:9.0-jdk17-temurin

# 設定と投稿画像の保存先を作り、実行ユーザーが画像やログ、WAR の展開先に書き込めるようにする。
RUN mkdir -p conf/Catalina/localhost /var/www/images && chown 10001:10001 /var/www/images logs temp work webapps

COPY docker/ROOT.xml conf/Catalina/localhost/ROOT.xml
COPY --from=build /app/target/CatsApp.war webapps/ROOT.war
USER 10001:10001
EXPOSE 8080
CMD ["catalina.sh", "run"]
