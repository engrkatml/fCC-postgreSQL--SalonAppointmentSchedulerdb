#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo -e "Welcome to my salon, how can I help you?\n"

SERVICES=$($PSQL "SELECT service_id, name FROM services")

CREATE_APPOINTMENT(){
  STORED_SERVICE_TIME=$($PSQL "INSERT INTO appointments(time, customer_id, service_id) VALUES ('$SERVICE_TIME', $CUSTOMER_ID, $SERVICE_ID_SELECTED)")
  echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
}

CHECK_PHONE_NUMBER() {
  REGISTERED_PHONE_NUMBER=$($PSQL "SELECT customer_id, name FROM customers WHERE phone='$CUSTOMER_PHONE'")
  if [[ -z $REGISTERED_PHONE_NUMBER ]]
  then
   echo -e "\nI don't have a record for that phone number, what's your name?"
   read CUSTOMER_NAME
   STORED_NAME=$($PSQL "INSERT INTO customers(phone, name) VALUES ('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
   CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
   SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")
   echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
   read SERVICE_TIME 
   
   CREATE_APPOINTMENT
  else 
  echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
  read SERVICE_TIME 

  CREATE_APPOINTMENT
  fi
}

MAIN_MENU() {
  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")
  
  CHECK_PHONE_NUMBER
  
}

LIST_OF_SERVICES() {
  if [[ $1 ]] 
  then
    echo -e "\n$1"
  fi
  
  echo "$SERVICES" | while IFS="|" read SERVICE_ID NAME 
  do 
    echo "$SERVICE_ID) $NAME service"
  done

  read SERVICE_ID_SELECTED
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")
  if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]] 
  then
    LIST_OF_SERVICES "I could not find that service. What would you like today?"
  else 
    SERVICE_AVAILABILITY=$($PSQL "SELECT service_id FROM services WHERE service_id=$SERVICE_ID_SELECTED")
     if [[ -z $SERVICE_AVAILABILITY ]]
     then
       LIST_OF_SERVICES "I could not find that service. What would you like today?"
     else
      MAIN_MENU
     fi
  fi
}



LIST_OF_SERVICES
