#!/bin/bash
set -euo pipefail
exec > >(tee -a /var/log/assignment1-bootstrap.log) 2>&1
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y openjdk-11-jdk-headless maven git tomcat9 mariadb-server curl
export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
export PATH="$JAVA_HOME/bin:$PATH"
systemctl enable --now mariadb
DB_PASSWORD=$(openssl rand -hex 24)
mysql <<SQL
CREATE DATABASE IF NOT EXISTS employeedb;
CREATE USER IF NOT EXISTS 'springapp'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON employeedb.* TO 'springapp'@'localhost';
SQL
git clone https://github.com/opstree/spring3hibernate.git /opt/spring3hibernate
cd /opt/spring3hibernate
git checkout 82d59771f414e2ea2583b200e688d2878c98cb29
export DB_PASSWORD
python3 - <<'PY'
import os,xml.etree.ElementTree as E
p='pom.xml';ns='http://maven.apache.org/POM/4.0.0';E.register_namespace('',ns)
t=E.parse(p);r=t.getroot();b=r.find('{'+ns+'}build');b.clear()
b.append(E.fromstring('''<plugins xmlns="http://maven.apache.org/POM/4.0.0"><plugin><groupId>org.apache.maven.plugins</groupId><artifactId>maven-compiler-plugin</artifactId><version>3.11.0</version><configuration><source>8</source><target>8</target></configuration></plugin><plugin><groupId>org.apache.maven.plugins</groupId><artifactId>maven-war-plugin</artifactId><version>3.4.0</version><configuration><warName>Spring3HibernateApp</warName></configuration></plugin></plugins>'''))
t.write(p,encoding='utf-8',xml_declaration=True)
open('src/main/resources/database.properties','w').write('database.driver=com.mysql.jdbc.Driver\ndatabase.url=jdbc:mysql://localhost:3306/employeedb\ndatabase.user=springapp\ndatabase.password='+os.environ['DB_PASSWORD']+'\nhibernate.dialect=org.hibernate.dialect.MySQLDialect\nhibernate.show_sql=false\nhibernate.hbm2ddl.auto=update\n')
PY
mvn -B -Dmaven.test.skip=true package
install -o tomcat -g tomcat -m 640 target/Spring3HibernateApp.war /var/lib/tomcat9/webapps/Spring3HibernateApp.war
mkdir -p /etc/systemd/system/tomcat9.service.d
cat > /etc/systemd/system/tomcat9.service.d/java.conf <<'EOF'
[Service]
Environment="JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64"
Environment="JAVA_OPTS=-Djava.awt.headless=true -Xms128m -Xmx512m"
EOF
systemctl daemon-reload
systemctl enable tomcat9
systemctl restart tomcat9
for i in $(seq 1 60); do
 if curl -fsS http://localhost:8080/Spring3HibernateApp/employees.html >/dev/null; then touch /var/lib/assignment1-ready; exit 0; fi
 sleep 5
done
exit 1
