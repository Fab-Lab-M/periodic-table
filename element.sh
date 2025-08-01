#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ $1 ]]
then
  ELEMENT_INPUT=$1
else
  echo -e "Please provide an element as an argument."
  exit
fi

if [[ $ELEMENT_INPUT =~ ^[0-9]+$ ]]
then
  ELEMENT_BY_NUMBER=$($PSQL "
    SELECT *
    FROM elements
    WHERE atomic_number = $ELEMENT_INPUT
  ")
  ELEMENT_ROW=$ELEMENT_BY_NUMBER
else
  ELEMENT_BY_SYMBOL=$($PSQL "
    SELECT *
    FROM elements
    WHERE symbol = '$ELEMENT_INPUT'
  ")

  ELEMENT_BY_NAME=$($PSQL "
    SELECT *
    FROM elements
    WHERE name = '$ELEMENT_INPUT'
  ")
  
  if [[ -z $ELEMENT_BY_SYMBOL ]]
  then
    ELEMENT_ROW=$ELEMENT_BY_NAME
  else    
    ELEMENT_ROW=$ELEMENT_BY_SYMBOL
  fi
fi

if [[ -z $ELEMENT_ROW ]]
then
  echo "I could not find that element in the database."
else
  IFS='|' read ATOMIC_NUMBER SYMBOL NAME <<< "$ELEMENT_ROW"

  PROPERTIES_ROW=$($PSQL"
    SELECT *
    FROM properties
    WHERE atomic_number = $ATOMIC_NUMBER
  ")

  IFS='|' read ATOMIC_NUMBER_P ATOMIC_MASS MELTING_POINT BOILING_POINT TYPE_ID <<< "$PROPERTIES_ROW"

  TYPE_ROW=$($PSQL "
    SELECT *
    FROM types
    WHERE type_id = $TYPE_ID
  ")

  IFS='|' read TYPE_ID_F TYPE <<< "$TYPE_ROW"

echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."

fi

