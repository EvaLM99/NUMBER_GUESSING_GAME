#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME

# Vérifie longueur
while [[ $(echo -n "$USERNAME" | wc -m) -gt 22 ]]
do
  echo "Username too long, please enter one with 22 characters or less:"
  read USERNAME
done

# Vérifie si utilisateur existe
USER_ID=$($PSQL "SELECT user_id FROM users WHERE name='$USERNAME'")

if [[ -z $USER_ID ]]
then
  # Nouvel utilisateur
  $PSQL "INSERT INTO users(name) VALUES('$USERNAME')" > /dev/null
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE name='$USERNAME'")
  echo "Welcome, $USERNAME! It looks like this is your first time here."
else
  # Ancien utilisateur
  USER_STATS=$($PSQL "SELECT COUNT(game_id), MIN(number_guess) FROM games WHERE user_id=$USER_ID")
  IFS="|" read GAMES_PLAYED BEST_GAME <<< "$USER_STATS"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Génère le nombre secret
SECRET_NUMBER=$((RANDOM % 1000 + 1))
NUMBER_GUESS=0
GUESS=-1

echo "Guess the secret number between 1 and 1000:"

while [[ $GUESS -ne $SECRET_NUMBER ]]
do
  read GUESS

  # Vérifie que c’est un entier
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    continue
  fi

  NUMBER_GUESS=$((NUMBER_GUESS + 1))

  if [[ $GUESS -lt $SECRET_NUMBER ]]
  then
    echo "It's higher than that, guess again:"
  elif [[ $GUESS -gt $SECRET_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
  fi
done

echo "You guessed it in $NUMBER_GUESS tries. The secret number was $SECRET_NUMBER. Nice job!"

# Enregistre la partie
$PSQL "INSERT INTO games(user_id, number_guess) VALUES($USER_ID, $NUMBER_GUESS)" > /dev/null
