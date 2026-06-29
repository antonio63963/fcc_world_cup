#! /usr/bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
UPSERT_TEAM_GET_ID() {
  TEAM_NAME="$1"
  TEAM_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$TEAM_NAME'")
  
  if [[ -z $TEAM_ID ]]
  then
    INSERT_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$TEAM_NAME')")
    TEAM_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$TEAM_NAME'")
  fi
  echo $TEAM_ID
}

# Сбрасываю таблицы и id
RESET_TABLES_RESULT=$($PSQL "TRUNCATE teams, games RESTART IDENTITY")
if [[ -z $RESET_TABLES_RESULT ]]
  then
    echo -e "\n~~~NOT CLEANED UP THE TABLES~~~\n"
fi    

cat games.csv | while IFS="," read  YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
  do
    if [[ $YEAR == "year" ]]
      then
        continue
    fi

    WINNER_ID=$(UPSERT_TEAM_GET_ID "$WINNER")  
    OPPONENT_ID=$(UPSERT_TEAM_GET_ID "$OPPONENT") 

    INSERT_GAME_RESULT=$($PSQL "INSERT INTO 
    games(year, round, winner_id, opponent_id, winner_goals, opponent_goals)
    VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS)
    ")

    if [[ -z $INSERT_GAME_RESULT ]]
      then
        echo "FAILURE $INSERT_GAME_RESULT"
      else
        echo "SUCCESS $INSERT_GAME_RESULT"
    fi    

  done

