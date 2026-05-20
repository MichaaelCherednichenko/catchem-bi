#!/bin/bash

#This script is AI generated based ont he deployDataArchitecture.ps1 script and not tested yes!


# Set network name
network="datacomponents"
pysparkjupyter_name="sparkjupyter"
postgres_name="postgres"
project_root="/Users/michaelcherednichenko/PycharmProjects/am_15_michael-kacper"

# Check if the network exists
if ! docker network ls --format "{{.Name}}" | grep -q "^${network}$"; then
    docker network create $network
fi

# Build the PySpark Jupyter image
docker build -t pysparkjupyter -f pysparkjupyter/Dockerfile .

# Run Postgres container
docker run \
  --network="$network" \
  --name="$postgres_name" \
  --hostname="$postgres_name" \
  --mac-address=c6:d8:da:94:7b:42 \
  -e POSTGRES_PASSWORD=data \
  -p 6432:5432 \
  -v pgdata:/var/lib/postgresql \
  --restart=no \
  -d postgres:17

# Run PySpark Jupyter container
docker run --detach --hostname=$pysparkjupyter_name --network=$network --name=$pysparkjupyter_name \
  -p 8888:8888 -p 4040:4040 -p 4041:4041 \
  -v ${project_root}:/home/jovyan/work \
  pysparkjupyter start-notebook.py \
  --PasswordIdentityProvider.hashed_password='argon2:$argon2id$v=19$m=10240,t=10,p=8$ytRWl+yXhDBZWMR0jC+O+g$RY3TdzRMbnkf9IoK7bExKYTaqD25fxFfujab7m+s1xA' \
  --notebook-dir=/home/jovyan/work
