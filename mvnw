#!/bin/sh
# Baixa o Maven na primeira vez (em ~/.m2/wrapper) e roda o comando pedido.
# Assim não é preciso instalar o Maven para rodar o projeto, só o Java 17 ou mais novo.
set -e

MAVEN_VERSION=3.9.11
REPO_URL="${MVNW_REPOURL:-https://repo.maven.apache.org/maven2}"
WRAPPER_HOME="$HOME/.m2/wrapper"
MAVEN_HOME="$WRAPPER_HOME/apache-maven-$MAVEN_VERSION"

if [ ! -x "$MAVEN_HOME/bin/mvn" ]; then
  echo "Baixando o Maven $MAVEN_VERSION..."
  mkdir -p "$WRAPPER_HOME"
  URL="$REPO_URL/org/apache/maven/apache-maven/$MAVEN_VERSION/apache-maven-$MAVEN_VERSION-bin.tar.gz"
  TMP_FILE="$(mktemp)"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$URL" -o "$TMP_FILE"
  else
    wget -q "$URL" -O "$TMP_FILE"
  fi
  tar -xzf "$TMP_FILE" -C "$WRAPPER_HOME"
  rm -f "$TMP_FILE"
fi

exec "$MAVEN_HOME/bin/mvn" "$@"
