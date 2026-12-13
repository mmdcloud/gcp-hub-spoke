#!/bin/bash
mkdir psc-app
cp -r ../src/psc-app/* psc-app/
cd psc-app

gcloud auth configure-docker "${1}-docker.pkg.dev" --quiet

docker buildx build --tag nodeapp --file ./Dockerfile .
docker tag nodeapp:latest $1-docker.pkg.dev/$2/nodeapp/nodeapp:latest
docker push $1-docker.pkg.dev/$2/nodeapp/nodeapp:latest