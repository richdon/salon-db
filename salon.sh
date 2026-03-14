#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"

# Show available services to user
SERVICES=$($PSQL "SELECT * FROM services;")
SELECT_SERVICES () {
  if [[ ! $1 ]]
  then
    echo "Welcome to My Salon, how can I help you?"
  else
    echo "I could not find that service. What would you like today?"
  fi
  while IFS="|" read -r ID SERVICE_NAME
  do
    echo "$ID) $SERVICE_NAME"
  done <<< "$SERVICES"
  read SERVICE_ID_SELECTED
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED; ")
}
# Ask/Read user input for service selection until a valid service is selected
SELECT_SERVICES

until [[ $SERVICE_NAME ]]
do
  SELECT_SERVICES 1
done

echo "you selected $SERVICE_NAME"
# Ask/Read in a phone number for the user and get customer name by phone number
echo "What's your phone number?"
read CUSTOMER_PHONE

CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'; ") 

# - If not exists: add the phone number and Ask/Read in user input for customer name, add new customer
if [[ ! $CUSTOMER_NAME ]]
then
  echo "I don't have a record for that phone number, what's your name?"
  read CUSTOMER_NAME
  $PSQL "INSERT INTO customers (name, phone) VALUES('$CUSTOMER_NAME', '$CUSTOMER_PHONE'); "
fi

# Ask/Read customer appointment time for their selected service
echo "What time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
read SERVICE_TIME

# add appointment for service to DB
CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE name='$CUSTOMER_NAME'; ")
$PSQL "INSERT INTO appointments(time, customer_id, service_id) VALUES('$SERVICE_TIME', $CUSTOMER_ID, $SERVICE_ID_SELECTED); "

echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."