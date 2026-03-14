#!/bin/bash

# salon database must already exist

PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"

#--- clean start ---#
$PSQL "DROP TABLE appointments"
$PSQL "DROP TABLE customers"
$PSQL "DROP TABLE services"


#--- create the tables ---#

# customers
$PSQL "CREATE TABLE customers(
  customer_id SERIAL PRIMARY KEY,
  name VARCHAR(30) NOT NULL,
  phone VARCHAR(30) UNIQUE NOT NULL
);"

# services
$PSQL "CREATE TABLE services(
  service_id SERIAL PRIMARY KEY,
  name VARCHAR(30) UNIQUE NOT NULL
);"

# appointments
$PSQL "CREATE TABLE appointments(
  appointment_id SERIAL PRIMARY KEY,
  time VARCHAR(30) NOT NULL,
  customer_id INT NOT NULL REFERENCES customers(customer_id),
  service_id INT NOT NULL REFERENCES services(service_id)
);"

#--- create some services ---#
SERVICES=("cut" "color" "perm" "style" "trim")
for service in "${SERVICES[@]}"
do
  $PSQL "INSERT INTO services(name) VALUES('"$service"')"
done
